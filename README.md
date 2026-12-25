# Mental Health Helpline

Mental Health Awareness and Helpline Directory App — a Flutter app (Android
first) built for VTU Community/Societal Project 1BCP308.

This app helps people reach mental health support quickly and look after their
wellbeing daily. It is **not** therapy, a diagnosis tool or an emergency
service.

## Status

v1 is being built one feature at a time:

| Step | Feature | Status |
| ---- | ------- | ------ |
| 1 | Project setup and navigation | Done |
| 2 | Helplines | Next |
| 3 | I need help now | Planned |
| 4 | Safety plan | Planned |
| 5 | SOS with location | Planned |
| 6 | Ambulance button (108) | Planned |
| 7 | Daily check-in | Planned |
| 8 | Breathing and grounding | Planned |
| 9 | Awareness articles | Planned |
| 10 | Mental math | Planned |

v2: binaural beats, counsellor and clinic directory, anti-stress games,
optional login. v3: community space.

## Requirements

- Flutter SDK 3.50.4 (stable), Dart 3.14.4
- Android SDK with an Android phone (Android 7.0 or newer is a safe minimum)
- A USB cable, and USB debugging turned on in the phone's Developer options

## Run the app on a real phone

1. On the phone: Settings → About phone → tap "Build number" 7 times, then
   Developer options → enable **USB debugging**.
2. Connect the phone by USB and tap **Allow** on the phone.
3. Check the phone is seen:

   ```bash
   flutter devices
   ```

4. Start the app:

   ```bash
   cd mental_health_helpline
   flutter run
   ```

5. To build an installable APK instead:

   ```bash
   flutter build apk --debug
   ```

   The file lands in `build/app/outputs/flutter-apk/app-debug.apk`.

## Checks

```bash
flutter analyze   # looks for code problems
flutter test      # runs the widget tests
```

## Project structure (lib/)

```
lib/
├── main.dart                    starts the app
├── app.dart                     app title, theme, first screen
├── theme/
│   └── app_theme.dart           colours and shared styles
├── navigation/
│   └── root_shell.dart          bottom navigation bar + five tabs
├── screens/
│   ├── home/home_screen.dart    urgent help button, check-in, shortcuts
│   ├── help/help_screen.dart    helplines, ambulance, SOS, safety plan
│   ├── tools/tools_screen.dart  breathing, mental math, sounds, games
│   ├── learn/learn_screen.dart  articles and directory
│   └── settings/settings_screen.dart
└── widgets/
    └── feature_preview.dart     shared "coming soon" list
```

## Safety and privacy rules (for every step)

- No AI therapist or chatbot giving crisis advice.
- Crisis wording is reviewed by a counsellor before release.
- Help is reachable in one tap from Home, offline, without login.
- Mood data and safety plan stay on the phone; collect as little as possible.
- Location permission is asked only when SOS is used.
- Start 18+; under-18 data needs parental consent under India's DPDP rules.
- Publish a privacy policy and a clear "not therapy" disclaimer.
- Never invent phone numbers: only Tele-MANAS 14416 / 1-800-891-4416,
  emergency 112, ambulance 108, and placeholders for anything unconfirmed.
