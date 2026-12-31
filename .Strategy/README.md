# Kanboard Modern-UI — Project Strategy

Kanboard Modern-UI is an independent, mobile-first Flutter client for [Kanboard](https://kanboard.org/), created by Frédéric Guillot and maintained with its contributors. The project aims to complement Kanboard's proven functionality, not to fork or replace it.

> Bridging the gap between Kanboard's proven functionality and a modern user experience.

These documents define the project's architectural principles, functional contracts, user experience and release strategy. They serve as a shared reference for maintainers, contributors and AI-assisted development. They describe the intended architecture and staged implementation, not a promise that all planned features are already available.

## Strategy documents

| Document | Scope |
| --- | --- |
| [00 – Architecture & Code Conventions](00-architecture-and-code-conventions.md) | Project identity, separation of concerns, code structure, licenses, testing, diagnostics, extension architecture, reconciliation, localization and security. |
| [01 – API Specification](01-api-specification.md) | Kanboard API authentication, communication, read/write contracts, concurrency, error handling, refresh and extension capabilities. |
| [02 – State & Data Architecture](02-state-and-data-architecture.md) | Connection-scoped state, caching, credentials, lifecycle, conflict handling, drafts and settings. |
| [03 – UI/UX & Interaction Specification](03-ui-ux-interaction-spec.md) | Adaptive mobile board, precise drag-and-drop, task presentation, navigation, feedback and interaction acceptance. |
| [04 – Release & Store Checklist](04-release-and-store-checklist.md) | Release milestones, quality gates, Android/Google Play requirements, signing, privacy and publication readiness. |

Read 00 first for project-wide principles, then 01–03 for implementation contracts. Use 04 to align development and release acceptance. Document-specific requirements complement the shared architecture; reconcile any contradiction explicitly before implementation rather than silently choosing a rule.

## Consolidation status

The five papers are consolidated following the strategy audit. Section 5 of document 03 intentionally awaits review of a working Kanboard instance before the final decisions on task card density, card contents and editing layout.

The [project roadmap](../ROADMAP.md) and [contribution guidelines](../CONTRIBUTING.md) are available in the repository root.

See the [independent Test Lab setup guide](../HOW-TO-INDEPENDENT-SPECIFICATION-TESTING.md), [testing workflow](../SPECIFICATION-TESTING-WORKFLOW.md) and [feature contract template](../templates/FEATURE-CONTRACT.md). The Kanboard demo setup guide (`SETUP-KANBOARD-DEMO.md`) is planned.