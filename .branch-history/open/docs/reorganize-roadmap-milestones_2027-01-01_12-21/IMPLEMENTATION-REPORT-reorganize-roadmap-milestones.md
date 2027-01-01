# Implementation Report — Reorganize roadmap milestones

## Scope and decisions

Updated both roadmap languages on `docs/reorganize-roadmap-milestones`. The maintainer approved the split of card design decisions and the mandatory technical Google Play Internal Testing rollout. No Branch Guide deviations or application changes were needed.

- M0 retains issue templates, release signing and the technical rollout. The planned first bundle is `0.0.1+1`. Acceptance requires installation via Google Play and verification on both the Redmi A5 and the Redmi Note 15 Pro 5G. The maintainer requested a separate invitation to their personal Google account to verify opt-in, installation and app behavior on the second device without USB debugging. The maintainer reported Xiaomi HyperOS 2.0.204.0 at planning time. Record the installed version again during testing.
- M1 starts with the Test Lab isolation review before the next feature contract. It covers per-connection settings and the initial card layout needed to display real tasks.
- M2 covers icon refinement and store graphics ahead of the first regular interactive release (`0.1.0`). Branding approval remains necessary before use.
- M3 decides on additional density variants and finalizes task detail and editing layouts.

## Strategy

Updated `.Strategy/04-release-and-store-checklist.md` §§1.1, 2.2–2.3, 3.1, 3.4, 4 and 5 to validate signing and delivery before board functionality exists. The technical rollout requires a verified upload signature, applicable quality gates and a Play installation test. Earlier Internal App Sharing exceptions in Strategy 00 do not apply. No other strategy document changed.

## Verification and follow-up

Both roadmaps have matching task status sequences across M0–M5, with 18 completed and three pending M0 tasks. Local Markdown file targets and whitespace checks passed. No implementation tests were added or changed. Flutter tests and builds were not run for this documentation-only change.

The three pending M0 tasks remain unverified. Confirm applicable Play Console requirements before submission. Technical Test Lab isolation remains unverified pending review.
