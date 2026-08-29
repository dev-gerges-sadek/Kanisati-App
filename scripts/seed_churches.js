const { initializeApp, applicationDefault } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const churches = require("./churches_seed_data.json");

initializeApp({ credential: applicationDefault() });
const db = getFirestore();

function tokenize(text) {
  return (text || "")
    .toLowerCase()
    .replace(/[^\p{L}\p{N}\s]/gu, " ")
    .split(/\s+/)
    .filter((t) => t.length > 1);
}

function buildKeywords(c) {
  const tokens = new Set([
    ...tokenize(c.nameEn),
    ...tokenize(c.nameAr),
    ...tokenize(c.areaEn),
    ...tokenize(c.areaAr),
    ...tokenize(c.addressEn),
    ...tokenize(c.denomination),
  ]);
  return Array.from(tokens);
}

async function run() {
  const batch = db.batch();
  for (const c of churches) {
    const ref = db.collection("churches").doc(c.id);
    batch.set(
      ref,
      {
        ...c,
        website: c.website || "",
        facebookUrl: c.facebookUrl || "",
        instagramUrl: c.instagramUrl || "",
        email: c.email || "",
        dataSource: "verified",
        searchKeywords: buildKeywords(c),
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true }
    );
  }
  await batch.commit();
  console.log(`Seeded ${churches.length} churches into Firestore.`);
}

run().catch((err) => {
  console.error(err);
  process.exit(1);
});