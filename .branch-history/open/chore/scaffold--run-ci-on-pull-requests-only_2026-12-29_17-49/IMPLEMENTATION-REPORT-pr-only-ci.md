# Pull request CI for main

Branch `chore/scaffold/run-ci-on-pull-requests-only` follows the GDW guide and the maintainer's approved scope. No deviations or strategy changes.

The quality workflow runs for `opened`, `reopened` and `synchronize` events on pull requests targeting `main`. Removing the push trigger avoids duplicate runs on open PRs and a separate run after merge. CONTRIBUTING.md explains local verification, retargeting and the required check. The job name, permissions, concurrency, caches, quality script and repository rulesets are unchanged.

## Verification

- actionlint and git diff --check passed.
- A local YAML assertion verified the exact event, target and activity list. Comparing the parsed workflow with HEAD after removing the trigger block confirmed that all other settings matched.
- No application or test code changed. The configuration check was run locally without adding a permanent test dependency. The Flutter suite was not rerun.

After push, confirm that no push run starts. Open a PR to main and verify that GitHub marks KB-MUI – Code Quality as required. A subsequent source branch update should trigger one PR run.
