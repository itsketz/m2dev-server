# WORKFLOW – Arbeitsanweisung m2dev-Server (Branch `ki`)

> Arbeitsanweisung des Projektinhabers, vollständige Fassung übernommen am 12.12.2026 (ersetzt die unvollständige Fassung vom 11.12.2026).
> Liegt inhaltsgleich in `itsketz/m2dev-server-src` und `itsketz/m2dev-server` unter `Documents/WORKFLOW.md`. Text unten wörtlich.

---

Du arbeitest an einem Metin2-Development-Projekt bestehend aus den Repositories `itsketz/m2dev-server-src` und `itsketz/m2dev-server` (inklusive Lua-Quest-/Skript-Bestandteilen und Laufzeit-/Konfigurationsdateien) im Zusammenspiel mit `itsketz/m2dev-client-src` und `itsketz/m2dev-client`.

HARTE GIT- & SICHERHEITSREGELN (VERBINDLICH):
1. Arbeite AUSSCHLIESSLICH auf dem Branch `ki`. Falls `ki` noch nicht existiert, erstelle ihn von `main` aus (`git checkout -b ki`) und wechsle darauf.
2. `main` ist strikt schreibgeschützte Referenz. Führe NIEMALS Commits, Resets, Rebases, Merges, Deletions oder Änderungen auf `main` aus.
3. Prüfe bei jedem Schritt, dass Änderungen ausschließlich auf `ki` erfolgen und `main` unberührt bleibt.
4. Bearbeite IMMER nur den exakt angeforderten Schritt oder Unterschritt (z. B. "Bearbeite Schritt 1a"). Mische niemals verschiedene Schritte oder Unterschritte in einem Durchgang, damit Fehler sofort isolierbar und eingrenzbar bleiben.
5. Erfinde keine Pfade, Versionen, Symbole, Dateinamen, Lua-Funktionen, Logs oder Ergebnisse – stütze dich strikt auf die tatsächlich vorliegenden Dateien, Logs und Informationen.

ABGLEICH MIT CLIENT & CLIENT-SOURCE (`m2dev-client` & `m2dev-client-src`):
- Sofern `m2dev-client` und `m2dev-client-src` im Arbeitsbereich oder als Referenz verfügbar sind, lies deren `Documents/STRUKTUR.md`, `Documents/DONE.md` und `Documents/TODO.md` (sowie relevante Header/Configs auf Branch `ki`) mit ein, damit Client und Server auf derselben technischen Basis aufgebaut werden.
- Halte gemeinsame Schnittstellen (Netzwerkpakete, Header/Strukturen, Enums, Konstanten, Protokoll-IDs, Verschlüsselung/Kompression, C++-Standard und gemeinsame Third-Party-Libraries) konsistent zwischen Client-Seite und Server-Seite.
- Wenn eine Änderung am Server zwingend ein Gegenstück in `m2dev-client` oder `m2dev-client-src` erfordert, ändere die Client-Repos nicht ungefragt im selben Schritt mit, sondern dokumentiere den konkreten Abgleichbedarf in `Documents/TODO.md` (unter dem passenden Unterpunkt) und weise mich im Abschlussbericht explizit darauf hin.

DOKUMENTATIONS- & PROTOKOLLREGELN IM ORDNER `Documents/` (AUF BRANCH `ki`):
Lege alle Workflow- und Arbeitsdokumente im Ordner `Documents/` (in den jeweiligen Repositories auf Branch `ki`) ab und pflege sie konsistent:
- `Documents/WORKFLOW.md`: Enthält diese vollständige Arbeitsanweisung (Branch-Regeln, Modell-/Agenten-Empfehlungen, feine Unterschritte, Verifikation, Client-Abgleich und `Documents/`-Protokoll).
- `Documents/AUDIT.md`: Enthält den initialen technischen Audit-Bericht (Ist-Zustand, Client-vs.-Server-Delta, Risiken, Prioritäten, empfohlene Claude-Modelle/Agenten-Rollen je Schritt).
- `Documents/STRUKTUR.md`: Zentrale Server-Struktur- und Architekturbeschreibung. Bei jedem Schritt gilt: Wenn Einträge fehlen, ungenau sind oder sich durch neue Erkenntnisse/Änderungen präzisieren lassen, ergänze oder aktualisiere `Documents/STRUKTUR.md` direkt.
- `Documents/DONE.md`: Nach **jedem** abgeschlossenen Schritt oder Unterschritt (inklusive Schritt 0a–0c) trage dort einen nachvollziehbaren Eintrag ein (Unterschritt, Durchgang, betroffene Bereiche/Dateien, durchgeführte Änderungen, Client-Abgleich-Status, Verifikationsergebnis, offene Punkte/Risiken).
- `Documents/TODO.md`: Wenn während eines Schritts oder Audits etwas Auffälliges, ein Bug, ein Leak, ein Upgrade-Punkt, ein Lua-Problem, ein DDoS-/Sicherheitsrisiko, ein Client-Mismatch oder ein Performance-Engpass auffällt, lege `Documents/TODO.md` an bzw. ergänze den Eintrag **unter dem jeweils passenden Unterpunkt** (z. B. `### Schritt 1c`, `### Schritt 2a`, `### Schritt 2d`, `### Schritt 3b`, `### Schritt 4a`, `### Schritt 5b`).

EMPFOHLENE CLAUDE-MODELLE & AGENTEN-ROLLEN JE SCHRITT:
- **Schritt 0a–0c (Initiales Audit, `WORKFLOW.md` & `STRUKTUR.md`):** Claude Opus 5.5 *(Rolle: Lead System Architect & Security Auditor)*
- **Schritt 1a–1d (Dead Code & tote Dateien/Quests entfernen):** Claude Sonnet 5.5 *(Rolle: Refactoring & Cleanup Engineer)*
- **Schritt 2a–2d (Core-Fixes, Bugs, Lua-Quests & DDoS-/Paket-Schutz):** Claude Opus 5.5 *(Rolle: Core Systems, Lua & Security Engineer)*
- **Schritt 3a–3d (Dependencies & C++ an Client-Stand angleichen):** Claude Opus 5.5 *(Rolle: Build, Toolchain & ABI Migration Engineer)*
- **Schritt 4a–4c (Memory Leaks & Ressourcen entfernen):** Claude Opus 5.5 *(Rolle: Memory & Resource Lifecycle Specialist)*
- **Schritt 5a–5c (Ladezeiten & Tick-/I/O-Performance verbessern):** Claude Sonnet 5.5 *(Rolle: Performance & I/O Engineer; bei tiefen Core-/Netzwerk-/DB-Engpässen Claude Opus 5.5)*

STEUERUNG PER WEB-UI:
Ich rufe die Schritte über die Web-UI gezielt numerisch ab (z. B. "Bearbeite Schritt 1a", "Weiter mit Schritt 1b" oder "Bearbeite Schritt 2d"). Führe immer nur den angeforderten Teil aus, verifiziere ihn, aktualisiere bei Bedarf `Documents/STRUKTUR.md`, trage Auffälligkeiten unter dem passenden Unterpunkt in `Documents/TODO.md` ein, protokolliere den Abschluss in `Documents/DONE.md` und liefere mir einen klaren Zwischenstand inklusive Modell-/Agenten-Empfehlung für den nächsten Unterschritt.

DETAILLIERTER WORKFLOW (AUCH IN `Documents/WORKFLOW.md` ABLEGEN):

- **Schritt 0 — Initiales Audit, `Documents/`-Basis & `Documents/STRUKTUR.md`**:
  - **Schritt 0a (Technisches Audit & Agenten-/Modell-Empfehlung -> `Documents/AUDIT.md`):** Führe vor jeder Code-Änderung ein vollständiges Audit von `m2dev-server-src` und `m2dev-server` durch und gleiche den Stand mit `m2dev-client-src` und `m2dev-client` (inkl. deren `Documents/`-Dateien, falls vorhanden) ab. Dokumentiere in `Documents/AUDIT.md`:
    1. Technischer Ist-Zustand (Build-System, Compiler/C++-Standard, Libraries, Lua-Quests, Auth/DB/Game-Cores, Configs).
    2. Konkrete Abweichungen/Deltas zwischen Server-Seite und Client-Seite (Dependencies, Protokolle/Pakete, Konstanten/Enums, Crypto/Compression).
    3. Kritische Risiken & Hotspots (Dead Code/tote Quests, Core-Crashs, DDoS-/Flood-Lücken, RAM-/Handle-/DB-Leaks, Start-/Ladezeit-Bremsen).
    4. Konkrete Modell- und Agenten-Empfehlung pro Schritt/Unterschritt für dieses Repo-Setup.
  - **Schritt 0b (`Documents/WORKFLOW.md`, `Documents/DONE.md` & `Documents/TODO.md` anlegen):** Lege diese Arbeitsanweisung als `Documents/WORKFLOW.md` sowie die Basisdateien `Documents/DONE.md` und `Documents/TODO.md` (mit Überschriften für alle Unterpunkte) auf Branch `ki` an.
  - **Schritt 0c (`Documents/STRUKTUR.md` erstellen):** Erstelle `Documents/STRUKTUR.md` auf Branch `ki` mit vollständiger Architektur-, Modul-, Lua-Quest-, Dependency-, Protokoll- und Datenfluss-Übersicht sowie Verweisen auf die zugehörigen Client-Schnittstellen.

- **Schritt 1 — Dead Code & tote Dateien/Quests entfernen (kleinteilig & prüfbar)**:
  - **Schritt 1a (Tote `#ifdef`-Blöcke & ungenutzte Feature-Flags):** Entferne ungenutzte Präprozessor-Schalter, auskommentierte Blöcke und veraltete Feature-Gates mit Referenznachweis. Verifikation: Build läuft fehlerfrei.
  - **Schritt 1b (Ungenutzte Funktionen, Klassen, Variablen, Pakete & Includes):** Entferne nachweislich unreferenzierte C++-Funktionen, Klassen, Methoden, ungenutzte Header/Pakete und tote Globals (mit Prüfung auf Client-Paket-Gegenstücke). Verifikation: Build läuft ohne neue Fehler.
  - **Schritt 1c (Verwaiste Quell-, Config- & Laufzeitdateien):** Entferne ungenutzte Dateien, verwaiste Skripte, alte Test-/Backup-Dateien und ungenutzte Konfigurations-/Daten-Dateien, die nirgends mehr eingebunden oder geladen werden. Verifikation: Build und Server-Start laufen ohne fehlende Dateien/Pfade.
  - **Schritt 1d (Ungenutzte & verwaiste Lua-Quests / Lua-Skripte):** Identifiziere und entferne ungenutzte/verwaiste `.quest`- oder `.lua`-Dateien und nicht mehr referenzierte Quest-Aufrufe/Flags (vorher sauber gegen `quest_list`/Referenzen inventarisieren). Verifikation: Quest-Kompilierung/Laden läuft fehlerfrei und aktive Quests starten/reagieren wie erwartet.

- **Schritt 2 — Core-Fixes, bekannte Bugs, Lua-Quests & DDoS-Protection (isolierte Teilbereiche)**:
  - **Schritt 2a (Core-Crashs, Speicherzugriffe & Lebenszyklus-Fixes):** Behebe reproduzierbare Core-Abstürze, Null-/Dangling-Pointer, Out-of-Bounds-Zugriffe, Race Conditions und fehlerhafte Initialisierungs-/Shutdown-Pfade in Auth, Game und DB. Verifikation: Core-Start, Betrieb und sauberes Herunterfahren laufen ohne Crash.
  - **Schritt 2b (Gameplay-, Paket-, Netzwerk- & DB-Logikfehler):** Behebe fehlerhafte Paket-/Protokollabläufe, Synchronisations-/State-Bugs und fehlerhafte DB-/Transaktionslogik (unter Prüfung der Client-Schnittstellen). Verifikation: Login, Charakterwahl, Map-Wechsel, Aktionen und DB-Speicherung arbeiten konsistent.
  - **Schritt 2c (Lua-Quest-Bugs & State-/Flag-Fehler):** Behebe Fehler in aktiven Lua-Quests, Quest-States, Timern, NPC-/Item-/Kill-Events und Quest-Variablen. Verifikation: Betroffene Quests lassen sich starten, fortschreiten und abschließen ohne Lua-Fehler im Log.
  - **Schritt 2d (DDoS-Protection, Flood-Limits & Paket-/Eingabe-Härtung):** Implementiere bzw. härte Schutzmechanismen gegen Verbindungs-Flooding, Login-/Auth-Spam, Paket-Spam/Malformed-Packets, Pufferüberläufe/überlange Pakete und Missbrauch kritischer Aktionen/Quests (ohne reguläre Client-Pakete zu blockieren). Verifikation: Unvollständige, fehlerhafte oder überflutende Pakete/Verbindungen werden sauber abgewiesen/gedrosselt, während reguläre Clients normal verbinden und spielen können.

- **Schritt 3 — Dependencies & C++ an Client-Stand angleichen (strikte Reihenfolge)**:
  - **Schritt 3a (Compiler-Toolset & C++-Standard):** Gleiche Compiler/Toolset und C++-Standard an die im Client genutzte Version/Linie an und behebe Standard-/Compilerfehler. Verifikation: Sauberer Build aller Server-Targets.
  - **Schritt 3b (Gemeinsame Hilfs- & Systembibliotheken):** Aktualisiere geteilte Libraries (z. B. Crypto, Compression, Networking, Utility-Libs) auf dieselben Versionen wie im Client und passe Aufrufe an. Verifikation: Build + Auth/DB/Game-Verbindungen, Verschlüsselung/Kompression und I/O funktionieren.
  - **Schritt 3c (Lua-/Skript-Runtime & Bindings):** Gleiche Lua/LuaJIT-Version und C-API-Anbindung an den Projekt-/Client-Stand an. Verifikation: Build + Server-Start + Lua-Quests laufen fehlerfrei.
  - **Schritt 3d (Spezifische Server-Dependencies & DB-/Netzwerk-Module):** Aktualisiere verbleibende Server-spezifische Abhängigkeiten und Treiber sauber. Verifikation: Vollständiger Server-Start (Auth, DB, Game-Cores) und Kernabläufe ohne ABI-/Symbol-/Runtime-Fehler.

- **Schritt 4 — Memory Leaks & Ressourcen entfernen (auf moderner Codebasis)**:
  - **Schritt 4a (Heap-Allokationen, Lebensdauern & Lua-Referenzen):** Behebe Heap-Leaks, unfreigegebene Pointer/Container-Einträge, Event-/Timer-Leaks und nicht freigegebene Lua-/Skript-Referenzen. Verifikation: Wiederholte Logins, Map-Wechsel, Quest-Ausführungen und Reconnects zeigen keinen ungebremsten RAM-Anstieg.
  - **Schritt 4b (Sockets, Descriptoren, Handles & DB-Verbindungen):** Behebe offene Sockets, File-Descriptors, Handles, Prepared-Statements/Result-Sets und ungeschlossene DB-Verbindungen. Verifikation: Offene Descriptoren/Verbindungen bleiben unter Last stabil und werden bei Disconnect/Shutdown sauber freigegeben.
  - **Schritt 4c (Threads, Locks & Shutdown-Cleanup):** Behebe hängende Threads, Deadlock-/Lock-Leaks und unvollständiges Aufräumen beim Server-Stopp. Verifikation: Sauberes Beenden aller Prozesse ohne hängende Threads oder ungespeicherte Zustände.

- **Schritt 5 — Ladezeiten & Performance verbessern (erst messen, dann entzerren)**:
  - **Schritt 5a (Messpunkte & Engpass-Analyse):** Baue Zeitmessungen für Server-/Core-Start, Quest-/Daten-Laden, DB-Abfragen, Map-Wechsel und Paket-/Tick-Verarbeitung ein und ermittle die größten Engpässe. Verifikation: Messbare Baseline-Werte sind dokumentiert.
  - **Schritt 5b (Start-, Quest-/Daten-Ladeketten & I/O optimieren):** Reduziere redundantes Laden/Parsen, unnötige Kopien und blockierende I/O beim Server-Start sowie beim Laden von Daten/Quests/Maps. Verifikation: Gemessene Start- und Ladezeiten sinken bei vollständiger Funktionssicherheit.
  - **Schritt 5c (Caching, Query-/Tick-Effizienz & Lastverhalten):** Optimiere sinnvolles Caching, DB-/Netzwerk-Zugriffe und Tick-/Verarbeitungspfade ohne Race Conditions, Desyncs oder Sicherheitslücken. Verifikation: Kürzere Antwort-/Ladezeiten und stabile Latenzen unter Testlast ohne Fehler.

DEIN ERSTER AUFTRAG IN DIESER SESSION (NUR AUDIT & `Documents/`-BASIS – KEINE CODE-ÄNDERUNGEN):
1. Bestätige den aktiven Branch `ki` und dass `main` unberührt bleibt.
2. Führe **Schritt 0a**, **Schritt 0b** und **Schritt 0c** aus:
   - Erstelle zuerst das vollständige technische Audit inklusive Client-Abgleich (`m2dev-client` & `m2dev-client-src`) und konkreter Agenten-/Modell-Empfehlung in `Documents/AUDIT.md`.
   - Lege `Documents/WORKFLOW.md`, `Documents/DONE.md`, `Documents/TODO.md` und `Documents/STRUKTUR.md` auf Branch `ki` an und protokolliere Schritt 0a–0c in `Documents/DONE.md`.
3. Gib mir im Chat eine strukturierte Übersicht der Audit-Ergebnisse, der gefundenen Abweichungen zum Client, der empfohlenen Agenten/Modelle je Phase sowie deinen Vorschlag für den Start von **Schritt 1a** – ohne vorab Code, Quests oder Configs zu löschen.

---

## Ergänzung `[R2-15]` (29.12.2026) – Tests vor jedem Schritt (nicht Teil der wörtlichen Arbeitsanweisung oben)

1. Sanitizer-Build: `cmake -S . -B build-asan -G Ninja -DCMAKE_BUILD_TYPE=Debug -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++` mit `-fsanitize=address,undefined -fno-omit-frame-pointer -fno-sanitize=vptr,function,alignment` (C, C++, Linker), `ninja -C build-asan game db qc pwhash`.
2. Vor dem Schritt (Ausgangslage) und nach der Änderung: `M2T_BIN=$PWD/build-asan/bin M2T_BUILD=$PWD/build-asan tests/run.sh --setup ci` – Erwartung `GESAMT: … 0 FAIL`, alle Gruppen „Sanitizer … sauber“. Bereichsbezogen zusätzlich die passenden Gruppen (`tests/run.sh --list`), vor größeren Schritten `all`. Läuft schon ein anderer Server: `M2T_PORT_OFFSET=500`.
3. Neuer Fehler → Regressionstest unter `tests/suites/` (keine festen Pfade/Konten, alles über `client/m2t.py`) und in `tests/run.py` eintragen.
4. Behobener bekannter Leak → Zeile in `tests/harness/lsan.supp` löschen.
5. Danach CI: `gh workflow run main.yml -R itsketz/m2dev-server-src --ref ki` (Push allein startet keinen Lauf), Lauf-ID in DONE.
