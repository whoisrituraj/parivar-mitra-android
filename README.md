# Parivar Mitra · Coordinating family support from a distance

**Android app · Version 1.2.2 (build 6)**

[Rituraj Srivastava](https://github.com/whoisrituraj) · [Parivar Mitra](https://www.parivarmitra.com/) · [Android source](lib/) · [Build guide](#build-prerequisites)

Imagine arranging help for a parent in Pune while you live abroad. You can describe what they need, but you still need to know who will follow up, what the service will cost and whether the work was completed.

I built Parivar Mitra around those questions. I defined the first release, prototyped the customer journey in Figma, built the Flutter app and took it through Google Play closed testing. **The goal was for a family member to follow a request from the first conversation to a completion report.**

## Product walkthrough

<p align="center">
<img src="01-home.png" width="23%" alt="Home dashboard with quick services in Pune and one active request">
<img src="02-assistant.png" width="23%" alt="Family assistant accepting a spoken or typed description of the help needed">
<img src="03-booking.png" width="23%" alt="Booking form for selecting a family member, address and preferred time">
<img src="04-tracking.png" width="23%" alt="Request timeline showing that the team received the request and will confirm the appointment">
</p>

*Draft iPhone App Store artwork with sample data. Select any image to view it at full size.*

**Has someone confirmed the appointment?** That’s the question a family member might ask after seeing an active request on the dashboard. In the example above, the timeline shows that the team received the request and still needs to confirm the time.

**[Watch the 14-second Android walkthrough](walkthrough.gif)** · [Open the booking form](book.png)

<details>
<summary>View the original Flutter screens from Android 1.2.2</summary>

<p align="center">
<img src="home.png" width="29%" alt="Home dashboard showing a sample appointment request"> &nbsp;
<img src="assistant.png" width="29%" alt="Assistant with voice and text input and a notice about human confirmation"> &nbsp;
<img src="timeline.png" width="29%" alt="Sample appointment request showing an estimate, pending date and service timeline">
</p>



These are Flutter screen captures from version 1.2.2 with fictional test data. The walkthrough visits the assistant and booking form, then opens an existing request. No live booking or payment takes place.

</details>

### Where I drew the line for AI

I wanted someone abroad to be able to say “My mother needs help getting to a doctor” without knowing which service to pick. I also wanted them to know whether anyone had actually agreed to go.

I could have made the conversation feel faster by treating a recommendation as a booking. Instead, I kept an explicit review step. The assistant proposes a service, the family checks the details, and the team confirms scope and payment. **The cost is one more decision for the family. The benefit is a clear distinction between asking for help and having it arranged.**

| Stage | Who makes the decision | What the family can verify |
| --- | --- | --- |
| Describe the need | Family member | The original message and suggested service |
| Review and submit | Family member | Person, address, timing and priority |
| Confirm the work | Service team | Status, updates and agreed next steps |
| Close the request | Family member reviews the outcome | Completion report and any outstanding balance |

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

### Where I would limit automation

I would keep manual booking available even if the assistant can handle most requests. An incorrect date in a voice message is easy to miss, especially when the person arranging help lives abroad. Before expanding voice support, I would check how often families correct dates and recipients in each language, then review those errors with the service team.

[Sample request requirements](https://github.com/whoisrituraj/product-management-playbook#1-product-requirements) · [Proposed AI release checks](https://github.com/whoisrituraj/product-management-playbook#5-ai-release-policy)

[Back to my portfolio](https://github.com/whoisrituraj) · [Marketplace growth at EGARAGI](https://github.com/whoisrituraj/egaragi) · [SwoshsVPN experiments](https://github.com/whoisrituraj/swoshsvpn)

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

