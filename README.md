# Ask Anything

A Flutter app for **Android, iOS and web** where adults can ask for help with anything:
advice, tech support, emotional support, office tasks, and **government errands done on
their behalf**.

**Who provides help:** only Ask Anything's own associates and approved professionals. Users
can't sign themselves up as providers. They can only apply to join the team, and your team
reviews each application outside the app. (Internally the code still calls providers
`Helper`.)

## Features

| Area | What's included |
|---|---|
| **16 help categories** | Life advice · Tech support · Emotional support · Office tasks · Government errands · Legal guidance · Money & finance · Health navigation · Errands & delivery · Home & repairs · Learning & tutoring · Translation & writing · Travel & visa · Business help · Elderly & family care · Anything else. Each has its own subcategories. |
| **Ask flow** | Category and subcategory, title and details, attachments, help mode (chat / voice / video / in person), location for errands, preferred date, urgency, budget, **anonymous asking**, and an authorization notice for government-office errands. |
| **Offers and matching** | Associates send offers with a price and ETA. You compare and accept one, or send a request straight to an associate from their profile. |
| **Request tracking** | Posted → Matched → In progress → Done progress bar, cancel (with refund), report a problem, mark done to release payment, then rate and review. |
| **Chat** | Per-request chat with safety notices, plus call and video-call entry points. |
| **Our team directory** | Search, filters (online now, licensed pros, saved, category), sorting, and badges ("Ask Anything associate", "Approved professional", background checked). Profiles show stats, skills, languages and reviews. |
| **Community Q&A** | Anyone can ask a public question for free (optionally anonymously) and upvote. **Only associates answer**. Each question has an "Ask privately" button that turns it into a request. |
| **Wallet and escrow** | Balance, top-up (card / mobile money / bank), payments held in escrow until the job is done, refunds, and transaction history. |
| **Safety centre** | Emergency and crisis contacts, safe-use tips, and crisis banners on sensitive categories. |
| **Account** | Onboarding with an 18+ check, sign up / sign in / guest mode, edit profile, **apply to join the team** (the application is reviewed; it gives no access), notifications. |
| **Accessibility** | Light / dark / system theme, adjustable text size, a language setting, and a responsive layout (bottom navigation on phones, navigation rail on tablets and desktop web). |
| **Persistence** | Your profile, requests, chats, wallet and settings are saved on the device (`shared_preferences`). |

## Run it

You need the Flutter SDK. This project targets the current stable release (Flutter 3.50 / Dart 3.14).

```bash
flutter pub get
flutter run                 # pick an Android emulator, iOS simulator or Chrome
flutter run -d chrome       # web
flutter test                # unit and widget tests
```

Release builds:

```bash
flutter build apk --release        # Android
flutter build appbundle --release  # Google Play
flutter build ipa --release        # iOS (on macOS, with Xcode)
flutter build web --release        # output in build/web
```

## Test APK (Android)

`flutter build apk --release` creates `build/app/outputs/flutter-apk/app-release.apk`.
Without a signing setup it's signed with the debug key. That's fine for installing on test
phones, but Google Play won't accept it. For Play Store upload, create an upload keystore
and set `signingConfigs` in `android/app/build.gradle.kts`. Requires Android 7.0 (API 24)
or newer.

## Project structure

```
lib/
  main.dart                  App entry point, theme, chooses onboarding / auth / main shell
  models/models.dart         HelpCategory, Helper, HelpRequest, Offer, ChatMessage, …
  data/
    categories.dart          All help categories and subcategories
    sample_data.dart         Demo helpers and community posts
    api_service.dart         ApiService interface + MockApiService
  state/app_state.dart       ChangeNotifier holding all app state, with persistence
  theme/app_theme.dart       Material 3 light and dark themes
  screens/                   One file per screen (home, ask, requests, chat, wallet, …)
  widgets/common.dart        Shared widgets (cards, badges, chips, empty states)
test/                        State and widget tests
```

## Going to production

The app runs fully offline on demo data, so you can try every flow right away. Before launch you need to:

1. **Backend.** Implement `ApiService` (`lib/data/api_service.dart`) against your server
   (Firebase, Supabase or your own REST API) and swap it in `main.dart`. Helpers, offers,
   chat and community posts should come from the server.
2. **Authentication.** Replace the demo sign-in in `auth_screen.dart` with real auth
   (for example Firebase Auth with email and phone OTP).
3. **Payments.** Replace `AppState.topUp` and escrow with a payment provider
   (Stripe, Chapa, Telebirr, M-Pesa, PayPal…). Escrow release must happen on the server.
4. **Real-time chat and calls.** Use something like Firestore or WebSockets for chat, and
   Agora, Twilio or WebRTC for voice and video.
5. **Uploads.** Add `file_picker` / `image_picker` where the app currently shows placeholders
   (attachments, helper ID verification).
6. **Push notifications.** Firebase Cloud Messaging.
7. **Localization.** The language setting is stored but the UI is English only. Add
   `flutter_localizations` and ARB files to translate it (Amharic, Afaan Oromo, Tigrinya, …).
8. **Legal and safety.** Have a lawyer write the real Terms and Privacy Policy (the current
   text is placeholder), check the emergency numbers for each country you launch in, and set up
   an internal process (or admin app) for vetting and onboarding associates and approved
   professionals: ID, background checks and professional licences.
9. **Branding.** Add a branded splash screen if you want one, and change the bundle ID
   `com.askanything.ask_anything` if needed.

## App icon

The icon is a white speech bubble with a question mark on the brand indigo→violet gradient.
Sources are in `assets/icon/source/*.svg`; the PNGs next to them are rendered from those.
After changing them, regenerate every platform's icons with:

```bash
dart run flutter_launcher_icons
```

This creates the Android adaptive icon (with an Android 13+ themed/monochrome layer), the iOS
app icon set (alpha removed, as the App Store requires), and the web favicon and PWA icons.
The same artwork appears in the app as `AppLogo` (`lib/widgets/common.dart`).
