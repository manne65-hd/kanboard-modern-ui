# 02 – State & Data Architecture

This document defines client state ownership, configuration, caching, mutation lifecycles and recovery. Kanboard remains the authoritative source of business data. Document 01 defines transport/API contracts and document 03 presentation. Requirements apply as features are implemented. Illustrative class names are not a mandate for speculative files.

## 1. State Management

### 1.1 Multiple configured connections

A connection represents one configured server and authentication context, with a persistent locally unique connectionId independent of the server URL. Multiple connections to the same server with different accounts are supported. Each retains independent configuration, credentials, runtime status and extension preferences. Never key a task or project globally by its server ID alone: scope by local connection and appropriate entity identity. Global administrator accounts are prohibited (01).

### 1.2 One foreground context

Only one connection is the active foreground business-data context. Only its relevant project/board state is retained; inactive connections do not poll or retain project/task caches. On switching, invalidate old reads, release old business data, stop polling and authenticate/reload the target connection. Already initiated writes are an explicit narrow exception: finish the operation and required reconciliation where feasible, retaining only necessary temporary contextual data until completion; report failures against the original connection. Do not repopulate its inactive cache. No automatic replay after cancellation, suspension or termination.

### 1.3 Flutter-native state and controller responsibilities

Use ChangeNotifier and ListenableBuilder, local StatefulWidget/setState for local UI, dependency injection through constructors; prefer Flutter-native mechanisms over third-party state-management packages. No code generation framework for state as baseline. Additional dependencies require demonstrated need, approval and license review (00).

| Logical owner (illustrative) | Scope and responsibility |
| --- | --- |
| AppSettingsController | App-wide preferences; no business data |
| ConnectionsController | Configured connection records, active connection ID and lifecycle |
| AuthController | Verified user identity and authentication status scoped to connection |
| ProjectsController | Shared project collection for active connection |
| BoardController | Active project/swimlane/column structure, task references, board mutation/sync state |
| Operation/feedback owner | Narrow pending operation contexts and unacknowledged notices |
| Extension state owner | Per-connection intent, runtime availability and feature-specific state |

Split only when meaningful. Controllers orchestrate and expose state, services handle transport/storage, widgets render typed data and emit callbacks. Model normalization is centralized. Scope notifications to meaningful components, preserve stable entity identities and avoid unnecessary rebuilds; ChangeNotifier by itself does not guarantee per-card rebuild isolation. Avoid atomizing every field into an independent notifier. Profile real device behavior before further optimization.

## 2. Data Management & Caching

### 2.1 Shared state and distinct editing states

Maintain one authoritative local representation per relevant entity within its connection scope; views derive data instead of retaining independent authoritative copies. Board order may use entity IDs referencing shared task objects, not duplicate mutable models. Respect actual swimlane and column relationships and order. The server is the ultimate authority. Separate:
- Confirmed server snapshot / shared client state.
- Optimistic provisional UI state while a mutation is pending.
- Editing draft and minimal original snapshot for unsaved user input.
- Runtime synchronization and error metadata.

Immutable snapshots or equivalent safe copies must prevent unintentional mutation across views. Do not introduce a universal global entity store before required; use pragmatic scoped structures.

### 2.2 Three-way field comparisons and conflict detection

When editing, capture the original relevant fields; preserve a separate draft. Refresh relevant data on opening and retrieve current server values before saving. Compare normalized field values, not hashes, timestamps or editor identity alone.

| Local differs from original | Server differs from original | Behavior |
| --- | --- | --- |
| No | No | Ignore |
| No | Yes | Preserve server value |
| Yes | No | Send intended field change |
| Yes | Yes, same target value | Already satisfied; no conflicting write required |
| Yes | Yes, different target value | Warn; preserve draft; require deliberate resolution |

Never silently overwrite active draft input during background updates. Warn and allow the user to review/resolve conflicts or cancel; richer visual diff is a later feature and automatic text merging is not planned. If current server state cannot be retrieved, do not silently proceed with an unsafe edit. The check is best-effort since independent API calls do not provide atomic compare-and-swap. Send only fields intentionally changed, with explicit clear semantics (01). Unrelated changes such as comments, attachments, images, subtasks or links do not constitute a conflict for a task field editor; those resources have separate operation scopes. Modification timestamps alone do not prove presence or absence of relevant conflicts.

### 2.3 Active draft retention

Keep at most one active editing draft. Normally remove business-data caches on backgrounding, context switch or termination. Allow a narrow exception for an active draft, minimal original snapshot and required identifiers, solely in volatile RAM.

| Per-connection background retention | Setting |
| --- | --- |
| Immediately discard | 0 minutes |
| Short | 5 minutes |
| Default | 15 minutes |
| Extended | 30 minutes |
| Maximum | 60 minutes |

On intentional navigation away or project/connection switch, warn about unsaved changes and offer save (if possible), discard or cancel navigation. Do not preserve a collection of abandoned drafts. On returning from background, check elapsed time before restoring, then refresh required state and apply conflict rules. Expired drafts are discarded and not shown; warn user where appropriate. Process termination loses drafts; do not persist or restore them from disk, including OS state restoration mechanisms. Suspend timers may not execute at the exact expiration time: enforce at latest upon reactivation. Protect sensitive content in OS app previews. Releasing memory is not guaranteed physical erasure.

### 2.4 Lazy loading and targeted prefetch

On activation, fetch authenticated user's project collection using getMyProjects; reuse for selectors. On board opening fetch only selected board structure and relevant active tasks, preferring aggregated getBoard when sufficient. Choose exact API procedures during feature implementation. No bulk download of all boards.

Frequently needed metadata may be fetched after the board is visible where useful: assignable users, categories, tags, colors, relevant project settings. Do not prefetch every attachment, comment, task detail or other related resource speculatively. Fetch detail or attachment content on meaningful demand. Avoid redundant fetching and release resources when no longer needed.

### 2.5 Invalidation and refresh on edit

Prefetch for responsiveness, refresh for editing. On opening a create/edit form, update current entity and every metadata set relevant to its actual controls (eligible assignees, categories, tags, priority range/default, columns, swimlanes, colors and extension data as applicable). Previously loaded data may render provisionally while fetching, but do not save until required metadata is ready. Do not overwrite draft selections silently; handle invalid selections visibly. Exact API list follows actual feature requirements.

Regular board polling does not blindly reload all metadata. Refresh affected data after own metadata mutations, on manual refresh and context changes; discard no-longer-needed cache on project switch and all inactive business data on connection switch. No universal arbitrary TTL for metadata. No normalization/merging or automatic correction of user tags beyond upstream rules.

### 2.6 Resource and lifecycle policy

Cache ordinary project/task and metadata exclusively in RAM and only while relevant in foreground. On actual background transition, discard business data except the bounded active draft and pending-operation necessity above; stop polling and release resources. Distinguish transient UI interruptions from actual backgrounding using verified platform lifecycle. On resume, reload authoritative data before enabling dependent writes. No offline business-data store, persistent attachment cache, or use of secure storage as business database. Temporary attachment processing (future) needs explicit bounded lifecycle and cleanup review.

Prevent outdated asynchronous responses from reviving invalidated state. Protect sensitive app-switcher previews to the extent supported. Verify memory use and platform requirements (00 §12.9 and 04). Handle abrupt process termination honestly.

## 3. Optimistic UI, Synchronization & Mutations

### 3.1 Mutation lifecycle and scopes

For a move, capture necessary prior state, update provisional local position promptly, and send one mutation on completed drop. Re-index affected display ordering as appropriate. Hold a per-board conflicting-mutation guard until required read-only reconciliation completes. No queued user gestures; show unobtrusive processing feedback. Other board contexts and unrelated navigation remain usable. A task move affecting concurrent ordering must refresh the relevant board and actual task; simple field updates can use a narrower verified scope.

On confirmed success reconcile with server; on confirmed failure locally undo provisional changes and re-read. On uncertainty, mark state unconfirmed, withdraw provisional UI as appropriate, reconcile via reads; no compensating server writes or blind write retry. Block further writes to unresolved affected scope, not the entire app. If reconciliation fails, mark freshness, offer manual recovery and preserve relevant notification state. Server-side unexpected relocation is surfaced with actionable navigation if destination is verified and accessible; no speculative cause. See 01 §4–5.

### 3.2 Composite actions

Task properties and column/swimlane changes may be specified together in an edit form. Sequential calls update only intended fields and move separately, with reconciliation and target revalidation between stages. Stop on first failure or uncertainty; report partial success if the second step fails. A deleted destination is a concrete test case. Do not automatically undo already successful writes. Never imply atomicity across requests.

### 3.3 Drag stability and response order

Freeze visible board structure during active drag. Incoming asynchronous changes may be retained temporarily or coalesced within active scope; apply them at safe interaction boundaries. Keep the dragged card and drop target stable. Concurrent reordered tasks do not by themselves invalidate a drop; deleted task, missing target column/swimlane or invalid target must cancel safely when detected. Verify index behavior under real Kanboard concurrency; server order remains authoritative. Never overwrite newer state with outdated reads, including after reload, connection switch, process lifecycle or navigation generation changes. See document 03 for gesture details.

### 3.4 Polling and responsiveness

Per-connection configured foreground interval: 10, 15, 30 (default), 60, 120 seconds or manual. Keep the effective interval separate; bounded backoff on transient failures, resume desired interval when healthy. No overlapping identical polls; no polling inactive connections/background. Preserve scroll/focus, avoid disruptive updates during interaction, and support manual refresh. User-initiated writes always reconcile even if periodic polling is off. Lightweight change detection only if validated against actual changes.

## 4. Credential Persistence & Session Restoration

### 4.1 Durable credentials and distinct local access control

Persist username and secret/token securely through platform-secure storage (initial package candidate flutter_secure_storage; verify actual backend and settings by platform/version). Do not hard-code obsolete storage implementation details. Scope credentials by connection ID and separate non-confidential preferences. Treat URL and username as potentially sensitive; never embed secrets in normal settings, URLs, logs or exports. Do not persist user/business responses. Ensure platform backup/restore behavior does not leak secrets; test update, deletion and restoration paths.

No periodic forced password/token entry by default; Kanboard determines credential validity. Keep stored credentials until explicit replacement or connection removal; no artificial expiration. On removal delete the credentials, configuration, cached state and associated notifications; cancel obsolete reads. Local app unlock (biometrics or OS device authentication, inactivity timeout) is a later feature independent of server authentication; optional long-inactivity re-entry is a future decision, not a requirement. No placeholder code required.

### 4.2 Authentication failure and manual recovery

On initial connection and every activation/restoration verify getMe and reject administrator accounts before exposing project data. No optimistic authenticated session. If a previously saved connection has HTTP 401, suspend all automatic activity for the authentication context immediately, clear cached business data and preserve existing configuration/secure credentials. Never automatically retry. Explain potential account lock after three failed User API authentications; an observed 401 does not prove lock. Offer explicit credential editing and opening the known installation base URL in the external browser without credentials. A subsequent attempt requires deliberate user action; revalidate role. Handle authorization, network and TLS errors distinctly. Authentication failure must not silently delete configuration. See 01.

### 4.3 Startup behavior

Persistent global preference:
- A: Show connection overview.
- B: Show project overview for most recently used connection (default).
- C: Open last board for most recently used connection.

Persist minimal connection/project navigation IDs only, not project names, descriptions, tasks or board contents. Restore navigation only after successful authentication and role validation and freshly loading needed data. Missing connection falls back to connection overview; missing/inaccessible last project to project overview. Reauthentication and authorization cannot be skipped. On first run or no configured connections show setup/overview. The optional public demo uses the normal secure connection path.

## 5. Configuration

### 5.1 Distinct domains

| Global preferences | Per-connection configuration |
| --- | --- |
| Language System/English/Deutsch | Unique ID, display name, server base URL, auth mode and securely stored credentials |
| Theme System/Light/Dark | Advanced endpoint/header overrides (later UI) |
| Startup view A/B/C | Polling interval and manual mode |
| Future haptic feedback and intensity, if supported | Card color style: full (default) or accent |
| Future local app unlock/preferences | Draft retention; destructive-operation opt-ins; extension activation |

Persist only required preferences; distinguish configured intent from runtime availability/status. Newly added destructive operations default to disabled irrespective of earlier approvals. Keep global and connection records versioned by a configuration schema version independent of app version from M0. Implement deterministic, tested data migrations and safe defaults, preserving user preferences and credentials across normal updates. Avoid framework speculation; add migration logic when needed.

### 5.2 Future configuration import/export

Roadmap feature for transfers between phones, tablets and supported platforms. Export/import only explicit user-selected non-secret preferences and connection configuration; no passwords/tokens, business data, raw diagnostics or destructive-operation opt-ins. Connection names, URLs and usernames may be sensitive; explain before export, validate imported configuration and schema, never treat imported credentials as authenticated. Re-authenticate and require fresh opt-in for destructive operations. Resolve duplicate/invalid connection records safely during future implementation; no synchronization service or cloud account implied.

## 6. Extension, Connection & Notification State

### 6.1 Persisted intent versus runtime state

Keep persistent user config distinct from runtime status: desired polling versus effective interval; enabled extension versus actual capability and compatibility; saved credentials versus authenticated role; preferred startup view versus actual view. Runtime failures must not silently change persistent preferences. Extension state is connection-scoped; each compiled extension defines read-only capability detection, compatible features and owned transient data. Do not expose inactive/incompatible UI or block unrelated core features.

### 6.2 Health, freshness and contextual notifications

Track communication health per active connection based on observed API behavior (latency, failures, recovery), not simply Wi-Fi/mobile signal. Separately track relevant data freshness, last successful refresh time, pending mutations and incomplete reconciliation. Exact thresholds defined by practical tests. Show honest localized state; stale state is not verified empty or fresh. Repeatable transient failures may trigger bounded backoff and manual recovery.

In-app failures from outstanding operations remain associated with their origin through navigation, with a timestamp and minimal actionable context. Allow direct navigation to correct accessible connection without exposing unrelated task data. Aggregate repeated equivalent notices; remove once acknowledged and upon connection removal. No durable notification history initially. Retain only within process session, maximum 14 days; expiry is not a guaranteed minimum lifetime. A future cross-session notice store is a separate Roadmap feature, limited to minimal non-business metadata (local connection ID, operation kind, classified outcome, timestamp), clearing on acknowledgement/removal and expiring no later than 14 days. No task text, raw response or secret. Diagnostic logging remains independent (00 §8). Expiry never triggers replay or implies server success.

Future OS notifications may support server events and local operation feedback; use generic lock-screen-safe messages without confidential details including project/instance/task names. Respect opt-in/permissions and platform limits; no guaranteed background delivery. No speculative background polling.

## 7. Acceptance Requirements

Test context switching with identical IDs on different servers/accounts; administrator rejection; migration and safe defaults; credential storage/removal; deterministic invalidation and draft timeout; edit conflicts including unrelated-resource changes, partial update and partial composite success; pending responses from inactive contexts; polling/backoff and manual recovery; scoped rebuilds and gesture stability; extension availability vs intent; notification expiry and acknowledgement. Keep acceptance aligned with documents 00, 01 and 03.
