# How to Set Up and Use the Independent Specification Test Lab

**Audience:** Maintainer / human developer
**When:** Prepare during `scaffold/setup-independent-testing`; use when the first meaningful, approved public contracts are available.
**Authority:** Strategy 00 §§7.2–7.5, Strategy 04 §3.2, the development repository's root AGENTS.md, and the separate Test Lab AGENTS.md.
**Companion guide:** [Specification testing workflow](SPECIFICATION-TESTING-WORKFLOW.md) provides the practical feature-by-feature workflow and diagrams.

The purpose is to test approved behavior independently of how the implementation agent writes the code. This is a practical workflow, not a second application project. The initial Flutter generator does not require independent tests of hypothetical future features.

## 1. Two separate roles

| Development repository | Independent Test Lab |
| --- | --- |
| Real Flutter application and its Git history | Approved strategy documents, requirements, interface contracts and synthetic fixtures only |
| Root AGENTS.md defines implementation-agent role | Its own AGENTS.md defines independent test-author role |
| test/implementation/ | Authoring of test/specification/ |
| Import and execute approved specification tests; implement the feature | Derive tests from contracts, without reading implementation |
| Existing GDW branch workflow | Separate test-authoring Git history and its own private GitHub remote |

You may use Codex for both roles, but use separate sessions and workspaces, with verified technical isolation as the long-term goal. Merely opening a second VS Code folder or creating another Git repository is not a technical security boundary. The human maintainer is the controlled transfer boundary. The temporary exception in Strategy 00 §7.4 permits organizational isolation during initial development; it does not permit the Test Lab agent to inspect production implementation material.

## 2. Establish and maintain the Test Lab environment

### Current setup — temporary organizational isolation

The dedicated Test Lab repository has been established with its own private GitHub remote, protected `main` branch, separate workspace and Test Lab AGENTS.md. The remote supports version control, backup and work on more than one computer. Never add the development repository as a remote or clone its history into the Lab.

During initial development, Strategy 00 §7.4 explicitly permits the Lab to run under the same OS user account as the development repository, on the maintainer’s development machines.

- Keep separate repositories, workspaces and AI sessions. Start a fresh test-authoring context, not a fork of the implementation session.
- Do not provide production source, Git history, diffs, implementation reports or prior implementation-specific context.
- The Test Lab agent must never inspect or retrieve production implementation material, even if its tools could technically access it.
- All transfers remain under maintainer control. Only approved inputs and necessary test tooling are permitted.
- Disclose the absence of verified technical isolation in each test handoff report. Do not claim technically verified independence or mark the technical-isolation acceptance criterion as passed.
- Review the temporary exception after the first uploadable Android build has been achieved.

The private remote and separate workspace support organizational separation; neither is a technical security boundary. The long-term goal remains technically enforced isolation.

### Future setup — verified technical isolation

Use a separate workspace/environment that cannot access the development repository, its Git history or other implementation material. Options include a separate virtual machine, a dedicated isolated remote/workspace execution environment, or a separate restricted local OS account with appropriate filesystem permissions.

A second folder under the same user account is not by itself a security boundary. If you use an isolated OS account, ensure the application's actual storage is not readable there, including shared folders, backups and Git credentials. Do not weaken existing filesystem protections.

Verify from the actual test-authoring context before claiming technical isolation:

- [ ] No production workspace mounted or readable, including the production .git directory, shared drives and copies of source.
- [ ] No connected GitHub/repository search, terminal permission, file connector or other tool that can fetch the production implementation.
- [ ] New independent session, not a fork of the developer/implementation session; no uploaded production source, diffs, implementation reports or prior implementation-specific context.
- [ ] Only the approved handoff files and required test tooling are available.
- [ ] If the app repository later becomes public, the Test Lab still has no route to fetch its source via browser, web search, shell/network or connected repositories. Re-check actual agent capabilities rather than assuming a private/public visibility change is harmless.

Use a harmless sentinel file in the protected development workspace to confirm access is denied from the Test Lab's actual execution context; do not expose its contents or test by reading real code. The exact isolation configuration depends on the available tooling. Once the temporary exception no longer applies, postpone independent specification-test authoring if technical isolation cannot be verified.

### Repository setup and structure

For the existing Test Lab, no new Git initialization or Flutter application scaffold is required. On another computer, clone only the Lab's own authorized private remote into the chosen workspace. Use its normal protected-main feature-branch/PR workflow; the maintainer authorizes commits and pushes.

Current layout:

```text
test-lab/
├── AGENTS.md
├── .gitignore
├── LICENSE
├── README.md
├── HOW-TO-INDEPENDENT-SPECIFICATION-TESTING.md
├── SPECIFICATION-TESTING-WORKFLOW.md
├── strategy/                 # Approved strategy documents and revisions
├── inputs/                   # Reviewed feature specifications
├── contracts/                # Approved interface declarations and contract metadata
├── lab-stubs/                # Lab-only minimal compilable scaffolding when needed
├── test/
│   └── specification/        # Independently authored deliverable tests
└── handoff/                  # Reviewed delivery reports and manifests
```

For future Labs, create a dedicated repository with its own Test Lab instructions and the required directories. A private remote may be used for version control and backup. To create missing directories in the Lab root:

```bash
mkdir -p strategy inputs contracts test/specification lab-stubs handoff
```

Use optional empty `.gitkeep` files if directories need to appear in Git before they contain deliverables. Keep Dart/Flutter-generated files, OS metadata and local caches out of version control. Do not overwrite an existing .gitignore. Do not copy the development repository's AGENTS.md into the Lab.

Verify the current repository and remote before working:

```bash
git status
git remote -v
```

### Test tooling — start small

A full Flutter application scaffold is not required in the Lab. For the first simple features, the test-authoring agent may write Dart/Flutter test files directly from the approved contracts without compiling or executing them locally. Clearly report which checks were and were not performed; the first real execution may take place in the development repository during RED.

If needed, add a small local package with a minimal pubspec and stub exports at agreed import paths rather than a full app scaffold. Match the required SDK and approved test dependencies. Never copy the real application's lib/, android/, build/, .git/ or full dependency tree just to get a harness running. A separate local package may use the agreed package name only to resolve the approved interface imports; it is not the production project.

## 3. When to start the first real specification tests

During the first two scaffold branches, build the app and establish the quality tools. During the third, verify this independent process. Perform a small synthetic, disposable rehearsal of the handoff, review and development-side RED–GREEN–REFACTOR cycle to satisfy the scaffold branch acceptance criteria. No product tests are needed for contracts that do not yet exist.

The first useful opportunities are branch 4 (persisted settings and safe defaults), branch 5 (language switching) and branch 6 (theme switching). Before the implementation agent writes that behavior:

1. Ask the implementation agent to read the relevant strategy and propose the public contracts, behavior and acceptance criteria.
2. Review and approve the requirements and signatures. Clarify any open points; update strategy documents in the current development branch if required.
3. Give the independent agent the resulting approved requirements and public interfaces, not the implementation proposal's private internals or working source.

A public contract needs enough information to make a test meaningful and executable. For example, an approved settings contract may define selection values, accessors or methods, return/error behavior, async completion semantics, persistence dependencies, and what happens for invalid stored values. The actual signatures will be established in the relevant branch, not in this guide.

## 4. Prepare a per-feature handoff

The maintainer exports an explicit allowlist to the Test Lab, rather than syncing whole directories. Use a sanitized handoff folder or manual file transfer. Review what will be sent before sending it. Keep the approved strategy documents in the Lab aligned with the corresponding approved revisions in the development repository; never automatically sync implementation material. Use the [feature contract template](templates/FEATURE-CONTRACT.md) in the development repository. Keep one contract per cohesive feature at `contracts/<module>/<feature>.md`. Select the exact module key from [GDW](config/gdw/modules.jsonc), use an English kebab-case feature name and create directories only as needed. For example, a future settings contract could use `contracts/scaffold/application-settings.md`.

The development repository owns the authoritative revision. Keep the revision and approval status inside the document. After a substantive change, increment the revision, return it to Draft and obtain fresh maintainer approval. Copy the approved file manually to the same relative path in the Lab. Do not copy the development repository or its history. Review the Lab report against that exact revision before approving the return transfer.

| Input | Include |
| --- | --- |
| Feature identifier and approved revision | Branch/feature name and requirement version or approved document revision |
| Relevant strategy | Only approved documents or necessary sections; omit implementation reports and later confidential material |
| Feature specification | Normal behavior, edge cases, expected errors, invariants, observable side effects |
| Public contract | Exact approved types, signatures, import paths, async semantics, required dependency interfaces |
| Test environment | Necessary supported SDK/dependency constraints and expected runner |
| Synthetic fixtures | Minimal fake data, approved fixture shapes and any required contract-only stubs |
| Ownership/instructions | Test Lab AGENTS.md and required destination paths |

Do NOT provide production source, Git history, implementation diff, private algorithm or implementation details, credentials, actual Kanboard data, or output snapshots that merely reveal what the implementation already does. An approved public interface declaration or a minimal compilable stub does not reveal the implementation and is permitted.

Example of a human-readable contract handoff (illustrative, not an approved Dart API):

```markdown
# Feature: Global language selection
Requirement revision: [approved revision]
Public interface: [approved type/signatures and import locations]
Allowed selections: system, English, German
Default: follow the system; English fallback for unsupported language
Behavior: explicit selection applies immediately and survives restart
Invariants: unrelated theme preference is unchanged
Error behavior: [approved handling of invalid or unavailable stored values]
Synthetic fixtures: [approved fake preferences and supported locales]
Expected destination: test/specification/[approved feature path]
Toolchain and runner: [verified constraints]
```

### Disposable rehearsal for this scaffold

Review [temperature conversion, revision 2](contracts/scaffold/temperature-converter.md). Transfer only the approved contract to the same Lab path. Use a fresh Lab session and the prompt below. Review the returned report and test separately. On the development side use a disposable Dart package outside the application repository, with the package name and runner specified in the contract. Rehearse a separate test commit in disposable history if practical. Record the observed results and any limitations in the branch report. Never add rehearsal code or tests to the app.

### Suggested prompt for the independent agent

**Rehearsal prompt** (after approval)

> Read your Test Lab AGENTS.md. Use only the approved revision of `contracts/scaffold/temperature-converter.md` as feature input. Confirm the revision and isolation status. Stop if the contract is a draft or ambiguous. Author the independent tests and supply the separate handoff report described in the contract. Do not fetch production material or implement the converter. Keep any harness and stubs in the Lab. Report exactly what you ran.

**Reusable feature prompt**

> Read your Test Lab AGENTS.md and the approved handoff files for the named feature. Report the current isolation status (including the approved temporary organizational isolation exception, if applicable), the requirement revision and public contracts. Ask me to resolve ambiguities or missing signatures before authoring tests. Produce independent, deterministic Specification Tests for externally observable behavior and relevant failure cases. Use only supplied contracts, minimal stubs and synthetic fixtures. Do not inspect or fetch the production implementation or implement the feature. Provide a report of test expectations, actual verification, dependencies and transfer-ready files.

## 5. Review the independent tests before transfer

- [ ] Each test represents an approved requirement or meaningful edge case.
- [ ] No arbitrary internal implementation coupling or unapproved method signature assumptions.
- [ ] Tests use synthetic inputs and necessary approved dependencies.
- [ ] Intended imports and destination-relative paths match the agreed public contract.
- [ ] Test Lab-only stubs and tooling clearly distinguished from transferable fixtures.
- [ ] Test author reports the contract revision, actual execution/compile status, known assumptions and current isolation limitations.
- [ ] If requirements or tests need a decision, resolve it before approving transfer.

Commit the reviewed Test Lab work locally using explicit paths. For example:

```bash
git status
git add inputs/ contracts/ test/specification/ handoff/
git diff --cached --stat
git diff --cached
git commit -m "Specification tests: approved feature contract"
```

Add necessary Lab harness/stubs files separately if they are intended to be versioned. Do not stage local caches or confidential files. Adjust the commands and commit message to the actual paths and feature. The maintainer may push the reviewed work to the Lab's own private remote and use its protected-main PR workflow.

## 6. Transfer into the active development branch

The maintainer performs or explicitly directs the transfer. The independent test agent must not gain access to the development repo by doing it.

Export only the reviewed test files and approved shared synthetic fixtures/contract files, preserving relative paths. For an isolated VM/workspace use an approved file-transfer mechanism; a shared bidirectional mount of the entire production repository is not acceptable. The implementation-side staging folder should contain only the approved transfer bundle.

Example: after transfer, on the **development side only**, with the GDW feature branch already created:

```bash
git branch --show-current
git status
```

Verify you are on the intended feature/scaffold branch, not main. Set BUNDLE to the actual imported bundle path (outside the repo), then copy only approved files, for example:

```bash
BUNDLE="/absolute/path/to/reviewed-feature-bundle"
mkdir -p test/specification
# Example only: replace the file name with the actual approved artifact.
cp "$BUNDLE/test/specification/language_selection_test.dart" test/specification/
git add -- test/specification/language_selection_test.dart
git diff --cached
git commit -m "test: add approved independent language specification"
```

Keep approved tests in their appropriate subdirectories if required. Transfer explicitly approved shared fixtures in the same logical step; inspect the full diff and avoid unintentionally overwriting existing tests. Do not copy the Lab's pubspec, .git, AGENTS.md or production-looking stubs wholesale. The separate pre-implementation commit is important evidence of independent test authorship; if an intermediate commit is not appropriate, document the reason and preserve traceability.

## 7. RED → GREEN → REFACTOR

| Phase | Responsible | Action |
| --- | --- | --- |
| Contracts | Maintainer + implementation agent | Approve interface and behavior before writing corresponding implementation |
| Test design | Independent agent | Author specification tests from the approved handoff |
| Review/transfer | Maintainer | Review, approve and transfer tests into active GDW branch |
| RED | Implementation agent | Run tests, using minimal compilable stubs if necessary; demonstrate expected missing behavior |
| GREEN | Implementation agent | Implement real behavior, add implementation tests, run all applicable tests |
| REFACTOR | Implementation agent | Improve code while preserving specified behavior and tests |
| Acceptance | Maintainer | Review changes and actual evidence; approve merge |

A failing test because a package import is missing, a stub is non-compiling, or a test runner is misconfigured is not the required RED. RED should demonstrate an unmet behavioral requirement, not merely an unimplemented exception unrelated to a specific expectation. If existing code already fulfills the requirement and a test passes, record that accurately; do not sabotage the code to manufacture a failure.

Normally demonstrate RED locally and document the actual result in the development branch's Implementation Report. The separate pre-implementation test commit preserves the transition. A standalone push does not start CI. Opening, reopening or synchronizing a PR targeting main runs the required check. If a PR is already open, pushing a new revision updates it and triggers CI. Verify GREEN and all applicable local quality checks before the final feature-branch push and required CI/PR checks. Refactor only where useful. See the [workflow](SPECIFICATION-TESTING-WORKFLOW.md) for the full cycle.

Example verification in the development repository after the approved test transfer:

```bash
flutter test test/specification/language_selection_test.dart
# After implementation:
flutter test
flutter analyze
```

Use the actual transferred test path and commands verified for the installed SDK. Implementation tests belong in test/implementation/. The production implementation agent may read and diagnose the transferred specification tests, but may not independently rewrite them.

### Suggested prompt for the implementation agent after transfer

> The approved contract and independently authored Specification Tests for this feature are now in the active branch. Use the root AGENTS.md, active GDW Branch Guide and approved requirements. Verify the transferred tests and expected RED before real code where practical. Implement the agreed behavior and appropriate Implementation Tests. Run the required checks and report results, including any conflict with the approved specification. Do not change specification-test expectations without my explicit approval.

## 8. When a specification test appears wrong

Do not allow either agent to edit a failing specification test simply to turn CI green.

1. The implementation agent explains the observed mismatch between code, requirement and expected test behavior, without changing the approved expectation.
2. The maintainer decides whether the implementation is wrong, the test is incorrect, or the feature requirement needs refinement.
3. If the requirement changes, approve and version the strategy/contract update first.
4. Send only the revised approved contract/clarification back to the independent Test Lab. If appropriate, have the independent agent revise the test; review and transfer it again in a traceable manner.
5. Record the approved test change and justification in the development branch's Implementation Report, including affected strategy sections.

Any change or removal of approved specification tests requires explicit maintainer approval and documented justification. CI cannot, by itself, prove this organizational rule was followed.

## 9. Repeat per feature

Re-check the current isolation status each time the environment, permissions, connectors or repository visibility change. During the temporary exception, disclose the lack of verified technical isolation; after the exception ends, verify technical isolation before independent authoring. Keep the approved contract revision, independent authorship, test handoff and implementation report traceable through Git. Preserve a minimal workflow; automate transfer or enforcement only after a genuine need emerges and after maintainership approval.

**This workflow applies before meaningful implementation where practical, not before a purely mechanical Flutter scaffold.**
