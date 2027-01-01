# AI Agent Instructions — Kanboard Modern-UI

These instructions establish the repository-wide working agreement for AI-assisted development. They apply across development branches and do not replace the project strategy, the active GDW Branch Guide or any referenced starter package.

## Mandatory Role Boundary — Independent Specification Testing

**AI agents working in this development repository act as implementation agents, not as independent specification test authors.**

- Author and maintain implementation tests in `test/implementation/`.
- Do not author specification tests from this development context, including rehearsal tests. Only the separate Test Lab authors them. Its agent must never inspect or retrieve production code, Git history, diffs or Implementation Reports.
- Apply the temporary organizational isolation exception in Strategy 00 §7.4. Separate repositories, workspaces and fresh AI sessions are mandatory. The same OS account is permitted. Disclose unverified technical isolation in each handoff report and review the exception after the first uploadable Android build.
- Draft [contracts](templates/FEATURE-CONTRACT.md) at `contracts/<module>/CONTRACT-<feature>.md` using the GDW module key. Keep prefixes and revision numbers out of the contract ID `<module>/<feature>`. Use the same feature name in `handoff/<module>/HANDOFF-REPORT-<feature>.md` in the Lab. Preserve the report filename when copying it beside the active `BRANCH_GUIDE.md`. The maintainer approves each revision and controls all transfers. Follow the [independent testing workflow](SPECIFICATION-TESTING-WORKFLOW.md).
- You may transfer approved, independently authored specification tests into this repository as directed by the developer, run them and investigate failures.
- If a specification test appears incorrect, report the conflict and request a developer decision. Any change or removal requires explicit developer approval and documented justification; never change test expectations simply to make the implementation pass.

This role separation is mandatory. Follow [Strategy 00, sections 7.2–7.5](.Strategy/00-architecture-and-code-conventions.md#72-specification-tests), particularly [section 7.4 — Independent AI-Assisted Test Development](.Strategy/00-architecture-and-code-conventions.md#74-independent-ai-assisted-test-development).

### Handoff Report links after transfer

After the maintainer transfers a Handoff Report, review only the development copy beside the active `BRANCH_GUIDE.md` before staging it.

- Resolve relative Markdown links from the report's actual destination directory. Adjust links to the approved contract, specification tests and other transferred files as needed. Derive the paths from the repository layout instead of assuming a fixed directory depth.
- Update any accompanying note that describes which repository layout the links use. Verify that each relative link resolves to the intended file and any referenced heading. Flag missing or ambiguous targets for the maintainer.
- Limit edits to link destinations and the layout note. Preserve the report's findings, revision, test results and isolation disclosure. Leave the Lab original and specification tests untouched.

## 1. Project Guidance

- Read [.Strategy/README.md](.Strategy/README.md) and the strategy documents relevant to the task.
- Follow [CONTRIBUTING.md](CONTRIBUTING.md) and use [ROADMAP.md](ROADMAP.md) to understand the current milestone and scope.
- Treat the approved strategy documents as the binding architectural foundation. Do not silently change approved requirements or architectural decisions.
- Keep changes focused. Clarify unresolved questions or conflicting instructions with the developer before implementation.

### Maintaining German Translations

The English documents at the repository root are authoritative. Whenever you change one of these documents, update its German translation in the same branch.

| English source | German translation |
| --- | --- |
| [README.md](README.md) | [README.de.md](README.de.md) |
| [ROADMAP.md](ROADMAP.md) | [ROADMAP.de.md](ROADMAP.de.md) |
| [PRIVACY.md](PRIVACY.md) | [PRIVACY.de.md](PRIVACY.de.md) |

Before submitting the branch for review, verify that each affected pair agrees on content, milestone status, version numbers and applicable dates. Keep the privacy policy's draft or effective status consistent in both languages. Check that the language links work in both directions.

### Maintaining Strategy Documents

The version-controlled strategy documents in `.Strategy/` are living documents. Implementation may reveal unresolved details, ambiguities or opportunities to refine the approved architecture.

- If a strategy decision is incomplete or ambiguous, explain the available options, relevant trade-offs and your recommendation to the developer.
- Obtain explicit developer approval before resolving or changing architectural decisions or approved requirements. Do not select an unresolved option unilaterally.
- Once approved, update the affected strategy documents within the current development branch to reflect the agreed decision. Keep related references and affected documents consistent.
- Record the affected strategy document paths, relevant sections and a concise summary of each approved change in the branch's Implementation Report. Do not silently rewrite the strategy to justify an implementation.
- Keep strategy updates focused on the current work. Unrelated or larger strategic changes require a separate developer-approved scope.

## 2. Guided Development Workflow (GDW)

- Only the maintainer may edit GDW configuration files and branch rules, including [the module registry](config/gdw/modules.jsonc). AI agents must treat them as read-only.
- Agents may propose module assignments or feature names based on the roadmap. If a module is missing, wait for the maintainer to register it before creating any directories for that module.
- Use only registered module keys. Reuse the exact same key across `inputs/<module>/`, `contracts/<module>/`, `test/specification/<module>/` and `handoff/<module>/` wherever these paths apply.
- The developer creates new development branches using the Guided Development Workflow (GDW) extension.
- AI agents must not independently create development branches or switch between active development branches.
- Determine the currently checked-out Git branch before starting work.
- Use `.ai-local/BRANCH_GUIDE.md` as the local entry point to the active Branch Guide. If it contains a pointer, read the referenced guide in `.branch-history/`.
- Verify that the guide belongs to the currently checked-out branch. A stale guide is not a valid work assignment.
- Read all relevant documents referenced by the active guide, including any shared scaffolding starter kit. Do not duplicate the strategy documents or starter kit for each scaffold branch.
- If the correct guide or required documents are missing, stop and ask the developer for clarification. An explicit developer-approved alternative work assignment is acceptable when GDW is unavailable.
- Begin implementation only after the developer has created the intended branch and authorized the work. Do not implement feature work directly on `main`.

## 3. Testing and Quality

- Follow the independent specification testing and implementation testing strategy defined in document 00, section 7.
- Create appropriate implementation tests and run the applicable formatting, analysis, test, license and other quality checks.
- Do not change, weaken, skip or remove specification tests to make failing code pass. Changes to approved specification tests require documented justification and explicit developer approval.
- Respect the explicitly defined initial scaffolding exceptions; do not extend them to other checks or later milestones without approval.
- Report verification results, checks that could not be run and unresolved limitations honestly.

## 4. Implementation Report

Before completing a development branch, the AI agent shall create a Markdown Implementation Report in the corresponding branch-specific directory within `.branch-history/`. Use the actual directory associated with the active GDW Branch Guide; do not invent a new history path. If the directory cannot be identified, ask the developer for clarification.

Name new reports `IMPLEMENTATION-REPORT-<feature>.md`. Use the feature component of the contract ID or a descriptive English kebab-case branch subject when no contract applies.

The report shall summarize:

- Implemented functionality and relevant changes.
- Architectural or technical decisions made during implementation.
- Automated tests added or modified.
- Verification performed and its results, including checks that could not be run.
- Deviations from the original Branch Guide, including their justification and approval where applicable.
- Strategy document updates: the affected paths and sections, the approved decisions or refinements, and why they were necessary. Explicitly state if no strategy documents were changed.
- Known limitations and any remaining follow-up tasks.

Keep the report concise but sufficiently detailed to allow future developers and AI agents to understand the completed work without reconstructing the entire Git history. Do not include credentials, confidential information or other sensitive data.

The report and any approved strategy updates shall be included in the branch before the final commit and push.

## 5. Branch Lifecycle and Responsibilities

- The developer retains responsibility for feature acceptance and final review.
- Use descriptive English commit messages. Obtain developer approval before the final commit and push to `origin`.
- Pull request approval, merging into `main` on GitHub and deletion of the merged remote branch remain the developer's responsibility.
- After the developer confirms the merge, the AI agent shall:
  1. Fetch the latest remote repository state, pruning obsolete remote-tracking references.
  2. Verify that the completed changes have been integrated into the main branch, including squash-merged changes. Check the authoritative remote main state, not just the possibly outdated local main. Remote branch deletion alone does not establish successful integration.
  3. Ensure that no uncommitted changes would be lost.
  4. Switch to `main` and update it from `origin` without rewriting local history.
  5. Delete the completed local development branch once successful integration and safe deletion have been verified.
- This confirmed post-merge return to `main` is the exception to the restriction on independent branch switching.
- If successful integration cannot be verified, the working tree is not clean, the local main cannot be updated safely, or the branch cannot be deleted safely, stop and ask for clarification.
- Never discard uncommitted changes, rewrite history, force-push or force-delete a branch without explicit developer approval.

