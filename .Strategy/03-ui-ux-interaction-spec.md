# 03 – UI/UX & Interaction Specification

This document defines the mobile-first user experience of Kanboard Modern-UI. Android is the first target; adapt to different viewport sizes and orientations without committing to releases on other platforms. Apply the architecture, API contracts and lifecycle rules of documents 00–02.

The primary proof of value is an actual usable Kanboard board: read tasks, navigate columns, move cards precisely and reliably in both directions. Task editing and additional functionality follow this foundation. Concrete dimensions, gesture thresholds and animations must be evaluated on real devices, not treated as immutable specifications.

## 1. Visual Design System (Material 3)

### 1.1 Application appearance

- Clean Material 3 surfaces, neutral board canvas and clear hierarchy. Kanboard task colors remain meaningful rather than competing with decorative application colors.
- Support Light, Dark and System default from M0; the selected theme is application-wide, persists, and applies immediately.
- Support English and German from M0, with global System default / English / Deutsch selection. Never translate user-authored board content.
- Use centralized theme tokens, platform-appropriate typography, accessible text scaling and adequate contrast. The original slate canvas suggestions (e.g. light #F1F5F9, dark #0F172A) and nominal typography (18/15/14/12 logical pixels for project title/column title/card title/metadata) are starting points, not acceptance thresholds.
- Provide adequate touch targets, distinguish selected/focused states without relying solely on color, and respect system accessibility settings, including reduced motion where applicable.

### 1.2 Task color display

| Mode | Presentation |
| --- | --- |
| Full card color (default) | Kanboard-equivalent colored card surface with legible foreground and indicators. |
| Accent strip | More saturated Kanboard-associated color accent on a neutral light/dark card surface. |

The choice is a connection-specific preference, independent of global light/dark theme. Use Kanboard's actual standard color IDs, palette, names and available official translations. Do not perpetuate an invented palette or replace semantic colors with arbitrary Material colors. Verify the values against upstream Kanboard when implementing. Accessible foreground contrast is required for both modes; do not silently change a task's assigned server color to improve contrast. Use a neutral fallback for unknown IDs without losing the underlying value. Custom plugin palettes are a possible later extension, not an M1 requirement.

## 2. Adaptive Centered Board Layout

### 2.1 Phone portrait

The active column is the focus of the board. The nominal proportions of available board viewport width (before internal spacing) are:

| Position | Previous column | Active column | Next column |
| --- | ---: | ---: | ---: |
| Intermediate column | 11% | 78% | 11% |

Neighboring columns are recognizable previews and valid navigation/drag affordances, not fully readable task lists. A drag can bring the actual neighboring column into focus so that its cards and precise insertion positions become visible.

At either boundary, never wrap to the opposite end. A possible starting layout is 78% for the first/last column and 22% for its sole neighbor; verify boundary alignment and spacing on a real phone. Where only one column exists, use available width appropriately rather than showing fictitious neighbors.

A centered paged viewport (e.g. a Flutter PageView with nominal viewportFraction of 0.78) is a candidate approach, not a mandatory implementation if it cannot support reliable drag, gesture arbitration and scroll preservation.

### 2.2 Wider displays and landscape

- Support portrait and landscape; no orientation lock as a general strategy.
- Determine layout from usable viewport width, not device category or orientation alone.
- In tablet portrait, increased space may provide larger previews while preserving a focused column.
- In landscape, prefer multiple fully readable columns when available width permits. Three columns on a phone and five on a large tablet are illustrative targets; show fewer when there are fewer actual columns or insufficient usable space. An odd count is not required.
- Determine minimum useful width, breakpoints, spacing and exact values during implementation and device testing.
- Preserve the most recently focused column by stable identity when resizing or rotating and center the new layout around it where feasible. Preserve relevant vertical scroll positions; avoid jumping to the first column.
- If a layout change makes an active drag unsafe, cancel it without writing and restore consistent state.
- Larger displays may support more convenient pointer interactions, but the touch-first workflow remains the foundation.

### 2.3 Position and navigation

Show a compact column position indicator, e.g. dots with the active column visibly larger/emphasized. Convey both count and current position in an accessible manner. For very many columns a compact scrollable indicator or equivalent representation may be preferable. No unnecessary indicator for a single column.

Horizontal paging is linear. The first and last column are hard boundaries; there is no carousel or wraparound. Switching the visible column is a local navigation operation, not a server mutation.

### 2.4 Projects and swimlanes

- Permit fast project switching from the board using a project selector; distinguish private projects when known (01).
- Support real swimlanes from the first connected board. Show one selected swimlane at a time in the mobile board, including on tablets, using a swimlane selector (dropdown).
- Preserve meaningful focus when switching/revisiting contexts as specified in 02. Do not aggregate all swimlanes into a single task list or silently mix their identities.
- The exact selector positions, relative widths, labels and behavior when only one option exists are visual refinements to be tested.
- Cross-swimlane drag gestures are outside the initial interactive board scope. A future task form supports changing swimlane as appropriate. Do not commit to a three-finger gesture or other speculative interaction at this stage.

## 3. Touch Gestures & Drag-and-Drop Mechanics

### 3.1 Gesture vocabulary

| Gesture | Behavior |
| --- | --- |
| Tap on card | Open task details/editing when implemented. |
| Long press on card | Pick up a movable task. |
| Vertical swipe outside active drag | Scroll the current column. |
| Horizontal swipe outside active drag | Navigate to the adjacent column. |
| Drag card within column | Reorder at a precise insertion position. |
| Drag toward previous/next column | Bring eligible target column into view, retain the active drag. |
| Hold dragged card near vertical scroll edge | Continuously scroll the target list sufficiently to reach the intended position. |

Arbitrate gestures to avoid picking up cards during normal scrolling. Long-press timing and gesture tolerances must be tested. A long press must not accidentally initiate an independent tap action.

### 3.2 Drag feedback and precise placement

- Show a recognizably lifted card and a clear visual indication of its source slot; a ghost placeholder, subtle elevation or similar feedback may assist orientation.
- Show a visible insertion marker between tasks, above the first or below the last task, or in a valid empty column. It must represent the intended one-based position according to the API contract.
- Display an eligible target distinctly from an unavailable target; use more than color alone. Do not imply permissions not actually known. Server authorization remains decisive.
- Keep the floating card attached to the gesture across viewport transitions. Do not require lifting and touching again simply to see the next column.
- Support reordering in the same column as well as movement to a different column, in either direction. A drop into an adjacent preview shall not force a blind append when the user intends precise placement.
- A valid completed release triggers the mutation; leaving a target, navigating columns, or canceled gestures do not write to Kanboard. No-op drops require no write.
- Provide the task form as a later alternative for users who cannot or do not want to drag. Consider an accessible non-drag move control during feature acceptance; precise interaction for assistive technology must be addressed before public release.

### 3.3 Multi-column movement

When a dragged card remains within the appropriate horizontal edge/neighbor activation zone, advance **one** column after a deliberate dwell. The target column then becomes sufficiently visible to inspect its actual cards and choose the intended insertion point.

A further column transition requires a renewed intentional interaction with the edge zone and its dwell; do not continuously page through all columns merely because the finger remains at the edge. Keep movement possible across several columns in one uninterrupted drag. Apply the same behavior leftward and rightward, stopping at the respective boundary.

Vertical edge scrolling is continuous rather than stepped. It allows moving through long task lists without releasing the card.

The original prototype suggestions of an approximately 250 ms long press, 36 logical pixel edge zone, 550 ms dwell and 300 ms transition are exploratory tuning values only. Check accidental activation, device sizes, pointer position, one-handed use, animation speed and interaction with vertical auto-scroll. Do not force arbitrary timings if testing suggests better ones.

### 3.4 Concurrency and interaction stability

Freeze the relevant visual board structure and drag geometry while a drag is active. Incoming polls must not unexpectedly move targets under the finger. Use document 02's deferred/coalesced updates and context identity rules. The actual server may concurrently change position order; current server ordering remains authoritative.

Where a source/target ceases to be valid (e.g. deleted column, lost permissions or disconnected context), cancel or reject safely. Never silently choose an unrelated target. A received server update does not itself justify discarding every drag if the intended operation remains valid.

Until the current board mutation and reconciliation are resolved, do not accept a second conflicting write gesture. Do not queue hidden writes. Give concise visual feedback that the operation is still being processed. Avoid locking unrelated navigation; results belong to the originating connection, even if the user switches accounts/servers.

### 3.5 Haptic feedback

Use optional restrained platform-supported feedback to reinforce picking up a task, meaningful interaction states and temporarily rejected gestures. Visual feedback remains essential; a vibration alone must not be the only indication.

Future application-wide settings may permit explicit enable/disable and supported intensity choices; respect platform capabilities and accessibility preferences. Do not invent intensity levels not supported on a device. Detailed settings and exact behavior are Roadmap items; the hooks for interaction feedback must remain separable from business logic.

## 4. Server-Authoritative Task Presentation

- The application reflects actual board order, swimlane, column, color and other task data returned by Kanboard.
- Apply optimistic presentation for supported task mutations, followed by mandatory reconciliation (00–02). An optimistic card is not a confirmed server result.
- Automatic actions may change color, priority, position, project or other fields. Show the authoritative result even if the original optimistic position differs.
- If a task disappears from the current view due to unexpected server-side changes (e.g. automatic actions or other plugins), provide clear, localized explanation and, when authorized and known, an actionable link to its actual destination. Do not claim a specific cause unless established.
- On a confirmed failure, roll back provisional client state and reconcile by reading; do not send a compensating write. If the outcome cannot be verified, label it accordingly and provide a refresh/recovery action. Do not display stale state as verified.
- Apply unrelated passive updates to affected items where practical rather than rebuilding the entire board or resetting viewing position.
- Preserve context, scroll and selection across refreshes as far as consistent with server state; distinguish confirmed empty state from inaccessible or not-yet-loaded data.

## 5. Task Card Density, Content & Editing UI — Pending Final Consolidation

**Status: intentionally unresolved.** The project owner will review a working Kanboard demo/test instance before deciding whether to offer one card presentation or two density/detail variants comparable to upstream Kanboard, and which metadata each must contain.

The following decisions are deferred:
- Compact versus more detailed cards, available modes and their default.
- Exact fields, iconography, text truncation, card height and information hierarchy.
- Layout and behavior of task detail/editing forms and placement of individual controls.

Do not turn the original prototype typography or suggested field list into a binding card content contract. For the M1/M2 board, implement only the readable card information necessary to validate the core interaction and server reconciliation, including task identity/title and assigned color; refine the final card requirements after direct inspection.

Already-agreed boundaries remain valid irrespective of the visual design:

- Task details/editing are secondary to the initial board and card movement milestone.
- Changes to column/swimlane will be possible through a suitable form when implemented, including explicit partial success handling for composite operations (01–02).
- Load relevant project metadata lazily, prefetch where beneficial, and refresh applicable editable options when opening a form.
- Preserve bounded in-memory drafts during interruptions and handle actual field-level conflicts without overwriting unrelated server changes.
- Future task attachments, comments and extension UI require separate interaction specifications as needed; they are not prerequisites for M2.

Review and update this section in the second consolidation pass. No speculative design decision for these open items is authorized by this document.

## 6. Loading, Empty, Refresh & Connection UX

### 6.1 Loading and empty states

Use a lightweight skeleton matching the actual layout during a sufficiently noticeable initial load; avoid a blocking full-screen spinner for ordinary board refresh. Respect reduced motion. Once loaded, an empty column is represented by a compact honest empty state and remains a drop target if allowed. Do not display skeleton cards for an actually empty result.

Offer an understandable no-projects state with refresh, and avoid suggesting creation operations that are not implemented or permitted. Distinguish no projects, loading, insufficient permissions, failed requests and confirmed empty results.

### 6.2 Manual and passive refresh

- Pull-to-refresh at the top of a column, with proper gesture arbitration.
- An explicit refresh action accessible from the board header even when scrolled far down a long column.
- Foreground polling per connection as specified in 01; manual refresh remains available independently.
- Keep existing data visible during an ordinary refresh, with clear freshness/health status when needed.
- Neither manual nor passive refresh may disrupt a live drag; defer conflicting presentation changes.

Exact refresh icon and header placement remain device-testing decisions.

### 6.3 Communication health and recovery

Provide a compact, discoverable connection-quality/freshness indicator when API latency, failures or delayed refresh mean data may not be current. This represents observed communication with the configured server, not simply network signal strength. Distinguish temporary trouble, stale data and confirmed recovery as needed; thresholds and iconography are determined during implementation.

Use centralized localized error categories, context-specific recommendations and minimally disruptive in-app feedback. Where browser login may be needed after authentication failure/lockout, offer to open the saved Kanboard base URL without embedding credentials. Never display raw server payloads or secrets to the user.

In-app failures from a pending operation on another connection must remain associated with that connection, not be misrepresented as a failure on the currently displayed board. Follow document 02's timestamp, expiry and privacy rules. Optional native OS notifications are a later feature and should be generic/redacted by default, including on the lock screen.

## 7. Application Navigation and Settings

- Use a compact board header with a hamburger menu leading to higher-level navigation, project and swimlane selectors, refresh action and contextual health/status information.
- Prefer direct access to essential board controls in the board view, not a mandatory additional navigation screen for every project change.
- Provide access to connection management, application-wide settings, relevant diagnostics and About/licenses. Respect document 02's distinction between global and connection-scoped preferences (language/theme/startup and future haptics globally; polling/color mode/destructive opt-ins/extensions per connection).
- Do not display grayed-out entries merely to advertise unimplemented future features. Document those in the Roadmap instead.
- During connection setup, explain HTTPS-only access and the reasons for it, linking to [Kanboard API security recommendations](https://docs.kanboard.org/v1/api/#security). Recommend user API tokens and non-administrator accounts. Never permit insecure alternatives.
- The built-in public demo entry is a later release feature once the service is available. Label it as public shared temporary data; never enter confidential information. Present the reset warning/countdown when the extension is supported. Do not expose a public administrator account.
- In About/Licenses, the first attribution entry must acknowledge upstream Kanboard, Frédéric Guillot and contributors as required by 00, followed by applicable app/dependency license information. Clearly identify the application as an independent complementary client.

Exact menu arrangement, icon selection and header sizing are subject to refinement on actual devices.

## 8. Extension Integration in the UI

Respect the compile-time extension strategy in 00 and 01. Use typed, explicit contribution points for concrete extension needs; install no arbitrary remote UI code. Keep extensions scoped to the currently active authorized connection.

Potential reference use cases:
- Demo Reset Countdown: provide a small header contribution displaying authoritative time remaining, using its server API. Hide it on unrelated connections.
- SortBoardByDates: reflect enforced server-side sorting and the corresponding capability; avoid offering arbitrary manual ordering where the server enforces a different order. Do not emulate server rules independently.
- DelegateTask and Group Assign: support contextual controls and data when the server extension exposes appropriate authorized API methods; never bypass permissions or destructive-operation policies.
- AdvancedCardOptions illustrates a desktop-oriented plugin whose interactions need not be reproduced on a small touch screen. Evaluate fitness before implementing an extension.

Extensions may contribute controls, presentation or behavior only through documented contracts; preserve accessibility, localization, theming, core state ownership and server reconciliation. Do not show unavailable extension controls. New hook points should follow demonstrated requirements rather than duplicate the entire upstream hook system speculatively.

## 9. Milestone and Manual Acceptance

- M0: global localization and themes, basic accessibility, flexible scaffold and navigation/settings foundations.
- M1: real read-only board, projects and swimlanes, adaptive layout, semantic color modes, polling/manual refresh and health feedback.
- M2: validate precise same-column and cross-column movement, both directions, multiple columns in a single drag, continuous vertical auto-scroll, hard endpoints, canceled gestures, concurrent updates, failure feedback and reconciled server state. This is the core mobile proof of concept and first regular Internal Testing milestone (04).
- M3: task management after section 5 refinement; include conflict, draft and metadata handling.
- Later: extension-specific and platform-specific refinements, additional controls, and notification settings as approved in the Roadmap.

Test portrait and landscape on a real phone as early as M1/M2; include larger viewport tests, many columns, long lists, empty targets, different swimlanes, both themes, both supported languages, text scaling, slow/unavailable server, automatic actions, and concurrent users. Validate touch ergonomics with actual use, not only simulator snapshots. Automated specification/implementation tests complement rather than replace device acceptance.

> **The board interaction must be usable and predictable on a real mobile device. The client must preserve Kanboard's server-authoritative behavior while making precise task movement easy, visible and trustworthy.**
