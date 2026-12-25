# AGENTS.md — Mental Health Helpline app

Guidance for AI coding agents (and the human developer) working in this
repository. Read this whole file before making changes.

## 1. What this app is

**Mental Health Awareness and Helpline Directory App** — an Android-first
Flutter app that helps people reach mental health support quickly and look
after their wellbeing daily.

- College project: VTU Community/Societal Project **1BCP308**, semester 3,
  topic 43.
- It will be launched first at **Bangalore Institute of Technology (BIT)**,
  college-wide, then publicly.
- **It is NOT therapy, NOT a diagnosis tool and NOT an emergency service.**

## 2. Developer and constraints

- Solo developer, new to app development, building with AI help.
- Heavy coding, minimal field work.
- Android first; built in Flutter so iOS stays possible later.
- Estimated timeline: 14–16 weeks.

## 3. Features

| Feature | What it does | Rating (/10) | Version |
| --- | --- | --- | --- |
| One-tap helplines | Works offline. Tele-MANAS 14416 or 1-800-891-4416, emergency 112, college counsellor (number to be confirmed) | 10 | v1 |
| I need help now | For suicidal thoughts: calm screen, call buttons, trusted contact | 10 | v1 |
| Safety plan | User's warning signs, coping steps, people to call, safe places | 9 | v1 |
| SOS with location | Opens a pre-filled SMS with current location to trusted contacts; the user presses send | 8 | v1 |
| Ambulance button | Opens the dialer with 108; no booking system | 8 | v1 |
| Daily check-in | "How are you feeling today?" with a private weekly trend | 8 | v1 |
| Breathing and grounding | Guided exercises with a timer | 8 | v1 |
| Awareness articles | Short articles from official sources | 7 | v1 |
| Mental math | Timed or untimed rounds, levels, personal streaks; no public leaderboard at first | 6 | v1 |
| Binaural beats | Optional sound modes with a timer | 6 | v2 |
| Counsellor and clinic directory | Verified entries only, with call and map links | 8 | v2 |
| Anti-stress games | One or two simple relaxing games | 5 | v2 |
| User login | Optional; help screens never require it | 4 | v2 |
| Community space | Topic discussions with moderators, report and block, crisis handling | 6 | v3 |

### Binaural beats (v2) details

| Mode | Beat | Evidence |
| --- | --- | --- |
| Sleep (delta) | 1–4 Hz | Early, mixed |
| Calm (theta) | 4–8 Hz | Some support for anxiety |
| Relax (alpha) | 8–13 Hz | Limited |
| Focus (beta) | 13–30 Hz | Mixed |

- Generate two tones in the app (e.g. 200 Hz left, 210 Hz right gives a 10 Hz
  beat). Matching modes to moods is a design choice, not a proven prescription.
- Say "may help you relax", never "treats".
- Require headphones, advise low volume, not while driving, and ask users with
  epilepsy to check with a doctor first.

## 4. Screens

- **Home**: large "I need help now" button, check-in, shortcuts.
- **Help**: helplines, ambulance, SOS, safety plan.
- **Tools**: breathing, mental math, sounds, games.
- **Learn**: articles and directory.
- **Settings**: trusted contacts, privacy policy, disclaimer, delete my data.
  Community and login come later.

## 5. Safety and privacy rules (never break these)

- **No AI therapist or chatbot** giving crisis advice.
- Crisis wording must be **reviewed by a counsellor before release**.
- Help must be reachable in **one tap from Home, offline, without login**.
- Keep mood data and safety plan **on the phone**; collect as little as possible.
- Ask for **location permission only when SOS is used**, and explain why.
- No **automatic calls or SMS**. The dialer opens pre-filled; the SMS app opens
  pre-filled and the user presses send. Never request `CALL_PHONE` or
  `SEND_SMS` permissions or read phone state/contacts.
- Start **18+**; under-18 data needs parental consent under India's DPDP rules.
- Publish a privacy policy and a clear "not therapy" disclaimer.
- **Never invent phone numbers.** Only these are confirmed by the brief:
  - Tele-MANAS: **14416** and **1-800-891-4416**
  - Emergency: **112**
  - Ambulance: **108** (added in its own step)
  - Anything else (e.g. the college counsellor) stays a clearly marked
    placeholder until the developer confirms the real number.
- Do not make medical claims ("treats", "cures"); use cautious wording
  ("may help you relax").
- User-facing features must be honest: placeholder buttons must say so.

## 6. Build order (v1) and progress

Build v1 one feature at a time, in this order. After each step: run
`flutter analyze` and `flutter test`, then stop and wait for the developer to
confirm on a real phone.

| Step | Feature | Status |
| --- | --- | --- |
| 1 | Project setup and navigation | Done |
| 2 | Helplines (offline, tap to open dialer) | Done |
| — | Trusted contacts + SOS with location (pulled forward at the developer's request; in the brief's numbering this is Step 5) | Done |
| 3 | I need help now (calm screen for suicidal thoughts) | Done (wording pending counsellor review) |
| 4 | Safety plan | Not started |
| 6 | Ambulance button (108) | Not started |
| 7 | Daily check-in | Not started |
| 8 | Breathing and grounding | Done |
| 9 | Awareness articles | Not started |
| 10 | Mental math | Done |

v2: binaural beats, counsellor/clinic directory, anti-stress games, optional
login. v3: community space.

### Timeline from the brief

| Weeks | Work |
| --- | --- |
| 1–2 | Learn Flutter basics, meet the college counsellor, draw screens, freeze v1 |
| 3–10 | Build v1 one feature at a time |
| 11–12 | Counsellor review and testing with classmates |
| 13–16 | Closed testing, fixes, launch at BIT. v2 and v3 afterwards |

## 7. Launch checklist (from the brief)

- [ ] Check whether Google Play treats this as a health app needing an
      organisation account; ask if BIT can publish it.
- [ ] A new personal Play account needs 12 testers opted in for 14 days in a
      row before public release.
- [ ] Complete the Play health apps declaration and privacy details.
- [ ] Re-check all phone numbers before each release.
- [ ] Counsellor has reviewed all crisis wording.
- [ ] Privacy policy and "not therapy" disclaimer published.

## 8. Tech stack and commands

- Flutter **3.50.4** stable (Dart 3.14.4), installed at `~/flutter`
  (`~/flutter/bin` is on PATH via `~/.zshrc`).
- Android SDK at `~/Library/Android/sdk`; Java from Android Studio's JBR.
- Project: `mental_health_helpline/` — application ID / namespace
  **`com.thevl.mindhelp`**. Display name "Mental Health Helpline".
- Platforms: Android (primary), iOS scaffold kept for later.
- Material import: use `package:material_ui/material_ui.dart` (the Material
  widgets are the `material_ui` package in this Flutter version; importing
  `package:flutter/material.dart` triggers deprecation warnings).
- State: plain `StatefulWidget`/`ChangeNotifier` + explicit constructor
  injection. No state-management package.
- On-device storage: `shared_preferences` only. No servers, no analytics, no
  accounts in v1.
- Packages added for real features: `url_launcher` (opens `tel:` / `sms:`
  links), `shared_preferences` (trusted contacts on device), `geolocator`
  (current location for SOS).
- Declared Android permissions: `ACCESS_FINE_LOCATION`,
  `ACCESS_COARSE_LOCATION` only. Never add `CALL_PHONE`, `SEND_SMS`,
  `READ_CONTACTS` or background location. Debug builds also show `INTERNET`
  from Flutter's debug manifest; the main manifest has none.

```bash
cd ~/mental_health_helpline
flutter analyze          # must report "No issues found!"
flutter test             # all tests must pass
flutter run              # run on a connected Android phone
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

## 9. Code map

```
lib/
├── main.dart                    starts the app, loads on-device data
├── app.dart                     MaterialApp: title, theme, RootShell
├── theme/app_theme.dart         colours and shared styles
├── data/calm_exercises.dart     breathing rhythms + grounding steps
├── data/helplines.dart          confirmed helpline list + placeholder
├── models/trusted_contact.dart  TrustedContact model (+ JSON)
├── services/
│   ├── external_links.dart      tel:/sms: link helpers (url_launcher)
│   ├── trusted_contacts_store.dart  on-device contacts (max 3)
│   ├── location_service.dart    device location (geolocator)
│   ├── math_stats_store.dart    private best score and streak on phone
│   ├── mental_math.dart         question generator for easy/medium/hard
│   ├── sos_flow.dart            shared countdown / location / SMS flow
│   └── sos_message.dart         builds the SOS SMS text
├── navigation/root_shell.dart   bottom navigation + five tabs
├── screens/
│   ├── home/home_screen.dart
│   ├── help/help_screen.dart
│   ├── help/help_now_screen.dart    Step 3 calm screen
│   ├── help/sos_countdown_dialog.dart
│   ├── tools/breathing_screen.dart    breathing timer
│   ├── tools/grounding_screen.dart    5-4-3-2-1 senses exercise
│   ├── tools/mental_math_screen.dart  easy to hard rounds, timed/untimed
│   ├── tools/tool_routes.dart         opens a tool screen by id
│   ├── tools/tools_screen.dart
│   ├── learn/learn_screen.dart
│   ├── settings/settings_screen.dart
│   └── settings/contact_form_dialog.dart
└── widgets/
    └── feature_preview.dart     shared "coming soon" list cards
test/
├── widget_test.dart             app-wide navigation + Settings→SOS flow
├── helplines_data_test.dart     only confirmed numbers, placeholder checks
├── help_screen_test.dart        dialer links, placeholder, friendly errors
├── trusted_contact_test.dart    phone/name validation, JSON
├── trusted_contacts_store_test.dart  add/edit/delete, max 3, persistence
├── settings_screen_test.dart    contacts UI (add, edit, delete, limit)
├── breathing_grounding_test.dart  breathing and grounding timers
├── external_links_test.dart     sms: body encoding (%20, not '+')
├── sos_message_test.dart        SMS text with/without coordinates
├── sos_flow_test.dart           countdown, cancel, location, SMS, no contacts
├── help_now_screen_test.dart    Step 3 calm screen buttons and SOS
└── mental_math_test.dart        levels, scoring, private streak
```

## 10. Working agreements for AI agents

1. Keep code simple, readable and commented for a beginner.
2. Make changes consistent with the existing files, names and patterns.
3. Never add an AI chatbot, hidden data collection, medical claims or invented
   phone numbers.
4. External side effects (URL launching, location) go behind small injectable
   interfaces so widget tests can use fakes; do not call real plugins in tests.
5. Add/adjust tests for every feature; update this file's progress table and
   the README status table when a step is finished.
6. Commit after each verified step (repository-local git).
7. If unsure about a package, a permission or a Play Store rule, say so instead
   of guessing.

## 11. Progress log

- **Step 1 — done**: Flutter SDK installed, project created, five-tab
  navigation shell (Home, Help, Tools, Learn, Settings), theme, placeholder
  lists, 4 widget tests, debug APK built. Package ID later changed to
  `com.thevl.mindhelp`.
- **Step 2 — done**: offline Helplines list on the Help tab. Confirmed
  numbers only: Tele-MANAS 14416, Tele-MANAS 1-800-891-4416, emergency 112.
  Tapping opens the dialer via `tel:` links (`url_launcher`); no call is
  placed automatically and no call permission is requested. College counsellor
  shown as a non-tappable "Number to be confirmed" placeholder.
- **Trusted contacts + SOS with location — done** (pulled forward from brief
  step 5): Settings tab lets the user add, edit and delete up to 3 trusted
  contacts, saved only on device with `shared_preferences`. Help tab has an
  SOS card: no contacts → dialog with "Add contact" (opens Settings) and
  "Call 112"; with contacts → 5-second cancellable countdown, then location
  (permission asked only here, via `geolocator`, 10 s limit), then the SMS app
  opens pre-filled with all contacts and a message with coordinates + Google
  Maps link (`sms:` link via `url_launcher`). No SMS is sent automatically and
  no SMS/call permission is requested. If location is off/denied/unavailable
  the message still opens and says the location could not be found. If the
  SMS app cannot open, the message is shown to copy plus a Call 112 button.
- **SOS fixes — done**: SMS body is encoded with `Uri.encodeComponent` (spaces
  are `%20`, not `+`); map link is `https://maps.google.com/?q=LAT,LNG`; when
  a fresh fix fails the phone's last known location (`Geolocator.getLastKnownPosition`)
  is used and the SMS says how old it is. If there is no cached location either,
  the SMS still says the location could not be found.
- **Step 3 — done (wording pending counsellor review)**: "I need help now"
  calm screen opened in one tap from the Home button and linked from the Help
  tab. Offline, short calm wording, no chatbot, no mention of self-harm
  methods. Large dialer-only buttons for Tele-MANAS 14416, emergency 112 and
  each saved trusted contact, plus the same cancellable SOS flow (countdown,
  location with last-known fallback, pre-filled SMS). With no trusted contact
  saved, says so honestly and offers a link to Settings. The screen states
  "Wording pending counsellor review." The SOS flow was extracted into
  `services/sos_flow.dart` so Help and HelpNow share it.
- **SOS accuracy and WhatsApp option — done**: high-accuracy location fix;
  fresh fixes include "accurate to about X m", while last known locations keep
  their age and are labelled approximate. After the countdown, SMS stays the
  main action ("Open SMS to all contacts"), plus "Share on WhatsApp" for one
  chosen trusted contact via `https://wa.me/NUMBER?text=ENCODED_MESSAGE`
  (+91 added only to 10-digit Indian numbers; "+" and spaces stripped). If
  WhatsApp cannot open, the SMS option stays available. Nothing is sent
  automatically.
- **Step 8 — done**: offline Breathing timer (Slow breathing and Box breathing,
  phases, pause/reset, rounds) and 5-4-3-2-1 Grounding senses exercise with a
  per-step timer and next/restart controls. Available from the Tools tab with
  cautious wording ("may help you feel steadier", not treatment).
- **Step 10 — done**: offline Mental math with Easy, Medium and Hard levels,
  timed (20 s per question) or untimed 10-question rounds, instant feedback,
  and a private best score and streak saved on this phone with
  `shared_preferences`. No account or public leaderboard.
- **Next**: Step 4 (safety plan), Step 6 (ambulance button), or the remaining
  requested tools, as the developer confirms.
