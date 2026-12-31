# Feature contract — <feature name>

| Field | Value |
|---|---|
| Contract ID | `<module>/<feature>` |
| Relative path | `contracts/<module>/CONTRACT-<feature>.md` |
| Revision | 1 |
| Status | Draft |
| Approval | Pending maintainer review |
| Scope | Product feature |
| Approved references | <document, section and revision, or self-contained> |

Use a module key from [GDW](../config/gdw/modules.jsonc) and an English kebab-case feature name. Keep one stable path per cohesive feature in both repositories. Keep prefixes and revision numbers out of the contract ID `<module>/<feature>`. Use the same feature name in `handoff/<module>/HANDOFF-REPORT-<feature>.md` in the Lab. The development copy is authoritative. Replace placeholders, remove these instructions and omit irrelevant sections. Increment the revision and return to Draft when changing approved behavior. Record maintainer approval and date for the exact revision before handoff.

## Purpose and boundaries

Describe the user-visible outcome, preconditions, supported contexts and exclusions. Resolve open questions before approval.

## Public interface

Specify the package, exact import URI, public declarations, types, nullability and dependency interfaces. Include completion, ordering and cancellation semantics where relevant. Supply declarations only.

## Observable requirements and acceptance criteria

| ID | Condition or input | Required observable outcome |
|---|---|---|
| R1 | <normal use> | <result and side effects> |
| R2 | <boundary or failure> | <result or exact error contract> |

Define valid ranges, defaults, invariants, precision, persistence across restarts and failure recovery where applicable. Avoid internal algorithms and implementation-derived expectations.

## Test environment and delivery

- SDK, approved test dependencies and runner command: <versions and command>
- Allowed additional inputs: <reviewed synthetic fixtures and minimal public stubs, or none>
- Transferable files: <exact paths under test/specification/ and any approved shared fixtures>
- Handoff report: include contract ID and revision, requirement coverage, files, dependencies, execution status, assumptions, unresolved issues and isolation status. Disclose any unverified technical isolation.
- Review: the maintainer approves tests separately before transfer. Keep Lab-only scaffolding in the Lab.
