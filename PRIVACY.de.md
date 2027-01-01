# Datenschutzerklärung — Kanboard Modern-UI

[🇬🇧 English](PRIVACY.md) · **🇩🇪 Deutsch**

> **Entwurf vor der Veröffentlichung – das tatsächliche Verhalten im Produktivbetrieb ist noch nicht überprüft.**
> Dieses Dokument beschreibt die vorgesehene Datenverarbeitung in Kanboard Modern-UI auf Grundlage der verabschiedeten Projektstrategie. Bevor die Erklärung für eine veröffentlichte Version in Kraft tritt, müssen alle Angaben mit der tatsächlichen Implementierung, den Abhängigkeiten, den unterstützten Plattformen und den verwendeten Diensten abgeglichen werden. Geplante Funktionen sind als solche gekennzeichnet.

**Anwendung:** Kanboard Modern-UI

**Entwickler:** Manfred Hoffmann (GitHub: [manne65-hd](https://github.com/manne65-hd))

**Datenschutzkontakt:** [Vor Veröffentlichung eine verifizierte Kontaktadresse oder eine vertrauliche Kontaktmöglichkeit ergänzen]

**Gültig ab:** [Vor Veröffentlichung ergänzen]

## 1. Grundsätze zum Datenschutz

Kanboard Modern-UI ist ein kostenloser, quelloffener und unabhängiger Client für [Kanboard](https://kanboard.org/), die von Frédéric Guillot entwickelte Projektmanagementsoftware. Die App ist weder eine eigenständige Kanban-Anwendung noch ein Ersatz für Kanboard oder ein Dienst, der deine privaten oder beruflichen Projekte hostet.

Leitprinzipien sind **Datenschutz durch Technikgestaltung (Privacy by Design), Sicherheit durch Technikgestaltung (Security by Design) und sichere Voreinstellungen (Secure by Default)**.

Die App ist für die Kommunikation mit einer von dir gewählten Kanboard-Installation ausgelegt. Du benötigst dafür weder ein separates Konto beim Entwickler noch einen Dienst zur Cloud-Synchronisierung oder ein zwischengeschaltetes Backend.

Für das Projekt gelten dauerhaft folgende Grundsätze:

- Keine Werbung, kostenpflichtigen Premiumfunktionen oder Abonnements.
- Kein Tracking, keine Verhaltensprofile, keine externen Analysedienste und keine Telemetrie.
- Keine automatische Übermittlung von Diagnoseprotokollen oder Absturzberichten an den Entwickler.
- Kein Verkauf und keine Vermarktung personenbezogener Daten oder Projektdaten.
- Keine unnötige Erhebung oder dauerhafte Speicherung von Projektdaten auf deinem Gerät.

Diese Grundsätze gelten für die Kernanwendung und alle darin integrierten Client-Erweiterungen.

## 2. Wer verarbeitet deine Daten?

Es gibt drei getrennte Bereiche.

| Bereich | Verantwortung und Ziel der Datenübermittlung |
| --- | --- |
| App auf deinem Gerät | Verarbeitet Verbindungsdaten, lokale Einstellungen und die für die gewählten Funktionen erforderlichen Kanboard-Daten. |
| Von dir ausgewählte Kanboard-Installation | Empfängt authentifizierte API-Anfragen direkt von der App und speichert eigene Projekt- und Kontodaten. Der Betreiber legt fest, wie der Server diese Daten verarbeitet, aufbewahrt und weitergibt. |
| Optionale öffentliche Demo des Entwicklers (geplant) | Separate Kanboard-Installation zum Ausprobieren mit gemeinsam genutzten öffentlichen Demokonten und künstlich erzeugten Beispieldaten. Einzelheiten zu Hosting und Aufbewahrung müssen vor der Bereitstellung veröffentlicht werden. |

Wenn du dich mit der Kanboard-Installation deines Arbeitgebers, deiner Schule oder einer anderen Person verbindest, gelten dort die Regeln und Berechtigungen der jeweiligen Organisation oder des Betreibers. Die App setzt diese Regeln nicht außer Kraft. Allein durch deine Nutzung der App erhält der Entwickler keinen Zugriff auf deinen unabhängig betriebenen Server.

Kanboard Modern-UI ist kein offizielles Produkt des Kanboard-Projekts. Frédéric Guillot und die Mitwirkenden des ursprünglichen Projekts werden weder als Empfänger deiner App-Daten noch als Betreiber dieser App dargestellt.

## 3. Welche Daten die App verarbeitet und wofür

Die App greift auf die Daten zu, die für die Verbindung mit dem gewählten Kanboard und für die von dir genutzten Funktionen erforderlich sind. Dazu können auch personenbezogene oder sensible Informationen gehören, wenn deine Kanboard-Inhalte solche Angaben enthalten.

| Daten | Zweck | Vorgesehene Verarbeitung |
| --- | --- | --- |
| Server-URL, lokaler Verbindungsname und Verbindungskennung | Eingerichtete Kanboard-Verbindungen erkennen und unterscheiden | Lokale Verbindungseinstellungen. Schon Serveradressen und Bezeichnungen können sensibel sein. |
| Benutzername, Passwort oder persönliches API-Token | Anmeldung mit deinem vorhandenen Kanboard-Konto | Sichere, plattformgerechte Speicherung der Zugangsdaten. Übertragung nur bei Bedarf an den vorgesehenen, überprüften Kanboard-Endpunkt. |
| Kontoidentität, Rolle, Projektzugriff und geltende Berechtigungen | Identität und verfügbare Funktionen prüfen | Vorübergehend im Arbeitsspeicher. Kanboard entscheidet weiterhin über die Berechtigungen. |
| Projekte, Spalten, Swimlanes, Aufgabentitel, Beschreibungen, Farben, Zuweisungen, Kategorien, Tags und andere Aufgabenmerkmale | Boards anzeigen und von dir autorisierte Vorgänge ausführen | Bei Bedarf von Kanboard abrufen und vorübergehend im Arbeitsspeicher halten. Keine dauerhafte Offline-Datenbank. |
| Kommentare, Teilaufgaben, Links, Anhänge und ähnliche Inhalte | Zugehörige Aufgabenfunktionen nach deren Umsetzung bereitstellen | Nur bei Bedarf abrufen. Für Anhänge sind eine gesonderte Implementierung und Datenschutzprüfung erforderlich. |
| Von dir eingegebene Aufgabenänderungen und ungespeicherte Formulareingaben | Bearbeitung und Übermittlung der beabsichtigten Änderungen ermöglichen | Übertragung an deine Kanboard-Instanz, wenn du eine unterstützte Aktion ausführst. Zeitlich und inhaltlich eng begrenzte Entwürfe wie unten beschrieben. |
| Sprache, Design, Startverhalten, Aktualisierungsintervall je Verbindung und weitere Einstellungen | Einheitliche und anpassbare Bedienung ermöglichen | Lokale Speicherung. Vertrauliche Werte gehören nicht in die allgemeinen Einstellungen. |
| Unbedingt erforderliche Kennungen der zuletzt verwendeten Verbindung und Projektnavigation | Gewählten Navigationszustand wiederherstellen, sofern aktiviert | Lokale Einstellungen ohne dauerhafte Speicherung von Board-Inhalten. |
| Bereinigte technische Diagnosedaten und Vorgangsstatus | Fehler erklären, den Betrieb nach Fehlern wieder aufnehmen und die Fehlersuche unterstützen | Standardmäßig nur lokal. Aufbewahrungsgrenzen und freiwillige Weitergabe sind unten beschrieben. |

Auf welche Daten die App tatsächlich zugreift, hängt vom veröffentlichten Funktionsumfang, deiner Serverkonfiguration, den aktivierten Erweiterungen und den Berechtigungen deines Kanboard-Kontos ab. Die App ruft keine Daten für sachfremde Zwecke oder zur Erstellung eines Nutzerprofils ab. Sie erhebt für Analyse- oder Marketingzwecke nicht gezielt eine eigene Werbekennung, deinen Nutzungsverlauf, deine Kontaktliste oder deinen Standort.

## 4. Direkte Kommunikation und Authentifizierung

Für Kanboard-Funktionen sendet die App JSON-RPC-Anfragen direkt an die konfigurierte Kanboard-Installation. Zugangsdaten, Anfrageparameter und die für die gewählte Aktion benötigten Daten gelangen ohne Umweg über einen Dienst des App-Entwicklers zu dieser Installation.

Die App verwendet die Berechtigungen deines vorhandenen Kanboard-Kontos. Empfohlen sind persönliche API-Token. Passwörter können unterstützt werden, wenn der Server dies zulässt. Die privilegierte Kanboard Application API und Systemadministratorkonten sind im Zugriffsmodell der App nicht vorgesehen.

HTTPS ist auch für Server in lokalen Netzwerken verpflichtend. Die App verlangt ein vertrauenswürdiges Zertifikat und überprüft die Identität des Servers. Sie bietet weder unverschlüsselte Verbindungen noch die Möglichkeit, Zertifikatsfehler zu ignorieren oder auf HTTP zurückzufallen. Zugangsdaten dürfen nicht an einen anderen als den vorgesehenen Server weitergeleitet werden.

Siehe [offizielle Sicherheitsempfehlungen zur Kanboard-API](https://docs.kanboard.org/v1/api/#security).

Dein Kanboard-Server und die für die Verbindung genutzte Infrastruktur können übliche Verbindungsmetadaten erhalten, etwa deine IP-Adresse, den Zeitpunkt der Verbindung und Angaben zur Anfrage. Serverkonfiguration und Betreiber bestimmen den Umgang mit Protokollen, Sicherungskopien, Plugins, automatischen Aktionen, Webhooks und anderen Integrationen. Die App kann nicht garantieren, wie eine unabhängig betriebene Kanboard-Installation nach Eingang einer gültigen Anfrage mit den Daten umgeht.

## 5. Speicherung auf deinem Gerät

### 5.1 Zugangsdaten und Einstellungen

Zugangsdaten sollen im sicheren Speicher der jeweiligen Plattform liegen, getrennt von gewöhnlichen Einstellungen und eindeutig der richtigen Verbindung zugeordnet.

Sie bleiben gespeichert, bis du sie ersetzt oder die Verbindung entfernst. Kanboard entscheidet, ob die Zugangsdaten noch gültig sind. Die App setzt standardmäßig keine regelmäßigen Ablauffristen.

Nicht geheime App-Einstellungen und Verbindungskonfigurationen bleiben lokal gespeichert, bis sie geändert, entfernt oder gelöscht werden. Server-URLs, Kontonamen und Verbindungsbezeichnungen können sensibel sein, auch wenn sie keine geheimen Anmeldedaten sind.

Für jede unterstützte Plattform müssen der sichere Speicher sowie das Sicherungs- und Wiederherstellungsverhalten des Betriebssystems geprüft werden. Ein Schutz bei kompromittiertem Gerät oder Betriebssystem kann nicht zugesichert werden.

### 5.2 Vorübergehende Projekt- und Aufgabendaten

Die App ist darauf ausgelegt, Geschäftsdaten nur im flüchtigen Arbeitsspeicher und so kurz wie praktisch möglich zu halten. Sie führt keine dauerhafte Offline-Kopie deiner Boards, Aufgaben oder sonstigen Projektinhalte.

Nur für die gerade genutzte Verbindung bleiben relevante Projekt- und Aufgabendaten im Speicher. Regelmäßige Aktualisierungen beschränken sich auf den aktiven Bereich im Vordergrund. Für inaktive Verbindungen laufen keine weiteren Abfragen.

Temporäre Daten werden verworfen, sobald sie nicht mehr benötigt werden, du die Verbindung wechselst, die App tatsächlich in den Hintergrund wechselt oder beendet wird. Dafür gelten zwei eng begrenzte Ausnahmen:

- Daten, die für den Abschluss und die Überprüfung eines von dir bereits gestarteten Vorgangs unbedingt erforderlich sind, dürfen bis zur Klärung vorübergehend im Speicher bleiben, soweit technisch möglich.
- Sobald Bearbeitungsfunktionen verfügbar sind, dürfen während einer kurzen Unterbrechung ein aktiver ungespeicherter Entwurf und die für seine Wiederherstellung und Prüfung unbedingt erforderlichen Originaldaten im Speicher bleiben.

Für Entwürfe sind je Verbindung 0, 5, 15, 30 oder 60 Minuten Aufbewahrungszeit vorgesehen. Die Voreinstellung beträgt 15 Minuten. Entwürfe werden weder dauerhaft gespeichert noch nach dem Beenden des Prozesses wiederhergestellt. Beim erneuten Aktivieren prüft die App die verstrichene Zeit, da das Betriebssystem im Hintergrund die Zeitsteuerung für das Aufräumen anhalten kann.

Bei der Rückkehr zur App werden relevante Serverdaten aktualisiert, bevor davon abhängige Vorgänge fortgesetzt werden. Die App soll sensible Inhalte in der Systemvorschau der zuletzt verwendeten Apps schützen, soweit die Plattform dies unterstützt. Weder die Speicherfreigabe durch die Laufzeitumgebung noch ein abruptes Prozessende garantieren, dass Speicherinhalte sofort physisch gelöscht sind.

### 5.3 Technische Diagnose und Fehlermeldungen

Das geplante Diagnosesystem speichert bereinigte technische Protokolle in einem lokalen, nur für die App zugänglichen Bereich. Sobald die lokale Protokollspeicherung umgesetzt ist, speichern Release-Versionen standardmäßig Warnungen und Fehler.

Protokolle können technische Angaben enthalten, etwa Zeitstempel, App-Version, Schweregrad, Namen von API-Methoden, HTTP-Statuscodes, Fehlerkategorien, Feldnamen und erwartete oder empfangene Datentypen.

Passwörter, Token, Autorisierungsheader, Server-URLs, Benutzernamen, Projekt- oder Aufgabeninhalte, personenbezogene Angaben sowie vollständige Anfrage- oder Antwortdaten dürfen nicht enthalten sein. Die Bereinigung muss bereits vor der Protokollierung erfolgen. Eine Bereinigung erst beim Export reicht nicht aus.

Für die Aufbewahrung sind folgende Grenzen vorgesehen:

| Grenze | Wert |
| --- | --- |
| Maximale Größe einer einzelnen Protokolldatei | 256 KB |
| Maximale Anzahl der Dateien einschließlich der aktiven Datei | 4 |
| Maximaler Speicherbedarf aller Protokolle | 1 MB |
| Maximale Aufbewahrungsdauer | 7 Tage |

Die App wechselt und bereinigt Protokolldateien bei geeigneten Ereignissen im Anwendungslebenszyklus, etwa beim Start. Sie läuft nicht allein zum Löschen von Protokollen unbegrenzt im Hintergrund. Eine manuelle Löschfunktion ist geplant.

Kurze Rückmeldungen zu Vorgängen können mitsamt Zeitstempel der ursprünglichen Verbindung zugeordnet bleiben, bis sie bestätigt werden, mit der Verbindung entfernt werden oder ablaufen. Anfangs gelten sie nur innerhalb der Sitzung und höchstens 14 Tage. Sie bilden keinen dauerhaften Benachrichtigungsverlauf und können früher verloren gehen.

## 6. Weitergabe an Dritte

Die geplante Anwendung umfasst keine Dienste für Analysen, Werbung, externe Telemetrie oder automatische Absturzberichte.

In folgenden Fällen gelangen Daten an andere Stellen:

- Die konfigurierte Kanboard-Instanz erhält die zur Ausführung der angeforderten Funktionen erforderlichen Anmelde- und Projektdaten.
- Wenn du die öffentliche Demo nach ihrer Bereitstellung ausdrücklich auswählst, erhält sie dieselben Arten von Anfragen wie eine normale Kanboard-Instanz.
- Wenn du freiwillig den Entwickler kontaktierst oder ein Problem meldest, erhält er die von dir übermittelten Informationen über den gewählten Kanal.
- Wenn du einen Link in einem externen Browser, zu GitHub oder einem anderen Dienst öffnest, verarbeitet der jeweilige Dienst deinen Besuch nach seinen eigenen Regeln. Links zur Fehlerbehebung im Browser dürfen keine Zugangsdaten enthalten.

Mit dem geplanten Diagnoseexport kannst du einen bereinigten Bericht prüfen und selbst entscheiden, ob du ihn weitergeben möchtest. Berichte werden nicht automatisch hochgeladen. GitHub-Issues und Anhänge können öffentlich sichtbar sein. Füge deshalb keine vertraulichen Daten, API-Zugangsdaten oder privaten Projektinhalte hinzu. Für Material, das du selbst veröffentlichst, gelten die lokalen Aufbewahrungsfristen der App nicht mehr.

Google Play und Betriebssystemdienste können eigenständig Informationen über die Verteilung und Aktualisierung der App, die Gerätenutzung oder die Systemdiagnose verarbeiten. Diese Verarbeitung erfolgt getrennt von der Datenverarbeitung der App. Vor der Veröffentlichung müssen Abhängigkeiten und Plattformeinstellungen geprüft werden, damit die tatsächliche Verarbeitung von Daten im Zusammenhang mit der App korrekt beschrieben wird.

## 7. Optionale öffentliche Demo – geplant

Für die öffentliche Demo ist eine separate, freiwillig nutzbare Kanboard-Installation vorgesehen. Du brauchst sie nicht, um die App zu verwenden.

Die Demo soll gemeinsam genutzte öffentliche Konten mit geeigneten Projektrollen und künstlich erzeugten Beispieldaten bereitstellen. Ein öffentliches Systemadministratorkonto wird es nicht geben.

**Gib niemals personenbezogene, sensible oder vertrauliche Daten, echte Kundendaten oder Unternehmensdaten in die öffentliche Demo ein.** Andere Personen können deine Änderungen möglicherweise sehen. Die Demo wird regelmäßig zurückgesetzt. Deine Änderungen können dabei verloren gehen.

Für die Demo findet eine eigene serverseitige Datenverarbeitung statt. Dazu gehören die für den Betrieb erforderlichen Netzwerk-, Hosting- und Sicherheitsprotokolle. Das Zurücksetzen der veränderlichen Demodaten löscht separate Hosting-Protokolle oder Sicherungskopien nicht zwangsläufig.

Vor dem Start der Demo sind der tatsächliche Betreiber, das Hosting, relevante Empfänger, die Aufbewahrungsdauer der Netzwerkprotokolle, das Rücksetzintervall, die Sicherungspraxis, die geltende Rechtsgrundlage sowie Lösch- und Kontaktmöglichkeiten zu veröffentlichen. Genaue Aufbewahrungsfristen dürfen erst nach Prüfung dieser Abläufe zugesichert werden. Vor dem Verbindungsaufbau ist auf den öffentlichen und vorübergehenden Charakter der Demo hinzuweisen.

## 8. Deine Wahlmöglichkeiten, Aufbewahrung und Löschung

Die App bietet kein separates Benutzerkonto beim Entwickler an. Wenn du dich mit einem bestehenden Kanboard-Konto verbindest, entsteht dadurch kein neues App-Konto.

Mit den vorgesehenen lokalen Funktionen kannst du:

- gespeicherte Zugangsdaten für eine Verbindung ändern oder ersetzen,
- lokale Einstellungen, Abfrageintervalle und die Aufbewahrungsdauer von Entwürfen anpassen,
- eine eingerichtete Verbindung samt Zugangsdaten, Konfiguration, zwischengespeicherten Daten und zugehörigen Vorgangsmeldungen entfernen,
- lokale Diagnoseprotokolle löschen, sobald die Diagnosefunktionen verfügbar sind,
- die freiwillige Weitergabe von Diagnosedaten ablehnen.

Wenn du die App-Daten löschst oder die App deinstallierst, können dadurch lokale Daten entfernt werden. Das hängt vom tatsächlichen Verhalten des sicheren Speichers und der Sicherungsfunktionen des Betriebssystems ab. Vor verbindlichen Aussagen zur Löschung muss für jede Plattform geprüft werden, welche Daten erhalten bleiben oder wiederhergestellt werden. Eine Sicherung oder ein Export von Zugangsdaten ist nicht vorgesehen.

Wenn du eine Verbindung entfernst, die App-Daten löschst oder die App deinstallierst, werden dein Kanboard-Konto und die serverseitigen Projekte, Aufgaben, Dateien und Protokolle **nicht gelöscht**. Wende dich bei Daten einer unabhängig betriebenen Kanboard-Instanz an deren Betreiber oder nutze dort die verfügbaren Funktionen zur Konto- und Datenverwaltung.

Bei Angaben, die du freiwillig an den Entwickler geschickt hast, oder bei Daten aus einer vom Entwickler betriebenen Demo nutze bitte den oben genannten Datenschutzkontakt. Die geltende Erklärung muss für diese Fälle die jeweiligen Aufbewahrungsfristen, Löschverfahren und Datenschutzrechte nennen.

## 9. Erweiterungen und künftige Funktionen

Client-Erweiterungen sind Bestandteil geprüfter App-Versionen und werden bei Kompatibilität je Verbindung aktiviert. Für sie gelten dieselben Anforderungen wie für die Kernanwendung hinsichtlich direkter Kommunikation, geringstmöglicher Berechtigungen, sicherer Speicherung, Protokollierung und Datenminimierung. Ein Store zum Herunterladen ausführbarer Plugins ist nicht geplant.

Folgende mögliche künftige Funktionen sind von den anfänglichen Datenschutzaussagen ausgenommen:

- **Systembenachrichtigungen.** Vertrauliche Projektnamen, Aufgabeninhalte und ähnliche Details dürfen weder in Systembenachrichtigungen noch auf dem Sperrbildschirm erscheinen. Erforderliche Zustelldienste, Berechtigungen und Datenflüsse müssen vor der Nutzung geprüft und offengelegt werden.
- **Lokale Geräteauthentifizierung oder biometrische Freigabe.** Vor der Implementierung muss geprüft werden, wie die Plattform mit diesen Daten umgeht.
- **Export und Import der Konfiguration.** Passwörter, Token, Geschäftsdaten, unbereinigte Diagnosedaten und Berechtigungen für destruktive Vorgänge sollen ausgeschlossen sein. Da Verbindungs-URLs und Benutzernamen dennoch sensibel sein können, ist vor dem Export ein Warnhinweis erforderlich.
- **Anhänge und Kameraaufnahmen.** Zugriffsrechte, Dateispeicherung, Übertragung und das Löschen temporärer Dateien erfordern eine eigene Datenschutzprüfung.

Allein die Erwähnung einer Funktion erlaubt keine neue Datenverarbeitung. Vor der Verteilung einer Version mit wesentlichen Änderungen müssen die Datenschutzerklärung und die einschlägigen Angaben im App-Store aktualisiert werden.

## 10. Datenschutzkontakt und Änderungen der Erklärung

Bei Datenschutzfragen zu Kanboard Modern-UI selbst erreichst du den Entwickler über die bestätigte vertrauliche Kontaktmöglichkeit am Anfang dieser Erklärung. Sende keine Passwörter, Token oder vertraulichen Geschäftsdaten.

Nach ihrem Inkrafttreten wird diese Erklärung in der versionierten Projektdokumentation gepflegt und auf einer öffentlichen Webseite bereitgestellt. Die App und der jeweilige Store-Eintrag verlinken diese Seite. Änderungen müssen das tatsächliche Verhalten der veröffentlichten Version wiedergeben. Das Gültigkeitsdatum ist bei Bedarf anzupassen.

---

## Checkliste für die Veröffentlichung – aus der geltenden öffentlichen Erklärung entfernen

Der obige Text ist ein Entwurf vor der Veröffentlichung. Die folgenden Punkte sind keine Zusagen an Nutzer. Sie müssen vor Veröffentlichung der verbindlichen Datenschutzerklärung abgeschlossen werden.

- [ ] Identität des Entwicklers und des Verantwortlichen, geeignete Kontaktdaten und geltende gesetzliche Informationspflichten prüfen. Für die tatsächlichen Verarbeitungstätigkeiten das anwendbare Datenschutzrecht prüfen, einschließlich einschlägiger Informationspflichten nach der DSGVO, Rechte, Rechtsgrundlagen, Empfänger, Aufbewahrungsfristen, Datenübermittlungen und Beschwerdemöglichkeiten.
- [ ] Öffentlichen Datenschutzkontakt und Datum des Inkrafttretens festlegen.
- [ ] Jede veröffentlichte Funktion und jede tatsächlich eingebundene Abhängigkeit anhand ihrer Datenflüsse überprüfen. Speicherung von Zugangsdaten, Sicherung und Wiederherstellung durch die Plattform, Entfernen einer Verbindung, rein flüchtige Zwischenspeicher, Unterdrückung und Bereinigung von Protokolleinträgen sowie das Aufräumen im Anwendungslebenszyklus testen.
- [ ] Prüfen, welche Diagnose-, Bearbeitungs- und Erweiterungsfunktionen tatsächlich verfügbar sind. Noch nicht verfügbare Funktionen kenntlich machen und unbelegte Aussagen entfernen.
- [ ] Falls die Demo verfügbar ist, Betreiber, Hosting, Aufbewahrung von Daten und Protokollen, Sicherungen, Berechtigungen, Rücksetzverhalten und erforderliche Angaben abschließend klären. Andernfalls die Demo ausdrücklich als nicht verfügbar kennzeichnen oder die geplanten Einzelheiten aus der geltenden Erklärung entfernen.
- [ ] Umgang mit freiwilliger Supportkorrespondenz und allen beim Entwickler eingehenden Daten sowie deren Aufbewahrung festlegen.
- [ ] Die geltende Erklärung auf einer dauerhaft erreichbaren, öffentlich zugänglichen und für Besucher nicht bearbeitbaren Webseite ohne Anmeldung oder geografische Einschränkungen veröffentlichen. Die Seite in der App und gegebenenfalls in der Play Console verlinken.
- [ ] Die Angaben zur Datensicherheit bei Google Play anhand der geprüften Implementierung und der tatsächlichen Datenflüsse von Demo und Abhängigkeiten ausfüllen. Auch ohne Telemetrie kann die App auf personenbezogene Daten zugreifen oder sie übertragen.
- [ ] Eine geeignete deutsche Fassung für deutschsprachige Nutzer bereitstellen und die veröffentlichten Übersetzungen inhaltlich konsistent halten.
- [ ] Die Erklärung und die Store-Angaben bei jeder relevanten Änderung der Datenverarbeitung aktualisieren.

### Verweise auf Projekt- und Plattformdokumentation

- [Strategie 00 – Architektur und Codekonventionen](.Strategy/00-architecture-and-code-conventions.md), Abschnitte 8 und 12.
- [Strategie 01 – API-Spezifikation](.Strategy/01-api-specification.md), Transport und Authentifizierung.
- [Strategie 02 – Zustands- und Datenarchitektur](.Strategy/02-state-and-data-architecture.md), Regeln für Zwischenspeicher, Zugangsdaten, Anwendungslebenszyklus und Benachrichtigungen.
- [Strategie 04 – Checkliste für Veröffentlichung und Store](.Strategy/04-release-and-store-checklist.md), Abschnitt 4.2.
- [Google Play-Richtlinie zu Nutzerdaten](https://support.google.com/googleplay/android-developer/answer/10144311).
- [Vorbereitung auf die App-Prüfung bei Google Play](https://support.google.com/googleplay/android-developer/answer/9859455).

Dieses Dokument stellt keine rechtliche Konformitätsprüfung dar. Die verbindliche Fassung muss anhand der tatsächlich veröffentlichten Funktionen und der geltenden Verpflichtungen überprüft werden.
