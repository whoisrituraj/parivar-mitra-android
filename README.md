# Parivar Mitra · Coordinating family support from a distance

**Android app · Version 1.2.2 (build 6)**

The public source below is the earlier Android V1 snapshot (1.0.0, build 1).  
[Rituraj Srivastava](https://github.com/whoisrituraj) · [Parivar Mitra](https://www.parivarmitra.com/) · [Android V1 source](lib/) · [Build guide](#build-prerequisites)

Imagine arranging help for a parent in Pune while you live abroad. You can describe what they need, but you still need to know who will follow up, what the service will cost and whether the work was completed.

I built Parivar Mitra around those questions. I defined the first release, prototyped the customer journey in Figma, built the Flutter app and took it through Google Play closed testing. **The goal was for a family member to follow a request from the first conversation to a completion report.**

## How families use the app

| Customer question | Android V1 experience |
| --- | --- |
| Who needs help? | Sign in with a one-time email code. Save family members and properties in Family 360, then choose a relative or enter someone manually when booking. |
| Which service should I request? | Browse the catalogue and starting prices, or describe the need to the AI Family Assistant by voice or text. A recommendation can carry the selected service and original message into the form. |
| What does the team need to know? | Enter the address, preferred date and time, priority and special instructions. Submit the request for review. |
| Does anything need my attention? | Check the home dashboard, filter requests by status, read notifications and follow the timeline for an individual request. |
| What happened and what do I owe? | View the completion report and supporting summary when available. Check invoices, outstanding balances and recorded payments. |
| What needs follow-up? | Review the monthly family summary for activity, recent requests, payments and follow-ups. Use **Book Again** on a completed request to start a new one with the service selected. |

## Product decisions

### Let the assistant suggest a service and the family confirm the request

A family member may know what happened without knowing the name of the service. The assistant can suggest one and save them from typing the same explanation twice. The customer still reviews the form and decides when to submit it. People who already know what they need can go straight to the catalogue.

### Keep estimates separate from commitments

A preferred time can look like a confirmed appointment, especially to someone coordinating from another time zone. In V1, submission starts a human review. The team confirms the scope and payment instructions. The app shows invoices and payment history, with no in-app checkout. Even urgent requests are for non-emergency assistance.

### Make the app usable across generations

The interface supports English, Hindi and Marathi. Voice input uses the selected language where the device supports speech recognition. Typing remains available, and **Easy Mode** remembers a larger text setting across sessions.

## How I’d measure success

I’d start with **the share of submitted requests completed with a report available to the family**. I’d group requests by submission week and service type, and allow the same follow-up period before comparing groups. These are proposed measures for V1. No production results are reported here.

| Product question | Measure | What to watch |
| --- | --- | --- |
| Does the assistant help people submit usable requests? | Submission rate for forms opened from a recommendation versus the catalogue | Requests that need clarification or a different service |
| Does the team respond promptly? | Median and 90th percentile time to first human update | Requests still waiting for any update |
| Can families follow progress independently? | Share of completed requests whose report the family opens | Support enquiries about status or missing details |

## What I’d test next

I’d test a confirmation screen that repeats the requested time, labels it **awaiting review**, and explains where the next update will appear. I’d compare status enquiries per 100 requests and check whether duplicate submissions increase. A short comprehension test in all three languages would help distinguish a clearer message from a drop in engagement.

## Android source and setup

Open the repository root in Android Studio. Start with [the Flutter entry point](lib/main.dart), [customer screens](lib/screens), [Android project](android) or [tests](test). Run the commands below from the repository root.

[API contract](API-CONTRACT.md) · [QA report](V5.19-QA-REPORT.md) · [Release notes](V5.19-RELEASE-NOTES.md) · [Original V1 archive](https://github.com/whoisrituraj/parivar-mitra-android/blob/824f8a956e5542cf876e8d5bf3c0f4e23da57f49/Parivar-Mitra-Android-Customer-App-V1-Source%281%29.zip)

## Customer app V1

The Flutter client connects directly to the same service and request data as the website through the `/api/v2` API. It uses a bearer access token and rotating refresh token. Customers can sign out from their profile.

## Backend requirement

For the original V5.19 backend, deploy the website/API patch and import `ParivarMitra_V5.19_ANDROID_APP_V1_UPGRADE.sql` before attempting app login. For newer deployments, verify that the required API and session tables are present before applying any migration.

## Build prerequisites

1. Install a current stable Flutter SDK and Android Studio.
2. Run `flutter doctor`.
3. In the repository root run `flutter pub get`.
4. Create `android/local.properties` automatically by running Flutter once or set `flutter.sdk=/path/to/flutter`.
5. Run `flutter analyze`.
6. Run `flutter test`.
7. Run `flutter build apk --release` for APK or `flutter build appbundle --release` for Play Store AAB.

## Signing

The included Gradle file uses debug signing as a safe development placeholder. Before Play Store release create a private upload keystore and configure release signing using Android/Flutter standard signing configuration. Never commit the keystore or passwords.

## API base URL

`lib/core/config.dart` points to `https://parivarmitra.com/api/v2`. Use a staging URL while testing server migrations and authentication.

## Important V1 behavior

Mobile request submission enters the existing Admin review workflow. The API returns the server-side estimate, but final scope/payment instructions remain human-reviewed in V1. V1 does not include direct Razorpay checkout.

## Source bundle note

The source bundle intentionally does not vendor the Gradle wrapper JAR binary. The original ZIP includes an optional build workflow. It is inactive here. On a developer machine, running `flutter create --platforms=android .` with a current Flutter SDK can also restore standard generated wrapper files if needed; preserve the Parivar Mitra package/application settings after regeneration.

Customer-facing login remains **email-only**. Phone/mobile login is not part of Android Customer App V1.
