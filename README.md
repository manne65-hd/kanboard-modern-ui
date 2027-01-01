# Kanboard Modern-UI

**🇬🇧 English** · [🇩🇪 Deutsch](README.de.md)

![Status](https://img.shields.io/badge/Status-Proof_of_Concept-orange)
![Language](https://img.shields.io/badge/Language-Dart-0175C2?logo=dart&logoColor=white)
![Framework](https://img.shields.io/badge/Framework-Flutter-02569B?logo=flutter&logoColor=white)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

![Android](https://img.shields.io/badge/Android-Planned-lightgrey?logo=android)
![iOS](https://img.shields.io/badge/iOS-Planned-lightgrey?logo=apple)

[![Last Commit](https://img.shields.io/github/last-commit/manne65-hd/kanboard-modern-ui)](https://github.com/manne65-hd/kanboard-modern-ui/commits/main/)
[![Issues](https://img.shields.io/github/issues/manne65-hd/kanboard-modern-ui)](https://github.com/manne65-hd/kanboard-modern-ui/issues)
![AI Assisted](https://img.shields.io/badge/AI%20assisted-OpenAI%20Codex-412991)
![Cross Checked](https://img.shields.io/badge/cross--checked-Google%20Gemini-4285F4)

## ❗ What This App Is Not

Kanboard Modern-UI is **not** a standalone Kanban application, nor is it a fork, replacement, or reimplementation of [Kanboard](https://kanboard.org/).

## 💡 What This App Is

Kanboard Modern-UI is an independent, mobile-first user interface for [Kanboard](https://kanboard.org/), the open-source project management software created by Frédéric Guillot.

It is designed to complement Kanboard, preserving its functionality, business logic, and plugin ecosystem while providing a modern and intuitive mobile user experience.

A running Kanboard instance is required to use this application, which fetches all data via Kanboard's [built-in API](https://docs.kanboard.org/v1/api/).

> **In essence:** Bridging the gap between Kanboard's proven functionality and a modern mobile user experience.

## 👍 Acknowledgements

This project exists because of the work of Frédéric Guillot and the Kanboard community. Kanboard is a mature, established project with a flexible plugin ecosystem and a proven foundation for personal and professional project organization.

Kanboard Modern-UI respects that foundation. Kanboard remains the backend and authoritative source of data, permissions, and business rules. This project focuses on the client-side experience rather than duplicating the functionality of the server.

Kanboard Modern-UI is an independent community project, not an official Kanboard product.

## 📊 Project Status

**Early development — strategy and project foundation.**

The project is being developed with Flutter, initially for Android. The first functional milestone is a connected, interactive board that makes precise task movement practical on a smartphone. Features described below represent the planned experience, not a claim that they are already available.

There is no announced production release date. Other Flutter platforms may be considered later, including macOS, Windows, Linux, and Web.

## ✨ The Mobile Board Concept

Desktop Kanban boards offer a broad overview, but their horizontal layout can be difficult to use on a narrow touchscreen. Kanboard Modern-UI approaches the problem from a mobile perspective.

- **Focused board navigation:** In phone portrait mode, the active column occupies most of the viewport, with previews of adjacent columns on both sides.
- **Precise drag-and-drop:** Pick up a task with a long press, move it left or right across one or more columns, and select the intended position within the destination column without releasing it prematurely.
- **Adaptive layouts:** Support both portrait and landscape, using wider viewports on phones and tablets effectively.
- **Projects and swimlanes:** Quickly switch between accessible projects and their swimlanes.
- **Server-authoritative synchronization:** Optimistic movement is reconciled with Kanboard's actual state, including changes caused by automatic actions and other server-side behavior.
- **Familiar task colors:** Preserve Kanboard's color semantics, with full-card coloring or an alternative accent style.
- **English and German, Light and Dark:** Localization and theming are part of the project foundation, not late additions.

Task creation, editing, further Kanboard functionality, and optional plugin integrations are planned in subsequent milestones. See the [Roadmap](ROADMAP.md) for the development sequence.

## 🛡️ Privacy and Security by Design

Kanboard Modern-UI is designed to communicate directly with the user's own Kanboard instance via its JSON-RPC User API.

- HTTPS is required; the app will not offer an insecure HTTP or certificate-validation bypass.
- Personal user API tokens are recommended. Username/password authentication is also planned where supported by the server.
- System administrator accounts and application-wide API credentials are outside the intended usage.
- Credentials are stored using platform-appropriate secure storage.
- Business data is held only as long as needed for active use, pending operations, or a bounded in-memory editing draft. There is no persistent offline board database.
- Destructive operations are disabled by default and require explicit opt-in where implemented.
- No advertising, premium tiers, subscriptions, tracking, telemetry, or monetization of user data.

See [Kanboard's API security recommendations](https://docs.kanboard.org/v1/api/#security), the [privacy policy draft](PRIVACY.md), and the [project strategy](.Strategy/README.md) for details.

## 🧩 Kanboard Plugin Compatibility

The core client is intended to work with an unmodified Kanboard installation.

Server-side automatic actions and plugins may change data independently of the app. The client must respect the resulting server state.

Additional client functionality for supported Kanboard plugins is planned through reviewed, compile-time extensions that can be activated per connection. Such extensions may use plugin-provided API methods where appropriate. There is no dynamic plugin store or download of executable extensions.

## 🚀 Getting Started

The project is in its initial development stage. Installation and store distribution instructions will be added when corresponding builds are available.

For development setup and contribution guidelines, see [Contributing](CONTRIBUTING.md).

## 📜 Project Documentation

| Document | Purpose |
| --- | --- |
| [Roadmap](ROADMAP.md) | Development milestones and future feature candidates |
| [Contributing](CONTRIBUTING.md) | Development setup, coding guidelines, testing, and contribution workflow |
| [Strategy](.Strategy/README.md) | Architectural decisions, API and state contracts, interaction design, and release strategy |
| [Privacy Policy](PRIVACY.md) | Privacy commitments, data handling, security and retention |

## § License

Kanboard Modern-UI is intended to be distributed under the MIT License and remain free and open source.

The project's source-code license does not imply ownership of, or permission to use, third-party logos, brands, or other separately licensed assets. Upstream Kanboard and its contributors retain their respective rights.
