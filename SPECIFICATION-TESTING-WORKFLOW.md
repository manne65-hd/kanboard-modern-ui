# Specification Testing Workflow — From Contract to Merge

**Kanboard Modern-UI · Independent Specification Test Lab**

This is a practical quick reference for the maintainer. It complements Strategy 00 §§7.2–7.5, Strategy 04 §3.2, both repositories' AGENTS.md files, and the [Test Lab setup guide](HOW-TO-INDEPENDENT-SPECIFICATION-TESTING.md).

## 1. Why two test-authoring roles?

- **Specification Tests:** Verify approved requirements and observable behavior without deriving expectations from the implementation.
- **Implementation Tests:** Verify technical correctness, meaningful internal logic, component boundaries and regressions with knowledge of the implementation.

Both test groups are necessary. Independent authorship reduces shared assumptions between tests and implementation; it does not guarantee that either is correct.

The information boundary is intentionally asymmetric: the implementation agent may read approved specification tests, but the Test Lab agent must never inspect or retrieve the production implementation, its history, diffs or Implementation Reports.

```mermaid
flowchart TD
    A["Approved strategy, requirements and contracts"]
    H["Maintainer review and controlled handoff"]
    L["Test Lab agent<br/>No production implementation access"]
    T["Independent specification tests"]
    R["Maintainer review and transfer"]
    D["Development agent<br/>May read approved tests and production code"]
    P["Production code and implementation tests"]
    A --> H --> L --> T --> R --> D --> P
    A --> D
```

All exchanges are controlled by the maintainer. Do not send implementation details back to the Test Lab when a test fails.

**Current temporary exception:** The Test Lab is a separate private GitHub repository with separate workspaces and AI sessions, but may run under the same OS user account. Technical isolation is not yet verified. Report that limitation in handoffs. Review the exception after the first uploadable Android build; technically enforced isolation remains the long-term goal.

## 2. Repeat this workflow for each feature

```mermaid
flowchart TD
    A["Development repository<br/>Active GDW feature branch"]
    B["Development agent proposes requirements<br/>and public contracts"]
    C{"Maintainer approves?"}
    D["Test Lab<br/>Author specification tests"]
    E{"Maintainer approves tests?"}
    F["Copy approved tests and report<br/>Review and commit before implementation"]
    G["RED<br/>Run tests before real implementation"]
    H["GREEN<br/>Implement feature and implementation tests"]
    I["REFACTOR<br/>Improve code if useful"]
    J["Run all applicable local quality checks"]
    K["Push feature branch, then open or update a PR to main for CI"]
    L{"Maintainer accepts<br/>and required checks pass?"}
    M["Merge into main"]
    A --> B --> C
    C -->|Clarify| B
    C -->|Yes| D --> E
    E -->|Revise| D
    E -->|Yes| F --> G --> H --> I --> J --> K --> L
    L -->|No| H
    L -->|Yes| M
```

If a requirement or approved test is challenged at any stage, stop and follow Section 5 rather than silently changing the expectation.

### Step A — Agree on the contract

In the active development feature branch, ask the implementation agent to read the strategy and propose:

- Feature requirements, acceptance criteria, edge cases and failure behavior.
- Exact public types, method signatures, return values, import paths and asynchronous semantics as needed.
- Relevant dependency interfaces, SDK constraints and permitted test dependencies.

On the development side, start from `templates/FEATURE-CONTRACT.md`. Store the authoritative contract in the development repository at `contracts/<module>/CONTRACT-<feature>.md`. Use the module key from `config/gdw/modules.jsonc` and an English kebab-case feature name. Only module keys already defined in `config/gdw/modules.jsonc` (Guided Development Workflow extension) are permitted. All GDW configuration files (including `config/gdw/modules.jsonc` and branch rules) are strictly maintainer-owned and hands-off for agents; the implementation agent may propose a module or feature name from the roadmap, but only the maintainer registers or modifies modules before directories are created under `<module>/`. Copy only the approved revision to the same relative path in the Lab. Keep the revision and approval status in the document. Revised behavior requires a new revision and fresh approval.

Review and approve the specification and contract before implementing the behavior. Record the approved revision. Resolve ambiguity rather than letting either agent invent requirements.

### Step B — Author tests in the Test Lab

Transfer only reviewed inputs to the separate Test Lab:

- Approved strategy and feature specification (for example under `inputs/`).
- Approved public interface contract (for example under `contracts/`).
- Necessary synthetic fixtures, minimal interface stubs and toolchain details.

The Test Lab agent derives deterministic tests from the contract and writes transferable files under `test/specification/`. It does not implement the feature. Lab-only harness code and stubs stay separate unless explicitly approved for transfer. Keep prefixes and revision numbers out of the contract ID `<module>/<feature>`. Use the same feature name in `handoff/<module>/HANDOFF-REPORT-<feature>.md` in the Lab.

The maintainer reviews the tests and report, including execution status, assumptions, dependencies and isolation limitations. Remove sensitive details from the report before approval. Commit the reviewed Lab work locally when authorized. Push the Lab's private remote only as authorized by the maintainer.

### Step C — Transfer and commit the tests and Handoff Report

After separate maintainer approval of the tests and report, the maintainer copies both directly into the active GDW development branch and leaves them unstaged. The Lab agent never accesses the development checkout. Only the synthetic rehearsal used a disposable package.

| Artifact | Destination in the development repository |
|---|---|
| Approved tests | Preserve the contract paths under `test/specification/<module>/` |
| Reviewed English Handoff Report | `HANDOFF-REPORT-<feature>.md` beside the active branch's `BRANCH_GUIDE.md` in `.branch-history/` |

Use the feature component of the contract ID `<module>/<feature>` without the `CONTRACT-` prefix or revision. Preserve the Lab report filename on transfer. Check the actual branch history directory before copying. Transfer only explicitly approved additional fixtures. Keep Lab-only scaffolding and instructions in the Lab.

The implementation agent reviews the files against the approved revision and raises any discrepancy before staging. With maintainer authorization, commit the tests and report together in a separate pre-implementation commit. Include the approved contract if it is still unversioned. Keep the later `IMPLEMENTATION-REPORT-<feature>.md` separate and private to the development side.

See [the setup guide, Section 6](HOW-TO-INDEPENDENT-SPECIFICATION-TESTING.md#6-direct-transfer-into-the-active-development-branch) for the application settings example and Git commands. The maintainer may copy the two reviewed root guides into the Lab together. Keep each repository's own `AGENTS.md`.

### Step D — RED, GREEN, REFACTOR

Run the transferred tests against the development repository before implementing the feature.

```mermaid
flowchart TD
    A["Run approved specification tests"]
    B{"Result?"}
    C["Compilation/import/runner problem<br/>Fix harness or minimal contract stubs"]
    D["RED<br/>Expected missing behavior detected"]
    E["Already passes legitimately<br/>Record result; do not break working code"]
    F["Implement missing functionality<br/>and add implementation tests"]
    G["GREEN<br/>All applicable tests pass"]
    H["REFACTOR if useful<br/>Preserve specified behavior"]
    I["Run tests and quality checks again"]
    A --> B
    B -->|Setup failure| C --> A
    B -->|Expected behavioral failure| D --> F --> G
    B -->|Already satisfied| E --> G
    G --> H --> I
```

An unrelated failure or unexpected failure must be investigated, not counted as RED.

- **RED:** Demonstrate that a meaningful requirement is not yet satisfied. Minimal compilable stubs may expose the agreed interface, but do not deliberately write incorrect production code or manufacture a failure. A missing import, syntax error or runner problem does not count. An unimplemented exception shows missing functionality but does not by itself prove that a particular behavioral assertion is effective.
- **GREEN:** Implement the agreed behavior and add implementation-informed tests in `test/implementation/`. Run both test groups and applicable quality checks.
- **REFACTOR:** Improve structure or readability where useful without changing the agreed behavior. Run all applicable tests again. Refactoring is not mandatory if no improvement is needed.

Example commands (adjust the test path and required checks to the actual feature):

```bash
flutter test test/specification/
flutter test
flutter analyze
```

Record the actual RED/GREEN results and any limitations in the feature's Implementation Report. Do not send that report to the Test Lab.

## 3. Local verification versus GitHub CI

| Phase | Local | GitHub |
| --- | --- | --- |
| Review and commit specification tests and Handoff Report | Required before implementation | Push optional |
| Demonstrate RED | Required where meaningful and practical | Dedicated CI run optional |
| Implement and verify GREEN | Required | Push optional |
| Refactor if useful and rerun checks | Required after changes | Push optional |
| Final feature verification | Required | Required CI and PR checks as applicable |
| Merge | After maintainer acceptance | Protected main and applicable review/check requirements |

The normal workflow demonstrates RED locally and keeps evidence in Git and the Implementation Report. A dedicated red CI run is not required. A feature branch may temporarily contain incomplete code or failing tests, but the applicable merge gates must pass before merging into main.

After authorized commit and push, the maintainer opens the PR against `main`. The required **KB-MUI – Code Quality** job runs on PR open, reopen and synchronization, including new commits pushed to an open PR. It checks the proposed merge. Standalone pushes and merges into main trigger no separate run. Use `./tool/check_quality.sh` for full local verification. The maintainer reviews CI, accepts the work, merges and removes the remote branch.

## 4. Example: global language selection

The actual Dart contracts must be approved in the relevant feature branch; the following examples describe behavior, not prescribed method signatures.

| Scenario | Expected behavior |
| --- | --- |
| Default selection | Follow the device language |
| Device language German | Use German |
| Device language English | Use English |
| Unsupported device language, e.g. French | Fall back to English |
| Explicit English or German selection | Override device language |
| Change language | Apply immediately, without restart |
| Restart | Restore the saved selection |
| Change language | Leave the global theme preference unchanged |

Possible test-first development history (illustrative commit messages):

```text
Add approved language selection specification tests
Verify expected RED against minimal contract stubs
Implement language selection and implementation tests
Refactor language selection
```

Keep these separate steps where they add traceability. If the behavior already exists or no refactoring is needed, document that accurately rather than creating artificial commits.

## 5. What if a specification test fails unexpectedly?

The implementation agent may read and diagnose the test, but must not independently rewrite, skip or weaken an approved specification expectation to make CI green.

1. Explain the mismatch between the approved requirement, test expectation and observed behavior.
2. The maintainer decides whether the code, test or requirement is wrong.
3. If the requirement changes, approve and version the revised contract first.
4. Send only the revised approved requirements or clarification to the Test Lab if a test revision is needed.
5. Review and transfer the revised tests through the same controlled process.
6. Document the reason, approval and affected requirement revision in the development repository.

## 6. Maintainer's quick checklist

- [ ] Active GDW feature branch and approved contract revision identified.
- [ ] Reviewed requirements and contracts handed to the Test Lab.
- [ ] Handoff report identifies the exact revision and discloses any unverified technical isolation.
- [ ] Specification tests authored without production implementation access.
- [ ] Reviewed tests and handoff report committed in the Test Lab.
- [ ] Maintainer approved and directly copied the tests and sanitized report to their development destinations.
- [ ] Development review completed and tests and report committed together before implementation.
- [ ] Expected RED verified locally, or legitimate already-passing behavior documented.
- [ ] Feature and implementation tests completed; applicable tests and checks pass.
- [ ] Refactoring checked if performed.
- [ ] Implementation Report and Feature Acceptance Checklist reviewed.
- [ ] Feature branch pushed, PR opened against main, required CI passed and maintainer approved the merge.

> The test author knows what the software should do. The implementation author knows what it should do and may read the approved tests. The maintainer controls the boundary between the two.
