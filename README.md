# Kanisati — Dynamic Backend Upgrade

This is the redesigned `lib/` tree plus backend infrastructure for the
Kanisati church-directory app, converting hard-coded church data into a
Firebase-backed, searchable, AI-assisted architecture — with minimal
changes to existing UI code.

**Start here:** `docs/ARCHITECTURE.md` — full decision rationale (Firebase
vs Supabase), schema, data flow, exact file list, and setup steps.

**Also see:**
- `docs/pubspec_additions.md` — the 3 new dependencies to add
- `functions/index.js` — the grounded, no-hallucination AI assistant backend
- `scripts/seed_churches.js` + `scripts/churches_seed_data.json` — migrates
  your original 20 real churches into Firestore, verbatim, tagged `verified`
- `firestore.rules` / `firestore.indexes.json` / `firebase.json` — backend config

## What changed vs. what didn't

- **Didn't change:** any screen's visual design, the map, church details,
  settings, splash — all pixel-identical to before.
- **Changed minimally:** `ChurchModel` (additive fields only),
  `ChurchRepository` (same method names, now backend-driven),
  `HomeBloc`/`home_screen.dart` (added search + an AI-chat entry icon).
- **Added, net-new:** the Firestore data source + offline cache, the
  `ai_chat` feature, and all backend/infra files listed above.

## Quick start

```bash
flutterfire configure --project=<your-project-id>
# add the 3 deps from docs/pubspec_additions.md, then:
flutter pub get
firebase deploy --only firestore:rules,firestore:indexes,functions
node scripts/seed_churches.js   # after setting GOOGLE_APPLICATION_CREDENTIALS
flutter run
```
