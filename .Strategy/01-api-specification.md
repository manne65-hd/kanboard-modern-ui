# 01 – Kanboard JSON-RPC API Specification

This specification defines the client API contract and integration principles. It complements documents 00 (Architecture), 02 (State & Data), 03 (UI/UX) and 04 (Release). Requirements are binding for implemented features; examples are illustrative, not a requirement to implement every procedure during scaffolding. Verify exact contracts against the supported Kanboard versions and real integration fixtures before implementing each feature.

## 1. Transport, Endpoint & Authentication

### 1.1 Protocol and trust boundary

Use Kanboard JSON-RPC 2.0 over HTTPS POST with valid, trusted TLS and hostname validation. No cleartext fallback, certificate bypass, or downgrade redirects, including local installations. Reject insecure inputs before sending credentials. Prevent credentials from being forwarded to unintended origins; redirects and any endpoint changes must respect transport security and the configured destination. Use the same security policy in development and integration tests. See [API Reference](https://docs.kanboard.org/v1/api/) and [API Authentication](https://docs.kanboard.org/v1/api/authentication/).

The app exclusively uses the User API in the authenticated user's permission context. Never use the privileged Application API (`jsonrpc` and global token) in the app, including extensions. The isolated automated test bootstrap/seeder may use Application API where justified (00 §7.9).

### 1.2 Authentication modes and application roles

Support username + personal API token (recommended) and username + account password. The token replaces the password for HTTP Basic Authentication; it is not an extra one-time factor. Accounts with 2FA enabled must use their personal API token. Explain this in both supported languages; no TOTP input or 2FA workflow is needed for the standard User API.

| Application role | Client access |
| --- | --- |
| `app-user` | Allowed |
| `app-manager` | Allowed |
| `app-admin` | Rejected |

Verify identity and role using `getMe` before activating a connection or exposing its business data. A missing, invalid or unsupported role must not establish an authorized client context. Revalidate on activation/restoration and handle subsequently detected elevation to administrator by suspending access. Do not retain newly submitted administrator credentials. Project Manager, Member, Viewer and custom project roles remain supported, subject to Kanboard's authorization. Project-level management may be implemented later; global administration is out of scope. See [Users and Groups](https://docs.kanboard.org/v1/user/users/) and [Current User procedures](https://docs.kanboard.org/v1/api/me_procedures/).

Kanboard documents account unlocking through the web login after three unsuccessful User API authentication attempts. After the first observed HTTP 401, suspend all automatic activity for the affected authentication context, including polling and queued reads. Already in-flight requests may not be cancellable. Never retry authentication automatically, switch credentials, or guess remaining attempts. Further attempts require explicit user action. Keep already saved credentials securely, remove cached business data, and provide localized help including opening the configured Kanboard base URL in a browser without passing credentials. Do not assume a 401 proves account lock or 2FA status. See 02 §4.

### 1.3 Endpoint configuration

Accept an HTTPS installation base URL at the domain root or a subdirectory. Normalize trailing slashes using structured URI handling, without changing the installation path. Derive `baseUrl/jsonrpc.php`; tolerate direct input of the standard full endpoint without appending it twice. Validate the endpoint via `getMe`. Reject unsupported or ambiguous URL components (such as embedded credentials); explain invalid input.

Architecturally accommodate a per-connection explicit endpoint override for non-standard installations (e.g. reverse proxies). The Advanced Connection Settings UI is a later Roadmap feature. The override must receive the same endpoint, origin and HTTPS validation; credentials must never silently follow a changed host. Browser recovery links use the installation base URL, not the override.

### 1.4 Headers and JSON-RPC envelope

Default headers: `Content-Type: application/json`, `Accept: application/json`, `Authorization: Basic <base64(username:secret)>`. Base64 is encoding, not encryption. A future alternative authentication header per connection is supported architecturally: Kanboard's configured `API_AUTHENTICATION_HEADER` expects the Base64 credential pair without the Basic prefix. Validate explicit header names, prohibit unsafe conflicts, treat credentials/headers as secrets, and never probe alternatives automatically. Implement the UI together with endpoint override later.

Use named parameters, a centrally generated monotonically increasing local Request Counter, and validate JSON-RPC version, response ID, result/error structure and procedure-specific result semantics. IDs must be distinct among outstanding requests within the client, not globally unique or persisted. An ID is correlation, not an idempotency key. A restart may reset the counter.

Example (illustrative identifiers):

```json
{
  "jsonrpc": "2.0",
  "method": "getBoard",
  "id": 101,
  "params": {"project_id": 1}
}
```

A successful HTTP response may contain a JSON-RPC error or a procedure-level false result. For example:

```json
{"jsonrpc":"2.0","id":101,"error":{"code":-32602,"message":"Invalid params"}}
```

Centralize transport, correlation, cancellation, sanitization and error classification. Independent reads may run concurrently. Kanboard supports batch requests; use them only when beneficial and independently match response IDs, regardless of response order. A batch is not a transaction and must not be used to circumvent mutation serialization. Batch support is not required for initial scaffolding.

## 2. Data Types, Normalization & Parsing

Normalize documented/verified representation differences across Kanboard database drivers (SQLite, MySQL/MariaDB, PostgreSQL). Use typed Dart models and centralized parsing helpers; no fabricated required values. Preserve field meaning rather than converting every numeric-looking value indiscriminately.

| Input | Expected field | Behavior |
| --- | --- | --- |
| 42 or "42" | Valid positive ID | Integer 42 |
| Missing/null/invalid/non-integral value | Required ID | Controlled parsing failure |
| 0, "0", empty or null | Optional relationship | Normalize only where the actual field contract defines an absent relationship |
| true, false, 1, 0, "1", "0" | Boolean with verified supported representations | Normalize to true/false |
| Other unexpected content | Boolean | Controlled parsing failure |
| "blue" | color_id | Preserve string identifier |

Do not assume a default swimlane ID or treat every zero as invalid: verify field-specific rules, including historical server representations. Timestamps, date values, priorities and optional values require explicit contracts. Ignore additional harmless fields not needed by the client, especially tokens or secrets returned in broad API payloads. Validate required references and collection shape before making data actionable; do not silently drop malformed tasks and present an incomplete board as complete. Use sanitized errors, not raw server data. Test representation variants, invalid and missing fields, and empty collection versus documented failure.

## 3. API Procedures & Data Retrieval

### 3.1 Connection and project discovery

- `getMe()`: verify credentials, identity and application role; expected user object, documented false on failure; a 401 is separately handled. Retain only required user fields (never return secrets to the UI or logs).
- `getMyProjects()`: primary shared source for projects available to the authenticated user; includes project properties such as ID, name, active/private status and other relevant metadata. Distinguish an empty successful list from failure. Apply the relevant active-project presentation policy; do not assume every returned project is active. Reuse shared project state for selectors and navigation, including private project indicators.
- `getMyProjectsList()`: compact ID/name lookup if a future concrete use case justifies it; avoid redundant calls.
- `getProjectById(project_id)`: targeted metadata refresh where required rather than fetching all projects again.
- `getVersion()`: optional compatibility investigation; verify supported versions and feature contracts.

### 3.2 Board retrieval and project metadata

Prefer `getBoard(project_id)`, the aggregated swimlane/column/task structure, over manually reconstructing equivalent data through multiple requests. Verify actual returned fields, order, active-task behavior, permissions and completeness with supported server versions. Every task must retain its actual project, swimlane, column and position; do not merge swimlanes or infer a default ID. Use single-swimlane presentation per 03. Load only the selected board and required metadata; never pre-load all project boards.

| Procedure | Purpose when required |
| --- | --- |
| getColumns | Structural column metadata and ordering |
| Swimlane procedures | Actual swimlane IDs, order, availability and metadata when not already supplied |
| getAllTasks(project_id,status_id) | Open (1) or closed (0) tasks as needed; verify exact response |
| getTask(task_id) | Current task details and targeted reconciliation |
| getAssignableUsers | Eligible assignees; normalize documented ID/name map, provide unassigned option where supported |
| getCategories | Category metadata |
| Tag procedures | Existing tags for autocomplete and task tag operations |
| getDefaultTaskColors / getDefaultTaskColor / getColorList | Upstream color definitions and options; verify actual semantics |
| Project and permission procedures | Project settings, priority range, role/capability information as required |

This is a candidate inventory, not a mandatory parallel call list. Initial board rendering requests only the necessary fields. Prefetch frequently needed metadata after initial rendering if useful; refresh all metadata relevant to the specific editing form when it opens (02). Do not duplicate information already returned by aggregated APIs. Exact selection and sequencing of procedures is determined during feature implementation.

References: [Board](https://docs.kanboard.org/v1/api/board_procedures/), [Projects](https://docs.kanboard.org/v1/api/project_procedures/), [Swimlanes](https://docs.kanboard.org/v1/api/swimlane_procedures/), [Application procedures](https://docs.kanboard.org/v1/api/application_procedures/). The latter category of procedure names is not the privileged Application API authentication mode; check permissions per procedure.

### 3.3 Task movement

Use `moveTaskPosition` for movement within the same project/board, including same-column reordering and eventual cross-swimlane moves. The required parameters are the actual project, task, column, position and swimlane identifiers. Position is the intended server insertion index; verify conversion from UI index and reordering semantics with real tests.

```json
{
  "project_id": 1,
  "task_id": 42,
  "column_id": 3,
  "position": 2,
  "swimlane_id": 5
}
```

Preserve swimlane on horizontal moves. Support precise insertion in the target column and free reordering from M2. A later form can change column and swimlane. Drag across several columns is one mutation at drop, not a mutation at each intermediate navigation step. No mutation on cancellation. Confirmed result is true/false; reconcile actual board ordering and affected task state after the response. Do not invent a position for unsupported server sorting policies.

### 3.4 Creation, updates and task lifecycle

| Procedure | Intended behavior |
| --- | --- |
| createTask | Create using required title and project ID, explicitly intended optional fields; returns new task ID or failure |
| updateTask | Update only intentionally changed supported fields, using required `id` |
| moveTaskPosition | Change column/swimlane/position within board |
| moveTaskToProject | Future cross-project movement; distinct procedure |
| closeTask / openTask | Prefer reversible close/reopen |
| removeTask | Permanent deletion; later feature, explicit per-connection opt-in and confirmation |

Example of partial update (note `id`, not `task_id`, inside updateTask parameters):

```json
{"id":42,"title":"Updated title"}
```

Never send the entire cached model as a replacement. Distinguish omitted fields (unchanged), explicitly modified fields, and deliberate clearing (use documented clearing value, not arbitrary null). Apply partial updates to other entities only when supported by their actual procedure contracts. Verify with real API tests, including preservation of unrelated fields and server-side side effects.

Editing compares original snapshot, draft, and fresh server fields as in 02. Do not automatically overwrite conflicts; field comparison is best-effort, not an atomic server guarantee. Attachments, comments, subtasks and links are separate operation scopes. The exact editor fields remain open in 03 §5.

A form may change properties and column/swimlane; this is a composite mutation, not a transaction. Perform the necessary calls sequentially, reconcile after each successful mutation and re-evaluate the next step against actual server state. On confirmed first-step failure, stop. On second-step failure, report partial success; on ambiguous status, stop and reconcile. Skip a move already satisfied by the actual state; if an unexpected relocation or invalid destination prevents safe continuation, inform the user rather than overriding server rules. Never compensate automatically with another write.

For all destructive actions, enforce granular opt-in per connection at the service/controller boundary and UI, require confirmation and retain server-side authorization (00 §1.6). No feature is implied merely by listing a procedure.

Reference: [Task API procedures](https://docs.kanboard.org/v1/api/task_procedures/).

## 4. Error Handling, Concurrency & Recovery

### 4.1 Mutation outcomes and recovery

| Outcome | Required behavior |
| --- | --- |
| Confirmed success | Read-only reconciliation; use server state |
| Confirmed failure | Reverse provisional local state as appropriate and read authoritative state |
| Uncertain outcome (timeout, lost response, cancellation, ambiguous error) | Mark state unconfirmed, withdraw provisional changes as appropriate, inform user, reconcile with reads; do not claim server failure |

Local State Rollback reverses only provisional client state. Never issue compensating mutations or assume a transaction rollback on Kanboard. Never blindly retry writes, including creation, move, deletion or a composite step. A subsequent user-authorized action is a new intent based on the verified current state. If reconciliation cannot determine whether creation occurred, explain uncertainty; do not guess an identity.

Automatic recovery first: attempt relevant read-only refreshes with bounded retry/backoff for transient communication failures. No auto retry of authentication errors, invalid certificates or deterministic malformed/permission errors. If recovery fails, identify potentially stale data, offer contextual manual recovery and block affected writes until a reliable state is established. Use task-level refresh for simple property edits if sufficient, board-level refresh for movement/order or creation, broader relevant scope if possible effects are unclear. Other independent app functionality must not be blocked.

### 4.2 Central error classification

| Condition | Classification / response |
| --- | --- |
| HTTP 401 | Authentication failure; suspend automatic activity, revalidate manually (1.2) |
| HTTP 403 | Authorization failure; verify relevant permissions, do not claim credentials invalid |
| HTTP 404 | Endpoint or resource unavailable; context-specific diagnosis |
| HTTP 5xx | Server error; read-only recovery when appropriate |
| Network/timeout | Communication failure; ambiguous mutation if outcome unknown |
| TLS/certificate/hostname failure | Refuse connection; no bypass |
| Invalid HTTP body/envelope/ID | Protocol or parsing failure; do not accept data |
| JSON-RPC error object | Classify supported code and operation context |
| result: false | Procedure-specific failure; do not invent cause |
| Unknown error | Safe localized fallback |

Centralized typed classification maps errors to localized, understandable and actionable guidance. Do not surface raw server messages, exception strings or payloads. Sanitize technical diagnostics before recording (00 §8); support explicit voluntary diagnostic sharing. Extend mapping incrementally for implemented methods; safe fallback is required from day one. A transport success or valid JSON does not prove business success. Configure explicit bounded timeouts during implementation and validate user experience on slow links.

### 4.3 Concurrency and request correlation

Independent reads can overlap; identical or redundant refreshes should be coalesced. Serialize conflicting writes per board, including post-mutation reconciliation. Do not queue attempted drag gestures for later execution. Keep independent navigation and unrelated data scopes usable. If an operation can affect multiple projects, coordinate all affected scopes conservatively. Do not allow old read responses to overwrite newer confirmed or provisional state; use request context and freshness checks in addition to response IDs. App-local serialization does not prevent concurrent edits by other clients.

### 4.4 Context isolation and feedback

Every request belongs to a configured local connection ID, authenticated context, project/entity and relevant lifecycle generation. On switch/removal/background invalidation, stop obsolete reads where feasible and discard their data; never repopulate unrelated or discarded caches. In-flight mutations may already be committed even if the request is cancelled; finish necessary reconciliation where technically feasible, preserve only minimal temporary operation context, and report relevant outcomes against their origin. Do not display another connection's task data in the active board.

Unacknowledged failure/uncertain-outcome notices remain associated with their origin and timestamp, including when a user navigates away. Offer safe navigation to the affected connection and context. OS notifications are a future optional privacy-preserving mechanism, not guaranteed background delivery. See 02 §6 and 03 §6.

## 5. Server-side Changes & Periodic Synchronization

### 5.1 Mandatory post-mutation reconciliation

After a confirmed successful write, perform a read-only reconciliation sufficient to capture authoritative state including automatic actions and plugin-induced changes (color, priority, assignee, category, column, swimlane, project etc.). Use no arbitrary unconditional additional polling or fixed artificial delay; test if a short delay or additional targeted reads are necessary. A successful response may be merely true and does not include all resulting state. No fixed wait guarantees all asynchronous server changes have completed. Reconcile again at later normal refreshes when appropriate.

If a task unexpectedly appears elsewhere or cannot be retrieved, explain what is verified and offer direct navigation to its accessible destination if known. Do not attribute the move to an automatic action without evidence, infer deletion from disappearance or bypass permissions. Minor confirmed changes may update silently. Passively reflect standard fields even without a client extension. Kanboard remains authoritative.

### 5.2 Foreground periodic synchronization

Per connection, provide preset user-selectable intervals: 10, 15, 30 (default), 60, 120 seconds, or manual only. Minimum 10 seconds. Implement from the connected board milestone. Poll only relevant foreground board data, never all configured connections or in background. Resume with fresh read on activation/re-entry; manual refresh remains available independently; mandatory mutation reconciliation cannot be disabled.

Prefer lightweight change detection (e.g. a project last_modified value) only after verifying coverage for all relevant changes and supported versions. Do not treat an unchanged timestamp as conclusive without verification; use full reads when needed. No overlapping polling requests; pause or defer interaction-disruptive updates through drag/drop and unresolved mutation. Back off temporarily on repeated transient failures and return to the user's configured interval after recovery. Keep the configured value unchanged. Exact timing/thresholds determined by testing.

Track connection health from actual API response behavior (not merely device network signal), and data freshness/synchronization separately. Report elevated latency, failed calls, unreachable server or incomplete reconciliation with suitable UI state. See 02 and 03.

Reference: [Kanboard board settings](https://docs.kanboard.org/v1/user/settings/#refresh-interval-for-private-board).

## 6. API Extensibility & Plugins

Core works with an unmodified Kanboard. Compile-time client extensions use the shared JSON-RPC transport, metadata normalization, authorization/mutation policies, error and lifecycle handling. No separate ungoverned API client, downloaded executable code, or privileged credentials.

There is no documented standard installed-plugin inventory procedure in the upstream API reference. Each extension defines its own non-destructive capability discovery and compatibility criteria; prefer a known read-only procedure or a dedicated info endpoint. The naming recommendation for new compatible server plugins is `get<PluginNamespace>Info`, using the exact technical namespace, not display name. Example: `getDemoResetInfo`. Return minimal plugin identity/version, API compatibility version and supported capabilities where useful. Distinguish version from capabilities. Manual per-connection activation is a fallback and does not establish compatibility.

Kanboard supports adding JSON-RPC methods through its plugin procedure handler; see [Add New API Methods](https://docs.kanboard.org/v1/plugins/hooks/#add-new-api-methods). Verify custom method authorization explicitly at the server, including applicable application and project roles; never grant permissions merely because the client has a hook.

Missing methods, incompatibility, authorization errors and network failures have distinct meanings. Degrade the affected feature only, do not continuously probe failing endpoints, preserve the user's requested activation, and re-evaluate availability under controlled conditions. Enable only verified supported capabilities. No mutation is performed merely to detect availability.

Reference sequence: Demo Reset Countdown (read-only real schedule API and info contract); SortBoardByDates (server-defined sorting and interaction policies; verify whether getBoard supplies sorted data); DelegateTask (server-authorized delegation action); Group Assign and selected AdvancedCardOptions features later. Exact API contracts, namespace and compatibility versions are feature-level decisions.

## 7. Specification and Integration Acceptance

Apply document 00's independent specification and implementation testing policy. Verify against reproducible, isolated Kanboard Docker/SQLite fixtures and supported versions. Cover authentication/role rejection/lockout handling, transport security, parsing, multiple swimlanes, exact positions and same-column moves, duplicate/out-of-order responses, context changes, concurrent writes, error mapping, read-only recovery, ambiguous writes, field-only updates, partial composite success, automatic actions and relocation, polling and missing/incompatible extension capabilities. No known incompatible API assumptions may be released without review.
