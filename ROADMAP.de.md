# Kanboard Modern-UI — Entwicklungsroadmap

[🇬🇧 English](ROADMAP.md) · **🇩🇪 Deutsch**

Die Roadmap gliedert die [Projektstrategie](.Strategy/README.md) in aufeinander aufbauende Meilensteine. Sie beschreibt die Prioritäten der Entwicklung und die Ziele für die Abnahme. Verbindliche Termine legt sie nicht fest. Alle Aufgaben gelten als geplant, bis ihr Status nach einer Prüfung aktualisiert wird.

Oberste Priorität hat ein gut bedienbares mobiles Board mit zuverlässigem, präzisem Drag-and-drop auf einem echten Android-Gerät. Für die erste interaktive Version sind ein vollständiger Aufgabeneditor und die Unterstützung optionaler Plugins noch nicht erforderlich.

## 🏁 Meilensteine im Überblick

| Meilenstein | Ziel |
| --- | --- |
| M0 — Projektgrundlagen | App, Architektur, Entwicklungsablauf und verbindliche Qualitätsprüfungen einrichten. |
| M1 — Board mit Serveranbindung und Lesezugriff | Eine sichere Verbindung herstellen und ein echtes Kanboard-Board ansehen. |
| M2 — Interaktives Board | Aufgaben per Touch-Gesten präzise und zuverlässig umsortieren und verschieben. |
| M3 — Aufgabenverwaltung | Aufgaben erstellen und bearbeiten, auch bei gleichzeitigen Änderungen durch andere. |
| M4 — Erweiterbarkeit und Demo-Umgebung | Die erste unterstützte Erweiterung für Server und App sowie eine öffentliche Demo bereitstellen. |
| M5 — Kontinuierliche Verbesserung | Funktionen und Plugin-Unterstützung ausbauen und die Veröffentlichung vorbereiten. |

## 🏗️ M0 — Projektgrundlagen

- ✅ Strategie erstmals gegenprüfen und die Dokumente 00–04 aufeinander abstimmen.
- ✅ Auf Basis der abgestimmten Datenschutzstrategie einen ersten Entwurf der [Datenschutzerklärung](PRIVACY.de.md) erstellen.
- ⏳ GitHub-Issue-Vorlagen für Fehlermeldungen und Funktionswünsche erstellen und darin erklären, wie sich Diagnosedaten datenschutzgerecht übermitteln lassen.
- ✅ Repository, MIT-Lizenz, Anleitungen für die Entwicklung und KI-Unterstützung sowie die GDW-Konfiguration vorbereiten.
- ✅ Android-Projekt mit endgültiger App-Identität, einer Material-3-Oberfläche, getrenntem Einstiegspunkt und Root-Widget sowie einer versionierten Lockdatei für Abhängigkeiten einrichten.
- ✅ Modelle, Dienste, Controller, Bildschirmansichten und Widgets entsprechend den Anforderungen der einzelnen Funktionen voneinander trennen.
- ✅ Deutsch und Englisch unterstützen. Dauerhaft speichern, ob die App der Systemsprache folgt oder eine appweit gewählte Sprache verwendet.
- ✅ Helle und dunkle Themes unterstützen. Dauerhaft speichern, ob die App dem System-Theme folgt oder ein appweit gewähltes Theme verwendet.
- ✅ Appweite Sprach- und Theme-Einstellungen mit Schemaversion und sicheren Standardwerten dauerhaft speichern. Auf dem Redmi A5 prüfen, dass sich beide unabhängig ändern lassen und nach Neustarts des Android-Prozesses wiederhergestellt werden.
- ✅ Hinweise zu Drittanbietern und die Lizenztexte für Unicode/ICU und libjpeg-turbo mitliefern. Die anfänglichen Abhängigkeiten und Build-Werkzeuge prüfen.
- ✅ Eine lokalisierte Ansicht für App-Informationen und Lizenzen mit gut sichtbarem Hinweis auf Kanboard vorbereiten.
- ✅ Implementation-Tests für die Grundoberfläche, den Wechsel der Bildschirmausrichtung und die mitgelieferten Lizenzhinweise ergänzen.
- ✅ Den [Arbeitsablauf mit dem separaten Test Lab](SPECIFICATION-TESTING-WORKFLOW.md) und das [Contract-Format](templates/FEATURE-CONTRACT.md) dokumentieren.
- ✅ Prüfung und Übernahme unabhängig erstellter Tests sowie den Ablauf RED–GREEN–REFACTOR an einem temporären Beispiel erproben.
- ✅ Den ersten Test-Lab-Durchlauf für eine Produktfunktion abschließen. Für die [App-Einstellungen](contracts/scaffold/CONTRACT-application-settings.md) bestehen alle 66 unabhängigen Tests lokal.
- ✅ Öffentliche Schnittstellen in Dart auf Englisch dokumentieren. Mit `slash_for_doc_comments` und `public_member_api_docs` Vorhandensein und Stil der Dokumentation prüfen, die Regeln in der CI verifizieren und die API-Referenz mit `dart doc .` erzeugen.
- ✅ Formatierung, Analyse, Tests, Dokumentationserzeugung und Lizenzprüfung der Abhängigkeiten lokal und bei Pull Requests gegen `main` ausführen.
- ⏳ Die Release-Signierung mit einem eigenen Upload-Schlüssel einrichten, Geheimnisse aus Git heraushalten und das signierte Android App Bundle (AAB) prüfen.
- ✅ Das vorläufige adaptive App-Symbol auf dem Redmi A5 installieren und prüfen.
- ✅ Das Android-Grundgerüst auf einem physischen Redmi A5 mit Android 15 prüfen.
- ⏳ Nach bestandenen Prüfungen das signierte AAB (geplant ist `0.0.1+1`) über Google Play Internal Testing verteilen. Auf dem Redmi A5 über Google Play installieren und den App-Start, die Einstellungen und den Offline-Zugriff auf die Lizenzen prüfen.
  - Zusätzlich das private Google-Konto des Maintainers einladen. Auf dem Redmi Note 15 Pro 5G mit diesem Konto die Einladung annehmen, die App über Google Play installieren und die Prüfungen ohne USB-Debugging wiederholen.

**Abnahmeziel** ist ein reproduzierbar erstellbares, lauffähiges Android-Grundgerüst mit geeigneten Qualitätsprüfungen und einer Architektur, auf der weitere Funktionen aufbauen können. Die Architektur soll Erweiterungen ermöglichen, ohne dafür vorzeitig ein vollständiges Hook-System einzuführen. Voraussetzung für den Abschluss von M0 sind die erfolgreiche Installation über Google Play Internal Testing und ein bestandener Funktionstest auf dem Gerät.

## 🚀 M1 — Board mit Serveranbindung und Lesezugriff

- ⏳ Zu Beginn von M1 nach dem ersten hochladbaren Android-Build und vor dem nächsten Feature Contract die vorübergehende Ausnahme zur organisatorischen Trennung des Test Labs prüfen (Strategie 00, Abschnitt 7.4). Die technische Isolation ist weiterhin unbestätigt.
- ⏳ Eine reproduzierbare, Docker-basierte Kanboard-Umgebung für Integrationstests einrichten und die Datenbank in zwei Schritten mit Testdaten befüllen.
- ⏳ Eine gemeinsame JSON-RPC-Kommunikation ausschließlich über HTTPS umsetzen. Dazu gehören lokal gültige Anfrage-IDs, Antwortprüfung, tolerante Normalisierung, Zeitlimits und typisierte Fehlerkategorien.
- ⏳ Diagnoseprotokolle vor dem lokalen Speichern um sensible Daten bereinigen und Rotation, Aufbewahrung und Löschung regeln.
- ⏳ Verbindungsspezifische Konfigurationen von den globalen Einstellungen trennen und plattformspezifische Adapter nur bei Bedarf hinzufügen.
- ⏳ Verbindungen einrichten und die Anmeldung per persönlichem API-Token oder, sofern unterstützt, per Passwort ermöglichen. Zugangsdaten sicher speichern, Identität und Rolle prüfen, Systemadministratoren ausschließen und bei Anmeldefehlern verständliche Hilfestellung geben.
- ⏳ Mehrere Verbindungen mit getrenntem Zustand unterstützen, auch für verschiedene Konten auf demselben Server. Im Vordergrund ist jeweils eine Verbindung aktiv.
- ⏳ Zugängliche Projekte gemäß den geprüften API-Verträgen abrufen. Navigation zwischen Verbindungen und Projekten ermöglichen und private Projekte kennzeichnen, soweit unterstützt.
- ⏳ Echte Boarddaten mit Spalten, Aufgaben und Swimlanes laden. Jeweils eine ausgewählte Swimlane anzeigen.
- ⏳ Anhand einer laufenden Kanboard-Instanz die erste Kartendarstellung mit sichtbaren Feldern, Informationsdichte und Regeln zur Textkürzung festlegen (Strategie 03, Abschnitt 5).
- ⏳ Im Hochformat eine Spalte in den Fokus rücken. Bei mittleren Spalten sind 11 % / 78 % / 11 % für die linke Vorschau, die aktive Spalte und die rechte Vorschau vorgesehen. Lineare Navigation und eine Positionsanzeige für die Spalte ergänzen.
- ⏳ Das Querformat und anpassungsfähige Layouts für breitere Displays unterstützen. Beim Drehen soll die aktive Spalte im Fokus bleiben.
- ⏳ Standardmäßig die gesamte Karte einfärben und pro Verbindung alternativ Farbakzente anbieten. Dafür die geprüften Farbkennungen und die Farbpalette von Kanboard verwenden.
- ⏳ Ladezustände, leere Ansichten und fehlende Verfügbarkeit erkennbar machen. Aktualisierung durch Herunterziehen und über eine eigene Aktion anbieten. Regelmäßige Abfragen im Vordergrund konfigurierbar machen und Verbindungszustand sowie Aktualität der Daten anzeigen.
- ⏳ Geschäftsdaten ausschließlich im Arbeitsspeicher zwischenspeichern. Verbindlich festlegen, wann sie im App-Lebenszyklus ungültig werden. Nur die jeweils betroffenen Teile des Zustands aktualisieren.
- ⏳ Bedienung, Lokalisierung, Themes, Berechtigungen und Fehlerbehandlung auf einem echten Gerät prüfen.

**Abnahmeziel** ist, dass Nutzer sicher durch ihre Kanboard-Boards navigieren und aktuelle Serverdaten sehen können. Schreibzugriffe sind dafür nicht erforderlich. Geschäftsdaten werden nicht dauerhaft für die Offline-Nutzung gespeichert.

## 🎯 M2 — Interaktives Board

**Zentraler Machbarkeitsnachweis. Die erste reguläre Version für Google Play Internal Testing ist als v0.1.0 geplant.**

- ⏳ Konkurrierende Gesten zuverlässig unterscheiden. Aufgaben durch langes Drücken aufnehmen und das Ziehen deutlich sichtbar machen.
- ⏳ Aufgaben innerhalb einer Spalte an eine genaue Position verschieben und den Wechsel in andere Spalten in beide Richtungen ermöglichen.
- ⏳ Die benachbarte Zielspalte in den Fokus rücken, während die Aufgabe am Finger bleibt.
- ⏳ Aufgaben über mehrere Spalten hinweg verschieben. Dabei horizontal gezielt jeweils eine Spalte weitergehen und vertikal kontinuierlich automatisch scrollen.
- ⏳ Die tatsächliche Einfügeposition anzeigen. Leere Zielspalten und abgebrochene Ziehvorgänge berücksichtigen. An den Boardrändern endet die Bewegung ohne Sprung zur gegenüberliegenden Seite.
- ⏳ Bei eintreffenden Aktualisierungen Position und Abmessungen während des Ziehens stabil halten und störende Neudarstellungen vermeiden.
- ⏳ Den geprüften Kanboard-API-Aufruf zum Verschieben erst ausführen, wenn die Aufgabe an einer gültigen Stelle losgelassen wurde.
- ⏳ Die Verschiebung sofort in der Oberfläche anzeigen. Bei konkurrierenden Schreibzugriffen jeweils den Serverabgleich abwarten. Änderungen weder für eine spätere Übermittlung einreihen noch ungeprüft wiederholen.
- ⏳ Das Ergebnis mit Kanboard abgleichen und dabei automatische Aktionen sowie unerwartete serverseitige Änderungen berücksichtigen. Eine abweichende Zielposition klar anzeigen und, soweit möglich und zulässig, die Navigation dorthin anbieten.
- ⏳ Bei bestätigten Fehlern die lokale Änderung zurücknehmen oder zur Wiederherstellung in den Lesemodus wechseln. Bei unklarem Ausgang weder Erfolg noch Fehlschlag voraussetzen.
- ⏳ Das Verhalten bei gleichzeitigen Änderungen, langsamen oder unerreichbaren Servern, Kontextwechseln, ungültigen Zielen und unterschiedlichen Bildschirmgrößen prüfen.
- ⏳ Haptische Rückmeldungen und eine barrierefreie Bedienalternative prüfen, ohne die Zuverlässigkeit der Gestensteuerung zu beeinträchtigen.
- ⏳ Den Kontrast des Symbols verbessern, weitere Masken für das App-Symbol testen und passende Grafiken für den Store vorbereiten. Vor der Verwendung fremder Marken die Genehmigung einholen oder prüfen.
- ⏳ Die Datenschutzerklärung anhand des geprüften App-Verhaltens und der tatsächlichen Datenflüsse fertigstellen und vor der betreffenden Veröffentlichung publizieren.
- ⏳ Tests auf physischen Geräten, automatisierte Prüfungen und die Release-Abnahme abschließen. Das signierte Android App Bundle und die reguläre Verteilung über Internal Testing vorbereiten.

**Abnahmeziel** ist, dass Nutzer Aufgaben auf dem Smartphone zuverlässig an die gewünschte Stelle verschieben können, auch über mehrere Spalten hinweg. Anschließend stimmt das Board mit dem Server überein. Ein vollständiger Aufgabeneditor ist für diese Version noch nicht erforderlich.

## 📋 M3 — Aufgabenverwaltung

- ⏳ Auf Basis der Kartendarstellung aus M1 und der Erfahrungen mit einer laufenden Kanboard-Instanz über weitere Varianten der Informationsdichte entscheiden und die Detail- und Bearbeitungsansichten für Aufgaben festlegen (Strategie 03, Abschnitt 5).
- ⏳ Das Erstellen und Bearbeiten von Aufgaben mit den vereinbarten Feldern ermöglichen. Dazu gehören die jeweils verfügbaren Optionen für Zuständigkeit, Kategorie, Tags, Farbe, Priorität und Fälligkeit.
- ⏳ Nur benötigte Projektmetadaten abrufen, ausgewählte Daten vorab laden und beim Öffnen des Formulars die verfügbaren Auswahlmöglichkeiten aktualisieren.
- ⏳ Änderungen feldweise übertragen und dabei Original, Entwurf und aktuellen Serverstand vergleichen. Tatsächliche Konflikte im selben Feld ausdrücklich behandeln.
- ⏳ Bei einer Unterbrechung der Bearbeitung Entwürfe ausschließlich im Arbeitsspeicher und innerhalb der vereinbarten Grenzen je Verbindung aufbewahren.
- ⏳ Spalten- und Swimlane-Wechsel über ein geeignetes Formular ermöglichen. Sind mehrere API-Aufrufe nötig, Teilerfolge ausdrücklich berücksichtigen und kenntlich machen.
- ⏳ Das Schließen von Aufgaben und weitere geprüfte, nicht destruktive Aktionen im Aufgabenverlauf unterstützen. Die Löschfunktion separat im Rahmen der ausdrücklichen Freigabe destruktiver Aktionen prüfen.
- ⏳ Passende manuelle und automatisierte Tests ergänzen und die Abnahme für die Veröffentlichung abschließen.

**Abnahmeziel** ist, dass Nutzer alltägliche Aufgaben verwalten können, ohne unbemerkt Entwürfe zu verlieren, unabhängige Änderungen anderer zu überschreiben oder Serverberechtigungen zu umgehen.

## 🧩 M4 — Erweiterbarkeit und Demo-Umgebung

Die Demo-Infrastruktur kann bereits vor diesem Meilenstein eingerichtet werden. M2 setzt sie nicht voraus.

- ⏳ Eine eigene öffentliche Kanboard-Demo mit synthetischen Daten und Konten für die Rollen Manager, Member und Viewer vorbereiten. Keinen öffentlichen Systemadministratorzugang anbieten. Ausgehende Kommunikation absichern, Ressourcen isolieren und veränderliche Daten regelmäßig zurücksetzen.
- ⏳ Einrichtung, Zeitplan für das Zurücksetzen und Schutzmaßnahmen in einer eigenen Anleitung dokumentieren.
- ⏳ Das serverseitige Plugin Demo Reset Countdown implementieren. Über eine minimale API mit Berechtigungsprüfung stellt es den verbindlichen Zeitplan für das Zurücksetzen bereit.
- ⏳ Anhand konkreter Anforderungen der Referenzimplementierung typisierte Erweiterungspunkte in der App einführen. Erweiterungen beim Kompilieren registrieren und zur Laufzeit je Verbindung aktivieren.
- ⏳ Über die gemeinsame API-Kommunikation ermitteln, welche Funktionen verfügbar und welche API-Versionen kompatibel sind. Festlegen, wie die App bei fehlender Unterstützung sicher weiterarbeitet. Eine manuelle Aktivierung dient als Ausweichmöglichkeit und belegt keine Kompatibilität.
- ⏳ Die passende App-Erweiterung für Demo Reset Countdown umsetzen. Die Anzeige an Sprache und Theme anpassen.
- ⏳ Nach Bereitstellung des Dienstes einen direkten Demo-Zugang mit Rollenauswahl in die App integrieren. Deutlich darauf hinweisen, dass die Daten öffentlich und nur vorübergehend verfügbar sind.
- ⏳ Prüfen, wie die App mit verfügbaren Plugins sowie inkompatiblen oder fehlenden Methoden umgeht und ob die Grundfunktionen ohne Erweiterungen wie gewohnt arbeiten.

**Abnahmeziel** ist eine erste durchgängige Plugin-Integration mit echten Kanboard-Daten. Die Grundfunktionen der App bleiben unabhängig von Server-Plugins nutzbar.

## 📈 M5 — Kontinuierliche Verbesserung

Die folgenden Themen kommen für weitere Feature-Branches infrage. Reihenfolge und Umfang künftiger Veröffentlichungen bleiben offen. Die Prioritäten richten sich nach Rückmeldungen aus der Nutzung auf echten Geräten und der Prüfung der API- und Plugin-Verträge von Kanboard.

### 🗂️ Kanboard-Funktionen

- ⏳ Ausführliche Aufgabeninformationen, Unteraufgaben und interaktive Checklisten.
- ⏳ Kommentare und Diskussionen.
- ⏳ Suche und Filterung nach geeigneten Projekt- und Aufgabenfeldern.
- ⏳ Anhänge einschließlich Kameraaufnahmen, Fotos und Dokumenten hochladen. Temporäre Dateien und Berechtigungen dabei ausdrücklich berücksichtigen.
- ⏳ Zeiterfassung, soweit die Kanboard-API sie unterstützt.
- ⏳ Erweiterte Projektverwaltung einschließlich Projektberechtigungen und gegebenenfalls automatischer Aktionen. Die globale Kanboard-Administration bleibt ausgeschlossen.
- ⏳ Weitere barrierefreie Möglichkeiten zum Verschieben von Aufgaben und Verbesserungen der Bedienbarkeit.

### 🔌 Plugin-Integrationen

- ⏳ **SortBoardByDates** – Die vom Server vorgegebene Sortierung und ihre Auswirkungen auf die manuelle Positionierung berücksichtigen.
- ⏳ **DelegateTask** – Das Delegieren von Aufgaben bei entsprechender Berechtigung über geprüfte Plugin-API-Methoden unterstützen.
- ⏳ **Group Assign** – Aufgaben Gruppen zuweisen, sofern kompatible API-Funktionen verfügbar sind.
- ⏳ Ausgewählte Funktionen von **AdvancedCardOptions** auf ihre Eignung für Touchscreens prüfen. Eine Übernahme reiner Desktop-Interaktionen ist nicht zugesagt.
- ⏳ Weitere von der Community beigesteuerte Erweiterungen im Rahmen von Pull Requests prüfen.

### ⚙️ App- und Verbindungsfunktionen

- ⏳ Erweiterte Konfiguration von Endpunkten und HTTP-Headern je Verbindung.
- ⏳ Appweite Einstellungen für haptische Rückmeldungen und die unterstützten Intensitätsstufen.
- ⏳ Optional gespeicherte Zugänge lokal per Biometrie oder Geräteauthentifizierung entsperren. Voraussetzung ist eine Sicherheitsprüfung.
- ⏳ Konfigurationen ohne Zugangsdaten, Geschäftsdaten oder Freigaben für destruktive Aktionen exportieren und importieren.
- ⏳ Datenschutzfreundliche native Benachrichtigungen mit allgemeinen Hinweisen auf dem Sperrbildschirm. Fehler bei Vorgängen in inaktiven Verbindungen angemessen behandeln.
- ⏳ Weitere Übersetzungen aus der Community und Verbesserungen der Barrierefreiheit.
- ⏳ Die Idee aus der ursprünglichen Roadmap aufgreifen, Verbindungen per QR-Code einzurichten. Vor einer Freigabe zur Umsetzung prüfen, wie sich die Offenlegung von Token vermeiden lässt, wie Nutzer die Einrichtung ausdrücklich bestätigen und wie Zugangsdaten sicher gespeichert werden.

### 🍎 Plattformen und Vorbereitung des öffentlichen Releases

- ⏳ Unterstützung für Android-Tablets, Barrierefreiheit und geräteabhängiges Layout verbessern.
- ⏳ Die Umsetzbarkeit für iOS und iPadOS prüfen. Dazu gehören der plattformspezifische sichere Speicher, App-Symbole, Signierung, Verteilung und Tests.
- ⏳ macOS, Windows, Linux und Web jeweils einzeln als mögliche Zielplattformen bewerten. Gleicher Funktionsumfang und Veröffentlichung sind nicht zugesichert.
- ⏳ Die HTML-Referenzdokumentation automatisch aus Dart-Quellcodekommentaren erzeugen und eine Veröffentlichung etwa über GitHub Pages prüfen. Auch Autoren von Erweiterungen sollen eine hilfreiche Referenz erhalten. M2 setzt dies nicht voraus.
- ⏳ Bei ausreichendem Entwicklungsstand die Anforderungen an eine öffentliche Verteilung prüfen und bewerten, ob die App sie erfüllt.
- ⏳ Die erste stabile Version (v1.0.0) erst vorbereiten, wenn Funktionalität, Sicherheit und Bedienbarkeit hinreichend geprüft und abgenommen sind.

## 🚧 Ausdrücklich außerhalb der aktuellen Strategie

- Kanboard neu implementieren, einen Fork erstellen oder ein konkurrierendes Backend einführen.
- Kanboard global administrieren oder über die App anwendungsweiten Administratorzugriff gewähren.
- Boards oder Aufgaben dauerhaft für die Offline-Nutzung zwischenspeichern oder offline vorgenommene Änderungen nachträglich synchronisieren.
- Herunterladbare App-Erweiterungen automatisch installieren.
- Werbung, kostenpflichtige Funktionen, Abonnements, Tracking oder Monetarisierung von Nutzerdaten.
- Feste Veröffentlichungstermine oder gleichzeitige Veröffentlichungen auf allen Flutter-Plattformen.

Jede Änderung dieser Grenzen erfordert vor der Umsetzung eine ausdrückliche Strategieentscheidung.

## Pflege der Roadmap

Aktualisiere diese Datei, sobald Meilensteine tatsächlich abgenommen wurden. Markiere Aufgaben erst dann als abgeschlossen, wenn geprüfte Nachweise vorliegen. Eine implementierte Funktion ist nicht automatisch bereit für die Veröffentlichung.

Die detaillierten Abnahmeanforderungen findest du weiterhin in der [Strategie](.Strategy/README.md), insbesondere in [04 – Checkliste für Veröffentlichung und App-Stores](.Strategy/04-release-and-store-checklist.md). Für einzelne Branches und Pull Requests gilt der [Ablauf für Beiträge](CONTRIBUTING.md).
