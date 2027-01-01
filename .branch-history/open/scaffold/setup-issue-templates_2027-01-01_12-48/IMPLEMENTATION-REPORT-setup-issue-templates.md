# Implementation Report — Issue templates

## Scope

Prepared English GitHub forms for M0 on `scaffold/setup-issue-templates`. No deviations from the Branch Guide and no strategy changes. No app behavior or dependencies changed.

- The chooser disables blank issues and links to the roadmap and private reporting.
- Bug reports separate expected and observed behavior, accept intermittent failures and collect device, OS, free-text app version and frequency. Server version and reviewed diagnostics are optional.
- Feature requests cover nine areas and optional workarounds. Both public forms warn about public visibility and sensitive data.
- The private form, root security policy and contribution guide direct suspected vulnerabilities to GitHub private reporting. The policy covers client scope, support for the latest development version and coordinated disclosure.
- Both roadmaps mark template preparation complete. Live verification follows the merge.

## Verification

- Ruby YAML parsing and local structure checks passed for all four YAML files. Checked chooser configuration, unique field IDs and labels, field types, required flags and dropdown options against GitHub's documented form syntax. These checks do not run GitHub's server-side validator.
- GitHub's API confirmed private reporting was enabled and the bug and enhancement labels existed. The roadmap, issues and security policy routes responded successfully. The issue chooser and private submission routes redirected anonymous requests to sign-in. No report was submitted.
- Whitespace checks passed. No implementation or specification tests changed. Flutter builds, tests and license checks were not run locally for this repository configuration and documentation change.

## After merge

Check the signed-in chooser, public previews, required fields and links on GitHub. Verify that the security policy is published and the private form shows the custom app version field. GitHub may fall back to its default form on validation errors. Review PR CI separately.
