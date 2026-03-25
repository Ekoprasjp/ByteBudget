# bytebudget

Personal finance app built with Flutter.

## Local setup

1. Install dependencies:
```bash
flutter pub get
```

2. Configure Firebase for your own project:
- Android: create `android/app/google-services.json` from Firebase Console.
- iOS: create `ios/Runner/GoogleService-Info.plist` from Firebase Console.
- FlutterFire options: run:
```bash
flutterfire configure
```
This generates `lib/firebase_options.dart` locally.

3. Files in this repo that are examples only:
- `android/app/google-services.json.example`
- `ios/Runner/GoogleService-Info.plist.example`
- `lib/firebase_options.dart.example`

4. Security note:
- Real credential files are ignored by git and must not be committed.
- If credentials were ever committed before, rotate/revoke keys first.

## Run

```bash
flutter run
```
