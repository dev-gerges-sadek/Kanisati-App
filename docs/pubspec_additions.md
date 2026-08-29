# pubspec.yaml additions

Your original `pubspec.yaml` wasn't included in the uploaded zip (only
`lib/`), so nothing there was modified. Add these dependencies to your
existing `dependencies:` block — everything else (flutter_bloc, equatable,
geolocator, cached_network_image, shared_preferences, latlong2, etc.) you
already have and none of it needs to change:

```yaml
dependencies:
  firebase_core: ^3.6.0
  cloud_firestore: ^5.4.4
  cloud_functions: ^5.1.4
```

That's it — only 3 new packages, all official FlutterFire packages, all
free. No paid or unnecessary packages were introduced (no rxdart, no
extra HTTP client — `cloud_functions` handles the AI call transport).

After adding them, run:

```bash
flutter pub get
flutterfire configure --project=<your-project-id>
```

`flutterfire configure` regenerates `lib/firebase_options.dart` with your
project's real (non-secret) client config and registers your Android/iOS
apps in Firebase — required before `Firebase.initializeApp()` in
`main.dart` will work.
