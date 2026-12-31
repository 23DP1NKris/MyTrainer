# MyTrainer

![MyTrainer](store/feature-1024x500.png)

A food diary, strength training and progress in one Android app, in Latvian,
English and Russian.

- **Food:** search, barcode, photo, voice or typing; common foods, Latvian shop
  products and fast food with their nutritional values.
- **Training:** 99 exercises, ready and own programs, sets with a rest timer,
  finished workouts from a spoken or typed description.
- **Progress:** weight, strength and calorie charts, goals, a leaderboard,
  training analysis and a progressive overload plan.
- Works without internet; everything is sent once there is a connection.

Premium and the ads are a demonstration: nothing is charged and no advertising
network is connected.

## Building

Flutter 3.41 and Android Studio are needed. The server is a Supabase project,
see [supabase/README.md](supabase/README.md).

```
flutter pub get
flutter run
flutter test
```

The icons come from `tool/logo.png` (`dart run tool/icons.dart`), the plate
sound from `tool/plates_sound.py`.

## Releasing

1. Once: `powershell -ExecutionPolicy Bypass -File tool\release_key.ps1` makes
   the release key. Without it the build is signed for testing only.
2. Raise `version` in `pubspec.yaml`.
3. `flutter build appbundle --release`; the file for Google Play is
   `build/app/outputs/bundle/release/app-release.aab`.
4. Texts for the store page are in [store/listing.md](store/listing.md), the
   icon and the top picture beside it.

A phone with a test build refuses the first release build, because the key
differs: sync the data, uninstall the test build and install the new one.

Still needed for Google Play:

- A public web page with the privacy policy and a way to ask for the deletion of
  an account, and a working contact address (`contactEmail` in
  `lib/profile/privacy_page.dart`).
- `USE_EXACT_ALARM` is only allowed for alarm and calendar apps. Without it the
  app has to ask for `SCHEDULE_EXACT_ALARM`, or reminders may come late.
- Real payments through Google Play Billing, or no Premium page; a real
  advertising network, or no sample ads.
