/**
 * Cloud Functions backend for Kanisati.
 *
 * Only ONE callable is defined: askChurchAssistant. It is the sole place
 * that talks to the LLM, so the API key lives only in Functions config /
 * Secret Manager and never in the Flutter client.
 *
 * Design goal (per the project's "no hallucination" requirement):
 *   1. Pull candidate churches from Firestore using cheap, deterministic
 *      matching (keyword overlap, or nearest-by-coordinates if the client
 *      sent GPS coordinates). This is REAL data, never invented.
 *   2. Build a context block from ONLY those verified Firestore fields.
 *   3. Ask the LLM to answer using ONLY that context, and to say so
 *      explicitly if the context doesn't contain the answer.
 *   4. Return the church IDs actually used, so the client can show a
 *      "based on verified data" badge instead of a blank assertion.
 *
 * If no relevant church is found, we skip the LLM call entirely and
 * return a canned "no verified information" response — cheaper AND safer.
 */

const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { defineSecret } = require("firebase-functions/params");
const admin = require("firebase-admin");
const fetch = require("node-fetch");

admin.initializeApp();
const db = admin.firestore();

// Stored via: firebase functions:secrets:set GEMINI_API_KEY
// Free tier: Gemini 1.5 Flash / 2.0 Flash has a generous free daily quota
// (see https://ai.google.dev/pricing) — chosen specifically to keep the
// AI feature inside a $0 budget for this project's scale.
const GEMINI_API_KEY = defineSecret("GEMINI_API_KEY");
const GEMINI_MODEL = "gemini-2.0-flash";

/** Haversine distance in km — same math the app uses via Geolocator. */
function distanceKm(lat1, lng1, lat2, lng2) {
  const R = 6371;
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLng = ((lng2 - lng1) * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos((lat1 * Math.PI) / 180) *
      Math.cos((lat2 * Math.PI) / 180) *
      Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

function tokenize(text) {
  return (text || "")
    .toLowerCase()
    .replace(/[^\p{L}\p{N}\s]/gu, " ")
    .split(/\s+/)
    .filter((t) => t.length > 1);
}

/**
 * Deterministic retrieval: no AI involved in deciding WHICH churches are
 * relevant, only in phrasing the answer about them.
 */
async function findCandidateChurches({ question, lat, lng }) {
  const snap = await db.collection("churches").get();
  const all = snap.docs.map((d) => ({ id: d.id, ...d.data() }));

  // "near me" / "nearest" style queries -> sort by real geolocation.
  const wantsNearby = /near|nearest|close to|قريب|أقرب/i.test(question);
  if (wantsNearby && typeof lat === "number" && typeof lng === "number") {
    return all
      .map((c) => ({ ...c, _distanceKm: distanceKm(lat, lng, c.latitude, c.longitude) }))
      .sort((a, b) => a._distanceKm - b._distanceKm)
      .slice(0, 5);
  }

  // Otherwise: keyword overlap against precomputed searchKeywords, plus
  // raw name/area tokens as a fallback for a small dataset.
  const qTokens = new Set(tokenize(question));
  const scored = all.map((c) => {
    const haystack = new Set([
      ...(c.searchKeywords || []),
      ...tokenize(c.nameEn),
      ...tokenize(c.nameAr),
      ...tokenize(c.areaEn),
      ...tokenize(c.areaAr),
      ...tokenize(c.denomination),
    ]);
    let score = 0;
    for (const t of qTokens) if (haystack.has(t)) score++;
    return { ...c, _score: score };
  });

  const matched = scored.filter((c) => c._score > 0).sort((a, b) => b._score - a._score);
  return matched.slice(0, 5);
}

function buildContext(churches) {
  return churches
    .map((c, i) => {
      const lines = [
        `[Church ${i + 1}] ${c.nameEn} (${c.nameAr})`,
        `Denomination: ${c.denomination}`,
        `Area: ${c.areaEn}`,
        `Address: ${c.addressEn}`,
        `Coordinates: ${c.latitude}, ${c.longitude}`,
        c._distanceKm != null ? `Distance from user: ${c._distanceKm.toFixed(1)} km` : null,
        `Phone: ${c.phone || "unknown"}`,
        `Mass times: ${(c.massTimes || []).join(", ") || "unknown"}`,
        `Description: ${c.descriptionEn}`,
        c.hasMiracles ? `Miracles/history: ${c.miraclesEn}` : null,
        `Data source: ${c.dataSource || "verified"}`,
        c.wikipediaUrl ? `Wikipedia: ${c.wikipediaUrl}` : null,
      ].filter(Boolean);
      return lines.join("\n");
    })
    .join("\n\n");
}

const SYSTEM_PROMPT = `You are a factual assistant for the Kanisati app, which lists churches in Egypt.
Rules you must follow strictly:
1. Answer ONLY using the CONTEXT block provided below. Do not use outside knowledge.
2. Never invent an address, phone number, coordinate, mass time, or historical claim that is not in the CONTEXT.
3. If the CONTEXT does not contain enough information to answer, say clearly that the information is not available in the verified database — do not guess.
4. Keep answers concise (2-4 sentences) and mention which church(es) the answer refers to by name.
5. If the user asked for the nearest church and distances are present in the CONTEXT, use those exact distances.`;

exports.askChurchAssistant = onCall(
  { secrets: [GEMINI_API_KEY], cors: true, region: "us-central1" },
  async (request) => {
    const question = (request.data?.question || "").toString().trim();
    const lat = request.data?.lat;
    const lng = request.data?.lng;

    if (!question) {
      throw new HttpsError("invalid-argument", "question is required");
    }
    if (question.length > 500) {
      throw new HttpsError("invalid-argument", "question too long");
    }

    const candidates = await findCandidateChurches({ question, lat, lng });

    if (candidates.length === 0) {
      return {
        answer:
          "I don't have verified information about that in the church database yet. Try rephrasing, or browse the map/search instead.",
        churchIds: [],
        unverified: true,
      };
    }

    const context = buildContext(candidates);
    const prompt = `${SYSTEM_PROMPT}\n\nCONTEXT:\n${context}\n\nUSER QUESTION:\n${question}`;

    const resp = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent?key=${GEMINI_API_KEY.value()}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ role: "user", parts: [{ text: prompt }] }],
          generationConfig: { temperature: 0.2, maxOutputTokens: 300 },
        }),
      }
    );

    if (!resp.ok) {
      const body = await resp.text();
      console.error("Gemini API error", resp.status, body);
      throw new HttpsError("internal", "assistant_unavailable");
    }

    const json = await resp.json();
    const text =
      json?.candidates?.[0]?.content?.parts?.map((p) => p.text).join("") ||
      "I couldn't generate an answer from the verified data right now.";

    return {
      answer: text,
      churchIds: candidates.map((c) => c.id),
      unverified: false,
    };
  }
);
