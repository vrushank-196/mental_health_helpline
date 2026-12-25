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
| 2 | Helplines | Done |
| 3 | I need help now | Done (wording pending counsellor review) |
| 4 | Safety plan | Planned |
| 5 | SOS with location + trusted contacts | Done (built ahead of steps 3–4) |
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
├── main.dart                    starts the app, loads saved trusted contacts
├── app.dart                     app title, theme, first screen
├── theme/
│   └── app_theme.dart           colours and shared styles
├── data/
│   └── helplines.dart           confirmed helpline numbers + placeholder
├── models/
│   └── trusted_contact.dart     trusted contact model + phone/name checks
├── services/
│   ├── external_links.dart      tel:/sms: links (opens dialer/SMS app)
│   ├── trusted_contacts_store.dart  saves up to 3 contacts on the phone
│   ├── location_service.dart    current location for SOS (geolocator)
│   ├── sos_flow.dart            shared countdown / location / SMS flow
│   └── sos_message.dart         builds the SOS SMS text
├── navigation/
│   └── root_shell.dart          bottom navigation bar + five tabs
├── screens/
│   ├── home/home_screen.dart    urgent help button, check-in, shortcuts
│   ├── help/help_screen.dart    SOS card, helplines, coming soon
│   ├── help/help_now_screen.dart    "I need help now" calm screen
│   ├── help/sos_countdown_dialog.dart  5-second cancellable countdown
│   ├── tools/tools_screen.dart  breathing, mental math, sounds, games
│   ├── learn/learn_screen.dart  articles and directory
│   ├── settings/settings_screen.dart   trusted contacts list
│   └── settings/contact_form_dialog.dart  add/edit contact form
└── widgets/
    └── feature_preview.dart     shared "coming soon" list
```

## Permissions

- `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` — declared for SOS only.
  Android asks the user the first time they run SOS (after the 5-second
  countdown); never at app startup.
- No `CALL_PHONE`, no `SEND_SMS`, no contacts or storage permissions. The
  dialer and SMS app open pre-filled and the user presses call/send.
- Debug builds also contain `INTERNET` because Flutter's debug tooling needs
  it to talk to your computer; release builds do not request internet.

## Packages added

- `url_launcher` — opens `tel:` and `sms:` links in the phone's own apps.
- `shared_preferences` — stores trusted contacts only on this device.
- `geolocator` — gets the current location for SOS.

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
