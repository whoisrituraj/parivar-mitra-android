# Parivar Mitra · Android

[Parivar Mitra](https://www.parivarmitra.com/) helps families coordinate services for relatives and properties in India. From one Android app, customers can describe a need by voice or text, submit a request, and follow its progress through review.

**Flutter · Dart · Android**  
English · हिन्दी · मराठी

[Setup](#backend-requirement) · [Build](#build-prerequisites) · [QA report](V5.19-QA-REPORT.md) · [Release notes](V5.19-RELEASE-NOTES.md)

## Product decisions

I designed the first Android version around one task. A family member should be able to explain what they need and see what happens next, even when they’re managing a property from another country.

| Decision | Why it matters |
| --- | --- |
| Accept voice and text in English, Hindi and Marathi | Families can describe the problem in their own words. |
| Show an estimate and keep final review with the service team | A request can change in scope. A person confirms the work and payment instructions before the customer pays. |
| Reuse the website’s request workflow | Customers and staff can follow the same request across mobile and web. |

I prototyped the flows in Figma, built the Flutter client and took it through Google Play closed testing. For the next iteration, I’d measure how many started requests reach review and how often staff need to ask for missing details.

## How families use the app

| Task | In the app |
| --- | --- |
| Set up an account | Verify an email address with a one-time code, complete a profile, and choose a language. |
| Organize family details | Manage people and properties in Family 360. |
| Request a service | Browse the catalog or use the AI Family Assistant with speech input. |
| Follow progress | Check the request timeline in My Services and receive notifications. |
| Review expenses | Find invoices, payment history, and the monthly family summary. |

## Customer app V1

The Flutter client connects directly to the same service and request data as the website through the `/api/v2` API. It uses a bearer access token and rotating refresh token. Customers can sign out from their profile.

## Backend requirement

Deploy the website/API patch and import `ParivarMitra_V5.19_ANDROID_APP_V1_UPGRADE.sql` before attempting app login.

## Build prerequisites

1. Install a current stable Flutter SDK and Android Studio.
2. Run `flutter doctor`.
3. In this directory run `flutter pub get`.
4. Create `android/local.properties` automatically by running Flutter once or set `flutter.sdk=/path/to/flutter`.
5. Run `flutter analyze`.
6. Run `flutter test`.
7. Run `flutter build apk --release` for APK or `flutter build appbundle --release` for Play Store AAB.

## Signing

The included Gradle file uses debug signing as a safe development placeholder. Before Play Store release create a private upload keystore and configure release signing using Android/Flutter standard signing configuration. Never commit the keystore or passwords.

## API base URL

`lib/core/config.dart` points to `https://parivarmitra.com/api/v2`. Use a staging URL while testing server migrations and authentication.

## Important V1 behavior

Mobile request submission enters the existing Admin review workflow. The API returns the server-side estimate, but final scope/payment instructions remain human-reviewed in V1. Direct Razorpay Android SDK checkout is intentionally deferred to the next mobile release rather than duplicating payment logic unsafely.

## Source bundle note

The source bundle intentionally does not vendor the Gradle wrapper JAR binary. The included GitHub Actions workflow seeds the standard wrapper from the installed Flutter SDK before analysis/build. On a developer machine, running `flutter create --platforms=android .` with a current Flutter SDK can also restore standard generated wrapper files if needed; preserve the Parivar Mitra package/application settings after regeneration.

Customer-facing login remains **email-only**. Phone/mobile login is not part of Android Customer App V1.
