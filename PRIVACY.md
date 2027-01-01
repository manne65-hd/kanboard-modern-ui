# Privacy Policy — Kanboard Modern-UI

**🇬🇧 English** · [🇩🇪 Deutsch](PRIVACY.de.md)

> **Pre-release draft — not yet a statement of verified production behavior.**
> This document describes the intended data handling of Kanboard Modern-UI, based on the approved project strategy. Before it becomes the effective privacy policy for a distributed version, its statements must be checked against the actual implementation, dependencies, supported platforms and services. Planned functionality is identified as such.

**Application:** Kanboard Modern-UI  
**Developer:** Manfred Hoffmann (GitHub: [manne65-hd](https://github.com/manne65-hd))  
**Privacy contact:** [To be completed before publication: verified contact address or private contact mechanism]  
**Effective date:** [To be completed before publication]  

## 1. Our Privacy Commitment

Kanboard Modern-UI is a free, open-source, independent client for [Kanboard](https://kanboard.org/), the project management software created by Frédéric Guillot. It is not a standalone Kanban application, a replacement for Kanboard, or a service that hosts your personal or professional projects.

Our guiding principles are **Privacy by Design, Security by Design, and Secure by Default**.

The app is designed to communicate with a Kanboard installation selected by you. It does not require a separate developer-operated account, cloud synchronization service, or intermediary backend.

The project has a permanent commitment to:

- No advertising, paid premium features or subscriptions.
- No tracking, behavioral profiling, external analytics or telemetry.
- No automatic transmission of diagnostic logs or crash reports to the developer.
- No sale or monetization of personal or project data.
- No unnecessary collection or persistent storage of project data on your device.

These commitments apply to the core application and to any client extensions integrated into it.

## 2. Scope: Who Handles Your Data?

There are three distinct contexts.

| Context | Responsibility and destination |
| --- | --- |
| The app on your device | Processes connection details, local preferences and the Kanboard data necessary to provide the selected functionality. |
| Your selected Kanboard installation | Receives authenticated API requests directly from the app and stores its own project and account data. Its operator determines how the server processes, retains and shares that data. |
| Optional developer-operated public demo (planned) | A separate Kanboard installation for evaluation, using shared public demo accounts and synthetic data. Its specific hosting and retention practices must be disclosed before it becomes available. |

If you connect to an employer's, school's or another person's Kanboard installation, the policies and permissions of that organization or operator apply to that installation. The app does not override them. The app developer does not obtain access to your independently operated server merely because you use this app.

Kanboard Modern-UI is not an official product of the upstream Kanboard project. Frédéric Guillot and the upstream contributors are not represented as recipients of your app data or operators of this app.

## 3. What Data the App Processes and Why

The app accesses and uses data necessary to connect to your chosen Kanboard and carry out the features you use. This may include personal or sensitive information if your own Kanboard content contains it.

| Data | Purpose | Intended handling |
| --- | --- | --- |
| Server URL, local connection name and connection identifier | Identify and distinguish configured Kanboard connections | Local connection settings; server addresses and labels may themselves be sensitive |
| Username, password or personal API token | Authenticate as your existing Kanboard user | Platform-appropriate secure credential storage; transmitted only to the intended validated Kanboard endpoint when necessary |
| Account identity, role, project access and applicable permissions | Verify identity and available functionality | Temporary in-memory state; authorization remains with Kanboard |
| Projects, columns, swimlanes, task titles, descriptions, colors, assignments, categories, tags and other task attributes | Display boards and perform user-authorized operations | Retrieve from Kanboard as needed; temporary in-memory state, not a persistent offline database |
| Comments, subtasks, links, attachments and similar content | Provide related task functionality when implemented | Retrieve only when needed; attachment handling requires a separate implementation and privacy review |
| User-entered task changes and unsaved form input | Enable editing and submit intended changes | Sent to your Kanboard instance when you perform a supported operation; narrowly bounded temporary drafts as described below |
| Language, theme, startup preference, per-connection polling interval and other settings | Provide a consistent and configurable experience | Locally persisted settings; confidential values are excluded from ordinary preferences |
| Minimal recent connection/project navigation identifiers | Restore the selected navigation context where enabled | Local settings; no persistent board content |
| Sanitized technical diagnostics and operation status | Explain errors, recover from failures and assist troubleshooting | Local only by default; retention limits and voluntary sharing are described below |

The exact data accessed depends on the released feature set, your server configuration, enabled extensions, and the permissions of your Kanboard account. Data is not retrieved for unrelated purposes or to build a user profile. The app does not intentionally collect a separate advertising identifier, usage history, contacts list or location for analytics or marketing.

## 4. Direct Communication and Authentication

For Kanboard functionality, the app sends JSON-RPC requests directly to your configured Kanboard installation. Credentials, request parameters and the data required to carry out your selected operation are sent to that installation, not routed through an app-developer service.

The app uses the permissions of your existing Kanboard user. Personal user API tokens are recommended; passwords may be supported where the server permits them. The privileged Kanboard Application API and system administrator accounts are outside the app's intended access model.

HTTPS is mandatory, including for servers on local networks. The app requires a trusted certificate and validates the server's identity. It does not offer a cleartext connection mode, an option to ignore certificate failures, or a downgrade to HTTP. Credentials must not be forwarded to an unintended server.

See [Kanboard's official API security recommendations](https://docs.kanboard.org/v1/api/#security).

Your chosen Kanboard server and the infrastructure used to reach it may receive normal connection metadata, such as your network IP address, connection time and request information. Server-side logs, backups, plugins, automatic actions, webhooks and other integrations are governed by the server's configuration and operator. The app cannot guarantee how an independently operated Kanboard installation handles data after receiving a valid request.

## 5. Storage on Your Device

### 5.1 Credentials and settings

Credentials are intended to be retained in platform-appropriate secure storage, separate from ordinary preferences and scoped to the correct configured connection.

They remain stored until you replace them or remove the connection. Kanboard determines whether the credentials remain valid; the app does not impose a periodic credential expiry by default.

Non-secret application preferences and connection configuration are retained locally until changed, removed or cleared. Server URLs, account names and connection labels can be sensitive even when they are not authentication secrets.

The secure-storage backend and operating-system backup and restore behavior must be verified for each supported platform. No promise of protection against a compromised device or operating system is made.

### 5.2 Temporary project and task data

The app is designed to hold business data only in volatile memory for the shortest practical period. It does not maintain a persistent offline copy of your boards, tasks or other project content.

Only the connection currently in use retains relevant project and task data. Periodic refresh is limited to the active foreground context; inactive connections do not continue polling.

Temporary data is discarded when it is no longer needed, when switching connections, or when the app actually enters the background or terminates, subject to the narrow exceptions below:

- Data strictly necessary to complete and verify an operation already initiated by you may remain temporarily until that operation is resolved, where technically feasible.
- When editing functionality is available, one active unsaved draft and the minimum original data required to restore and verify it may remain in memory during a temporary interruption.

The planned per-connection draft retention setting offers 0, 5, 15, 30 or 60 minutes, with a default of 15 minutes. Drafts are not written to persistent storage and are not restored after process termination. The elapsed time is checked upon reactivation, since the operating system may suspend cleanup timers in the background.

On return to the app, relevant server data is refreshed before dependent operations continue. The app is designed to protect sensitive content in system recent-app previews to the extent supported by the platform. Managed-runtime memory release and abrupt process termination do not guarantee immediate physical erasure of memory.

### 5.3 Technical diagnostics and error feedback

The planned diagnostic system keeps sanitized technical logs in an app-private local location. Release builds persist warning and error entries by default once local diagnostic persistence is implemented.

Logs may include technical information such as timestamps, app version, severity, API method names, HTTP status codes, error categories, field names and expected or received data types.

Passwords, tokens, authorization headers, server URLs, usernames, project or task content, personal information, and complete request or response payloads must not be included. Sanitization must occur before logging, not merely before export.

The planned retention limits are:

| Limit | Value |
| --- | --- |
| Maximum individual log file | 256 KB |
| Maximum number of files, including the active file | 4 |
| Maximum total log storage | 1 MB |
| Maximum retention | 7 days |

Logs are rotated and cleaned up during applicable app lifecycle events, including startup; the app does not run indefinitely in the background solely to delete logs. A manual deletion option is planned.

Minimal operation feedback may remain associated with the originating connection, including its timestamp, until acknowledged, removed with the connection or expired. Initially it is session-local with a maximum retention of 14 days; it is not a durable notification history and may be lost sooner.

## 6. Sharing with Other Parties

No analytics, advertising, external telemetry or automatic crash-reporting service is part of the planned application.

The following situations involve data reaching another destination:

- The configured Kanboard instance receives the authentication and project data necessary to perform requested functions.
- A public demo, once available, receives the same kinds of requests as a normal Kanboard instance when you explicitly choose it.
- If you voluntarily contact the developer or report a problem, the information you choose to send is received through that channel.
- If you follow a link to an external browser, GitHub or another service, that service handles your visit under its own policies. The app must not include credentials in a browser recovery link.

The planned diagnostics export allows you to inspect a sanitized report and decide whether to share it. No report is automatically uploaded. GitHub issues and attachments may be publicly visible; do not include confidential data, API credentials or private project content. Material you manually publish is no longer controlled by the app's local log retention.

Google Play and operating-system services may independently process information relating to app distribution, updates, device use or system diagnostics. Their practices are distinct from the application's own data processing. Dependencies and platform settings must be reviewed before release so any actual app-related data handling is accurately disclosed.

## 7. Optional Public Demo — Planned

The public demo will be a separate, optional Kanboard installation, not a backend required to use the application.

It will provide shared public demonstration accounts with appropriate project roles and synthetic example data. No public system administrator account will be provided.

**Never enter personal, sensitive, real customer, company or other confidential data into the public demo.** Other people may be able to view changes you make. The demo will be periodically reset, and changes you make may be lost.

The demo is subject to its own server-side processing, including any network, hosting and security logs necessary to operate it. Resetting the mutable demo state does not necessarily erase independent hosting logs or backups.

Before the demo is launched, publish its actual operator, hosting and relevant recipients, network-log retention, reset interval, backup practices, applicable legal basis and deletion/contact arrangements. Do not give a precise retention guarantee until these arrangements have been verified. Inform users of the public, temporary nature of the demo before connecting.

## 8. Your Choices, Retention and Deletion

The app does not provide a separate developer-operated user account. Connecting an existing Kanboard user is not the creation of a new app account.

The intended local controls permit you to:

- Change or replace saved connection credentials.
- Adjust local preferences, polling and draft retention.
- Remove a configured connection and its saved credentials, configuration, cached data and associated operation notices.
- Clear local diagnostic logs when the diagnostic controls are available.
- Decline voluntary diagnostic sharing.

Clearing the application's data or uninstalling it can remove local app data, subject to the actual operating-system secure-storage and backup behavior. Platform-specific retention and restoration behavior must be tested before making definitive deletion claims. No credential backup or export is intended.

Removing a connection, clearing the app, or uninstalling it does **not** delete your Kanboard account or server-side projects, tasks, files or logs. For data stored by a separately operated Kanboard instance, contact its operator or use its available account and data-management controls.

For information you have sent voluntarily to the developer, or data processed through a developer-operated demo, use the privacy contact identified above. The effective policy must state the applicable retention, deletion arrangements and privacy rights for those activities.

## 9. Extensions and Future Features

Client extensions are integrated into reviewed app releases and activated per connection where compatible. They must comply with the same direct-communication, least-privilege, secure-storage, logging and data-minimization requirements as the core app. There is no planned downloadable executable plugin store.

Potential future features, not part of the initial privacy claims, include:

- Native notifications. Confidential project names, task content and similar details must not appear in operating-system or lock-screen notifications. Any required delivery service, permissions and data flows must be reviewed and disclosed before use.
- Local device or biometric authentication to unlock access. Platform handling must be reviewed before implementation.
- Configuration export and import. It is intended to exclude passwords, tokens, business data, raw diagnostics and destructive-operation permissions. Connection URLs and usernames may still be sensitive; users must be warned before export.
- Attachments and camera capture. Access permissions, file storage, transfer and temporary-file cleanup require a feature-specific privacy review.

New data processing is not authorized merely because a feature is listed here. The privacy policy and applicable store disclosures must be updated before distributing a version that introduces material changes.

## 10. Privacy Contact and Policy Updates

For privacy questions concerning Kanboard Modern-UI itself, contact the developer through the confirmed private contact channel listed at the beginning of this policy. Do not send passwords, tokens or confidential business data.

Once effective, this policy will be maintained in the project's version-controlled documentation and made available through a public web page linked from the application and its applicable store listing. Changes must reflect actual released behavior, and the effective date must be updated when appropriate.

---

## Maintainer Release Checklist — Remove From the Effective Public Policy

The policy above is a pre-release draft. The following items are not user-facing promises and must be completed before publication as the effective privacy policy.

- [ ] Verify developer/controller identity, appropriate contact details, and applicable legal disclosure obligations. Assess the relevant privacy law, including applicable GDPR information duties, rights, lawful bases, recipients, retention, transfers and complaint mechanisms, for the actual processing activities.
- [ ] Decide the public privacy contact channel and effective date.
- [ ] Review each released feature and resolved dependency against its actual data flows. Test credential storage, platform backup/restore, connection removal, RAM-only caches, log suppression/sanitization, and lifecycle cleanup.
- [ ] Confirm which diagnostic, editing and extension features are actually available; distinguish unavailable functionality and remove unsupported statements.
- [ ] If the demo is available, finalize its operator/hosting, data and log retention, backups, permissions, reset behavior and applicable disclosures. If not, clearly identify it as unavailable or omit its planned details from the effective policy.
- [ ] Determine the handling and retention of voluntary support correspondence and any developer-received data.
- [ ] Publish the effective policy on a stable, publicly accessible, non-editable web page without login or geographic restrictions. Link it from the app and the Play Console as applicable.
- [ ] Complete the Google Play Data Safety declarations from the verified implementation and actual demo/dependency data flows. Do not equate absence of telemetry with absence of personal-data access or transmission.
- [ ] Provide an appropriate German version for German-speaking users and ensure the published translations remain consistent.
- [ ] Update the policy and store declarations whenever relevant data processing changes.

### Project and platform references

- [Strategy 00 — Architecture & Code Conventions](.Strategy/00-architecture-and-code-conventions.md), sections 8 and 12.
- [Strategy 01 — API Specification](.Strategy/01-api-specification.md), transport and authentication.
- [Strategy 02 — State & Data Architecture](.Strategy/02-state-and-data-architecture.md), cache, credentials, lifecycle and notification rules.
- [Strategy 04 — Release & Store Checklist](.Strategy/04-release-and-store-checklist.md), section 4.2.
- [Google Play User Data policy](https://support.google.com/googleplay/android-developer/answer/10144311).
- [Google Play app review preparation](https://support.google.com/googleplay/android-developer/answer/9859455).

This document is not a legal compliance determination; the effective version requires review against actual released functionality and applicable obligations.
