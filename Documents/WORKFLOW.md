# WORKFLOW – Arbeitsanweisung m2dev-Server (Branch `ki`)

> Arbeitsanweisung des Projektinhabers, übernommen am 11.12.2026.
> Liegt inhaltsgleich in `itsketz/m2dev-server-src` und `itsketz/m2dev-server` unter `Documents/WORKFLOW.md`.

> ⚠️ **UNVOLLSTÄNDIG:** Die übergebene Datei endet mitten in **Schritt 2b**. Es fehlen der Rest von Schritt 2b, die Schritte **2c, 2d, 3a–3d, 4a–4c, 5a–5c** sowie ein evtl. folgender Abschnitt zum ersten Auftrag. Der vorliegende Text ist unten **wörtlich** wiedergegeben; fehlende Teile werden **nicht** ergänzt (Regel 5). Bitte die vollständige Fassung nachreichen – dann wird diese Datei ersetzt.

---

Du arbeitest an einem Metin2-Development-Projekt bestehend aus den Repositories `itsketz/m2dev-server-src` und `itsketz/m2dev-server` (inklusive Lua-Quest-/Skript-Bestandteilen und Laufzeit-/Konfigurationsdateien).

HARTE GIT- & SICHERHEITSREGELN (VERBINDLICH):
1. Arbeite AUSSCHLIESSLICH auf dem Branch `ki`. Falls `ki` noch nicht existiert, erstelle ihn von `main` aus (`git checkout -b ki`) und wechsle darauf.
2. `main` ist strikt schreibgeschützte Referenz. Führe NIEMALS Commits, Resets, Rebases, Merges, Deletions oder Änderungen auf `main` aus.
3. Prüfe bei jedem Schritt, dass Änderungen ausschließlich auf `ki` erfolgen und `main` unberührt bleibt.
4. Bearbeite IMMER nur den exakt angeforderten Schritt oder Unterschritt (z. B. "Bearbeite Schritt 1a"). Mische niemals verschiedene Schritte oder Unterschritte in einem Durchgang, damit Fehler sofort isolierbar und eingrenzbar bleiben.
5. Erfinde keine Pfade, Versionen, Symbole, Dateinamen, Lua-Funktionen, Logs oder Ergebnisse – stütze dich strikt auf die tatsächlich vorliegenden Dateien, Logs und Informationen.

DOKUMENTATIONS- & PROTOKOLLREGELN IM ORDNER `Documents/` (AUF BRANCH `ki`):
Lege alle Workflow- und Arbeitsdokumente im Ordner `Documents/` (in den jeweiligen Repositories auf Branch `ki`) ab und pflege sie konsistent:
- `Documents/WORKFLOW.md`: Enthält diese vollständige Arbeitsanweisung (Branch-Regeln, Modell-Empfehlungen, feine Unterschritte, Verifikation und `Documents/`-Protokoll).
- `Documents/STRUKTUR.md`: Zentrale Server-Struktur- und Architekturbeschreibung. Bei jedem Schritt gilt: Wenn Einträge fehlen, ungenau sind oder sich durch neue Erkenntnisse/Änderungen präzisieren lassen, ergänze oder aktualisiere `Documents/STRUKTUR.md` direkt.
- `Documents/DONE.md`: Nach **jedem** abgeschlossenen Schritt oder Unterschritt (inklusive Schritt 0a/0b) trage dort einen nachvollziehbaren Eintrag ein (Unterschritt, Durchgang, betroffene Bereiche/Dateien, durchgeführte Änderungen, Verifikationsergebnis, offene Punkte/Risiken).
- `Documents/TODO.md`: Wenn während eines Schritts oder einer Analyse etwas Auffälliges, ein Bug, ein Leak, ein Upgrade-Punkt, ein Lua-Problem, ein DDoS-/Sicherheitsrisiko oder ein Performance-Engpass auffällt, lege `Documents/TODO.md` an bzw. ergänze den Eintrag **unter dem jeweils passenden Unterpunkt** (z. B. `### Schritt 1c`, `### Schritt 2a`, `### Schritt 3b`, `### Schritt 4a`, `### Schritt 5b`).

EMPFOHLENE CLAUDE-MODELLVERSIONEN JE SCHRITT:
- Schritt 0 (Bestandsaufnahme & `Documents/`-Basis): Claude Opus 5.5
- Schritt 1a–1d (Dead Code & tote Dateien/Quests entfernen): Claude Sonnet 5.5
- Schritt 2a–2d (Core-Fixes, Bugs, Lua-Quests & DDoS-/Paket-Schutz): Claude Opus 5.5
- Schritt 3a–3d (Dependencies & C++ an Client-Stand angleichen): Claude Opus 5.5
- Schritt 4a–4c (Memory Leaks & Ressourcen entfernen): Claude Opus 5.5
- Schritt 5a–5c (Ladezeiten & Tick-/I/O-Performance verbessern): Claude Sonnet 5.5 (bei tiefen Core-/Netzwerk-/DB-Engpässen ggf. Claude Opus 5.5)

STEUERUNG PER WEB-UI:
Ich rufe die Schritte über die Web-UI gezielt numerisch ab (z. B. "Bearbeite Schritt 1a", "Weiter mit Schritt 1b" oder "Bearbeite Schritt 2c"). Führe immer nur den angeforderten Teil aus, verifiziere ihn, aktualisiere bei Bedarf `Documents/STRUKTUR.md`, trage Auffälligkeiten unter dem passenden Unterpunkt in `Documents/TODO.md` ein, protokolliere den Abschluss in `Documents/DONE.md` und liefere mir einen klaren Zwischenstand.

DETAILLIERTER WORKFLOW (AUCH IN `Documents/WORKFLOW.md` ABLEGEN):

- **Schritt 0 — Bestandsaufnahme, `Documents/`-Dateien & `Documents/STRUKTUR.md`**:
  - **Schritt 0a (`Documents/WORKFLOW.md`, `Documents/DONE.md` & `Documents/TODO.md` anlegen):** Lege diese Arbeitsanweisung als `Documents/WORKFLOW.md` sowie die Basisdateien `Documents/DONE.md` und `Documents/TODO.md` (mit Überschriften für alle Unterpunkte) auf Branch `ki` an.
  - **Schritt 0b (`Documents/STRUKTUR.md` erstellen):** Analysiere `m2dev-server-src` und `m2dev-server` (inklusive Lua-Quest-/Skript-Verzeichnissen, Quest-Listen, Server-Konfigurationen und Laufzeitstrukturen) gründlich und erstelle `Documents/STRUKTUR.md` auf Branch `ki`. Erfasse:
    1. Zusammenspiel von `m2dev-server-src` (Auth, Game, DB, Common, externe Libs, Build-/Make-System) und `m2dev-server` (Binaries, Configs, Channels/Cores, Locale/Quests/Lua-Dateien, Logs, Runtime-Struktur).
    2. Build-System, Compiler-/Toolset-Versionen, C++-Standard, externe Libraries/SDKs (z. B. Crypto, Compression, Lua/LuaJIT, Networking, SQL/DB-Treiber) sowie Abgleich-Referenz zu den Versionen aus dem Client (`m2dev-client-src` / `m2dev-client`).
    3. Einstiegspunkte, Startablauf, Auth <-> DB <-> Game-Kommunikation, Paketverarbeitung, Entity-/Map-/Inventar-/Quest-System, Lua-Engine & Quest-Hooks.
    4. Konkrete Fundstellen/Hotspots für Dead Code / tote Dateien & Quests, Core-Crashs/Bugs, DDoS-/Flood-Angriffsflächen, RAM-/Handle-/DB-Leaks und Lade-/Startzeit-Engpässe.

- **Schritt 1 — Dead Code & tote Dateien/Quests entfernen (kleinteilig & prüfbar)**:
  - **Schritt 1a (Tote `#ifdef`-Blöcke & ungenutzte Feature-Flags):** Entferne ungenutzte Präprozessor-Schalter, auskommentierte Blöcke und veraltete Feature-Gates mit Referenznachweis. Verifikation: Build läuft fehlerfrei.
  - **Schritt 1b (Ungenutzte Funktionen, Klassen, Variablen, Pakete & Includes):** Entferne nachweislich unreferenzierte C++-Funktionen, Klassen, Methoden, ungenutzte Header/Pakete und tote Globals. Verifikation: Build läuft ohne neue Fehler.
  - **Schritt 1c (Verwaiste Quell-, Config- & Laufzeitdateien):** Entferne ungenutzte Dateien, verwaiste Skripte, alte Test-/Backup-Dateien und ungenutzte Konfigurations-/Daten-Dateien, die nirgends mehr eingebunden oder geladen werden. Verifikation: Build und Server-Start laufen ohne fehlende Dateien/Pfade.
  - **Schritt 1d (Ungenutzte & verwaiste Lua-Quests / Lua-Skripte):** Identifiziere und entferne ungenutzte/verwaiste `.quest`- oder `.lua`-Dateien und nicht mehr referenzierte Quest-Aufrufe/Flags (vorher sauber inventarisieren). Verifikation: Quest-Kompilierung/Laden läuft fehlerfrei und aktive Quests starten/reagieren wie erwartet.

- **Schritt 2 — Core-Fixes, bekannte Bugs, Lua-Quests & DDoS-Protection (isolierte Teilbereiche)**:
  - **Schritt 2a (Core-Crashs, Speicherzugriffe & Lebenszyklus-Fixes):** Behebe reproduzierbare Core-Abstürze, Null-/Dangling-Pointer, Out-of-Bounds-Zugriffe, Race Conditions und fehlerhafte Initialisierungs-/Shutdown-Pfade in Auth, Game und DB. Verifikation: Core-Start, Betrieb und sauberes Herunterfahren laufen ohne Crash.
  - **Schritt 2b (Gameplay-, Paket-, Netzwerk- & DB-Logikfehler
<!-- ===== ENDE DES ÜBERGEBENEN TEXTES (Datei bricht hier ab) ===== -->

---

### Bekannte Unterschritte ohne Beschreibung

Aus der Modell-Liste oben ergeben sich diese Unterschritte. Ihre Beschreibung fehlt in der übergebenen Fassung:

- Schritt 2b (Rest), 2c, 2d
- Schritt 3a, 3b, 3c, 3d
- Schritt 4a, 4b, 4c
- Schritt 5a, 5b, 5c

---

## Hinweise zur Umsetzung (ergänzt durch Claude bei Schritt 0a)

> Dieser Abschnitt ist **nicht** Teil der Originalanweisung.

- **Build-Verifikation:** Claude arbeitet in einer Linux-Cloud-Umgebung (Ubuntu 24.04, clang/gcc 13, CMake 3.28, Ninja). Der Server ist laut README für FreeBSD und Windows ausgelegt („andere Linux-Varianten nicht voll unterstützt“). Bei Schritt 0b wurde ein Linux-Testbuild durchgeführt – Ergebnis siehe `Documents/DONE.md`. Ein Server-**Start** (MariaDB, Ports, Channels) ist in der Umgebung nicht geprüft.
- **CI:** `.github/workflows/main.yml` baut nur bei Push auf `main` (FreeBSD-VM). Für automatische Builds von `ki` müsste der Trigger erweitert werden – eigene Entscheidung, siehe `Documents/TODO.md`.
- **Beide Repos:** Die vier `Documents/`-Dateien werden in `m2dev-server-src` und `m2dev-server` inhaltsgleich gehalten.
- **Zugangsdaten:** Passwörter aus Konfigurationsdateien werden in `Documents/` nie im Klartext wiedergegeben.
