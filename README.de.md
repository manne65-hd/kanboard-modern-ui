# Kanboard Modern-UI

[🇬🇧 English](README.md) · **🇩🇪 Deutsch**

![Status](https://img.shields.io/badge/Status-Proof_of_Concept-orange)
![Programmiersprache](https://img.shields.io/badge/Sprache-Dart-0175C2?logo=dart&logoColor=white)
![Framework](https://img.shields.io/badge/Framework-Flutter-02569B?logo=flutter&logoColor=white)
[![Lizenz](https://img.shields.io/badge/Lizenz-MIT-green)](LICENSE)

![Android](https://img.shields.io/badge/Android-Geplant-lightgrey?logo=android)
![iOS](https://img.shields.io/badge/iOS-Geplant-lightgrey?logo=apple)

[![Letzter Commit](https://img.shields.io/github/last-commit/manne65-hd/kanboard-modern-ui)](https://github.com/manne65-hd/kanboard-modern-ui/commits/main/)
[![Issues](https://img.shields.io/github/issues/manne65-hd/kanboard-modern-ui)](https://github.com/manne65-hd/kanboard-modern-ui/issues)
![KI-Unterstützung](https://img.shields.io/badge/KI%20unterst%C3%BCtzt-OpenAI%20Codex-412991)
![Gegenprüfung](https://img.shields.io/badge/Gegengepr%C3%BCft-Google%20Gemini-4285F4)

## ❗ Was diese App nicht ist

Kanboard Modern-UI ist **keine** eigenständige Kanban-Anwendung. Das Projekt ist weder ein Fork noch eine Neuimplementierung von [Kanboard](https://kanboard.org/) und soll Kanboard auch nicht ersetzen.

## 💡 Was diese App bietet

Kanboard Modern-UI ist eine unabhängige, vorrangig für mobile Geräte entwickelte Benutzeroberfläche für [Kanboard](https://kanboard.org/), die Open-Source-Projektmanagementsoftware von Frédéric Guillot.

Die App ergänzt Kanboard um eine moderne, intuitiv bedienbare mobile Oberfläche. Die Funktionen, die Geschäftslogik und das Plugin-Ökosystem von Kanboard bleiben erhalten.

Um die App zu nutzen, brauchst du eine laufende Kanboard-Instanz. Die App ruft alle Daten über die [integrierte API](https://docs.kanboard.org/v1/api/) von Kanboard ab.

> **Die bewährten Funktionen von Kanboard sollen sich auch auf dem Smartphone einfach und komfortabel nutzen lassen.**

## 👍 Danksagung

Die Arbeit von Frédéric Guillot und der Kanboard-Community macht dieses Projekt erst möglich. Kanboard ist ein ausgereiftes, etabliertes Projekt mit einem flexiblen Plugin-Ökosystem. Es hat sich bei der Organisation privater und beruflicher Projekte bewährt.

Kanboard Modern-UI baut darauf auf. Kanboard bleibt das Backend und gibt vor, welche Daten, Berechtigungen und Geschäftsregeln gelten. Der Schwerpunkt von Kanboard Modern-UI liegt auf der mobilen Bedienung. Die serverseitigen Aufgaben übernimmt weiterhin Kanboard.

Kanboard Modern-UI ist ein unabhängiges Community-Projekt und kein offizielles Produkt von Kanboard.

## 📊 Projektstand

**Frühe Entwicklungsphase – Strategie und Projektgrundlagen.**

Die App entsteht mit Flutter, zunächst für Android. Das erste funktionale Ziel ist ein interaktives Board mit Serveranbindung, auf dem sich Aufgaben per Smartphone präzise verschieben lassen. Die folgenden Abschnitte beschreiben die geplanten Funktionen. Welche davon bereits umgesetzt sind, siehst du in der [Roadmap](ROADMAP.de.md).

Für die erste produktiv nutzbare Version steht noch kein Veröffentlichungstermin fest. Später kommen weitere Flutter-Plattformen wie macOS, Windows, Linux und das Web infrage.

## ✨ Das mobile Board

Am Desktop bieten Kanban-Boards einen guten Überblick. Auf einem schmalen Touchscreen erschwert die horizontale Anordnung der Spalten jedoch die Bedienung. Deshalb richtet sich das Konzept von Kanboard Modern-UI nach den Besonderheiten mobiler Geräte.

- **Eine Spalte im Fokus.** Im Hochformat nimmt die aktive Spalte den größten Teil des Smartphone-Displays ein. Links und rechts siehst du Ausschnitte der benachbarten Spalten.
- **Präzises Drag-and-drop.** Halte eine Aufgabe länger gedrückt und ziehe sie nach links oder rechts über eine oder mehrere Spalten. Lass sie erst los, wenn du die gewünschte Position in der Zielspalte erreicht hast.
- **Anpassungsfähige Darstellung.** Die App unterstützt Hoch- und Querformat und nutzt den zusätzlichen Platz auf breiteren Smartphone- und Tablet-Displays.
- **Projekte und Swimlanes.** Wechsle schnell zwischen den Projekten, auf die du Zugriff hast, und den zugehörigen Swimlanes.
- **Abgleich mit dem Server.** Die App zeigt eine Verschiebung sofort an und gleicht sie anschließend mit dem tatsächlichen Stand in Kanboard ab. Dabei berücksichtigt sie auch automatische Aktionen und andere serverseitige Änderungen.
- **Vertraute Aufgabenfarben.** Die Farben behalten ihre Bedeutung aus Kanboard. Du kannst die ganze Karte einfärben oder die Farbe als Akzent verwenden.
- **Deutsch und Englisch, hell und dunkel.** Sprachunterstützung und Erscheinungsbild gehören von Anfang an zu den Projektgrundlagen.

Das Erstellen und Bearbeiten von Aufgaben, weitere Kanboard-Funktionen und optionale Plugin-Integrationen folgen in späteren Meilensteinen. Die [Roadmap](ROADMAP.de.md) zeigt die geplante Reihenfolge.

## 🛡️ Datenschutz und Sicherheit von Anfang an

Kanboard Modern-UI soll über die JSON-RPC-Benutzer-API direkt mit deiner eigenen Kanboard-Instanz kommunizieren.

- HTTPS ist Pflicht. Die App bietet weder eine ungesicherte HTTP-Verbindung noch eine Möglichkeit, die Zertifikatsprüfung zu umgehen.
- Für die Anmeldung empfiehlt sich ein persönliches API-Token. Wo der Server es unterstützt, ist auch die Anmeldung mit Benutzername und Passwort vorgesehen.
- Die App ist für die Nutzung mit Benutzerkonten ausgelegt. Systemadministratorkonten und anwendungsweite API-Zugangsdaten sind ausgeschlossen.
- Die App nutzt für Zugangsdaten den sicheren Speicher der jeweiligen Plattform.
- Geschäftsdaten bleiben nur so lange im Arbeitsspeicher, wie sie für die aktive Nutzung, laufende Vorgänge oder einen zeitlich begrenzten Bearbeitungsentwurf erforderlich sind. Es gibt keine dauerhafte Offline-Datenbank für Boards.
- Destruktive Aktionen sind standardmäßig deaktiviert. Soweit solche Funktionen verfügbar sind, musst du sie ausdrücklich freischalten.
- Die App kommt ohne Werbung, kostenpflichtige Premiumstufen, Abonnements, Tracking und Telemetrie aus. Nutzerdaten werden nicht monetarisiert.

Einzelheiten findest du in den [Sicherheitsempfehlungen zur Kanboard-API](https://docs.kanboard.org/v1/api/#security), im [Entwurf der Datenschutzerklärung](PRIVACY.de.md) und in der [Projektstrategie](.Strategy/README.md).

## 🧩 Kompatibilität mit Kanboard-Plugins

Für die Grundfunktionen der App soll eine unveränderte Kanboard-Installation ausreichen.

Automatische Aktionen und Plugins können Daten auf dem Server unabhängig von der App ändern. Für die App ist der daraus resultierende Serverstand maßgeblich.

Für ausgewählte Kanboard-Plugins sind zusätzliche Funktionen in Form geprüfter Erweiterungen geplant. Sie werden beim Kompilieren in die App eingebunden und lassen sich je Verbindung aktivieren. Bei Bedarf können sie API-Methoden der jeweiligen Plugins nutzen. Einen dynamischen Plugin-Store oder das Nachladen ausführbarer Erweiterungen gibt es nicht.

## 🚀 Erste Schritte

Das Projekt befindet sich am Anfang der Entwicklung. Anleitungen zur Installation und zum Bezug über die App-Stores folgen, sobald entsprechende Versionen verfügbar sind.

Wie du deine Entwicklungsumgebung einrichtest und mitwirken kannst, erfährst du in den [Hinweisen zur Mitarbeit](CONTRIBUTING.md).

## 📜 Projektdokumentation

| Dokument | Inhalt |
| --- | --- |
| [Roadmap](ROADMAP.de.md) | Meilensteine und mögliche künftige Funktionen |
| [Hinweise zur Mitarbeit](CONTRIBUTING.md) | Entwicklungsumgebung, Programmierrichtlinien, Tests und Ablauf für Beiträge |
| [Strategie](.Strategy/README.md) | Architekturentscheidungen, API- und Zustandsverträge, Bedienkonzept und Veröffentlichungsstrategie |
| [Datenschutzerklärung](PRIVACY.de.md) | Datenschutzgrundsätze, Datenverarbeitung, Sicherheit und Aufbewahrung |

## § Lizenz

Kanboard Modern-UI soll unter der MIT-Lizenz veröffentlicht werden und dauerhaft kostenlos und quelloffen bleiben.

Die Lizenz des Quellcodes begründet weder Eigentumsrechte an Logos, Marken oder anderen gesondert lizenzierten Inhalten Dritter noch eine Erlaubnis zu deren Nutzung. Das Kanboard-Projekt und seine Mitwirkenden behalten ihre jeweiligen Rechte.
