# Kanisati — Dynamic Backend Architecture

## A) Recommended Architecture

Clean, minimal-change layering added on top of the existing BLoC structure:

```
UI (unchanged widgets)
   │
Bloc (HomeBloc / MapBloc / new ChatBloc)
   │
Repository (ChurchRepository — same public methods as before + searchChurches)
   │
   ├── ChurchRemoteDataSource (interface)
   │      └── FirestoreChurchDataSource (Firebase impl)
   │
   └── ChurchLocalCache (shared_preferences JSON — offline fallback)

AI Chat: ChatBloc → AiChatRepository → Cloud Functions (askChurchAssistant)
                                           → Firestore (retrieval, deterministic)
                                           → Gemini Flash (grounded phrasing only)
```

No screen/widget had to change its rendering logic. `ChurchModel` kept every
existing field and method; new fields are additive with safe defaults.

## B) Firebase vs Supabase — Decision: **Firebase**

| Criterion | Firebase | Supabase |
|---|---|---|
| Flutter SDK maturity | Excellent, official, used by `geolocator`-style apps widely | Good, community-maintained (`supabase_flutter`) |
| Free tier for this scale (~20-500 churches, low write volume) | Firestore: 50k reads/1MB storage per day free forever | Free project pauses after 1 week inactivity on free tier; 500MB DB |
| Serverless functions for the AI proxy | Cloud Functions, generous free invocations, tight Firestore integration | Supabase Edge Functions (Deno) — also free-tier viable |
| Realtime updates (admin edits reflected live) | Native `snapshots()` streams | Native via Realtime/Postgres changes |
| Ops overhead for a small team | Fully managed, zero server maintenance | Fully managed, similar |
| Query model fit | Document store fits "one church = one doc" perfectly; no joins needed | Relational — overkill, no relational data here |

**Decision: Firebase (Firestore + Cloud Functions).** The data is naturally
document-shaped (one church, one record, no relations to other tables),
this project needs zero joins/transactions, and Firestore's free tier
comfortably covers the expected read volume. Supabase's relational model
and pausing-free-tier behavior make it a worse fit here, not because it's
inferior in general — for a project with relational data or SQL-heavy
reporting needs it would be the better pick.

## C) Required Services / APIs + Free-Tier Notes

| Service | Purpose | Free tier |
|---|---|---|
| Cloud Firestore | Church data store | 50k reads, 20k writes, 20k deletes/day, 1GiB storage — free forever |
| Firebase Cloud Functions (2nd gen) | AI proxy, keeps API key server-side | 2M invocations/month free |
| Google Gemini API (`gemini-2.0-flash`) | Grounded natural-language answers | Free tier daily request quota (see ai.google.dev/pricing) |
| Geolocator (existing dependency) | Real device GPS for "nearby" | Free, on-device |
| Wikipedia | Verified historical links (already curated per-church) | Free, no API key needed — plain URLs |
| Firebase Auth | *Not added* — app has no user accounts; avoided to prevent unnecessary complexity/cost |
| Firebase Storage | *Not added* — images already come from Wikimedia Commons URLs or bundled assets; avoided to keep everything on the free Spark-adjacent path |

No paid service is required at this scale.

## D) Database Schema (Firestore)

Single collection, `churches/{churchId}`:

```
churches/{id}
├─ nameAr, nameEn: string
├─ denomination: string ("orthodox" | "catholic" | "evangelical")
├─ areaAr, areaEn: string
├─ addressAr, addressEn: string
├─ phone: string
├─ latitude, longitude: number
├─ descriptionAr, descriptionEn: string
├─ isHistoric, hasMiracles: boolean
├─ miraclesAr, miraclesEn: string
├─ massTimes: array<string>
├─ images: array<string>              // Wikimedia URLs or "assets/..." bundled fallback
├─ rating: number
├─ wikipediaUrl: string
├─ website, facebookUrl, instagramUrl, email: string   // additive, default ""
├─ dataSource: string                 // "verified" | "unverified" — provenance flag
├─ searchKeywords: array<string>      // precomputed lowercase tokens for search
└─ updatedAt: timestamp
```

One collection is intentional — the dataset has no relations, so a
join-free document model keeps reads to exactly one round trip.

## E) Data Flow

1. **App start** → `HomeBloc` requests `ChurchRepository.getAllChurches()`.
2. Repository checks memory cache → else calls `FirestoreChurchDataSource`
   → on success, refreshes memory + `SharedPreferences` cache.
   → on failure (offline), serves last cached copy instead of erroring.
3. **Search** → debounced (350ms, client-side) → `searchChurches(query)` →
   Firestore `array-contains` on `searchKeywords`; falls back to an
   in-memory substring scan over the cached list if the backend query
   fails or the dataset is tiny.
4. **Nearby** → `Geolocator` gets real device coordinates → distance is
   computed locally with the Haversine formula against real Firestore
   coordinates (never AI-estimated).
5. **AI Chat** → user question (+ optional real GPS) → Cloud Function
   `askChurchAssistant` → deterministic Firestore retrieval (keyword or
   geo-nearest) → Gemini call constrained to that retrieved context only
   → response includes which church IDs grounded the answer, or an
   explicit "not available" flag if nothing matched.
6. **Content updates** → an admin edits a document directly in the
   Firebase Console (or a future lightweight admin tool) → no app
   rebuild needed; `watchAllChurches()` stream is available if live
   in-app refresh is later wired to a UI trigger.

## F) Files Modified / Added

**Modified (minimal, behavior-preserving):**
- `lib/features/home/data/models/church_model.dart` — additive fields + `fromMap`/`toMap`
- `lib/features/home/data/repositories/church_repository.dart` — now backend-driven, same public API + `searchChurches`
- `lib/features/home/presentation/bloc/home_bloc.dart` / `home_event.dart` / `home_state.dart` — added search event/state
- `lib/features/home/presentation/screens/home_screen.dart` — added search bar + AI chat entry icon
- `lib/core/localization/app_localizations.dart`, `l10n/en.json`, `l10n/ar.json` — new strings
- `lib/main.dart` — Firebase initialization

**Added (new files only, nothing else touched):**
- `lib/core/errors/church_exceptions.dart`
- `lib/features/home/data/datasources/{church_remote_data_source.dart, firestore_church_data_source.dart, church_local_cache.dart}`
- `lib/features/home/presentation/widgets/church_search_bar.dart`
- `lib/features/ai_chat/**` (full new feature: model, repository, bloc, screen, widget)
- `lib/firebase_options.dart` (placeholder — regenerate with `flutterfire configure`)
- `functions/index.js`, `functions/package.json`
- `firestore.rules`, `firestore.indexes.json`, `firebase.json`
- `scripts/seed_churches.js`, `scripts/churches_seed_data.json` (the original 20 churches, extracted verbatim)

**Untouched:** map feature, church_details feature, settings feature, splash — all UI/widgets unchanged.

## G) Implementation Plan (steps taken)

1. Inspect project, identify `ChurchRepository`'s hard-coded list as the single seam.
2. Extract the 20 existing churches verbatim into `scripts/churches_seed_data.json` (no data invented or altered).
3. Extend `ChurchModel` additively; write `ChurchRemoteDataSource`/`FirestoreChurchDataSource`/`ChurchLocalCache`.
4. Rewrite `ChurchRepository` to use the data source + cache, preserving its original method signatures; add `searchChurches`.
5. Add `SearchChurchesEvent` to `HomeBloc`; add a debounced search bar widget; wire into `home_screen.dart`.
6. Build the `ai_chat` feature end-to-end (model/repo/bloc/UI) calling a Cloud Function.
7. Write the Cloud Function with deterministic retrieval + grounded, refusal-capable LLM prompting.
8. Write Firestore security rules (public read, no client writes) and indexes.
9. Write the seed script that uploads the extracted churches, tagged `verified`.
10. Wire `Firebase.initializeApp()` into `main.dart`; leave `firebase_options.dart` as a placeholder for `flutterfire configure`.

## H) Setup Steps To Go Live

```bash
# 1. Create/connect your Firebase project and generate real client config
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id>

# 2. Add dependencies (see pubspec_additions.md) then
flutter pub get

# 3. Deploy Firestore rules/indexes
firebase deploy --only firestore:rules,firestore:indexes

# 4. Seed the database with the real church data
cd scripts
npm install firebase-admin
export GOOGLE_APPLICATION_CREDENTIALS=/path/to/serviceAccountKey.json
node seed_churches.js

# 5. Set the AI secret and deploy the function
firebase functions:secrets:set GEMINI_API_KEY
cd functions && npm install
firebase deploy --only functions

# 6. Run the app
flutter run
```
