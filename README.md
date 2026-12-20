# Parivar Mitra · Coordinating family support from a distance

**Android app · Version 1.2.2 (build 6)**

The source on this branch matches Android 1.2.2 (build 6).  
[Rituraj Srivastava](https://github.com/whoisrituraj) · [Parivar Mitra](https://www.parivarmitra.com/) · [Android source](lib/) · [Build guide](#build-prerequisites)

Imagine arranging help for a parent in Pune while you live abroad. You can describe what they need, but you still need to know who will follow up, what the service will cost and whether the work was completed.

I built Parivar Mitra around those questions. I defined the first release, prototyped the customer journey in Figma, built the Flutter app and took it through Google Play closed testing. **The goal was for a family member to follow a request from the first conversation to a completion report.**

## How families use the app

| Customer question | Android experience |
| --- | --- |
| Who needs help? | Sign in with a one-time email code. Save family members and properties in Family 360, then choose a relative or enter someone manually when booking. |
| Which service should I request? | Browse the catalogue and starting prices, or describe the need to the AI Family Assistant by voice or text. A recommendation can carry the selected service and original message into the form. |
| What does the team need to know? | Enter the address, preferred date and time, priority and special instructions. Review and edit the details before submitting the request. |
| Does anything need my attention? | Check the home dashboard, filter requests by status, read notifications and follow the timeline for an individual request. |
| What happened and what do I owe? | View the completion report and supporting summary when available. Check invoices, outstanding balances and recorded payments. |
| What needs follow-up? | Review the monthly family summary for activity, recent requests, payments and follow-ups. Use **Book Again** on a completed request to start a new one with the service selected. |

## Product decisions

### Let the assistant suggest a service and the family confirm the request

A family member may know what happened without knowing the name of the service. The assistant can suggest one and save them from typing the same explanation twice. The customer still reviews the form and decides when to submit it. People who already know what they need can go straight to the catalogue.

### Keep estimates separate from commitments

A preferred time can look like a confirmed appointment, especially to someone coordinating from another time zone. In this version, submission starts a human review. The team confirms the scope and payment instructions. The app shows invoices and payment history, with no in-app checkout. Even urgent requests are for non-emergency assistance.

### Make the app usable across generations

The interface supports English, Hindi and Marathi. Voice input uses the selected language where the device supports speech recognition. Typing remains available, and **Easy Mode** remembers a larger text setting across sessions.

## How I’d measure success

I’d start with **the share of submitted requests completed with a report available to the family**. I’d group requests by submission week and service type, and allow the same follow-up period before comparing groups. These are proposed measures. No production results are reported here.

| Product question | Measure | What to watch |
| --- | --- | --- |
| Does the assistant help people submit usable requests? | Submission rate for forms opened from a recommendation versus the catalogue | Requests that need clarification or a different service |
| Does the team respond promptly? | Median and 90th percentile time to first human update | Requests still waiting for any update |
| Can families follow progress independently? | Share of completed requests whose report the family opens | Support enquiries about status or missing details |

## What I’d test next

I’d test a confirmation screen that repeats the requested time, labels it **awaiting review**, and explains where the next update will appear. I’d compare status enquiries per 100 requests and check whether duplicate submissions increase. A short comprehension test in all three languages would help distinguish a clearer message from a drop in engagement.

## Android source and setup

Open the repository root in Android Studio. Start with [the Flutter entry point](lib/main.dart), [customer screens](lib/screens), [Android project](android) or [tests](test). Run the commands below from the repository root.

[API contract](API-CONTRACT.md) · [V5.19 QA report](V5.19-QA-REPORT.md) · [V5.19 release notes](V5.19-RELEASE-NOTES.md) · [Original V1 archive](https://github.com/whoisrituraj/parivar-mitra-android/blob/824f8a956e5542cf876e8d5bf3c0f4e23da57f49/Parivar-Mitra-Android-Customer-App-V1-Source%281%29.zip)

## Build prerequisites

Use a Flutter SDK compatible with the committed lockfile, JDK 17 and Android SDK 36. Open the repository root in Android Studio.

1. Check the toolchain with `flutter doctor`.
2. Run `flutter pub get --enforce-lockfile`, then `flutter analyze` and `flutter test`.
3. Use a staging backend for development. Replace the example URL with your staging endpoint before running `flutter run --dart-define=PARIVAR_API_URL=https://staging.example.com/api/v2`.

## Backend and signing

The app defaults to the production API when no override is supplied. Verify that the staging backend provides the customer API and session tables before testing sign-in. The V5.19 documents above are historical references. Check the deployed schema before applying any migration.

Release tasks require four environment variables. Supply PM_UPLOAD_STORE_FILE, PM_UPLOAD_STORE_PASSWORD, PM_UPLOAD_KEY_ALIAS and PM_UPLOAD_KEY_PASSWORD through your local environment or CI secret store. Keep the keystore outside the repository. Never commit signing credentials or include them in the app bundle.

Run `flutter build appbundle --release` for a signed Android App Bundle or `flutter build apk --release` for an APK. The Gradle configuration rejects release builds when signing values are missing.
