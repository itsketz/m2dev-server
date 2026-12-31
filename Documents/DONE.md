# DONE – Protokoll abgeschlossener Schritte (Server)

> Ein Eintrag pro abgeschlossenem Schritt/Unterschritt. Neueste Einträge unten.
> Liegt inhaltsgleich in `itsketz/m2dev-server-src` und `itsketz/m2dev-server` (Branch `ki`).

---

## Vorlauf — Branch `ki` angelegt

- **Zeit:** 11.12.2026, ca. 13:50 (Europe/Berlin)
- `ki` in beiden Repos von `main` erstellt und gepusht (`m2dev-server-src@ff37302`, `m2dev-server@baece27`, identisch mit `main`).

## Schritt 0a — `Documents/WORKFLOW.md`, `DONE.md`, `TODO.md` angelegt

- **Durchgang / Zeit:** 1 · 11.12.2026, ca. 14:05 (Europe/Berlin)
- **Modell:** Claude Opus 5.5
- **Branch-Prüfung vorher:** beide Repos auf `ki`, keine lokalen Änderungen; `main` unverändert.
- **Betroffene Dateien (beide Repos):** `Documents/WORKFLOW.md`, `Documents/DONE.md`, `Documents/TODO.md` (neu).
- **Änderungen an Code/Daten:** keine.
- **Verifikation:** Dateien in beiden Repos identisch; `git diff main..ki` enthält nur `Documents/`.
- **Offene Punkte / Risiken:** **Die übergebene Arbeitsanweisung ist unvollständig** (Text endet in Schritt 2b). `WORKFLOW.md` enthält den vorhandenen Text wörtlich und markiert die Lücke; 2b (Rest), 2c, 2d, 3a–5c sind nur als Überschriften angelegt. Vollständige Fassung nachreichen.

## Schritt 0b — `Documents/STRUKTUR.md` erstellt

- **Durchgang / Zeit:** 1 · 11.12.2026, ca. 14:05 (Europe/Berlin)
- **Modell:** Claude Opus 5.5
- **Betroffene Dateien (beide Repos):** `Documents/STRUKTUR.md` (neu), `Documents/TODO.md` (≈40 Einträge unter 1a–5c).
- **Analysegrundlage:** CMake-Dateien, alle Module unter `src/`, Vendor-Versionen, Start-/Loop-/Netzwerk-/Auth-/Quest-Code; `m2dev-server`: Skripte, `channels.py`, `share/conf`, Karten-Index, Quest-Liste, Lua-Ladekette.
- **Änderungen an Code/Daten:** keine.
- **Verifikation:**
  - **Linux-Testbuild** außerhalb des Repos (`/home/claude/build/server`, Ubuntu 24.04, clang 18 via `CC=clang CXX=clang++`, CMake 3.28 + Ninja, `RelWithDebInfo`): **458/458 Schritte, 0 Fehler**, `game`, `db`, `qc` gebaut. 370 Warnungen, **alle in Vendor-Code** (libsodium „undocumented method“, zlib im MariaDB-Connector); **0 Warnungen im eigenen Code** (Hinweis: `-Wall` ist nicht aktiv). `qc`/`game` starten und melden fehlende Eingabe bzw. `Can not open [CONFIG]` (erwartet ohne Laufzeitumgebung).
  - Paket-Header `CG`/`GC` mit dem Client verglichen: 183/183 identisch.
  - Quest-Liste gegen Dateien, Karten-Ordner gegen `index`/`channels.py` per Skript abgeglichen.
- **Offene Punkte / Risiken:** Server-**Start** (MariaDB, Ports) nicht getestet. Kritischste Befunde: `[2d-02]` offener P2P-Port, `[2a-01]`/`[2d-01]` fehlende Paketgrößen-Prüfung.

---

> **Hinweis zur Nummerierung:** Die beiden Einträge oben folgen der unvollständigen Anweisung vom 11.12.2026 (dort 0a = Dokumente, 0b = STRUKTUR). Ab hier gilt die vollständige Anweisung vom 12.12.2026: 0a = Audit, 0b = `WORKFLOW`/`DONE`/`TODO`, 0c = `STRUKTUR`.

## Schritt 0a — Technisches Audit (`Documents/AUDIT.md`)

- **Durchgang / Zeit:** 2 · 12.12.2026, ca. 11:50–12:40 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 · Lead System Architect & Security Auditor
- **Branch-Prüfung vorher:** beide Server-Repos auf `ki`, sauber; `main` unverändert (`src@ff37302`, `srv@baece27`).
- **Betroffene Dateien (beide Repos):** `Documents/AUDIT.md` (neu).
- **Änderungen an Code/Daten:** keine.
- **Durchgeführt:** Ist-Zustand (Build, Standard, Libraries inkl. neuester Upstream-Versionen, Prozesse, Lua); Client-Abgleich gegen `m2dev-client-src@ki`: Paket-IDs, **Strukturgrößen aller zuordenbaren Pakete** (beide Header-Sätze unter Linux kompiliert, Packing/`time_t`/`long` als plattformneutral geprüft), Längen-Konstanten, `SecureCipher`, LZO; Risiken priorisiert; Modell-/Rollen-Empfehlung je Unterschritt.
- **Client-Abgleich-Status:** Paket-IDs 70/113 identisch; 144/148 Strukturen gleich groß. **Neue Befunde:** `[2b-03]` `GC::VIEW_EQUIP` (32 vs. 11 Ausrüstungsplätze), `[2b-04]` `GC::PLAYER_CREATE_FAILURE` (13 statt 5 Byte), `[2d-06]` `CG::STATE_CHECKER` falsch registriert, `[1b-03]` einseitige Handler. Client-Gegenstücke nur dokumentiert, Client-Repos nicht geändert.
- **Verifikation:** Linux-Build des Servers aktuell (`ninja: no work to do`, Stand 458/458 aus 0b); Größenvergleich über kompilierte `sizeof`-Programme (Werkzeug außerhalb der Repos).
- **Offene Punkte / Risiken:** Server-Start mit MariaDB und echten Clients hier nicht prüfbar.

## Schritt 0b — `WORKFLOW.md`, `DONE.md`, `TODO.md` (aktualisiert)

- **Durchgang / Zeit:** 2 · 12.12.2026, ca. 12:40
- **Modell / Rolle:** Claude Opus 5.5 · Lead System Architect
- **Betroffene Dateien (beide Repos):** `Documents/WORKFLOW.md` (vollständige Anweisung wörtlich, ersetzt die unvollständige Fassung), `Documents/TODO.md` (Gliederung 0a–0c und alle Unterschritte mit Kurzbeschreibung und Verifikation; neue Einträge `[1b-03]`, `[2b-03]`, `[2b-04]`, `[2d-06]`, `[3a-04]`, `[3a-05]`, `[3b-04]`; Hinweis auf fehlende Anweisungsteile entfernt), `Documents/DONE.md`.
- **Änderungen an Code/Daten:** keine.
- **Verifikation:** `git diff main..ki` enthält nur `Documents/`; Dokumente in beiden Repos identisch.

## Schritt 0c — `Documents/STRUKTUR.md` (geprüft und aktualisiert)

- **Durchgang / Zeit:** 2 · 12.12.2026, ca. 12:45
- **Modell / Rolle:** Claude Opus 5.5 · Lead System Architect
- **Betroffene Dateien (beide Repos):** `Documents/STRUKTUR.md`.
- **Änderungen:** Stand-Zeile; neueste Upstream-Versionen in Kap. 2; Protokoll-Hotspots in Kap. 5; falsche ID (`[3b-01]` → `[3b-03]`, Passwort-Hash) korrigiert; Kap. 6 auf den aktuellen Client-Stand gebracht (C++23/C23, libsodium 1.0.22, Python 3.14.11, zstd 1.6.0, Strukturgrößen, `WEAR_MAX_NUM`) und um die Fundstellen der Client-Schnittstellen ergänzt.
- **Änderungen an Code/Daten:** keine.
- **Verifikation:** Alle in Kap. 6 genannten Werte gegen die Repos auf `ki` geprüft.

## Schritt 1a — Tote `#ifdef`-Blöcke & ungenutzte Feature-Flags

- **Durchgang / Zeit:** 1 · 12.12.2026, ca. 12:00–12:30 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 (empfohlen: Sonnet 5.5) · Refactoring & Cleanup Engineer
- **Branch-Prüfung vorher:** `m2dev-server-src` auf `ki`, sauber; `main` unverändert (`ff37302`).
- **Commit:** `src@d6ad8f1` (Code), Doku-Commit in beiden Repos.
- **Betroffene Dateien (16):** `src/game/{main.cpp, stdafx.h, char.cpp, char_manager.{h,cpp}, item_manager.{h,cpp}, event.{h,cpp}, event_queue.{h,cpp}, pool.h, object_allocator.h, debug_allocator.h, debug_ptr.h}`, `src/libpoly/main.cpp`.
- **Änderungen:** `M2_USE_POOL`, `DEBUG_ALLOC`, `USE_STACKTRACE`, `TW1X1_TEST`, `LIBPOLY_STANDALONE` samt Blöcken entfernt (alle nur als auskommentierte `#define` vorhanden, keine `-D`/CMake-Definition); auskommentierter gtest-Block und -Include in `main.cpp`; auskommentierte Schalter-Zeilen. 863 Zeilen, nur Löschungen.
- **Bewusst nicht geändert:** auskommentierte interne P2P-Bindung (gehört zu `[2d-02]`); aktive Schalter `ENABLE_AUTODETECT_INTERNAL_IP`, `ENABLE_PROXY_IP`, `__PET_SYSTEM__` (`[1a-07]`, ohne tote Zweige); leer gewordene Dateien → `[1c-08]` (Datei-Löschungen sind Schritt 1c).
- **Client-Abgleich-Status:** nicht betroffen (keine Pakete, Strukturen oder Konstanten geändert).
- **Verifikation:**
  - Token-Äquivalenz alt/neu aller 16 Dateien nach Auswertung der fünf Schalter (undefiniert) für **drei Plattformzweige**: `OS_*` undefiniert, `OS_FREEBSD`, `OS_WINDOWS` – jeweils 0 Abweichungen (einzige Differenz: Leerraum nach dem BOM in `stdafx.h`).
  - Linux-Build (clang 18, Ninja, RelWithDebInfo): fehlerfrei, `game`/`db`/`qc` gebaut, keine neuen Warnungen im eigenen Code.
  - Werkzeug `unifdef.py` um BOM-Erkennung und `defined(A) && defined(B)`-Auswertung erweitert (außerhalb der Repos).
- **Offene Punkte / Risiken:** Windows- und FreeBSD-Build nicht direkt gebaut (nur Präprozessor-Äquivalenz geprüft); Server-CI läuft nur auf `main` (`[3a-01]`).

## Schritt 1b — Ungenutzte Funktionen, Klassen, Variablen, Pakete & Includes

- **Durchgang / Zeit:** 1 · 12.12.2026, ca. 12:05–12:50 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 (empfohlen: Sonnet 5.5, Paket-Handler Opus) · Refactoring & Cleanup Engineer
- **Branch-Prüfung vorher:** `m2dev-server-src` auf `ki`, sauber; `main` unverändert (`ff37302`).
- **Commit:** `src@a164116` (Code), Doku-Commit in beiden Repos.
- **Methode:** Separater Build (außerhalb des Repos) mit `-ffunction-sections -fdata-sections`, `lld --gc-sections --print-gc-sections` und Linker-Maps für `game`, `db`, `qc`: Funktion gilt als Kandidat, wenn sie in keinem Programm erreichbar ist, das ihr Objekt einbindet. Gegenprobe per Volltextsuche über `src/` (alle Plattformzweige): jede Fundstelle muss Deklaration, Definition oder Kommentar sein – kein Aufruf (auch nicht `return f(…)`), kein Funktionszeiger, kein Eintrag in Lua-Registrierungstabellen.
- **Änderungen:** 111 Funktionen entfernt (u. a. `CAsyncSQL::PeekQuery/PopQuery*`, `CLock::Trylock/Unlock`, `thecore_msleep`, `LC_IsThailand/Vietnam/…`, `castle_*`-Hilfen, 6 nie registrierte `quest::pc_*`/`forked_*`-Lua-Funktionen, `CClientManager::*`-Altfunktionen); 1.569 Zeilen in 99 Dateien, nur Löschungen.
- **Bewusst nicht geändert:** Fremdcode (stb, Lua 5.0, Vendor); `SecureCipher::ComputeClientKeys/ComputeChallengeResponse/DecryptToken` (Client-Hälfte der gemeinsamen Klasse); Paket-Handler `CG::TEXT` (Admin-Schnittstelle → `[2d-07]`), `CG::WARP`/`CG::CHARACTER_POSITION` (→ Warp-Analyse `[2b-05]`); `iRegisteredSize` (→ `[2a-01]`); nie eingebundene Header (Datei-Löschung → `[1c-08]`).
- **Client-Abgleich-Status:** Keine Paket-IDs, Strukturen oder Konstanten geändert. Client hat 22 `GC::*`-Handler ohne Server-Sendestelle – dokumentiert in `[1b-03]`, Client-Repos nicht geändert.
- **Verifikation:**
  - Linux-Build (clang 18): fehlerfrei, `game`/`db`/`qc` gebaut.
  - **Quest-Kompilierung:** alle 239 Quests aus `locale_list` mit dem neuen `qc` und mit `qc` vom Stand `main` kompiliert → je 9.579 Ausgabedateien, **bitgleich**, 0 Fehler.
- **Offene Punkte / Risiken:** Windows-/FreeBSD-Build nicht direkt gebaut (Volltextsuche deckt deren Code-Zweige ab); Server-Start mit DB hier nicht testbar.

## Schritt 1c — Verwaiste Quell-, Config- & Laufzeitdateien

- **Durchgang / Zeit:** 1 · 12.12.2026, ca. 12:20–13:00 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 (empfohlen: Sonnet 5.5) · Refactoring & Cleanup Engineer
- **Branch-Prüfung vorher:** beide Server-Repos auf `ki`, sauber; `main` unverändert.
- **Commits:** `src@173d2e2` (11 Quelldateien), `srv@3e04248` (nur `install.py`, s. Korrektur), `srv@b3c0734` (227 Dateilöschungen, Nachtrag), Doku-Commit in beiden Repos.
- **Korrektur (12.12.2026, während 1d festgestellt):** Der ursprüngliche Commit `srv@3e04248` enthielt nur die `install.py`-Änderung. Die vorgemerkten Löschungen gingen durch `git stash`/`stash pop` während der Verifikation aus dem Index verloren und wurden mit `srv@b3c0734` nachgetragen. Die Verifikation (Kartenprüfung, `install.py`-Lauf) war auf dem Arbeitsverzeichnis mit den Löschungen erfolgt und bleibt gültig. Künftig kein `stash` mehr während eines Schritts; Commit-Inhalt wird nach jedem Commit per `git show --stat` geprüft.
- **Änderungen:**
  - `m2dev-server-src`: 11 verwaiste Quelldateien gelöscht (nach 1a leer bzw. nirgends per `#include` eingebunden).
  - `m2dev-server`: 42 ungeladene Kartenordner (215 Dateien, ~7 MB), 7 Backup-/Altdateien, `sql/my.cnf.bak_for_mysql5.6`, `quest/test.py`, `quest/questing.lua`, `monkey_dungeon.lua`, `mob_drop_item_hector.txt`; `install.py`: unbenutzte Anlage von `share/package` entfernt. 228 Dateien.
- **Bewusst behalten:** Kartenordner `easter`, `metin2_map_battlearena01–03` (werden per Pfad geladen), `mob_invasion` (→ `[1d-05]`); `ori_to_new_table.txt` (wird geladen – alter TODO-Eintrag korrigiert); `translate_<xx>.lua`, `oxquiz_germany.lua` (Sprachvarianten).
- **Client-Abgleich-Status:** nicht betroffen (nur Server-Daten; die gelöschten Karten sind auch im Client nicht aktiv, vgl. `cl:[1c-09]`).
- **Verifikation:**
  - Je Kandidat Namenssuche in Code, Quests, Lua, Konfiguration und Kartendaten; Kartenlader (`input_db.cpp` → `map/index`) geprüft.
  - Linux-Build nach CMake-Neukonfiguration fehlerfrei.
  - Alle 66 Index-Karten haben `Setting.txt` und `server_attr`; alle 34 Dateinamen, die der Code mit festem Pfad öffnet, vorhanden (einzige Ausnahme `shop_table_ex.txt` fehlte schon auf `main` und ist laut Code optional).
  - `install.py` in einer Kopie ausgeführt: 7 Prozessverzeichnisse, 74 Verknüpfungen, **0 defekt**.
- **Offene Punkte / Risiken:** echter Server-Start (DB) hier nicht testbar.

## Schritt 1d — Ungenutzte & verwaiste Lua-Quests / Lua-Skripte

- **Durchgang / Zeit:** 1 · 12.12.2026, ca. 12:35–13:15 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 (empfohlen: Sonnet 5.5) · Refactoring & Cleanup Engineer (Lua)
- **Branch-Prüfung vorher:** `m2dev-server` auf `ki`; `main` unverändert.
- **Commit:** `srv@39386d5` (43 Dateien, nur Löschungen), Doku-Commit in beiden Repos.
- **Inventur:** 286 → **246** `.quest`-Dateien; 239 in `locale_list`. Jede der 47 nicht kompilierten Quests auf Verweise aus aktiven Quests geprüft – Treffer waren nur Übersetzungsschlüssel (`gameforge.<name>`) oder gleichnamige aktive Neufassungen (z. B. `collect_quest_lv85/90`, `training_mount`, `deviltower_zone`).
- **Änderungen:** 40 Quests + `spider_dungeon_3floor_boss.quest.lua` entfernt; 22 Lua-Funktionen ohne Aufrufer (geprüft gegen aktive + Saison-Quests, alle Bibliotheken, `qc`-Ausgabe und C++-Code) sowie das auskommentierte `dofile` entfernt.
- **Bewusst behalten:** 7 Saison-Events (zum Aktivieren); `test_att_resist`/`notify_test_server` (nur auf Testservern aktiv); Kartenordner `mob_invasion` (gehört zu `event_mob_invasion`).
- **Client-Abgleich-Status:** nicht betroffen.
- **Verifikation:** `luac -p` mit dem Lua 5.0.3 aus `src/liblua` für `questlib.lua`, `GFquestlib.lua`, `settings.lua`: OK. Alle 239 Quests mit dem aktuellen `qc` kompiliert: 9.579 Dateien, 0 Fehler, **identisch mit dem Stand von `main`**.
- **Weiteres:** Zusatzschritt **1e** (Datenbank) und Feature **`[F-01]` HWID-Bann** (nach Abschluss) in `TODO.md` angelegt.

## Schritt 1e (Zusatzschritt) — Datenbank: ungenutzte Tabellen & Spalten

- **Durchgang / Zeit:** 1 · 12.12.2026, ca. 13:15–14:00 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 · Refactoring & Cleanup Engineer (Datenbank)
- **Branch-Prüfung vorher:** beide Server-Repos auf `ki`, sauber; `main` unverändert.
- **Commits:** `srv@022f1b5` (Schema + Migrationsskript), Doku-Commit in beiden Repos.
- **Änderungen (`m2dev-server/sql`):**
  - `log.sql`: 4 Tabellen entfernt; `player.sql`: 8 Tabellen entfernt (Liste `TODO.md` `[1e-01]`).
  - `player.sql`: 9 Spalten entfernt (`item.socket3–5`, `item_proto.refine_set2/socket3–5`, `mob_proto.mount_capacity`, `skill_proto.szAttackGradePoly`), mitgelieferte Daten spaltengenau angepasst (71 + 5.743 + 1.334 + 77 Datensätze).
  - Neu: `sql/migration/1e_unused_tables_columns.sql` für bestehende Datenbanken (`DROP … IF EXISTS`, wiederholt ausführbar, Backup-Hinweis). **Nicht** auf einer echten Datenbank ausgeführt – das macht der Projektinhaber nach Backup.
- **Bewusst behalten:** `account.gametime*` (Homepage-Frage offen, im Skript optional/auskommentiert); Spalten in Tabellen mit `SELECT *` oder `INSERT … VALUES` ohne Spaltenliste; Homepage-typische `account`-Spalten (`[1e-03]`).
- **Client-Abgleich-Status:** nicht betroffen (Datenbank ist rein serverseitig).
- **Verifikation:**
  - Je Tabelle/Spalte Suche in allen String-Literalen des C++-Codes, in Quests, Lua und Konfiguration, inkl. dynamischer Tabellennamen (`%s`/`TABLE_POSTFIX`).
  - Bereinigtes Schema in lokale MariaDB 10.11 eingespielt: `account` 5, `common` 4, `log` 17, `player` 31 Tabellen, fehlerfrei.
  - `db`, `game_auth`, `channel1_core1` gegen das bereinigte Schema gestartet und mit dem Referenzlauf (Originalschema) verglichen: `syserr` ohne neue Einträge (Mehrzeilen nur durch das Beenden des Referenzlaufs), keine SQL-Fehler, Protos geladen, 238 Quests geladen, `LoadSettings`/`LoadQuestlib`/`LoadTranslate`/`LoadQuestLocale` = 0.
  - Migrationsskript auf das Originalschema (`main`) angewendet: Spaltenstruktur aller 57 Tabellen identisch mit dem bereinigten Schema, `CHECKSUM TABLE` aller Tabellen identisch; zweiter Lauf fehlerfrei.
- **Nebenbefund:** Linux-Fehler im `select`-Backend (`[2a-05]`) beim Starttest gefunden; nur in einer lokalen Testkopie korrigiert, im Repo unverändert (gehört zu 2a).
- **Offene Punkte / Risiken:** Externe Werkzeuge (Homepage, Adminpanel) können entfernte Tabellen nutzen – vor der Migration prüfen. `[1e-04]` Konfigurationsreste (`CMD`, `quest_functions`).

## Schritt 2a — Core-Crashs, Speicherzugriffe & Lebenszyklus-Fixes

- **Durchgang / Zeit:** 1 · 12.12.2026, ca. 13:05–13:45 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 · Core Systems Engineer
- **Branch-Prüfung vorher:** `m2dev-server-src` auf `ki`, sauber; `main` unverändert.
- **Commit:** `src@51a374c` (10 Dateien, +94/−16), Doku-Commit in beiden Repos.
- **Vorgehen:** Neben den Einträgen aus dem Audit ein Linux-Build mit AddressSanitizer + UndefinedBehaviorSanitizer (Debug) gegen die lokale MariaDB gestartet und mit einem eigenen Testclient betrieben: Schlüsselaustausch (libsodium), Login am Auth-Server, Login am Core, Reichswahl, Charakter anlegen und auswählen, Spiel betreten, Bewegen, Chat, Abmelden, erneutes Einloggen (Position gespeichert), Herunterfahren bei angemeldetem Spieler. Dazu Fehlerproben (zu kurze/zu lange/unbekannte Pakete, Zufallsdaten, 200 Verbindungen in Folge) und Zufalls-Fuzzing aller 68 registrierten Client-Pakete in Handshake-, Auth-, Login- und Spielphase (~75.000 Pakete).
- **Behoben:**
  - `[2a-06]` Use-after-free bei jedem erfolgreichen Auth-Login (ASan: Absturz beim ersten Testlogin).
  - `[2a-01]` Mindestgrößen-Prüfung je Paket; dazu `[2d-06]` `CG::STATE_CHECKER` auf die tatsächlich gesendeten 4 Byte registriert (sonst hätte die neue Prüfung die Kanalstatus-Abfrage des Clients abgewiesen).
  - `[2a-05]`/`[2a-07]` `select`-Backend unter Linux (`nfds`, `FD_SETSIZE`-Grenze).
  - `[2a-02]` Segfault bei `game -p`/`game -I` ohne Argument; Portbereich geprüft.
  - `[2a-08]` Signal-Handler async-signal-sicher.
  - `[2a-09]` drei Fälle undefinierten Verhaltens (Singleton-Zeiger, float→unsigned, int-Überlauf).
- **Geprüft, unverändert:** `[2a-03]` (gewollt), `[2a-04]` (Schleife endet immer), `[2a-10]`.
- **Neue Befunde:** `[2a-11]` toter Shutdown-Pfad, `[2b-06]` Charakter mit Reich 0, `[2d-08]` offene Frames mit großer Länge, `[4a-05]` LeakSanitizer-Erstbefund, `[5a-04]` `select` ignoriert `oneshot`.
- **Client-Abgleich-Status:** kein Abgleich nötig. Die STATE_CHECKER-Änderung passt den Server an das an, was der Client bereits sendet; alle 65 vom Client gesendeten Paketarten sind mindestens so groß wie die Server-Registrierung (Größenvergleich aus 0a).
- **Verifikation:**
  - Release-Build (clang 18) und ASan/UBSan-Build fehlerfrei.
  - ASan/UBSan: nach den Fixes **keine** Speicher- oder UB-Fehler in Start, Testsitzungen, Fuzzing und Shutdown (nur Leak-Berichte beim Beenden → `[4a-05]`).
  - Release-Build: Start von `db`, `game_auth`, `channel1_core1`; Testsitzung und alle Proben erfolgreich; `syserr` ohne `accept`-Fehler; Herunterfahren per SIGTERM sauber (`<shutdown> … thecore_destroy()`, DB: Cache-Flush), Spielerposition danach in der Datenbank.
  - Alter Stand zum Vergleich: `game -p`/`-I` → Segfault (Exit 139); neuer Stand → Hilfetext.
- **Hinweise:** Windows- und FreeBSD-Build hier nicht baubar; Änderungen sind dort entweder hinter `#ifndef OS_WINDOWS` oder plattformneutral. Der Testclient und die Testkonten liegen nur in der Arbeitsumgebung, nicht im Repo.

## Schritt 2b — Paket-, Protokoll- & DB-Logikfehler

- **Durchgang / Zeit:** 1 · 12.12.2026, ca. 13:45–14:40 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 · Core Systems & Protocol Engineer
- **Branch-Prüfung vorher:** `m2dev-server-src` auf `ki`, sauber; `main` unverändert.
- **Commit:** `src@5a1fc9d` (11 Dateien, +63/−79), Doku-Commit in beiden Repos.
- **Behoben:**
  - `[2b-03]` `GC::VIEW_EQUIP` 426 statt 1.224 Byte (11 Plätze wie im Client), Paket genullt.
  - `[2b-04]` `GC::PLAYER_CREATE_FAILURE` immer mit der 5-Byte-Struktur.
  - `[2b-06]` Charaktererstellung nur mit gewähltem Reich.
  - `[2b-07]` `GC::QUEST_INFO` mit korrektem Längenfeld (neu gefunden).
  - `[2b-08]` Handler mit variabler Länge prüfen gegen den eigenen Frame; fehlerhafte Pakete trennen statt endlos neu verarbeitet zu werden (neu gefunden).
  - `[2b-05]` toter `CG::WARP`-Pfad samt `WarpEnd` entfernt.
  - `[2b-02]` SQL-Escaping aller 176 Queries mit Zeichenketten geprüft; einzige Lücke (`BlockChat` im DB-Server) geschlossen.
- **Offen / neu:** `[2b-01]` Kartendaten (Client-Seite), `[2b-09]` toter `vote_block_chat`, `[2a-12]` Formatstrings (17 absturzrelevante Stellen, als 2a-Nachtrag vorgeschlagen).
- **Client-Abgleich-Status:** kein Client-Eingriff nötig. Alle Änderungen bringen den Server auf das, was der Client bereits erwartet. Paketgrößen-Vergleich (Werkzeug aus 0a) erneut: 83 gemeinsame GC- und 64 CG-Pakete ohne Abweichung (einzige Meldung: `GC::GUILD` mit Unterpaketen, gewollt).
- **Verifikation** (Testclient aus 2a erweitert; ASan/UBSan-Build und Release-Build; `db`, `auth`, Kanal 1 Kern 1–3 gegen MariaDB):
  - Login, Reichswahl, Charakter anlegen (Erfolg, ohne Reich, ungültiger Name – danach jeweils Datenstrom synchron), Charakterwahl inkl. Charakter auf Kern 2 über den Port aus dem Login-Paket.
  - Map-Wechsel Kern 1 → Kern 2 → Kern 1 per Warp: Ziel jeweils exakt erreicht.
  - 65 GM-Befehle (Level, Items, Mobs, Kampf, Pferd, Gilde, Affekte, Polymorph, Safebox …) mit Längenprüfung jedes empfangenen Pakets: 28 Pakettypen, **keine** Framing-Fehler.
  - Speicherung: Level 30 und Positionen nach dem Herunterfahren in der Datenbank.
  - Fuzzing Spiel- und Login-Phase (~48.000 Pakete): Server stabil, keine ASan/UBSan-Fehler; fehlerhafte Pakete führen jetzt zur Trennung.
- **Hinweis:** Testkonten (`kitest`, `kitest2`, GM-Eintrag) existieren nur in der lokalen Testdatenbank.

## Schritt 2c — Lua-Quest-Bugs & State-/Flag-Fehler

- **Durchgang / Zeit:** 1 · 12.12.2026, ca. 14:20–15:05, fortgesetzt 14.12.2026, ca. 13:30–14:00 (Europe/Berlin; Unterbrechung durch Nutzungslimit)
- **Modell / Rolle:** Claude Opus 5.5 · Core Systems, Lua & Security Engineer
- **Branch-Prüfung vorher/nachher:** beide Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`).
- **Commits:** `src@af6c99c` (4 Dateien, +41/−12), `srv@17733b3` (23 Dateien, +28/−27), Doku-Commit in beiden Repos.
- **Vorgehen (statisch):** Alle 239 Quests mit dem aktuellen `qc` kompiliert; jede Objektdatei mit `luac -p` (Lua 5.0.3) geprüft (6.982 Skripte, 0 Fehler). Server-Lua-Umgebung nachgebaut (alle in `questlua_*.cpp` registrierten Funktionen als Platzhalter, `settings.lua`, `questlib.lua`, `translate.lua`, `locale.lua`, alle Zustandsdateien geladen) und jeden globalen Zugriff der Objekte aus dem `luac -l`-Listing dagegen geprüft (undefinierte Funktionen, Tabellenfelder, Übersetzungsschlüssel). Dazu: `set_state`/`set_quest_state`-Ziele, Timer (74 gestartete Timer ↔ Handler, alle passend), Quest-Flags gelesen/nie geschrieben (inkl. `SetQuestFlag`/`GetQuestFlag` im C++), Item-/Mob-Vnums gegen `item_proto.txt`/`mob_proto.txt`, Warp-Ziele gegen `map/index` + `Setting.txt`.
- **Behoben (C++, `src@af6c99c`):**
  - `[2c-02]` when-Bedingungen von Chat-/Ziel-Events werden im Kontext der eigenen Quest ausgewertet (vorher lasen 29 `with pc.getqf(...)`-Bedingungen Flags der zuletzt gelaufenen Quest).
  - `[2c-03]` `qc` gibt Zahlenliterale exakt aus (`%.14g`); vorher auf 6 Stellen gerundet (z. B. EXP 10.421.740 → 10.421.700).
  - `[2c-04]` Use-after-free in `event_process`/`event_cancel` beim Selbstabbruch eines laufenden Ereignisses (Absturz `channel1_core1` beim NPC-Test, ausgelöst über Quest-Ziel-Events).
- **Behoben (Quests, `srv@17733b3`):** `[2c-05]` `guild_manage` (Questname, Auflöse-Flags, Lua-Fehler im GM-Dialog), `[2c-06]` fehlende/falsche Übersetzungsschlüssel (u. a. `main_quest_lv90` blieb hängen, `subquest_05`, `pre_event_heavens_cave` mit Lua-Fehlern), `[2c-07]` weitere Flag-/Variablen-/Event-Fehler (Bestenliste, `new_quest_lv75`, `premium_lv4`, `collect_quest_lv94`, Ziel-Events in 5 Subquests, `QUEST_SCROLL_TYPE_KILL_MOB2` …).
- **Bewusst behalten / offen:** `[2c-08]` Übersetzungslücken ohne Lua-Fehler (Text fehlt), `[2c-09]` inhaltliche Entscheidungen (Belohnungs-Item, unerreichbare Dialoge, fehlende Items 71173/71174), `[2c-10]` Lua-Fehler nur mit manipulierter Antwort (→ `[2d-09]`), `[2c-11]` Dungeon-NPC-Diagnosen. Absichtlicher Doppel-Escape `\\\\` in `pet_system` bleibt (gleicht die Escape-Behandlung von `qc` aus). `[2c-01]` unverändert (Client-Kartendaten).
- **Client-Abgleich-Status:** kein Client-Eingriff nötig; keine Paket- oder Strukturänderung. Hinweis für den Projektinhaber: vorkompilierte `srv:…/quest/qc` (FreeBSD) und `qc.exe` (Windows) enthalten `[2c-03]` noch und sind neu zu bauen.
- **Verifikation:**
  - Release- und ASan/UBSan-Build fehlerfrei. Quest-Kompilierung: 9.592 Dateien (vorher 9.579; +18 Ziel-Event-Dateien, +1 Zustandsdatei `guild_manage`, −6 nie auslösbare `__TARGET__…/click`-Dateien), 0 Fehler. Unterschiede zum alten Stand vollständig erklärt: 131 Dateien durch Quest-Änderungen (mit altem `qc` gegengeprüft), 198 Dateien nur durch Zahlenformat – keine nicht-numerische Abweichung, jeder geänderte Wert entspricht dem Literal im Quelltext.
  - `luac -p` auf `questlib.lua`, `translate.lua` und alle Objekte; statische Prüfungen erneut: keine undefinierten Funktionen/Felder außer den unter `[2c-08]`/`[2c-09]` dokumentierten.
  - Laufzeit (ASan/UBSan, `db`, `auth`, Kanal 1 Kern 1–3, Testclient mit Quest-Dialogen: NPC-Klick, Menüauswahl, Eingabe, Weiter, Item-Benutzung, GM-`/set_state`/`/setqf`): 7 Szenarien vorher mit Lua-Fehler/syserr (`guild_manage`, `subquest_5`, `christmas_tree`, `dragon_soul_daily_gift_mgr`, `pre_event_heavens_cave` – Menüpunkt fehlte, `new_quest_premium_lv4`, `collect_quest_lv94`), nachher alle bis zum Ende ohne neue syserr-Zeile; Bestenliste richtig sortiert (400/200). Level-Sweep 1–120 plus Neu-Login: 0 neue syserr-Zeilen (vorher 1: `new_quest_lv75`). Klick auf alle 181 Quest-NPCs (164 erschienen, 90 Menüs): kein Absturz mehr, keine ASan/UBSan-Fehler; einzige Meldungen `[2c-11]`. Startlog aller Kerne: 239 Zustandsdateien geladen, syserr leer. Herunterfahren per SIGTERM sauber; ASan nur Leak-Berichte beim Beenden (`[4a-05]`). Release-Build: Kurzprobe (`guild_manage`, `pre_event_heavens_cave`) ohne syserr.
- **Hinweis:** Analyse- und Testskripte (`/tmp/c2`, `/tmp/tc/qlib.py`, `q2c.py`, `npcsweep.py`, `sweep.py`) liegen nur in der Arbeitsumgebung. Die Testfigur `KiTest` hat durch die Tests Quest-Zustände/Affekte in der lokalen Testdatenbank.

## Schritt 2d — DDoS-Schutz, Flood-Limits & Paket-/Eingabe-Härtung

- **Durchgang / Zeit:** 1 · 14.12.2026, ca. 13:55–14:50 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 · Core Systems, Lua & Security Engineer
- **Branch-Prüfung vorher/nachher:** beide Repos auf `ki`, sauber; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`).
- **Commits:** `src@fbbbd7c` (Code, 15 Dateien, +847/−110, davon neu `src/game/net_guard.cpp/.h`), `srv@a3ab362` (`share/conf/game.txt`: neue Schlüssel mit Standardwerten), `srv@531e313` (`sql/my.cnf`, `sql/Readme.txt`, `[2d-05]`), Doku-Commit in beiden Repos.
- **Änderungen (Details und Schlüssel: `STRUKTUR.md` Kap. 4.7, `TODO.md` Schritt 2d):**
  - `[2d-03]` Accept-Limits je IP: `MAX_CONNECTIONS_PER_IP` 32, `CONNECT_RATE_LIMIT` 30 je `CONNECT_RATE_WINDOW` 10 s; abgewiesene Sockets werden vor jedem Setup geschlossen; Ausnahmen `CONNECT_LIMIT_EXEMPT_IP`, `PROXY_IP`.
  - `[2d-01]` Paket- und Byte-Rate je Client-Verbindung (Token-Bucket, 300 Pakete/s bei 1.000 Burst, 64 KiB/s bei 256 KiB Burst); vor dem Login max. 1.024 Byte je Frame.
  - `[2d-04]` höchstens 16 Null-Header in Folge.
  - `[2d-08]` `INCOMPLETE_PACKET_TIMEOUT` 20 s für angefangene Frames ohne Fortschritt; `HANDSHAKE_TIMEOUT` konfigurierbar (5 s wie bisher).
  - `[2d-02]` P2P-Port nimmt nur Kern-Adressen an (Loopback, eigene Adressen, `DB_ADDR`, `AUTH_MASTER_IP`, `P2P_ALLOW_IP`).
  - `[2d-07]` Admin-Textschnittstelle: Zeile nur aus dem eigenen Frame, kein Standardpasswort, ohne `ADMINPAGE_PASSWORD`+`ADMINPAGE_IP` aus, alles außer `IS_SERVER_UP` nur von `ADMINPAGE_IP`, Passwortvergleich in konstanter Zeit, ein Versuch je Verbindung, kein Passwort im Log.
  - `[2d-09]`/`[2c-10]` `QUEST_SELECT` außerhalb der angebotenen Optionen → letzte Option.
  - `[2d-10]` (neu) Login-Spam: ersetzter Login-Key wird entwertet (vorher hängender DESC-Zeiger), eine Login-Abfrage je Verbindung (Auth und Kern), `LOGIN2`-Fehlversuche zählen zur IP-Sperre, Erfolg setzt den Zähler nicht mehr zurück; Sperrwerte konfigurierbar (`LOGIN_FAIL_LIMIT` 10, `LOGIN_BLOCK_TIME` 60 s).
  - `[2d-11]` (neu) `socket_bind` beachtet Loopback-Adressen auf allen Plattformen → DB-Port unter Linux/Windows nur noch auf `127.0.0.1`.
  - `[2d-05]` (teilweise) Beispiel-`my.cnf` an `127.0.0.1`, Sicherheitshinweise in `sql/Readme.txt`, Startwarnung bei kurzem `ADMINPAGE_PASSWORD`.
- **Bewusst behalten:** Admin-Textschnittstelle selbst (`[1b-03]`); P2P-Bindung auf `PUBLIC_IP` (andere Kerne verbinden sich über die vom DB-Server gemeldete `PUBLIC_IP`); Spiel-/P2P-Port unter Linux/Windows weiter `INADDR_ANY`; `SCRIPT_BUTTON` ohne Änderung (geprüft, s. `[2d-09]`); Antworttext `UNKNOWN` nach erfolgreichem Passwort (Werkzeug-Kompatibilität).
- **Client-Abgleich-Status:** kein Client-Eingriff nötig, keine Paket-/Strukturänderung. Die Grenzen sind am tatsächlichen Client-Verhalten ausgerichtet: Client sendet keine Null-Header und vor dem Login nur kleine Pakete (`KEY_RESPONSE`, `LOGIN3`, `STATE_CHECKER` 4 Byte), `CG::TEXT` sendet er nicht (nur Namenstabelle in `cl-src:src/EterLib/NetStream.cpp`), Kanalstatus-Abfrage = 1 Verbindung je Serverauswahl (`cl-src:src/UserInterface/ServerStateChecker.cpp`), ESC im Auswahldialog sendet die letzte Option (`cl:assets/root/uiquest.py`).
- **Verifikation** (ASan/UBSan-Build und Release-Build; `db`, `auth`, Kanal 1 Kern 1–3 gegen MariaDB; neues Testskript mit 51 Prüfungen, Quell-Adressen `127.0.0.x` bzw. ein zur Laufzeit angelegter Alias `192.0.2.x` als „fremder Rechner“):
  - Verbindungs-Flut: 40 Verbindungen in < 1 s von einer Adresse → genau 10 abgewiesen, 1 syserr-Zeile + 1 Zusammenfassung; gleichzeitig vollständige Sitzung von anderer Adresse; nach Fensterende wieder zugelassen. 32 gleichzeitige (verschlüsselte) Verbindungen erlaubt, die 33. abgewiesen, nach Schließen wieder Platz. `CONFIG`-Überschreibung (`MAX_CONNECTIONS_PER_IP: 2` auf Kern 3) und `CONNECT_LIMIT_EXEMPT_IP` geprüft; ungültige `P2P_ALLOW_IP`-Einträge werden gemeldet.
  - Handshake ohne Schlüsseltausch → nach 5,0 s getrennt; unvollständiger 60.000-Byte-Frame → nach 20,0 s getrennt; langsamer, vollständiger Verkehr (30 s) bleibt verbunden; 5.000/4.000-Byte-Frames in Handshake-/Auth-Phase sofort getrennt; 10 Null-Header erlaubt, 5.000 → getrennt.
  - Paket-Flut 3.000 Pakete auf einmal → getrennt (1 Logzeile); 250 Pakete/s über 10 s erlaubt; 360 KB in einem Schub → getrennt. Im Spiel: 600 Bewegungs-/Angriffspakete auf einmal und 120 Pakete/s über 8 s → Verbindung bleibt.
  - P2P: Verbindung von fremder Adresse zum P2P-Port abgewiesen (1 Logzeile bei 2 Versuchen), Spielport von derselben Adresse erreichbar; Kerne 1–3 verbunden, Warp Kern 1 → 2 → 1 (`flow2b`) exakt am Ziel.
  - Admin: `IS_SERVER_UP` von überall (auch ohne `\n`), `USER_COUNT`/`DELETE_AWARDID`/richtiges Passwort von fremder Adresse → `UNKNOWN` + Trennung; von `ADMINPAGE_IP`: `USER_COUNT` ok, falsches Passwort → Folgebefehl ignoriert, richtiges Passwort → `EVENT`-Befehl ausgeführt; Passwort in keinem Log.
  - Quest: `new_quest_lv75` Antwort 6 von 5 und 200 → letzte Option, **kein** Lua-Fehler (vorher Lua-Fehler `[2c-10]`), reguläre Antwort ohne Logzeile.
  - Login: 10 Fehlversuche → `BLOCK` (auch für das richtige Passwort), andere Adresse meldet sich normal an; 50 `LOGIN3` bzw. 50 `LOGIN2` in einem Schub → je 1 DB-Abfrage; falsche Login-Keys → `BLOCK`.
  - Regression: `flow2b` (Login, Warp über 3 Kerne), `actions.py` 65 GM-Befehle ohne Framing-Fehler, Probe-Modus des Testclients, Fuzzing aller Phasen (~68.000 Pakete): Server stabil.
  - ASan/UBSan: keine Speicher- oder UB-Fehler; nur die bekannten Leak-Berichte beim Beenden (`[4a-05]`, Größenordnung unverändert, keine Fundstelle im neuen Code). Herunterfahren per SIGTERM sauber (`thecore_destroy` in allen Kernen). Release-Build: Kurzlauf (Warp, Admin, Quest, Paket-Flut, P2P – 23/23) sauber; `ss`: DB nur `127.0.0.1:9000`.
- **Offene Punkte / Entscheidungen Projektinhaber:** `[2d-05]` echte Passwörter setzen (SQL, `ADMINPAGE_PASSWORD` ist kürzer als 16 Zeichen – Startwarnung); `[2d-12]` Admin-Schnittstelle unverschlüsselt / `DELETE_AWARDID` nur per IP; `[2d-13]` Mehr-Rechner-Betrieb: `P2P_ALLOW_IP` eintragen, optional Peer-Geheimnis; `[2d-14]` Leerlauf in Auth-Phase; `[2d-15]` Betrieb hinter Proxy; `[2a-13]` `parse_token` (neu, 2a). `[2a-12]` (Formatstrings) unverändert offen. Windows-/FreeBSD-Build hier nicht baubar: `net_guard.cpp` hat für die Adressliste einen Windows-Zweig (`gethostbyname`), sonst nur portable Aufrufe.
- **Hinweis:** Testskript `/tmp/tc/t2d.py` liegt nur in der Arbeitsumgebung. Die Testfigur `KiTest` hat dadurch geleertes Inventar (`/ipurge`) und das Event-Flag `kitest_2d` = 0 in der lokalen Testdatenbank.

## Schritt 3a — Compiler-Toolset & C++-Standard

- **Durchgang / Zeit:** 1 · 14.12.2026, ca. 14:55–16:20 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 · Build, Toolchain & ABI Migration Engineer
- **Branch-Prüfung vorher/nachher:** beide Repos auf `ki`, sauber; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`).
- **Commits (`src`):** `24493db` (Standard, Warnstufe, Zeichensatz, VLA), `789edcf` (CI `[3a-01]`), `1f50eab` (libsodium unter FreeBSD, MSVC-Warnschalter), `3136025` (CI: Warnungszählung MSVC), `5b860c9` (`<cmath>` in `char_state.cpp`), `a6971bb` (CI: `gmake -k`); Doku-Commit in beiden Repos. Client-Repos nicht verändert.
- **Änderungen (Details: `TODO.md` Schritt 3a, `STRUKTUR.md` Kap. 2 und 6):**
  - `[3a-04]` **C++23 / C23** wie Client (`CMAKE_CXX_STANDARD 23`, `CMAKE_C_STANDARD 23`, beide `REQUIRED`), CMake-Mindestversion 3.15 → 3.21. Ausnahme, eng begrenzt und kommentiert: MariaDB Connector/C 3.4.5 als C17 (`[3a-06]`: K&R-Definitionen der eingebetteten zlib, `typedef char bool`).
  - Standardkonformität: einzige Nicht-Standard-Konstruktion im eigenen Code (VLA in `SECTREE_MANAGER::LoadAttribute`, `-Wvla-cxx-extension`; unter MSVC war es `new[]`) → `std::vector<BYTE>` gleicher Größe, die vier `#ifdef _MSC_VER`-Freigaben entfallen.
  - `[3a-09]` FreeBSD-Build repariert (war auch auf `main` defekt, die CI lief dort nie): `HAVE_SYS_RANDOM_H` für libsodium (`getrandom()` ohne Deklaration), `#include <cmath>` für `std::isfinite` (libc++).
  - `[3a-05]` Warnstufe nur für eigene Targets: `-Wall -Wextra -Wno-unused-parameter -Winvalid-utf8` bzw. `/W4 /wd4100 /wd4996`.
  - `[3a-03]` Zeichensatz: Befund korrigiert – alle Quelltexte sind bereits UTF-8 (0 von 430 Dateien ungültig, 192 mit koreanischem Text in UTF-8). `-finput-charset=UTF-8` für GCC und clang, `/utf-8` bei MSVC auch für C.
  - `[3a-01]` CI: Trigger `main`/`ki` + `workflow_dispatch`, nur Leserechte; FreeBSD-Job mit `llvm23`, neuer Windows-/MSVC-Job; beide zeigen Versionen, Sprachstandard und Warnungen je Kategorie im Log.
- **Bewusst behalten / nicht geändert:** GNU-Erweiterungen (`gnu++23`/`gnu23`, `[3a-10]`); Warnungen des eigenen Codes nur gezählt und bewertet, keine Code-Bereinigung (`[3a-08]`); Fehlerkandidaten aus den Warnungen als neue Einträge `[2a-14]`, `[2b-10]`, `[2b-11]`, `[2c-12]`, `[4a-06]` (Regel 4: nicht in 3a gemischt); Bibliotheksversionen unverändert (→ `[3b-05]`, `[3b-06]`); `[2a-12]`/`[2a-13]` unberührt.
- **Client-Abgleich-Status:** Sprachstandard jetzt gleich (C++23/C23), Windows-Toolchain gleich (MSVC 19.52, VS 2026, v145, CMake 4.5 wie in der Client-CI). Kein Client-Gegenstück nötig: keine Änderung an Paketen, Strukturen, Konstanten oder gemeinsamen Bibliotheken.
- **Verifikation:**
  - **Tatsächlich festgestellte Versionen:** lokal Ubuntu 24.04, CMake 3.28.3, clang 18.1.3 und clang 20.1.2 (aus Ubuntu-Paketen nachinstalliert; clang 23 lokal nicht beziehbar → `[3a-12]`). FreeBSD-CI: **FreeBSD 15.2-RELEASE** (nicht 15.1), Basissystem-clang 21.1.8, Build mit **clang 23.1.7** (`/usr/local/llvm23/bin/clang`, Paket `llvm23-23.1.7`), CMake 3.31.12. Windows-CI: Visual Studio 18 2026, **MSVC 19.52.37029.0**, Toolset v145 (239×), CMake 4.5.0, `LanguageStandard` 32× `stdcpp23`, `LanguageStandard_C` 12× `stdclatest` + 24× `stdc17` (MariaDB).
  - **Build aller Targets** (`game`, `db`, `qc`, `libgame`, `libpoly`, `libsql`, `libthecore`, `liblua`, Vendor-Libs; 458 Schritte) fehlerfrei: lokal clang 18 (RelWithDebInfo, frisch), clang 18 ASan/UBSan (Debug), clang 20 (frisch), clang 20 + libc++ (FreeBSD-Näherung); CI-Lauf `49314137194` (`a6971bb`): **FreeBSD/clang 23 grün** (`db`, `game`, `qc` gebaut, 0 Fehler) und **Windows/MSVC grün**. Vorherige Läufe `49309687495` und `49312403986` zeigten die beiden FreeBSD-Fehler aus `[3a-09]`.
  - Warnungsvergleich clang 18, C++20 (vorher) gegen C++23 (nachher), gleiche Schalter: identische eindeutige Warnungen bis auf die entfernte VLA-Warnung. Bestand: `[3a-08]`.
  - **Quest-Compiler:** `make.py` in Kopien von `share/locale/english/quest` mit `qc` vom Stand vor 3a (`7625320`) und neuem `qc`: Ausgaben identisch, `object/` byteweise identisch (9.592 Dateien, 2.343.509 Byte).
  - **Laufzeit (Release-Build):** `db`, `auth`, Kanal 1 Kern 1–3 gegen MariaDB: `flow2b` (Login, Warp über 3 Kerne, exakt am Ziel), `actions.py` (65 GM-Befehle, keine Framing-Fehler, 28 Pakettypen), `t2d.py all` **51/51 OK**; syserr nur die vom Test erzwungenen Meldungen; Herunterfahren sauber. Nach dem letzten Code-Commit erneut `flow2b` + `actions.py` ohne Befund.
  - **Laufzeit (ASan/UBSan-Build):** `flow2b`, `actions.py`, `t2d.py all` 51/51 OK; **keine** ASan-/UBSan-Fehler, nur die bekannten Leak-Berichte beim Beenden (`[4a-05]`, Kern 1 ~41,7 MB / 48.911 Allokationen, `auth` ~13,7 KB, `db` ~55,9 KB – Größenordnung wie zuvor).
  - libsodium-Änderung unter Linux: Maschinencode der beiden `randombytes`-Objekte vor/nach identisch (objdump-Vergleich).
- **Offene Punkte / Entscheidungen Projektinhaber:** `[3a-07]` Push startet keinen CI-Lauf (CI derzeit manuell per „Run workflow“); `[3a-06]`/`[3b-05]` MariaDB-Connector C17; `[3a-08]` Warnungsbestand; `[3a-11]` `OS_WINDOWS`-Makrokollision (MSVC); neue Fehlerkandidaten `[2a-14]`, `[2b-10]`, `[2b-11]`, `[2c-12]`, `[4a-06]`. Die Windows-Binaries wurden nur gebaut, nicht gestartet.

## Schritt 3b — Gemeinsame Hilfs- & Systembibliotheken

- **Durchgang / Zeit:** 1 · 14.12.2026, ca. 16:05–17:05, fortgesetzt ca. 19:40–20:00 (Europe/Berlin; Unterbrechung durch Nutzungslimit)
- **Modell / Rolle:** Claude Opus 5.5 · Build, Toolchain & ABI Migration Engineer
- **Branch-Prüfung vorher/nachher:** beide Repos auf `ki`, sauber; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nicht verändert.
- **Commits (`src`):** `e3cb10f` (libsodium 1.0.22 + Wrapper, 129 Dateien), `22ce2a2` (spdlog 1.17.0), `b8ef0dc` (MariaDB Connector/C 3.4.12, C23), `222b28d` (Standard-Build-Typ); Doku-Commit in beiden Repos.
- **Versionen vorher → nachher** (Upstream geprüft per `git ls-remote` der offiziellen Repos und Release-Notizen; Quellen ausschließlich offizielle Tags):

  | Bibliothek | vorher | nachher | Quelle | Client |
  |---|---|---|---|---|
  | libsodium | 1.0.20 | **1.0.22** | Tag `1.0.22-RELEASE` (`jedisct1/libsodium`, `77e1ce5`) | 1.0.22 – Quellbaum identisch |
  | spdlog | 1.15.3 | **1.17.0** (fmt 12.1.0) | Tag `v1.17.0` (`gabime/spdlog`) | – |
  | MariaDB Connector/C | 3.4.5 (zlib 1.2.13) | **3.4.12** (zlib 1.3.1) | Tag `v3.4.12` (`mariadb-corporation/mariadb-connector-c`), Release 10.12.2026 | – |
  | LZO | minilzo 2.10 | unverändert | = `lzo-2.10.tar.gz` (byteweise) | LZO 2.10 – gleich |
  | stb_image / _write | 2.30 / 1.16 | unverändert | – | gleich (Upstream 2.34/1.19 → `[3b-09]`) |
  | XoshiroCpp | – | unverändert | = Upstream (keine Releases) | – |

- **Änderungen (Details: `TODO.md` Schritt 3b, `STRUKTUR.md` Kap. 2 und 6):**
  - `[3b-04]` drei Vendor-Bäume durch die unveränderten Upstream-Tags ersetzt; eigener Code brauchte **keine** Anpassung (API-kompatibel).
  - `[3b-06]` libsodium-Wrapper bildet für clang/GCC die `configure.ac`-Prüfungen nach (`CONFIGURED=1`, `TLS`, `HAVE_PTHREAD`, Header/Funktionen, `TI_MODE`, `CPUID`, x86-Intrinsics); MSVC zusätzlich `NATIVE_LITTLE_ENDIAN` wie Upstream. Folgen: kein `#warning` mehr, SIMD-Varianten mit Laufzeitauswahl, `sodium_init()` threadsicher.
  - `[3b-05]`/`[3a-06]` C17-Ausnahme für den Connector entfernt – das ganze Projekt ist C23.
  - `[3b-07]` (neu) Standard-Build-Typ `Release` im Haupt-`CMakeLists.txt`, weil spdlog 1.17.0 ihn als Unterprojekt nicht mehr erzwingt (sonst wären `cmake ..`-Builds wie in README/FreeBSD-CI unoptimiert mit aktiven `assert()`).
- **Bewusst behalten:** `DEFAULT_SSL_VERIFY_SERVER_CERT OFF` (`[3b-02]`, Probe: mit ON scheitert die Verbindung zu MariaDB ohne TLS); minilzo statt voller LZO (`[3b-08]`); stb 2.30/1.16 wie Client (`[3b-09]`); `[3b-03]` nur als Vorschlag (Argon2id, Upgrade beim Login) – Designänderung mit Migration, Entscheidung Projektinhaber. Andere Schritte (`[2a-12]`, `[2a-13]`, `[2a-14]`, `[2b-10]`, `[2b-11]`, `[2c-12]`, `[4a-06]`, `[3a-08]`) nicht angefasst.
- **Client-Abgleich-Status:** libsodium und LZO jetzt versionsgleich mit dem Client, keine Paket-/Struktur-/Formatänderung → kein Client-Eingriff nötig. Optionale Gegenstücke im Client: `[3b-10]` (`NATIVE_LITTLE_ENDIAN` im MSVC-Wrapper, nur Leistung), `[3b-09]` (stb gemeinsam aktualisieren).
- **Verifikation:**
  - **Build:** lokal fehlerfrei (480 Schritte): clang 18 RelWithDebInfo, clang 18 ASan/UBSan, frisch konfiguriert clang 18 (ohne Build-Typ → `Release`, `-O3 -DNDEBUG` wie vor 3b), clang 20 + libc++ (FreeBSD-Näherung). Vendor-Warnungen lokal 0. **CI-Lauf `49327993033` (`222b28d`): FreeBSD/clang 23.1.7 grün und Windows/MSVC grün**; Vendor-Warnungen FreeBSD 370 → 0, MSVC nur 2× C4005 (`[3a-11]`); Warnungen eigener Code unverändert (clang 23: 167 eindeutige wie in 3a; MSVC 489, vorher 490 inkl. libsodium-C4319). Vorlauf `49325665514` (`b8ef0dc`) ebenfalls grün, zeigte aber den Build-Typ-Effekt → `[3b-07]`.
  - **Verschlüsselung:** Known-Answer-Test mit dem echten `SecureCipher.cpp` (feste Seeds/Nonces: `crypto_kx`-Schlüssel beider Seiten, Challenge-HMAC, AEAD-Token, 71.415 Byte Stromverschlüsselung in Paketgrößen 1–65.535 über Blockgrenzen, Zähler > 2³² Blöcke, Grundfunktionen) gegen libsodium 1.0.20 (alt) und 1.0.22 (neu): **Ausgaben byteweise identisch** (einzige Differenz: Versionszeile). Alle 101 Upstream-Tests `test/default` gegen die neue Bibliothek fehlerfrei. Live: Handshake/Sitzungen des Testclients (nutzt unabhängig die System-libsodium 1.0.18) in allen Suiten.
  - **Kompression:** 1.675 Dateien – Server-minilzo und Client-LZO 2.10 erzeugen byteweise gleiche `lzo1x_1`-Ausgabe; Kreuz-Entpacken (auch Client-`lzo1x_999`) fehlerfrei.
  - **Laufzeit Release** (`db`, `auth`, Kanal 1 Kern 1–3 gegen MariaDB 10.11): `flow2b` (Warp 1→2→1 exakt), `actions.py` (65 GM-Befehle, keine Framing-Fehler, 28 Pakettypen), `t2d.py all` **51/51 OK**; Speichern/Laden: Level 33 + Position nach Herunterfahren in der DB, beim nächsten Login von dort geladen. Zusätzlich Kurzlauf mit dem `Release`-Build ohne Build-Typ-Angabe.
  - **Laufzeit ASan/UBSan:** `flow2b`, `actions.py`, `t2d.py all` 51/51, Fuzzing Handshake/Login/Spiel (~20.700 Pakete), Level 34 gespeichert; **keine** ASan-/UBSan-Fehler, nur die bekannten Leak-Berichte beim Beenden (Kern 1 ~41,7 MB / 48.902 Allokationen wie in 3a; Connector-Ergebnis-Sets → `[4b-02]`).
  - **Logging/syserr:** Zeilenformat von `syslog`/`syserr` in allen Dateien unverändert (Regex-Prüfung, Vergleich mit Läufen der Binaries vor 3b); keine neuen SQL-/Connector-/TLS-Meldungen. syserr nach `actions.py` mit alten und neuen Binaries identisch; die DB-Meldungen „Recv failed“ beim Herunterfahren treten auch mit den alten Binaries auf. Herunterfahren sauber.
  - **Quest-Compiler:** `make.py` mit altem (`608d425`) und neuem `qc`: `object/` byteweise identisch (9.592 Dateien, 2.343.509 Byte).
- **Offene Punkte / Entscheidungen Projektinhaber:** `[3b-03]` Passwort-Hashing (Vorschlag in TODO); `[3b-02]` TLS zur Datenbank nur bei entfernter DB relevant; `[3b-09]` stb gemeinsam mit dem Client; `[3b-10]` optionales Client-Gegenstück; `[3a-07]` CI weiter nur manuell. Windows-Binaries nur gebaut, nicht gestartet.
- **Hinweis:** Testprogramme (`/tmp/kat3b`: KAT, LZO-Abgleich, TLS-Probe, `/tmp/tc/save3b.py`) liegen nur in der Arbeitsumgebung. Für die TLS-Probe wurde ein temporärer DB-Benutzer angelegt und wieder gelöscht. Die Testfigur `KiTest` steht wieder auf Level 30.

## Schritt 3c — Lua-/Skript-Runtime & Bindings

- **Durchgang / Zeit:** 1 · 14.12.2026, ca. 20:20–22:40 (Europe/Berlin; Unterbrechung durch Neustart der Sitzung gegen 22:18)
- **Modell / Rolle:** Claude Opus 5.5 · Build, Toolchain & ABI Migration Engineer
- **Branch-Prüfung vorher/nachher:** beide Repos auf `ki`, sauber; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nicht verändert.
- **Commits:** `src@b4fb694` (Lua 5.5.1, C-API, `qc`, Kompatibilitätsschicht; 115 Dateien), `srv@120c94f` (`questlib.lua`, `guild_manage.quest`, `quest_functions`, `translate_fr.lua`; 4 Dateien); Doku-Commit in beiden Repos.
- **Version vorher → nachher:** Lua **5.0.3** (2006, von Ymir verändert) → **5.5.1** (neueste stabile Version laut lua.org, geprüft 14.12.2026: Download-Liste `lua-5.5.1.tar.gz` 24.07.2026, Versionsseite 03.08.2026; 5.4.9 = letzte 5.4). Quelle: offizielles Git-Mirror `lua/lua`, Tag `v5.5.1`, Commit `7579fc9d7ed9…`, alle 59 Dateien byteweise wie im Tag (www.lua.org war aus der Arbeitsumgebung gesperrt, `[3c-10]`). LuaJIT verworfen (5.1-Semantik, Quelle nicht von lua.org/`lua/lua`, kein CMake/MSVC-Build). 5.5 statt 5.4: zusätzliche Inkompatibilitäten treffen den Bestand nicht (`[3c-01]`).
- **Vorgehen (Inventur zuerst):** C-API-Aufrufe in `game`/`qc` (u. a. `lua_open`, `luaopen_*`, `lua_dofile` 6×, `lua_dobuffer` 3×, `lua_setgcthreshold`, `lua_ref`/`lua_unref`, `luaL_getn` 2×, `luaL_reg` 27×, `lua_resume`/`lua_yield`, `lua_pushnumber` 336×, `lua_tostring` 190×; `qc` nutzte die Lua-Interna `llex`/`lzio`/`lstring`); 5.0-Sprachmittel in 239 aktiven Quests + Bibliotheken (`[3c-04]`); Unterschied der eingebetteten 5.0.3 zum Original: Ymir-Lexer (`[3c-03]`). Danach Zielwahl, Umsetzung, Vergleich alt/neu auf allen Ebenen.
- **Änderungen (Details: `TODO.md` Schritt 3c, `STRUKTUR.md` Kap. 2 und 4.8):**
  - `src/liblua`: unverändertes Lua 5.5.1, CMake mit `LUA_USE_POSIX` (Unix), ohne Zusatzwarnungen wie bisher.
  - `qc`: eigener Lexer `qc_lexer.*` (Port des Ymir-Lexers: `quest`/`state`/`when`/`with`, `begin`, `!=`, `!`, Zwei-Byte-Regel) → Ausgabe Standard-Lua (`do` statt `begin`; Strings mit demselben Laufzeitwert wie unter der alten Doppel-Dekodierung); `check_syntax` mit dem 5.5-Parser.
  - `game`: C-API 5.5 (`luaL_newstate`, `luaL_requiref`, `luaL_ref`/`luaL_unref`, `lua_gc(LUA_GCCOLLECT)`, `luaL_Reg`, `lua_resume(co, L, n, &nres)` mit `LUA_YIELD`/`LUA_OK`, Entfernen der yield-Werte vor dem Fortsetzen); `lua_incl.h` `m2lua_pushnumber`/`m2lua_tostring`/`m2lua_getn`/`m2lua_dofile`/`m2lua_dobuffer` (Zahlen- und Ladeverhalten wie 5.0); `questlua_compat.cpp` öffnet die Bibliotheken wie 5.0 und lädt die Kompatibilitätsschicht vor `settings.lua`.
  - `[3c-09]` `RunState` robust bei unbekanntem yield; `luaL_typename`; `BuildStateIndexToName` trägt nicht mehr während `lua_next` ein (fehlende Zustandsnamen, unter 5.5 zufällig).
  - Quests/Bibliotheken (`srv`): `questlib.lua` (`!=` → `~=` 3×, `select` mit `table.pack`, `color256` mit `tostring50`), `guild_manage.quest` (`tostring50`), `quest_functions` (+`tostring50`), `translate_fr.lua` (`\.` → `.`).
- **Bewusst behalten:** `io`/`os`/`debug` im Quest-Zustand wie unter 5.0 (`[3c-06]`, Härtung später); nicht nachgebildete 5.5-Unterschiede ohne Wirkung auf den Bestand (`[3c-07]`); Quest-Inhalte unverändert außer den zwingenden Stellen (`[F-06]`, `[F-07]` unberührt). Andere Schritte (`[2a-12]`–`[2a-14]`, `[2b-10]`, `[2b-11]`, `[2c-08]`, `[2c-09]`, `[2c-11]`, `[2c-12]`, `[3a-08]`, `[4a-*]`, `[4b-02]`) nicht angefasst; neu eingetragen: `[2c-13]` (Timer-UB, UBSan), `[3c-11]` (inaktive Quest `event_mob_invasion`).
- **Client-Abgleich-Status:** Der Client enthält kein Lua (Python 3.14 für die Oberfläche) – kein Gegenstück nötig. Die an den Client gesendeten Quest-Texte (`[COLOR r;…]`, Zahlen in Dialogen) sind byteweise gleich geblieben (NPC-Dialogvergleich alt/neu).
- **Verifikation:**
  - **Build:** lokal fehlerfrei: clang 18 RelWithDebInfo (frisch, 486 Schritte), clang 18 ASan/UBSan (Debug), clang 20 + libc++ (FreeBSD-Näherung, `-std=gnu++23`/`gnu23`). Warnungen eigener Code clang 18 frisch: **157 eindeutige wie vor 3c** (identisch bis auf zwei verschobene Zeilennummern in `qc.cpp`), 0 aus `liblua` und den neuen Dateien. **CI-Lauf `49390786598` (`b4fb694`): FreeBSD 15.2 / clang 23.1.7 grün** (`db`, `game`, `qc`; Build-Typ Release; Warnungen eigener Code: dieselben 169 eindeutigen Zeilen wie im 3b-Lauf `49327993033`, keine aus `liblua`) **und Windows / MSVC 19.52 grün** (`qc.exe`, `db.exe`, `game.exe`; Warnungen 3 weniger als in 3b (489 → 486 eindeutige) – 2× C4267 in `BlueDragon_Binder.cpp`, 1× C4459 in `qc.cpp` entfallen –, keine neue, keine aus Lua 5.5).
  - **Quest-Compiler:** `make.py` (Python 3) mit altem `qc` (Stand `1b62f72`) und neuem `qc` in Kopien des Quest-Ordners: beide 239 Quests ohne Fehler, je **9.592 Dateien**; Compiler-Ausgabe (stdout) gleich bis auf `begin`/`do`. Unterschiede in `object/`: **35 Dateien** – 32 nur `begin` → `do`, 3 (`guild_man1–3/chat/guild_manage.start.0.script`) durch die Quelländerung `tostring50`. Syntaxprüfung mit Lua 5.5 (wie `luac -p`, `[3c-10]`): alle 9.592 Objektdateien (1.477 `.arg` als `return <arg>`) und alle 22 `.lua`-Dateien **0 Fehler**; die alten Objekte hätten unter 5.5 **32 Fehler** (`'do' expected near 'begin'`). Die 6 inaktiven Saison-Quests übersetzen ebenfalls; `event_mob_invasion` scheitert mit altem und neuem `qc` gleich (`[3c-11]`).
  - **Werte der Bibliotheken:** `settings.lua` (+ `BlueDragon.lua`, `GFquestlib.lua`), `questlib.lua`, `translate.lua`, `locale.lua`, `oxquiz.lua` unter der alten Lua 5.0.3 (aus den alten Quellen gebaut) und unter 5.5.1 + Kompatibilitätsschicht geladen, alle globalen Werte rekursiv byteweise verglichen (15.513 Einträge inkl. aller Strings und der Aufrufe beim Laden): **identisch** (einziger Unterschied: `select` ist in 5.5 schon eingebaut, Artefakt des Vergleichs). Ebenso alle 14 `translate_<xx>.lua` und `oxquiz_germany.lua`: 0 Unterschiede.
  - **Kompatibilitätsschicht:** gleiche Prüfskript-Ausgabe unter 5.0 und 5.5 (`string.format` mit `%d`/`%s`/`%x`/`%c` auf Bruchzahlen, `table.getn` mit `n`/Lücken, `foreach`/`foreachi` mit Abbruch, `math.mod` inkl. Divisor 0, `unpack`, `math.random` mit Bruchgrenzen, Zahlentext); einzige Abweichung: Trefferzahl von `string.gsub` (`[3c-07]`).
  - **Laufzeit Release** (`db`, `auth`, Kanal 1 Kern 1–3, MariaDB 10.11; gleiche Testreihe einmal mit den Binaries **vor** 3c + alten Objekten und einmal **nach** 3c, Datenbank vor jedem Lauf auf denselben Stand zurückgesetzt): Start: **239 Zustandsdateien** `returns 0`, `settings.lua`/`questlib.lua`/`translate.lua`/`locale.lua` `returns 0`, syserr nur `pid_init`. **NPC-Klick auf alle 181 Quest-NPCs** (90 Menüs): alle empfangenen Dialogtexte alt/neu **identisch** (einzige Abweichung: welche der unzuverlässig erscheinenden NPCs 20047–20052 beim Spawn nicht erkannt wurde – keiner davon zeigte in irgendeinem Lauf einen Quest-Dialog, Einzelnachtest gleich); syserr in beiden Läufen dieselben 3 bekannten Zeilen (`[2c-11]`). Level-Sweep 1–120 + Relog: 0 syserr. `q2c` (7 Szenarien mit Auswahl, Eingabe, `wait`, Item-Benutzung, Bestenliste): Ausgabe alt/neu identisch, 0 syserr. Neues Szenario `q3c` (`main_quest_flame_lv101`): Quest-Flag übersteht Relog, Quest-Knopf zeigt „Wait another 3 hrs. 25 min.“ (`math.mod` auf `/`-Ergebnis + `%d` – ohne Kompatibilitätsschicht Lua-Fehler), `login`-Timer feuert und setzt `state3_1` – alt/neu identisch. `flow2b` (Warp über 3 Kerne), `actions.py` (65 GM-Befehle, 0 Framing-Fehler), `t2d.py all` **51/51 OK**. syserr aller Prozesse nach dem Lauf alt/neu (ohne Zeitstempel) **gleich**; einzige zusätzliche Zeile stammt vom Testskript (`wrong QUEST_WAIT request` nach `[DONE]`, im alten Lauf ebenso).
  - **Laufzeit ASan/UBSan:** dieselbe Testreihe: Dialogtexte wie Release, `t2d` 51/51, **keine** ASan-Fehler; Leak-Berichte nur beim Beenden wie bisher (`[4a-05]`, Kern 1 41,7 MB / 48.923 Allokationen, `auth` 15,5 KB, `db` 57 KB), keine Lua-Allokation darunter. UBSan meldete einmal `questevent.cpp:109` (Timer mit negativer Restzeit nach dem Aufräumen des Testskripts – Code unverändert seit vor 3c → `[2c-13]`); im selben Lauf zeigte `/getqf` „(null)“ als Zustandsname → Ursache `BuildStateIndexToName` gefunden und behoben (`[3c-09]`), Nachtest ohne Befund.
  - **Endlauf mit den Binaries von `b4fb694`** (komplette Testreihe erneut, Release und ASan/UBSan, DB jeweils zurückgesetzt): Start 239/239 Zustandsdateien und alle Bibliotheken `returns 0`; NPC-Dialogtexte identisch mit dem Lauf vor 3c; Level-Sweep 0 syserr; `q2c` identisch; `q3c` wie oben; `actions.py` 0 Framing-Fehler; `t2d.py all` **51/51 OK**; syserr aller Prozesse wie vor 3c (plus die Testskript-Zeile). ASan/UBSan: **0 Laufzeitfehler, 0 ASan-Fehler**, nur Leak-Berichte beim Beenden (Kern 1 41,7 MB / 48.919, Kern 2 45,2 MB, Kern 3 40,1 MB, `auth` 15,6 KB, `db` 57,3 KB; keine Lua-Allokationen).
- **Offene Punkte / Entscheidungen Projektinhaber:** ⚠️ `[3c-05]` vorkompilierte `qc`/`qc.exe` ersetzen (sonst laden 32 Objektdateien nicht); `[3c-06]` `io`/`os`/`debug` im Quest-Zustand einschränken?; `[3c-10]` optional Tarball-Prüfung; `[3c-11]` `event_mob_invasion`; `[2c-13]` Timer-Grenzen. Windows-Binaries nur gebaut, nicht gestartet.
- **Hinweis:** Prüfwerkzeuge (`/tmp/3c/tools`: Lib-Wertevergleich, Syntaxprüfung, Kompatibilitätstest, NPC-Dialogaufzeichnung, `q3c.py`, Testreihe) liegen nur in der Arbeitsumgebung. Die Testdatenbank wurde vor jedem Lauf auf den Stand vor 3c zurückgesetzt.

## Schritt 3d — Server-spezifische Dependencies, DB-/Netzwerk-Module

- **Durchgang / Zeit:** 1 · 15.12.2026, ca. 05:30–08:15 (Europe/Berlin; mehrere Neustarts der Arbeitsumgebung, laufende Tests/Server wurden dabei beendet und neu angesetzt)
- **Modell / Rolle:** Claude Opus 5.5 · Build, Toolchain & ABI Migration Engineer
- **Branch-Prüfung vorher/nachher:** beide Repos auf `ki`, sauber; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nicht verändert. Kein `git stash`/`reset`.
- **Commits:** `src@682e061` (Systembibliotheken, OpenSSL-Prüfung, PARSEC; 5 Dateien), `src@7105a47` (CI: `NEEDED` der FreeBSD-Binaries), `srv@4bfb829` (`find_map.py` Python 3, `qc` ausführbar); Doku-Commit in beiden Repos (inkl. README-Korrekturen, `srv:sql/Readme.txt`, Entwurf `srv:sql/migration/3d_engine_innodb_VORSCHLAG.sql`).
- **Inventur (`[3d-01]`, Tabelle `STRUKTUR.md` Kap. 2.1):** Nach 3a–3c blieben als Abhängigkeiten: CMake ≥ 3.21, Threads, `libm`, **OpenSSL** (vom Connector für TLS/Anmelde-Plugins benutzt, auf FreeBSD im Basissystem), FreeBSD-`libmd` (ungenutzt), Windows `ws2_32`/Schannel-Bibliotheken, der **MariaDB-Server** und **Python** für die Werkzeuge. Keine weiteren Fremdbibliotheken im Baum (stb, XoshiroCpp, minilzo → 3b).
- **Versionen vorher → nachher / geprüft** (Quellen: endoflife.date und mariadb.org für MariaDB, FreshPorts für FreeBSD-Pakete, python.org für Python, CI-Logs für Toolchain/OpenSSL):

  | Abhängigkeit | vorher (Doku/Build) | nachher / Empfehlung | Nachweis |
  |---|---|---|---|
  | MariaDB-Server | „11.8 empfohlen“, getestet 10.11; `sql/Readme.txt`: 10.6; Windows-Anleitung: 12.1 | **11.8 LTS oder 12.3 LTS** (12.3.4 vom 13.11.2026 = neueste LTS); getestet **12.3.4** und 10.11 | Tag `mariadb-12.3.4` (`github.com/MariaDB/server`, Commit `e4549ea`) lokal gebaut |
  | Python | „Python 3“ | **≥ 3.11** (Minimum 3.8); aktuell 3.15.1 | getestet 3.11.18 / 3.12.3 / 3.13.18 / 3.14.6 / 3.15.0b4 |
  | OpenSSL (Unix) | implizit, README „ohne externe Abhängigkeiten“ | Pflicht, geprüft; FreeBSD 3.5.9 (Basis), Linux 3.0.13 | CI `49481290486`, lokal |
  | Connector-Plugins | `parsec` DYNAMIC (nicht vorhanden) | `parsec` STATIC | `[3d-04]` |
  | Threads / libmd | `pthread` fest, `md` (FreeBSD) | `Threads::Threads`, ohne `libmd` | `[3d-02]` |
  | FreeBSD / Windows | 15.2 + `llvm23` / VS 2026 v145 (3a) | unverändert; `mariadb118-server` 11.8.10, `mariadb123-server` 12.3.4 als Pakete für 15 | CI, FreshPorts |
  | CMake | ≥ 3.21 | unverändert | CI 3.31.12 / 4.5.0 |

- **Änderungen (Details: `TODO.md` Schritt 3d):**
  - `[3d-02]` `find_package(Threads REQUIRED)` + `Threads::Threads` statt `pthread`; `libmd` entfernt (kein Aufrufer); `qc` linkt nur `liblua`; toter `MARIADB_INCLUDE_DIR`-Eintrag weg; CI listet `NEEDED`.
  - `[3d-03]` Frühe, klare OpenSSL-Prüfung in `vendor/CMakeLists.txt` (vorher Abbruch erst beim Kompilieren; `WITH_SSL=OFF` lehnt Connector/C 3.4.12 selbst ab).
  - `[3d-04]` PARSEC-Plugin fest eingebaut (DB-Benutzer mit `IDENTIFIED VIA parsec` jetzt erreichbar).
  - `[3d-06]` `srv:share/locale/english/map/find_map.py` von Python 2 portiert (war unter Python 3 ein Syntaxfehler und las den falschen Pfad).
  - `[3d-07]` `srv:share/locale/english/quest/qc` mit Ausführungsrecht im Repo (Inhalt gleich; `make.py` brach nach frischem Clone ab).
  - Doku: `src:README.md` (Anforderungen, C++23/C23 statt „C++20/C17“ in der Visual-Studio-Anleitung, MariaDB-LTS-Pakete), `srv:README.md` (Versionen), `srv:sql/Readme.txt` (warum `NO_ENGINE_SUBSTITUTION`, Upgrade, getestete Minimal-Rechte inkl. `hotbackup`), `db.md`, `STRUKTUR.md` Kap. 2/2.1.
- **Bewusst nicht geändert:** Schema-Dateien (Engines/Zeichensätze) – nur Vorschlag + Entwurf `[3d-09]` (Teil A getestet, Teil B braucht Code-Änderung wegen `INSERT DELAYED`, Teil C Zeichensätze bewusst nicht); `perms.py` (`[3d-11]`, Entscheidung Projektinhaber); `buildtool/Utils.cmake` (`[3d-12]`); Vendor-Code unverändert; `MYSQL_OPT_RECONNECT`, Verbindungszeichensatz, `mysql_old_password`-Registrierung (`[3d-13]`). Gefundene Fehler anderer Schritte nur eingetragen: `[2b-12]` (`loginlog2.is_gm`, Proto-Spiegel), `[5c-02]`. Nicht angefasst: `[2a-12]`, `[2a-13]`, `[2a-14]`, `[2b-10]`, `[2b-11]`, `[2c-12]`, `[2c-13]`, `[3a-08]`, `[3c-06]`, `[4a-*]`, `[4b-02]`.
- **Client-Abgleich-Status:** keine Paket-, Struktur- oder Protokolländerung → kein Client-Gegenstück nötig (`cl:Documents/TODO.md` unverändert). Die Zeichensatz-Frage (`[3d-09]` Teil C) wäre später ein gemeinsames Client+Server-Thema.
- **Verifikation:**
  - **Build:** lokal clang 18 Release + ASan/UBSan, frisch konfiguriert clang 20 + libc++ (FreeBSD-Näherung, `Threads` gefunden, `parsec` statisch), Negativprobe ohne OpenSSL → klare Konfigurationsmeldung. Warnungen eigener Code unverändert (Änderungen betreffen nur das Linken). Nach der letzten CMake-Änderung (`vendor`) waren die Binaries byteweise gleich (kein Neubau nötig).
  - **CI:** `49477194527` (`682e061`) und **`49481290486` (`7105a47`) – FreeBSD/clang 23.1.7 grün, Windows/MSVC 19.52 grün**; Warnungen wie im letzten 3c-Lauf (FreeBSD 168 eindeutige Zeilen, MSVC 486); FreeBSD-Binaries nur mit Basissystem-Bibliotheken (`libssl.so.35`/`libcrypto.so.35` OpenSSL 3.5.9, `libthr`, `libc++` …, kein `libmd`); Windows: TLS Schannel 10.0.26100, `parsec` statisch.
  - **Laufzeit Release, MariaDB 10.11** (volle Testreihe wie 3c: Start Kern 1–3, NPC-Dialog-Aufzeichnung 181 NPCs, `sweep`, `q2c`, `q3c`, `flow2b`, `actions.py`, `t2d.py all`): Quest-Ladeliste und NPC-Aufzeichnung **identisch mit dem 3c-Endlauf**, `t2d` 51/51, Warp 1→2→1 exakt, 65 GM-Befehle ohne Framing-Fehler, syserr-Zeilen je Prozess wie 3c.
  - **MariaDB 12.3.4:** frischer Import aller `srv:sql/*.sql` fehlerfrei (Warnungen nur bekannte Daten, `[2b-12]`); Upgrade einer Kopie der 10.11-Testdatenbank per `mariadb-upgrade` – 57/57 Spieltabellen OK; **volle Testreihe Release und ASan/UBSan** wie oben: `t2d` 51/51, Warp exakt, GM-Befehle ohne Framing-Fehler, Quest-Ladeliste identisch; NPC-Aufzeichnung bis auf zufällige Spawn-Aussetzer einzelner NPCs (20047/20051/20052 – Testwerkzeug, in beiden Richtungen, auch zwischen 3c-Läufen) gleich; **keine** ASan-/UBSan-Fehler, nur die bekannten Leak-Berichte beim Beenden (Kern 1 41,7 MB / 48.920 Allokationen, `[4a-05]`). **Fuzzing** (ASan, 12.3.4) Handshake/Login/Spiel, Seed 41: 39.400 Pakete, alle Prozesse am Leben, keine Fehler.
  - **Strikter `sql_mode` (12.3.4, `[3d-08]`):** Spielabläufe laufen, aber 1.342 abgewiesene Proto-Spiegel-Zeilen und alle `loginlog2`-Einträge fehlen → `NO_ENGINE_SUBSTITUTION` bleibt Pflicht.
  - **Eingeschränkter DB-Benutzer:** nur `SELECT, INSERT, UPDATE, DELETE` (4 Datenbanken) → `db` hängt an `hotbackup`; mit zusätzlich `SELECT` auf `hotbackup` `flow2b`, `actions.py`, `t2d.py` 51/51 ohne SQL-Fehler.
  - **Engine-Entwurf Teil A** auf der 12.3-Kopie: 27 Tabellen → InnoDB, Zeilenzahlen 35/35 gleich, danach `flow2b`, `actions.py`, `t2d.py` 51/51, keine SQL-Fehler.
  - **PARSEC/ed25519:** Testprogramm gegen 12.3.4 – mit neuem Connector beide Verfahren verbunden, mit dem Stand vor 3d „Plugin parsec could not be loaded“.
  - **Frische Installation** in leerem Ordner (`git archive ki`, neue Binaries, neues `qc`): `make.py` mit Python 3.11–3.15b4 → 239 Quests, 9.592 Objektdateien byteweise gleich der 3c-Referenz; `install.py` (3.14) → Verzeichnisse für `db`, `auth`, Kanal 1–4 und 99 mit `CONFIG` und Verknüpfungen; `start.py 1` startet `db`, `auth`, Kanal 1 Kern 1–3 und Kanal 99 sauber (syserr nur Standardzeilen); `flow2b` und `actions.py` fehlerfrei; `stop.py` beendet alle 6 Prozesse, `db` schreibt den Cache wie gewohnt.
- **Offene Punkte / Entscheidungen Projektinhaber:** `[3d-09]` Engine-Umstellung (Teil A freigeben?); `[3d-11]` `perms.py` ersetzen/löschen (nicht ausführen!); MariaDB 11.8 nicht eigens getestet, Windows-Start weiter ungetestet; `[2b-12]` (DB-Logik) für einen späteren Schritt. Alles auch in der Liste „⚑ Zu tun durch den Projektinhaber“.
- **Hinweis:** MariaDB 12.3.4 wurde nur für die Tests aus den offiziellen Quellen gebaut (`/tmp/mdb3d`, ohne `performance_schema` – daher Meldungen zu `sys`-Views beim Upgrade); Docker Hub, `dlm.mariadb.com`/`mirror.mariadb.org` und `releases.astral.sh` waren gesperrt (nicht umgangen); Python 3.14.6/3.15.0b4 lagen bereits im lokalen `uv`-Bestand. Test-DB-Benutzer (`t3d_*`) wieder gelöscht; geänderte Rechte und InnoDB-Umstellung nur auf der Kopie `/tmp/mdb3d/upg`; Standard-Testdatenbank 10.11 (`/tmp/mdb`, Schema unverändert) wieder in Betrieb.

## Einzelauftrag — Entscheidungen des Projektinhabers (15.12.2026)

- **Zeit / Modell:** 15.12.2026, ca. 11:10–11:30 (Europe/Berlin) · Claude Opus 5.5 (Hauptsitzung)
- **Branch-Prüfung:** alle Repos auf `ki`; `main` unverändert (src `ff37302`, srv `baece27`).
- **Commits:** `srv@5b6485d` (Code/SQL), Doku-Commits in beiden Server-Repos; Client nur Doku.
- **Umgesetzt:**
  - `[3d-11]` **`perms.py` ersetzt** durch eine sichere Version: Binaries und `qc` 0750, `share/conf/game.txt`/`db.txt` 0600, Kanal-`CONFIG` 0640, „für alle schreibbar“ bei allen übrigen Dateien entfernt; MariaDBs Datenordner wird nie verändert (`--check-db` meldet nur). `--dry-run`, Root-Warnung, Windows ohne Absturz. In einer Kopie getestet (Ändern, zweiter Lauf 0 Änderungen, DB-Prüfung meldet 0777-Dateien).
  - `[3d-09]` **InnoDB Teil A**: `sql/common.sql` und `sql/player.sql` vollständig InnoDB (35 Tabellen); frischer Import: alle Zeilenzahlen gleich (u. a. `item_proto` 5.743, `mob_proto` 1.334). Laufzeittest gegen die umgestellte Test-DB (Release-Build, db/auth/Kern 1–3): Login/Warp 1→2→1 exakt, 65 GM-Befehle ohne Framing-Fehler, `t2d` 51/51, keine SQL-Fehler. Teil B (`log`) vorgemerkt als `[5c-03]`.
  - `[3d-05]` **MariaDB 12.3 LTS** als Zielversion in README (beide Repos), `sql/Readme.txt`, STRUKTUR und `db.md`.
- **Notiert:** `[F-11]` neue Discord-Integration (Server, Karte, Reich, Level, Gilde, Sitzungsdauer), `[F-12]` Runde Corefixes/Stabilität/Sicherheit; Client: `cl:[F-13]` Partikel-Batching, `cl:[F-14]` PK-Schutzmodus (vorgemerkt, mit Erklärung). Die in 3d genannten Befunde `[2b-12]`, `[5c-02]`, `[3d-12]` bleiben für ihre Schritte vermerkt.

## Schritt 4a — Heap-Allokationen, Lebensdauern & Lua-Referenzen

- **Durchgang / Zeit:** 1 · 15.12.2026, ca. 11:15–16:30 (Europe/Berlin; ein Neustart der Arbeitsumgebung, Release-Messreihe danach in Teilen wiederholt)
- **Modell / Rolle:** Claude Opus 5.5 · Memory & Resource Lifecycle Specialist
- **Branch-Prüfung vorher/nachher:** `m2dev-server-src` und `m2dev-server` auf `ki`, sauber; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nicht verändert. Kein `git stash`/`reset`.
- **Commits:** `src@b018d5f` (Betriebslecks, 6 Dateien), `src@1ba3e7f` (`/reload q`), `src@e7d0511` (Exit-Reste, doppelte Einträge, `[4a-06]`, 10 Dateien), `src@9510214` (Vnum-Range-Liste); Doku-Commit in beiden Server-Repos.
- **Vorgehen:**
  - **Wachstumsmessung** gegen die laufenden Server (`db`, `game_auth`, Kanal 1 Kern 1–3, Test-MariaDB 10.11) mit eigenem Zyklus-Werkzeug: Login/Logout, Warp Kern 1↔2 (Reconnect mit gleichem Schlüssel wie der Client), Quest-Dialoge an 16 Quest-NPCs, Trennen bei offenem Dialog, Trennen nach `LOGIN2`/nach Charakterwahl, Abbruch an der Auth, harter Reconnect (RST). Gemessen: `VmRSS`/`VmHWM`, glibc `malloc_stats()` (belegte Bytes, per `gdb`) und der Lua-Heap (`lua_gc COUNT`, vorher Vollsammlung per `gdb`). Für die vielen Verbindungen nur in der **Laufzeit-Kopie** `CONNECT_LIMIT_EXEMPT_IP: 127.0.0.1` gesetzt (Repo-Standard unverändert; `t2d` lief mit der Originaldatei).
  - **LeakSanitizer im laufenden Betrieb:** kleiner `LD_PRELOAD`-Hook (nur Testumgebung) ruft auf Anforderung `__lsan_do_recoverable_leak_check()` und `__sanitizer_print_memory_profile()` auf; Heap-Profile je Allokations-Stack wurden vor/nach jedem Szenario verglichen. Was mit der Zahl der Durchläufe wuchs → echtes Leck; was nur beim Beenden übrig blieb → Exit-Rest (`[4a-05]`).
- **Behoben – Lecks im Betrieb (Details `TODO.md` Schritt 4a):**
  - `[4a-07]` Spam-Liste: `AccountDB::Process` gab kein Ergebnis frei (`delete` hinter der Schleife) – alle 10 min je Spielprozess Ergebnis + Result-Set (Ursache auch von `[4b-02]`).
  - `[4a-08]` `DESC_MANAGER::MakeRandomKey`: ein Map-Eintrag je Login/Warp, nie entfernt.
  - `[4a-09]` Auth: `CLoginData` je Login nie freigegeben.
  - `[4a-10]` `event_cancel`: abgebrochene Ereignisse samt Info blieben bis zum alten Termin belegt (Pferd 12 min, Ping/Speichern 3 min, Quest-Timer ggf. Stunden) – jetzt sofort frei, nur 32 Byte Queue-Element bleiben (`[5c-04]`).
  - `[4a-11]` Quest-Server-Timer: Name beim Abbruch nie freigegeben (Destruktor der Timer-Infos).
  - `[4a-13]` `db`: Shop-Zwischenspeicher je Start/Neuladen, Objekt-Tabelle beim Neuladen.
  - `[4a-14]` Event-Stein-Lotto: `DWORD[2]` angelegt, `pdw[2]` gelesen (Lesen hinter dem Heap-Block).
  - `[4a-15]` doppelte Gruppennummern in Datendateien: zweiter Eintrag wurde verworfen, aber nie freigegeben (jetzt freigegeben + `syserr`; Daten → Projektinhaber).
  - Item-Proto-Neuladen: Vnum-Range-Liste wuchs je `/reload p` (`[4a-17]` Rest offen).
- **Behoben – Lebensdauer/Lua:** `[4a-12]` `/reload q` bei offenem Dialog → **heap-use-after-free** in `CQuestManager::Select` (ASan, Kern beendet); laufende Dialoge werden jetzt vor `lua_close` wie beim Abbruch beendet (`CloseState` + `CancelRunning`). Lua sonst ohne Leck: Jede Dialog-/Login-Ausführung legt Coroutine-Threads an (`OpenState`: `lua_newthread` + `luaL_ref`), `CloseState` löst die Referenz auf allen Pfaden (Ende, Abbruch `QUEST_CANCEL`, Logout/Trennen im Dialog, Fehler); der GC sammelt sie verzögert ein (vorher ~600 Threads/100 Logins ausstehend, Lua-Heap 3,58 MB → nach Vollsammlung 2,18 MB). Code-Cache `__codecache` ist durch die Zahl der Skripte begrenzt und wird bei `/reload q` mit dem Zustand neu angelegt.
- **Behoben – Exit-Reste / `[4a-06]`:** `SECTREE_MANAGER::Destroy` (neu, zuletzt im Shutdown), `CMobManager::Destroy` (war nie definiert), Drop-/Spezial-Gruppen, `CShop` virtueller Destruktor + jeder NPC-Shop genau einmal frei (CShopEx), `REGEN` per Konstruktor/Kopierkonstruktor statt `memset`/`memcpy`, `db`-Tabellen beim Beenden.
- **Bewusst behalten:** Roh-Allokationen ohne Befund (`[4a-01]`, kein genereller Smart-Pointer-Umbau); Cube-/Blend-Listen beim Beenden (12,8 KB, `[4a-18]`); `/reload p` (`[4a-17]`, Umbau braucht eigene Tests – bis dahin nicht live verwenden); `[4a-02]` → `[4b-03]` (Datei-Handle/Robustheit). Gefundenes anderer Schritte nur eingetragen: `[2b-13]` (Shop-Grenzprüfung `db`), `[2d-16]` (Gildenzeichen-Login ohne Prüfung), `[5c-04]`, Nachtrag `[4b-02]`. Nicht angefasst: `[2a-12]`, `[2a-13]`, `[2a-14]`, `[2b-10]`–`[2b-12]`, `[2c-12]`, `[2c-13]`, `[3a-08]`, `[3c-06]`, `[3d-12]`, `[5c-*]`, `[F-*]`.
- **Client-Abgleich-Status:** keine Paket-, Struktur- oder Protokolländerung (Login-Paket mit `random_key` unverändert) → kein Client-Gegenstück, `cl:Documents/TODO.md` unverändert.
- **Verifikation:**
  - **ASan, Heap-Profil je Szenario (nach Lua-Vollsammlung), vorher → nachher:** 100 Logins: Kern 1 +100 Random-Key-Einträge und +100 Pferde-Ereignisse (je ~150 Byte), Auth +100 `CLoginData` (16,8 KB) und +58 Ping-Ereignisse → nachher nur noch leere Queue-Elemente (32 Byte) bis zum alten Termin, Auth-Login-Daten 0. Warp (2×60): vorher Random-Key/Pferd + Spam-Ergebnis (8,2 KB je 10 min) → nachher keine wachsenden Stacks. Quest-Dialoge (120/60), Trennen im Dialog (50/30), nach `LOGIN2`/Charakterwahl (50/40), Auth-Abbruch (100/100), harter Reconnect (50/40): nachher kein Stack, der mit den Durchläufen wächst; Gesamtbelegung Kern 1/2 nach der Reihe −1,5/−1,4 MB (Mob-Bestand schwankt), Auth +7,5 KB (nur ausstehende Ping-Queue-Elemente, ≤ 3 min).
  - **LeakSanitizer im Betrieb:** vorher 399 B beim Start (doppelte Gruppen) + 8,6 KB je Spam-Neuladen und Kern; nachher **0** in `db`, `game_auth`, Kern 1–3 nach allen Szenarien.
  - **LeakSanitizer beim Beenden:** Kern 1 **41.695.800 B / 48.938 → 12.814 B / 435** (Kern 2 45,2 MB → 12,8 KB, Kern 3 40,1 MB → 12,8 KB), `db` 55.201 B → 1.216 B, `game_auth` 12,8 KB; keine ASan-/UBSan-Fehler im Shutdown (neue Karten-Freigabe).
  - **Release (RelWithDebInfo), RSS/belegter Heap:** vorher 240 Logins: Kern 1 RSS 525,6 → 529,2 MB, belegter Heap danach weiter +0,5/+0,9 MB je 60 Logins (inkl. Lua-Müll). Nachher: erste 240 Logins (Aufwärmen, Regen, Lua-Müll bis zur GC-Schwelle) 524,4 → 529,0 MB, **danach flach**: Warp 120, Quest 150, Reconnect 100, Trennen nach Login 100, Trennen im Dialog 60, Auth-Abbruch 200 – RSS Kern 1 durchgehend **528.992 KB**, belegter Heap nach Lua-Vollsammlung 527,08 → 525,98 MB, Lua-Heap 2.176 → 2.235 KB (einmalig neue Skripte im Code-Cache) → 2.235 KB; Auth 9,84 → 9,85 MB. Nach Neustart der Umgebung: 3×100 Logins – RSS Kern 1 526.812 → 526.812 → 526.816 KB, Auth 20.800 KB konstant, Lua 2.176 KB konstant, belegter Heap Kern 1 526,97 → 526,73 → 525,94 MB. **Kein ungebremster Anstieg.** (Kern 3 wächst nach dem Start einige Minuten ohne Spieler – Regen füllt die Karten.)
  - `/reload q` mit offenem Dialog: vorher Absturz (ASan UAF), nachher „wrong QUEST_SELECT request“, NPC sofort wieder ansprechbar.
  - **Testreihen:** Release und ASan/UBSan (Originalkonfiguration, Kern 1–3): `flow2b` (View-Equip 426 Byte, Warp 1→2→1 exakt), `actions.py` 65 GM-Befehle ohne Framing-Fehler, `q3c` und `q2c` wie im 3c-Endlauf, **`t2d` 51/51**; syserr nur Standardzeilen plus die neuen Meldungen zu doppelten Gruppen (`[4a-15]`); ASan/UBSan **ohne Fehler**, Exit-Berichte wie oben (Auth zusätzlich 160 B: 10 Login-Schlüssel aus dem `t2d`-Lauf, die sonst nach 15 s ablaufen). Einmalig im Release-Lauf beim `db`-Start „cannot set locale … Server has gone away“ (eine der Verbindungen direkt nach dem Neustart der Test-MariaDB; im ASan-Lauf nicht wiederholt, Code unverändert → bei 4c beobachten).
  - **CI:** Lauf `49539819271` (`9510214`): **FreeBSD/clang 23 grün, Windows/MSVC grün**. Eindeutige Warnzeilen FreeBSD 166 → 159 (−5 `nontrivial-memcall` in `regen.cpp`, −3 `delete-non-abstract-non-virtual-dtor` `CShop`, +1 bekannte Header-Warnung `char_manager.h` in einer weiteren Übersetzungseinheit), MSVC 493 → 493. Vorher auch Lauf `49534792192` (`e7d0511`) grün.
- **Offene Punkte / Entscheidungen Projektinhaber:** doppelte Gruppen in `group.txt`/`group_group.txt`/`special_item_group.txt` bereinigen (`[4a-15]`); `/reload p` im Live-Betrieb meiden (`[4a-17]`); Sicherheitsbefund Gildenzeichen-Server `[2d-16]` (späterer Schritt). Alles auch in „⚑ Zu tun durch den Projektinhaber“.
- **Hinweis:** Messwerkzeuge (`/tmp/4a/cyc.py`, LSan-Hook, Messskripte) und Rohdaten liegen nur in der Arbeitsumgebung, nicht im Repo.

## Einzelauftrag — Gildenzeichen-Upload absichern (`[2d-16]`)

- **Auftrag (Projektinhaber, 15.12.2026 17:10):** „Fix gildenzeichen Upload rechte, entferne auch das mindestlevel. Eine gilde soll nicht erst Level 3 sein müssen um ein Logo hochladen zu dürfen“
- **Zeit / Modell:** 15.12.2026, ca. 17:12–17:50 (Europe/Berlin) · Claude Opus 5.5
- **Branch-Prüfung vorher/nachher:** `m2dev-server-src` und `m2dev-server` auf `ki`; `main` unverändert (src `ff37302`, srv `baece27`, lokal und auf `origin`). Client-Repos nur Doku auf `ki` (`main` cl-src `1fa22c8`, cl `565a4a0` unverändert). Kein `git stash`/`reset`.
- **Commits:** `src@a4fd3e9` (Code, 13 Dateien), `src@6c258ca` (Kommentar `desc.h`); Doku-Commit in beiden Server-Repos; Client nur Doku (`cl-src@fe5166c`, `cl@f4eda69`).
- **Befund:** `MARK_LOGIN` las `handle`/`random_key` nie; `MARK_UPLOAD` prüfte nur Gilde vorhanden + Stufe ≥ `guild_mark_min_level` (3), `GUILD_SYMBOL_UPLOAD` nur Grundstück. Die Upload-Pakete werden in `CInputLogin` behandelt, also in **jeder** Verbindung in Login-/Auswahlphase – auch ganz ohne `MARK_LOGIN`. Jede Verbindung konnte damit Zeichen/Symbol jeder Gilde ersetzen. Zusätzlich wechselte `MARK_LOGIN` in der Handshake-Phase ohne Schlüsseltausch nach `PHASE_LOGIN`.
- **Wo lädt der Client hoch?** `cl:assets/root/intrologin.py` Z. 1103 setzt den Zeichen-Server aus `serverinfo.MARKADDR_DICT` (Port `PORT_MARK` = 11011 = Kanal 1 Kern 1), unabhängig vom Kern des Spielers. `handle`/`random_key` stammen aus `LOGIN_SUCCESS4` der **aktuellen** Spielverbindung (nach jedem Warp neu, `PythonNetworkStreamPhaseLogin.cpp` Z. 109). Der Schlüssel ist daher oft auf einem anderen Kern ausgestellt → Prüfung über P2P nötig.
- **Änderungen (`src:src/game/`):**
  - `input_login.cpp`: `HandleMarkLogin` (Z. ~1030) merkt `handle`/`random_key` in der Verbindung (`DESC::SetMarkLogin`). Neu `GuildMark_FindUploader` (Z. ~830): Schlüssel gehört zu einer offenen Spielverbindung mit Charakter im Spiel – eigener Kern über `DESC_MANAGER::GetRandomKey` + `FindByHandle`, anderer Kern über `P2P_MANAGER::FindByMarkKey`. `GuildMark_CheckUploader` (Z. ~866): außerdem Gilde vorhanden und **Spieler = Gildenleiter** (wie im Client: Knöpfe nur für den Leiter, `uiguild.py` Z. 1437). Fehlschlag → `syserr` (Handle, Gilde, PID – nie der Schlüssel) und Trennung. Aufgerufen in `GuildMarkUpload` (Z. ~900, **ohne Mindeststufe**) und `GuildSymbolUpload` (Z. ~782, vor der unveränderten Grundstücksregel).
  - `input.cpp` Z. 629: `MARK_LOGIN` vor dem Schlüsseltausch → Trennung (der Client sendet es immer erst nach `KEY_COMPLETE`, Uploader wie Downloader).
  - `packet_structs.h` `TPacketGGLogin` + `dwMarkHandle`/`dwMarkKey` (nur Server-zu-Server); gesetzt in `input_db.cpp` (P2P-Login beim Betreten, Z. ~422) und `p2p.cpp` `Boot` (Abgleich mit neu verbundenen Kernen); `p2p.h`/`p2p.cpp`: Felder im `CCI`, `FindByMarkKey`.
  - `desc_manager.cpp` `MakeRandomKey`: Zuweisung statt `insert` – nach der Reichswahl sendet der Server ein zweites `LOGIN_SUCCESS` mit neuem Schlüssel, die Tabelle behielt den alten (Upload wäre für neue Konten bis zum nächsten Login abgelehnt worden); Schlüssel jetzt 1…INT_MAX (0 = keiner). Neu `GetRandomKey`.
  - `config.cpp`/`config.h`: `guild_mark_min_level` entfernt; `MARK_MIN_LEVEL` in einer CONFIG wird mit Hinweis auf stderr ignoriert. In `srv:` stand der Wert in keiner CONFIG/Vorlage (`install.py`, `share/conf`) → dort nichts zu ändern.
  - Bewusst unverändert: Herunterladen (`MARK_IDXLIST`, `MARK_CRCLIST`, `SYMBOL_CRC`) bleibt ohne Prüfung – öffentliche Daten, und der Client lädt schon in `PHASE_SELECT` (ggf. vor seinem Schlüssel). Paketgrößen waren bereits begrenzt (feste Größen; Symbol ≤ 64 KB, Rahmenprüfung `[2d]`), `imgIdx` wird geprüft.
- **Client-Abgleich:** Client-Pakete unverändert. Der Client prüft selbst noch Gildenstufe 3 (`cl:assets/root/localeinfo.py` Z. 16, `uiguild.py` Z. 1674) → `cl:[2d-16]` im Client-TODO (nur dokumentiert, Client nicht geändert). Bis dahin blockt der Client Gilden unter Stufe 3 vor dem Senden.
- **Verifikation:**
  - Neuer Test `/tmp/tc/t2d16.py` (nur Arbeitsumgebung), Release und ASan/UBSan, `db`/Auth/Kanal 1 Kern 1–3, Test-Gilde `KiGuild` **Stufe 1**: **15/15 OK** – (a) Upload ohne `MARK_LOGIN`, mit falschem Schlüssel, mit fremdem Handle → getrennt, kein `MARK_UPDATE`; `MARK_LOGIN` im Handshake → getrennt; Download (`MARK_IDXLIST`) ohne gültigen Login weiter möglich. (b) gültiger Schlüssel eines Spielers auf **Kern 2** ohne Gilde → über P2P erkannt („pid 7 is not master of guild 2“), Zeichen und Symbol abgelehnt. (c) Gildenleiter auf Kern 1, Gilde Stufe 1 → angenommen, `GC::MARK_UPDATE` beim Spieler, `mark_0.tga`/`mark_index` geschrieben; Symbol des Leiters besteht die neue Prüfung (danach Grundstücksregel wie bisher). (d) Leiter warpt auf Kern 2 → Upload mit dem Kern-2-Schlüssel über Kern 1 angenommen, `MARK_UPDATE` per P2P beim Spieler auf Kern 2; der alte Kern-1-Schlüssel (Verbindung beendet) wird abgelehnt.
  - Regression Release **und** ASan/UBSan: `flow2b` (View-Equip 426 Byte, Warp 1→2→1 exakt), `actions.py` 65 GM-Befehle ohne Framing-Fehler, **`t2d` 51/51**. syserr nur Standardzeilen und die erwarteten `MARK_SERVER`-Ablehnungen. ASan/UBSan ohne Fehler; LSan beim Beenden Kern 1–3 je **12.814 B / 435** (= Stand 4a), Auth 12,9 KB, `db` 2.032 B (`QUERY_AUTH_LOGIN`, Login-Daten aus `t2d`-Läufen, `db`-Code unverändert).
  - **CI:** Lauf `49591700288` (`6c258ca`): **FreeBSD/clang 23 grün, Windows/MSVC grün**; keine Warnung in den geänderten Stellen (MSVC eindeutige Warnzeilen 493 → 492). Vorheriger Lauf für `a4fd3e9` abgebrochen (Folge-Commit nur Kommentar).
- **Offene Punkte / Projektinhaber:** alle Spielkerne gleichzeitig aktualisieren (`GG::LOGIN` 8 Byte größer); `MARK_MIN_LEVEL` aus einer Live-CONFIG entfernen, falls gesetzt; Client-Anpassung `cl:[2d-16]`. In „⚑ Zu tun durch den Projektinhaber“ eingetragen.

## Schritt 4b — Sockets, Deskriptoren, Handles & DB-Verbindungen

- **Durchgang / Zeit:** 1 · 15.12.2026, ca. 17:45–21:20 (Europe/Berlin; Unterbrechung durch Nutzungslimit)
- **Modell / Rolle:** Claude Opus 5.5 · Memory & Resource Lifecycle Specialist
- **Branch-Prüfung vorher/nachher:** `m2dev-server-src` und `m2dev-server` auf `ki`, sauber; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nicht verändert. Kein `git stash`/`reset`.
- **Commits:** `src@9568c36` (Sockets/fdwatch), `src@6998939` (Datei-Handles, `[4b-03]`), `src@ed4972b` (`CAsyncSQL`), `src@2412012` (db-Verbindungsaufbau), `src@19f876c` (syslog-Rotation); Doku-Commit in beiden Server-Repos.
- **Vorgehen:**
  - **Messung** gegen die laufenden Server (`db`, `game_auth`, Kanal 1 Kern 1–3, Test-MariaDB 10.11): eigenes Werkzeug zählt je Prozess `/proc/<pid>/fd` nach Typ (Socket, davon MySQL-Verbindungen; Datei, Pipe, anon_inode) sowie MariaDB `Threads_connected`/`Open_files`. Zyklen (Werkzeug aus 4a erweitert): 300 Logins, 60 Warps Kern 1↔2, 64 Quest-Dialoge, 60 harte Reconnects (RST im Spiel), 60× Trennen nach `LOGIN2`/Charakterwahl, 40× Trennen im Dialog, 100 Auth-Abbrüche, 400 Handshake-Abbrüche (FIN/RST, Auth und Kerne 1–3), 200 RST nach Handshake, 100 RST nach `LOGIN3`, 60 RST in der Ladephase, 200 Gildenzeichen-Verbindungen (falscher `MARK_LOGIN`/Download), 30× 30 gleichzeitige Verbindungen; 100 `/reload` (`u`, `q`, `f`, `a`, `c` – ohne `p`), Kern 2 dreimal per SIGTERM und einmal per SIGKILL beenden und neu starten, MariaDB-Neustart im Betrieb mit anschließenden Logins. Für die vielen Verbindungen nur in der **Laufzeit-Kopie** `CONNECT_LIMIT_EXEMPT_IP: 127.0.0.1` (danach Originaldatei, `t2d` mit Original).
  - **Code-Audit:** alle `fopen`/`fclose` (Skript: jeder Rückweg zwischen Öffnen und Schließen), `socket`/`accept`/`close`/`fdwatch_*`, `DESC`/`DESC_P2P`/`CLIENT_DESC`/db-Peers, `mysql_init`/`mysql_close`/`mysql_store_result`/`mysql_free_result`/`SQLMsg`-Besitz, `DirectQuery`/`PopResult`-Aufrufer, Windows-Handles (`WSAStartup`, Semaphore), Verzeichnisse, Log-Dateien (spdlog, eigene Rotation).
  - **Gezielte Fehlerfälle:** `setsockopt`-Fehlerinjektion (Testumgebung, `LD_PRELOAD`), beschädigte `server_attr` (Laufzeitkopie), falscher DB-Name für einen db-Slot (Laufzeitkopie), Rotation ohne `log/`-Ordner (Testprogramm), db-Start unter ASan.
- **Behoben (Details `TODO.md` Schritt 4b):**
  - `[4b-04]` Socket-Optionshelfer schlossen bei `setsockopt`-Fehlern den Deskriptor, die Aufrufer arbeiteten mit der Nummer weiter und schlossen sie später noch einmal (dann evtl. fremde Verbindung). Unter FreeBSD bei sofort abgebrochenen Verbindungen möglich; mit Fehlerinjektion: **vorher fährt Kern 1 bei der 3. Verbindung herunter** (`select` → `EBADF`), nachher normal.
  - `[4b-05]` `socket_accept` schloss beim fd-Limit den lauschenden Socket statt der neuen Verbindung. `[4b-06]` `socket_bind` ohne `close` bei `bind`-Fehler; `kqueue`-fd nie geschlossen.
  - `[4b-03]` (mit `[2a-14]` Teil Karten) `SECTREE_MANAGER::LoadAttribute`: RAII-Datei, kein `abort()`, Blockgröße/Lesevorgänge geprüft, `Build()` wertet den Fehler aus → geordneter Shutdown.
  - `[4b-07]` `blend_item.txt` blieb bei ungültigem `apply_type` offen; Windows: `WSAStartup` ohne `WSACleanup`.
  - `[4b-08]` **Start-Race auf DB-Verbindungen der db** (Hauptthread setzte den Zeichensatz auf Verbindungen der Arbeits-Threads) – Ursache des in 4a beobachteten „Server has gone away“ beim db-Start; ASan: heap-use-after-free im Connector, „Got packets out of order“, Slot-Verbindung tot. Zeichensatz wird jetzt im eigenen Thread gesetzt.
  - `[4b-09]` `mysql_close` auch nach fehlgeschlagenem Verbindungsaufbau. `[4b-02]` nicht abgeholte Ergebnisse/Abfragen werden vor `mysql_close` freigegeben und gezählt.
  - `[4b-10]` db: ein gescheiterter Slot schloss alle anderen Verbindungen → **SIGSEGV** beim Start; jetzt nur eigener Slot, nach 6 Versuchen geordneter Abbruch.
  - `[4b-11]` syslog-Rotation löschte das Tageslog, wenn es nicht nach `log/` verschoben/kopiert werden konnte.
- **Bewusst behalten / nur eingetragen:** siehe `[4b-12]` (geprüft ohne Befund, u. a. `CStmt` ohne Aufrufer, kein `O_CLOEXEC` → Nachtrag `[3c-06]`). Für 4c eingetragen: `[4c-02]` (Endlosschleife `while (!QueryLocaleSet())` bei nicht erreichbarem Server), `[4c-03]` (Retry wartet auf die nächste neue Abfrage – beim MariaDB-Neustart 5 s gemessen), `[4c-04]` (Thread endet nach gescheitertem `Connect()`, Abfragen bleiben liegen), `[4c-05]` (weitere Zugriffe auf Thread-Verbindungen aus dem Hauptthread), `[4c-06]` (db verarbeitet beim Beenden die letzten Ergebnisse nicht mehr). `[2a-14]`: Teil `blend_item.cpp` (uninitialisierter Zeiger) bleibt offen. Nicht angefasst: `[4a-17]` (`/reload p`), `[2a-12]`, `[2a-13]`, `[2b-10]`–`[2b-13]`, `[2c-12]`, `[2c-13]`, `[3a-08]`, `[3c-06]` (nur Nachtrag), `[3d-12]`, `[5c-*]`, `[F-*]`.
- **Client-Abgleich-Status:** keine Paket-, Struktur- oder Protokolländerung → kein Client-Gegenstück, `cl:Documents/TODO.md` unverändert.
- **Verifikation:**
  - **fd/DB-Verbindungen (Release, alle 13 Szenarien + `/reload` + P2P + MariaDB-Neustart), vorher (`c5a0c15`) und nachher identisch und konstant:** je Messpunkt (Start, Hälfte, Ende, Ende + 7 s) Kern 1–3 je **15 fd** (10 Sockets, davon 5 MySQL; 5 Dateien), Auth **12** (7/4), `db` **22** (17/12), MariaDB `Threads_connected` **32** (31 Server + Messwerkzeug); einzige Abweichung +1 Socket in Kern 1, solange die Test-Sitzung (Warp/Quest/Reload) verbunden ist. Kein wachsender Bestand nach rund 3.000 Verbindungen je Lauf. P2P: Kern 2 weg → Kern 1/3 je 14, `db` 21, MariaDB 27; Kern 2 neu → wieder 15/15/22/32 (SIGTERM ×3, SIGKILL ×1). MariaDB-Neustart: Sockets bleiben gleich (Connector ersetzt die Verbindung beim nächsten Zugriff, MYSQL_OPT_RECONNECT), nach 20 Logins 7 von 31 Verbindungen neu aufgebaut, keine zusätzlichen. Unter Linux gab es also **schon vorher keinen fd-/Verbindungs-Leck im Normalbetrieb** – die Befunde betreffen Fehlerpfade (s. o.), die nur gezielt auslösbar waren.
  - **Fehlerinjektion `[4b-04]`** (jede 3. angenommene Verbindung auf Port 11011, `SO_KEEPALIVE` → `ECONNRESET`): vorher Kern 1 nach der 3. Verbindung beendet (`io_loop`: `fdwatch` −1), 58 von 90 Testzyklen gescheitert; nachher 90/90 Zyklen fehlerfrei, 20 Meldungen `setsockopt: keepalive`, fd-Bestand vorher = nachher (15).
  - **`[4b-03]`** (beschädigte `server_attr` von `metin2_map_a1`, Laufzeitkopie, danach wiederhergestellt): A) Breite +1 → vorher `abort()` ohne Shutdown, nachher „can't load file … in LoadAttribute“, „cannot load MapIndex“, geordneter Shutdown (21 `<shutdown>`-Zeilen, „End of pid“). B) erste Blockgröße 0x7FFFFFFF → vorher Kern ohne Meldung weg, nachher „invalid or truncated block (size 2147483647, max …)“ + geordneter Shutdown; ASan/UBSan dabei ohne Fehler.
  - **`[4b-10]`** (falscher DB-Name nur für `SQL_HOTBACKUP`, Laufzeitkopie): vorher nach 33 s **SIGSEGV** (`gdb`: `CAsyncSQL::DirectQuery(this=0x0)` ← `CDBManager::DirectQuery(iSlot=2)` ← `InitializeLocalization`); nachher „cannot connect to MySQL server (hotbackup), giving up“, geordnetes Ende; je Fehlversuch jetzt „closing mysql connection“ (`[4b-09]`).
  - **`[4b-08]`:** ASan-Bericht vorher (db-Start): heap-use-after-free `send` ← `mysql_set_character_set` ← `CDBManager::SetLocale` (Hauptthread), freigegeben in `mysql_real_connect` (Thread T8); stdout „Got packets out of order“. Nachher 10 db-Starts unter ASan und alle Testläufe ohne „out of order“/„gone away“/„cannot set locale“.
  - **Testreihen Release** (Originalkonfiguration, `db`/Auth/Kern 1–3): `flow2b` (Warp 1→2→1 exakt), `actions.py` 65 GM-Befehle ohne Framing-Fehler, `q2c`/`q3c` wie im 4a-Lauf (1 erwartete Zeile „wrong QUEST_WAIT request“), **`t2d` 51/51**, **`t2d16` 15/15**, Fuzzing (Handshake/Login/Spiel je 60 s, Seed 4; 183/180 Sitzungen, Server erreichbar). fd-Bestand nach der ganzen Reihe gleich dem Start. syserr nur Standardzeilen und die erwarteten Test-Meldungen.
  - **Testreihen ASan/UBSan** (gleiche Reihe): `flow2b`, `actions.py` ohne Framing-Fehler, `q2c`/`q3c` wie Release, **`t2d` 51/51**, **`t2d16` 15/15**, Fuzzing (185/180 Sitzungen, Server erreichbar); fd-Bestand Start = Ende. **Keine ASan-/UBSan-Fehler.** Danach **Beenden unter Last** (Login-Schleife läuft weiter, `[4b-02]`): `db` meldet „AsyncSQL: 3 unfetched result(s) and 0 unsent query(s) discarded at close (db player)“ – die Result-Sets werden freigegeben, LeakSanitizer ohne `mysql_store_result`/`unpack_fields`. Exit-Berichte: Kern 1–3 je **12.814 B / 435** (= Stand 4a, Cube/Blend `[4a-18]`), Auth 12.926 B, `db` 2.048 B (Login-Daten aus `t2d` sowie zweimal 32 B `CQueryInfo` der verworfenen Ergebnisse → `[4c-06]`).
  - **CI:** Lauf `49606475384` (`2412012`) und Lauf `49617332427` (`19f876c`, Endstand Code): **FreeBSD/clang 23 grün, Windows/MSVC grün**; eindeutige Warnzeilen FreeBSD 159, MSVC 492 – keine neue Warnung in den geänderten Stellen (MSVC wie nach 2d-16).
- **Offene Punkte / Projektinhaber:** FreeBSD-Laufzeittest der Socket-Änderungen auf eigener Hardware (`[4b-04]`, kqueue-Pfad im CI nur gebaut) – in „⚑ Zu tun“ beim Testlauf ergänzt. Keine neuen Entscheidungen nötig.
- **Hinweis:** Messwerkzeuge (`/tmp/4b/fds.py`, `cyc4b.py`, `battery.sh`, Fehlerinjektion `sockfail.c`, Testskripte) und Rohdaten liegen nur in der Arbeitsumgebung, nicht im Repo.

## Schritt 4c — Threads, Locks & Shutdown-Cleanup

- **Durchgang / Zeit:** 1 · 15.12.2026, ca. 22:10 – 16.12.2026, 00:50 (Europe/Berlin; Unterbrechung durch Neustart der Arbeitsumgebung gegen 22:41; davon ~45 min Warten auf hängende CI-Läufe)
- **Modell / Rolle:** Claude Opus 5.5 · Memory & Resource Lifecycle Specialist
- **Branch-Prüfung vorher/nachher:** `m2dev-server-src` und `m2dev-server` auf `ki`, sauber; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nicht verändert. Kein `git stash`/`reset`.
- **Commits:** `src@4ff8b23` (`CAsyncSQL`-Thread), `src@2b8eb21` (db-Beenden), `src@6d077b7` (Spielkern: SQL-Threads, `FlushOutput`, `/shutdown`), `src@4ee74b2` (SQL-Threads parallel beenden), `srv@efac6c9` (`stop.py`); Doku-Commit in beiden Server-Repos.
- **Vorgehen:**
  - **Inventar:** alle Thread-Erzeugungen (`std::thread`, `pthread_create`, `CreateThread`, spdlog), Mutexe/Condition Variables/Atomics, Signal-Handler, Shutdown-Abläufe von `game` (`main.cpp`, `shutdown_event`, `DESC::FlushOutput`) und `db` (`Main.cpp`, `CClientManager::MainLoop`, Cache-Flush, `CDBManager::Quit`), `stop.py`. Ergebnis in STRUKTUR 4.1/4.2: Kern 6, Auth 5, `db` 11 Threads; außer `CAsyncSQL` und spdlog keine Threads; `CLock`/`CSemaphore` ungenutzt (`[1b-04]`).
  - **ThreadSanitizer:** eigener Build `/home/claude/build/server-tsan` (nur Arbeitsumgebung, Flags über den CMake-Cache, kein Repo-Schalter), Szenarien Login/Warp 1↔2/65 GM-Befehle/Quest-Dialoge/Reconnect/Trennen nach Login und im Dialog/`/reload u q f a c`/MariaDB-Ausfall/Beenden mit Spieler online. Zusätzlich Testprogramm gegen `libsql` (socat-Proxy als abschaltbare Datenbank, Testbenutzer nur in der Test-MariaDB).
  - **Beenden/Persistenz:** Werkzeug setzt unmittelbar vor dem Stopp per GM-Befehl Stufe, Yang (+Zufallsbetrag), neue Items und ein Ereignis-Flag, hält die Sitzung offen; danach Vergleich mit MariaDB. Zeit je Prozess bis zum Ende, Threads vorher, bei > 60 s automatisch `gdb`-Backtrace. Varianten: SIGTERM, `/shutdown`, `stop.py` (alt/neu), MariaDB 10 s weg beim Beenden, MariaDB dauerhaft weg beim Beenden, MariaDB-Ausfall 20 s im Betrieb.
- **Behoben (Details `TODO.md` Schritt 4c):**
  - `[4c-02]` Endlosschleife `while (!QueryLocaleSet());` (ungültiger Zeichensatz nach Reconnect: **5,1 Mio. Logzeilen in ~42 s**, Thread nicht beendbar) → ein Versuch, Verbindungsfehler mit Wartezeit.
  - `[4c-03]` Wiederholung wartete auf die nächste neue Abfrage (Abfrage nach 2 s Ausfall **nie** ausgeführt) → Wiederholung derselben Abfrage nach 100 ms … 1 s.
  - `[4c-04]` Thread endete nach gescheitertem Verbindungsaufbau → Aufbau im Thread mit Wiederholung.
  - `[4c-05]` Datenrennen `EscapeString` (Hauptthread) ↔ Arbeitsthread (TSan: `ma_read_ok_packet` ↔ `mysql_real_escape_string`), ungeschützte Warteschlangen-Prüfung, mögliche verlorene Benachrichtigung in `Quit()`.
  - `[4c-06]`/`[4c-01]` Beenden: Abfragen mit Verbindungsfehler wurden im Abschluss verworfen und liegengebliebene nicht geschrieben → alle offenen Abfragen werden geschrieben (Frist 30 s bei Datenbankausfall, danach Text jeder Abfrage in syserr); db-Warteschleife (endlos möglich) entfernt, späte Ergebnisse freigegeben; Spielkern beendet seine SQL-Threads vor dem Schließen des Logs.
  - `[4c-07]` `DESC::FlushOutput` (select-Backend): lesbare Verbindung verdeckte die Schreibbereitschaft → 10-s-Wartezeit und „FLUSH FAIL“ (Pufferrest verloren).
  - `[4c-08]` `/shutdown`/Admin-`SHUTDOWN` beendete die Kerne nicht (liefen leer weiter).
  - `[4c-09]` `stop.py` stoppte die `db`, ohne auf die Kerne zu warten (Wettlauf um die letzten Speicherpakete).
  - `[4c-10]` Fristen summierten sich beim Beenden mehrerer SQL-Threads (61 s) → erst alle benachrichtigen, dann warten.
- **Bewusst behalten / nur eingetragen:** `[4c-12]` `CR_SERVER_LOST` wird nicht wiederholt (Ausführung unbekannt, sonst evtl. doppelte `INSERT`s). `[4c-11]` Windows hat kein geordnetes Beenden (kein Konsolen-Handler, `stop.py` mit `taskkill /F`) – nicht testbar hier, Vorschlag eingetragen, ⚑-Liste. Neu für andere Schritte: `[1b-04]` (`CLock`, `CSemaphore` ungenutzt), `[2a-15]` (`do_shutdown`: Null-Prüfung dereferenziert `ch`); `[2a-11]` (toter `ShutdownOnFatalError`-Pfad) bestätigt, nicht angefasst. Nicht angefasst: `[2a-12]`–`[2a-14]` (inkl. `blend_item`), `[2b-*]`, `[2c-12/13]`, `[3a-08]`, `[3c-06]`, `[3d-12]`, `[4a-17]`, `[5c-*]`, `[F-*]`.
- **Client-Abgleich-Status:** keine Paket-, Struktur- oder Protokolländerung → kein Client-Gegenstück, `cl:Documents/TODO.md` unverändert.
- **Verifikation:**
  - **Testprogramm `CAsyncSQL`** (Release-Bibliotheken, vorher `f6ff1d0` / nachher): T1 Server beim Thread-Start weg, 2 s später da – vorher nie ausgeführt / nachher 0,7 s nach Wiederkehr; T2 2 s Ausfall ohne Folgeabfrage – vorher nie (beim Beenden verworfen) / nachher 0,2 s; T3 ungültiger Zeichensatz + Reconnect – vorher Endlosschleife (5.104.429 syserr-Zeilen, abgebrochen) / nachher CPU 0 %, 3 Logzeilen, `Quit` 0,00 s; T4 `Quit` im Ausfall, Server nach 3 s zurück – vorher 0 von 3 geschrieben (`Quit` 0,3 s) / nachher 3 von 3 (`Quit` 3,5 s); T5 Server bleibt weg – vorher 0 von 2 ohne Meldung des Inhalts / nachher `Quit` 30,5 s, jede Abfrage mit Text gemeldet. Gleiche Tests unter TSan ohne Meldung; T6 (Escape parallel zu Abfragen) vorher 1 „data race“, nachher keine.
  - **Beenden per SIGTERM, Spieler online, Release:** vorher Kern 1 **13,1 s** (P2P „FLUSH FAIL“), übrige 2,0–2,2 s, `db` 2,0 s; nachher Kerne/Auth 1,7–2,9 s, `db` 1,9–2,0 s, kein „FLUSH FAIL“. Persistenz (Stufe, Yang, Items, Ereignis-Flag) vorher und nachher vollständig in MariaDB. `db` meldet „2 late result(s) released“ statt „unfetched result(s) discarded“.
  - **MariaDB-Ausfall 20 s im Betrieb (Release):** CPU aller Prozesse vorher und nachher ≤ 0,3 % (die Schleife `[4c-02]` tritt nur bei Fehlschlag **nach** gelungenem Reconnect auf); syserr im Ausfall vorher `db` +26 / Kern 1 +38 Zeilen, nachher +4 / +2; Ereignis-Flag (Async-Abfrage der `db`) vorher erst > 30 s nach Wiederkehr (mit der nächsten neuen Abfrage), nachher sofort; die 3 Item-Logs aus dem Ausfall nachher in der Sekunde der Wiederkehr geschrieben.
  - **Beenden bei Datenbankausfall:** MariaDB 10 s weg → Kern 1 wartet mit seinen Log-Abfragen bis zur Wiederkehr (11,8 s), alles in MariaDB, Persistenzprüfung OK. MariaDB dauerhaft weg → vorher hätten die Threads alles verworfen; nachher `db` und Kern 1 nach 32–33 s beendet (erst 61 s vor `[4c-10]`), 114 Abfragen der `db` und 1 Log-Abfrage mit vollem Text als „query NOT written“ in syserr/stdout (Spielstand ist dann erwartungsgemäß nicht in der DB).
  - **`/shutdown` (GM):** vorher 50 s nach dem Befehl alle 5 Prozesse aktiv; nachher Kerne nach ~20 s geordnet beendet („shutdown_event: all clients disconnected“, „SQL threads stopped“), Auth/`db` wie vorgesehen per `stop.py`.
  - **`stop.py`** (Laufzeitkopie mit `pids.json`, Spieler online): alt kehrt nach 1,6 s zurück, SIGTERM an die `db` vor dem Ende der Kerne (diesmal knapp rechtzeitig, Daten vollständig); neu 6,6 s, Reihenfolge Kerne → Auth → `db` jeweils nach Prozessende, Daten vollständig.
  - **ThreadSanitizer (Server):** vorher (`f6ff1d0`) und nachher keine einzige Meldung in allen Szenarien (inkl. Ausfall und Beenden); Persistenzprüfung unter TSan vorher/nachher OK, Beenden 1,6–3,9 s.
  - **Testreihen Release** (Originalkonfiguration, `db`/Auth/Kern 1–3): `flow2b` (Warp exakt), `actions.py` 65 Befehle ohne Framing-Fehler, `q3c` wie bisher (1 erwartete Zeile „wrong QUEST_WAIT request“), **`t2d` 51/51**, **`t2d16` 15/15**, Fuzzing (184/180/2 Sitzungen, Server erreichbar, wie 4b); `q2c`: im Batterielauf scheiterte `collect_quest_lv94` (Menüeintrag fehlte – Testzustand nach den vorherigen Tests), Einzelwiederholung 7/7 wie in 4b. fd-Bestand Start = Ende (15/15/15/22/12, MariaDB 32). Beenden unter Last (Login-Schleife läuft): alle Prozesse 1,9–2,0 s, keine verworfenen Ergebnisse.
  - **Testreihen ASan/UBSan** (gleiche Reihe): `flow2b`, `actions.py` ohne Framing-Fehler, **`q2c` 7/7**, `q3c` wie Release, **`t2d` 51/51**, **`t2d16` 15/15**, Fuzzing (187/180/10 Sitzungen, Server erreichbar); fd-Bestand Start = Ende. **Keine ASan-/UBSan-Fehler.** Beenden unter Last: alle Prozesse 2,0–3,3 s. Exit-Berichte (LeakSanitizer): Kerne je **12.814 B / 435** (= 4a/4b), Auth 12.926 B, `db` 2.000 B (Login-Daten aus `t2d`); die in 4b gemeldeten `CQueryInfo` der späten Ergebnisse sind weg (`[4c-06]`).
  - **CI:** Lauf `49658252341` (`6d077b7`) und Lauf `49675854904` (`4ee74b2`, Endstand Code): **FreeBSD/clang 23 grün, Windows/MSVC grün**. Warnungen gegenüber dem 4b-Lauf `49617332427` gleich (Vergleich ohne Zeilennummern: keine neue Warnung). Zwei Zwischenläufe scheiterten an der CI-Infrastruktur (FreeBSD-Paketspiegel hing bzw. Ubuntu-Spiegel 404 beim Installieren von qemu), nicht am Code.
- **Offene Punkte / Projektinhaber:** `[4c-11]` Windows ohne geordnetes Beenden (⚑-Liste, Übergangsregel dort); `[4c-08]` Verhaltensänderung `/shutdown` bestätigen (⚑ Entscheidungen). FreeBSD-Laufzeittest steht weiterhin aus (⚑ Testlauf), der kqueue-Pfad von `FlushOutput` ist unverändert.
- **Hinweis:** Messwerkzeuge (`/tmp/4c/persist.py`, `stopt.sh`, `outage.py`, `gmshutdown.py`, Testprogramm `ut/sqltest.cpp` mit socat-Proxy, `reg.sh`), TSan-Build und Rohdaten liegen nur in der Arbeitsumgebung, nicht im Repo. Der dafür angelegte Testbenutzer der Test-MariaDB wurde danach wieder entfernt.

## Schritt 5a — Messpunkte & Engpass-Analyse

- **Durchgang / Zeit:** 1 · 16.12.2026 (Beginn, ca. 05:00–06:00) und 22.12.2026, ca. 10:10–11:30 (Europe/Berlin; dazwischen unterbrochen durch das Nutzungslimit und einen Neustart der Arbeitsumgebung)
- **Modell / Rolle:** Claude Sonnet 5.5, Fortsetzung am 22.12. mit Claude Sonnet 5.6 · Performance & I/O Engineer
- **Branch-Prüfung vorher/nachher:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nicht verändert. Kein `git stash`/`reset`.
- **Commits:** `src@6af841e` (Messpunkte), `src@0aefbe0` (`<boot>`-Zeile der `db`), `src@0186df6` (Zähler Ereignis-Warteschlange/leere Schreibereignisse); Doku-Commit in beiden Server-Repos.
- **Änderungen:** neu `src/common/perf.h` (Zeitmessung, Start-Phasen, Ausgabe über `sys_log`); Messpunkte in `game` (`main.cpp`, `config.cpp`, `input*.cpp`, `db.cpp`, `event.cpp`, `quest*.cpp`, `sectree_manager.cpp`, `char.cpp`, `desc.h`), `db` (`Main.cpp`, `ClientManager.cpp`, `ClientManagerBoot.cpp`, `CsvReader.cpp`) und `libsql` (`AsyncSQL.*`). Schalter `PERF_LOG`, Standard aus (STRUKTUR 4.9). **Nichts optimiert.** Zusätzlich je Prozessstart eine `<boot>`-Zeile.
- **Client-Abgleich-Status:** keine Paket-, Struktur- oder Protokolländerung → kein Client-Gegenstück.

### Messaufbau
Release (RelWithDebInfo), Linux, 2 CPU-Kerne, 8 GB, MariaDB 10.11 auf demselben Rechner, `PASSES_PER_SEC: 60`, `db` `CLIENT_HEART_FPS = 60`, `db` + Auth + Kanal 1 Kern 1–2 (Testreihen: Kern 1–3). Testclient auf 127.0.0.1 (keine echte Netzlaufzeit). `perf` ist in der Umgebung nicht vorhanden, ein CPU-Profil fehlt. FreeBSD/kqueue und Windows wurden nicht gemessen. Die Testdatenbank ist fast leer – Datenbankzeiten sind Untergrenzen.

### Baseline: Start (Sekunden ab Prozessbeginn, je 3 Läufe)
| Prozess | kalt (Seiten-Cache geleert) | warm, `PERF_LOG` an | warm, aus |
|---|---|---|---|
| `db` bis bereit | 0,24–0,31 | 0,21–0,35 | 0,23–0,33 |
| Auth bis Hauptschleife | 0,039–0,046 | 0,012–0,015 | 0,012–0,017 |
| Kern 1 bis BOOT verarbeitet | 2,43–2,82 | 1,49–1,86 | 1,48–1,62 |
| Kern 2 | 1,60–1,83 | 1,51–1,86 | 1,51–1,72 |
| Kern 3 | 1,49–1,86 | 1,42–1,48 | 1,37–1,50 |

„Kalt“ betrifft nur Dateien; MariaDB blieb gestartet. An/aus unterscheidet sich nicht außerhalb der Streuung.

| Phase Spielkern (ein Lauf, warm) | Kern 1 | Kern 2 |
|---|---|---|
| Konfiguration, Sockets, SQL-Verbindungen | 0,012 | 0,011 |
| Quest-Manager (Lua, questlib, 239 Zustände, NPC-Skripte) | 0,52 | 0,18 |
| Warten auf BOOT-Paket der `db` | 0,068 | 0,068 |
| `CInputDB::Boot` gesamt | 1,82 | 1,61 |
| – Mob-Tabelle / Item-Tabelle | 0,37 / 0,08 | 0,16 / 0,04 |
| – CommonDrop / SpecialItemGroup / MonsterDrop | 0,07 / 0,35 / 0,24 | 0,10 / 0,38 / 0,17 |
| – `SECTREE_MANAGER::Build` (15 bzw. 14 Karten) | 0,55 | 0,67 |
| **gesamt** | **2,44** | **1,88** |

`db`: `InitializeTables` 0,23 s (davon Item 0,16, Mob 0,04), Gilden/Heirat/ID-Bereiche 0,05–0,10 s.

### Baseline: Anmeldung und Kartenwechsel (Testclient, Mittel / p95 in ms)
| Schritt | 30 Anmeldungen nacheinander | 30 gleichzeitige Clients |
|---|---|---|
| Auth `LOGIN3` → Erfolg | 66,6 / 66,9 | 66,7 / 67,2 |
| Verbindung + Handshake | 47,4 / 48,2 | 47,9 / 49,6 |
| `LOGIN2` → Charakterliste | 100,6 / 101 | 142 / 152 |
| Auswahl → `MAIN_CHARACTER` | 67,9 / 83,6 | 76 / 86 |
| `ENTERGAME` → im Spiel | 33,4 / 34,2 | 33,7 / 37,2 |
| Anmeldung gesamt | 352 / 366 | – |

Kartenwechsel Kern 1 ↔ Kern 2 (20×): gesamt **274** / 276 ms (bis `GC::WARP` 32, Zielkern 242). Gegenprobe Kerne/Auth mit 30 Pulsen/s: Anmeldung 601 ms.

### Baseline: Server-Innenzeiten
| Messpunkt | Wert |
|---|---|
| Tick-Arbeit Leerlauf / 30 Clients (`tick.work`, Mittel) | 0,03–0,05 ms / 0,7 ms (p99 2,6 ms) von 16,7 ms |
| `pkt.main.Move` / `Chat` | 36–39 µs / 64–72 µs |
| `LOGIN_BY_KEY` / `PLAYER_LOAD` Kern ↔ `db` | 83 ms / 50 ms |
| Auth-Anmeldung serverseitig | 50 ms (Konto-Abfrage 17, `db` 32) |
| SQL-Ausführung `player` / `account` / `log` | 0,25–0,7 / 0,4–0,6 / 0,3–0,4 ms |
| `db`-Warteschlange beim Quest-Speichern | bis 104, Wartezeit 4 ms (p99 10 ms) |
| Cache-Flush `db` (1×/s, kleiner Bestand) | < 0,01 ms |
| Quest-Fortsetzung (`lua_resume`, 2.599 in der Testreihe) | Mittel 11 µs, Maximum 1,5 ms |
| `warp.WarpSet` (Quellkern) | 0,04–0,15 ms |
| Ereignis-Warteschlange Kern 1 | ~7.500–7.650 |

### Engpass-Rangliste
| Rang | Engpass | Messwert | Eintrag |
|---|---|---|---|
| 1 | Netzwerkschleife an den Puls gebunden | Kartenwechsel 274 ms, Anmeldung 352 ms, Serverarbeit darin wenige ms | `[5c-05]` (+ `[5a-04]`) |
| 2 | 35.000 Logzeilen beim Kernstart | ≈ 0,3 s von 1,5 s (≈ 20 %) | `[5b-03]` |
| 3 | Kartenaufbau (`regen.txt`, `server_attr`) | 0,55–0,67 s | `[5b-04]` |
| 4 | Drop-Tabellen | 0,55–0,75 s | `[5b-05]` |
| 5 | Quest-/NPC-Skripte laden | 0,18–0,52 s (kalt bis 0,9 s) | `[5b-06]` |
| 6 | Mob-Tabelle mit Gruppen | 0,16–0,43 s | `[5b-07]` |
| 7 | Quest-Flags einzeln speichern | ~100 Abfragen je Abmeldung | `[5c-06]` |
| 8 | synchrones `UPDATE` in der Auth | 1 ms je Anmeldung, blockierend | `[5c-07]` |

Kein Engpass: Text-Protos der `db` (`[5b-01]`, CSV-Laden < 50 ms), Ereignis-Warteschlange (`[5c-04]`), CPU im Tick bei 30 Clients (`[5b-02]`), Quest-Laufzeit. Die Ränge 3–6 überschneiden sich mit Rang 2 (die Logzeit steckt in diesen Phasen).

- **Verifikation:**
  - Release- und ASan-Build lokal erfolgreich, keine Warnung aus `perf.h`.
  - Testsuiten viermal mit dem Endstand: Release und ASan, je mit `PERF_LOG: 10` und ohne. Alle vier gleich: beide Kartenwechsel (`flow2b`) kommen an, `actions.py` ohne Framing-Fehler, `t2d` 51/51, `t2d16` 15/15, `q2c` (7 Szenarien) ohne neue `syserr`-Zeilen, `q3c` mit der einen erwarteten Zeile (`wrong QUEST_WAIT request! : 4`), Fuzzing Handshake/Login/Spiel ohne Prozessende, offene Deskriptoren am Ende wie am Anfang, sauberer Stopp. Ohne `PERF_LOG` keine `PERF`-Zeilen.
  - ASan: keine Speicher- oder UB-Meldung; nur die aus 4a–4c bekannten LeakSanitizer-Berichte beim Prozessende (höchstens 12.814 Byte/435 Allokationen je Spielkern, 2.000/31 `db`).
  - CI (`build`, FreeBSD clang + Windows MSVC): Läufe 51021530226 (`6af841e`) und 51024196565 (`0186df6`, Endstand des Codes) erfolgreich; Zahl der Warnzeilen wie im letzten 4c-Lauf (49675854904).
- **Offene Punkte / Projektinhaber:** `[5c-05]` freigeben (⚑ Entscheidungen). Kein FreeBSD-/Windows-Laufzeittest. Für echte Werte: auf eigener Hardware mit vollem Datenbestand `PERF_LOG: 60` einschalten.
- **Hinweis:** Messwerkzeuge (`/tmp/5a/tools`: `bootrun.py`, `load.py`, `scen.sh`, `mobs.py`) und Rohdaten liegen nur in der Arbeitsumgebung, nicht im Repo. Die Testkonten `perfload01–30` wurden aus der Test-Datenbank wieder gelöscht.

---

## Schritt 5b — Start-, Quest-/Daten-Ladeketten & I/O optimieren

- **Durchgang / Zeit:** 1 · 22.12.2026, ca. 12:15–14:00 (Europe/Berlin)
- **Modell / Rolle:** Claude Sonnet 5.6 (vorgesehen war Claude Sonnet 5.5) · Performance & I/O Engineer
- **Branch-Prüfung vorher/nachher:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nicht verändert. Kein `git stash`/`reset`.
- **Commits:** `src@433fc79` (Itemnamen-Suche), `src@24b5ac6` (Kartenattribute), `src@6283622` (Dateisystemabfragen Quests), `src@46db466` (Logzeilen), `src@0dcbb76` (`db`-Protos), `src@ba1bd88` (Skriptordner auflisten); Doku-Commit in beiden Server-Repos.
- **Client-Abgleich-Status:** keine Paket-, Struktur-, Protokoll-, DB- oder Datenänderung → kein Client-Gegenstück.

### Änderungen
| Nr. | Änderung | Stelle | Gemessene Wirkung |
|---|---|---|---|
| 1 | `GetVnumByOriginalName` suchte linear (`strncasecmp` über 5.748 Items) – laut Callgrind **58 % aller Instruktionen** des Kernstarts, weil die Drop-Tabellen meist Nummern nachschlagen, die in keinem Namen vorkommen. Jetzt sortierter Namensindex; Ergebnis wie bisher (erstes Item in vnum-Reihenfolge, dessen Name so beginnt, ohne Groß/Klein). War in 5a nicht als Ursache erkannt | `game/item_manager.cpp:79` (Aufbau), `:681` (`BuildNameIndex`), `:698` (Suche) | Kern 1 1,53 → 1,05 s; `SpecialItemGroup` 0,34 → 0,03 s |
| 2 | `CAttribute` belegte jede Zelle erst mit 0 und überschrieb sie dann; Umwandlung über Zeilenzeiger. Jetzt ohne Vorbelegen, flache Kopie | `libgame/attribute.cpp:20` (`Alloc`), `:98` (Konstruktor) | `server_attr` 0,15 → 0,12 s (Kern 1) |
| 3 | Quest-Ordner: `exists` + `is_directory` je einmal statt doppelt; NPCs ohne Skriptordner werden sofort übersprungen | `game/questnpc.cpp:46` (`NPC::Set`), `questmanager.cpp:1706` (`RegisterNPCVnum`) | allein nicht messbar |
| 4 | Einzelzeilen beim Laden auf Log-Stufe 1, je Datei eine Summenzeile: **35.075 → 5.071 Zeilen** (3,5 → 0,48 MB) | siehe Liste unten | Kern 1 0,96 → 0,83 s (Versuchsreihe 1) |
| 5 | `db`: `mob_proto.txt`/`item_proto.txt` nur noch einmal gelesen (`Rewind`); Apply-Typ-Tabelle `static` statt je Aufruf neu (laut Callgrind 35 % der `db`-Instruktionen) | `db/ClientManagerBoot.cpp:277`, `:634`, `CsvReader.h:274`, `ProtoReader.cpp:380` (`get_Item_ApplyType_Value`) | `db` 0,24 → 0,18 s; `InitializeItemTable` 0,13 → 0,06 s |
| 6 | Jeder vorhandene Skriptordner wird einmal aufgelistet, statt jeden der rund 23 Ereignisnamen zu suchen | `game/questnpc.cpp` (`NPC::Set`) | erfolglose `stat` unter `quest/object` 17.820 → 970 (mit 3) |

Zeilennummern Stand `src@ba1bd88`.

**Geänderte Logmeldungen** (Stufe 0 → 1, im Release nicht mehr ausgegeben, im Debug-Build weiterhin; `syserr` unverändert):
- `questnpc.cpp`: `QUEST loading %s : %s [STATE] %s`
- `questmanager.cpp` (`RegisterNPCVnum`): Objektpfad-Zeile und vnum-Zeile
- `mob_manager.cpp`: `MOB: #…`, `MOB_SPLASH …`, `GROUP: …`, die zwei Mitgliederzeilen der Gruppen
- `item_manager_read_tables.cpp`: `DROP_ITEM_GROUP` (zwei Stellen), `MOB_ITEM_GROUP`, `ETC_DROP_ITEM`, die Eintragszeilen (`name … count … prob … rare`, `… count … rare`, `name … pct … count` zweimal, `… %d %d`)

**Neu (Stufe 0):** `MOB: N protos, N groups, N group groups loaded`, `SPECIAL_ITEM_GROUP:`/`MOB_ITEM_GROUP:`/`DROP_ITEM_GROUP: N groups read from <Datei>`, `ETC_DROP_ITEM: N entries read from <Datei>`, `QUEST: N state scripts loaded`.

**Nebenwirkung:** `syslog.log` wird beim Start seltener von selbst auf die Platte geschrieben (weniger Zeilen); die Zeile `<boot> BOOT data processed` kann bis zu 1 s später in der Datei erscheinen (`flush_every(1s)`, `libthecore/log.cpp`). Deshalb zeigt die Wanduhr-Messung von außen ohne `PERF_LOG` für Kern 1 1,02 s statt der intern gemessenen 0,79 s. Skripte, die auf diese Zeile warten, sind davon nur um diese Spanne betroffen.

### Vorher/Nachher (Release, Linux, 2 CPU-Kerne; Sekunden ab Prozessbeginn, Median (min–max))
Abschlussreihe, Stand `src@3c39ad4` gegen `src@ba1bd88`, abwechselnd gemessen. Warm je 5 Läufe, kalt (Seiten-Cache vor dem `db`-Start geleert) je 3 Läufe.

| Prozess | warm vorher | warm nachher | warm, `PERF_LOG` aus: vorher → nachher | kalt vorher | kalt nachher |
|---|---|---|---|---|---|
| `db` bis bereit | 0,22 (0,20–0,24) | **0,19** (0,16–0,21) | 0,22 → 0,16 | 0,19 (0,19–0,22) | **0,16** (0,13–0,16) |
| Auth bis Hauptschleife | 0,01 | 0,02 | 0,02 → 0,02 | 0,07 | 0,06 |
| Kern 1 bis BOOT verarbeitet | 1,47 (1,44–1,53) | **0,72** (0,71–0,85) | 1,54 → 0,79 | 2,45 (2,43–2,82) | **1,85** (1,83–2,55) |
| Kern 2 | 1,55 (1,48–1,59) | **0,78** (0,77–0,92) | 1,54 → 0,81 | 1,52 (1,51–1,59) | **0,80** (0,79–0,82) |
| Kern 3 | 1,46 (1,41–1,53) | **0,70** (0,65–0,72) | 1,41 → 0,67 | 1,42 (1,36–1,43) | **0,66** (0,64–0,68) |

| Phase (Messpunkte 5a, warm, Median) | Kern 1 | Kern 2 | Kern 3 |
|---|---|---|---|
| Quest-Manager `Initialize` | 0,133 → 0,078 | 0,133 → 0,073 | 0,136 → 0,073 |
| – darin/danach `boot.quest.NPC_Set` (Summe) | 0,196 → 0,077 | 0,190 → 0,072 | 0,197 → 0,073 |
| Warten auf BOOT-Paket der `db` | 0,068 → 0,068 | 0,068 → 0,068 | 0,069 → 0,068 |
| `CInputDB::Boot` gesamt | 1,240 → 0,551 | 1,326 → 0,617 | 1,211 → 0,538 |
| – Mob-Tabelle | 0,112 → 0,042 | 0,106 → 0,039 | 0,112 → 0,041 |
| – Item-Tabelle | 0,025 → 0,013 | 0,027 → 0,012 | 0,026 → 0,012 |
| – CommonDropItem | 0,066 → 0,001 | 0,062 → 0,001 | 0,066 → 0,001 |
| – SpecialItemGroup | 0,344 → 0,013 | 0,349 → 0,012 | 0,355 → 0,013 |
| – MonsterDropItemGroup | 0,177 → 0,006 | 0,175 → 0,006 | 0,179 → 0,006 |
| – `SECTREE_MANAGER::Build` | 0,458 → 0,414 | 0,529 → 0,479 | 0,395 → 0,379 |
| – darin `server_attr` | 0,147 → 0,120 | 0,220 → 0,190 | 0,166 → 0,145 |
| – darin `regen.txt` | 0,291 → 0,271 | 0,288 → 0,272 | 0,212 → 0,215 |
| – `CMotionManager::Build` | 0,060 → 0,059 | 0,060 → 0,058 | 0,061 → 0,060 |

`db` (Kern-unabhängig): `InitializeTables` 0,160 → 0,104 s, `InitializeItemTable` 0,114 → 0,058 s, `item_proto.txt` 0,028 → 0,015 s, `mob_proto.txt` 0,009 → 0,006 s.

Die erste Reihe (je Zwischenstand 5 warme Läufe, Kern 1 intern): vorher 1,53 · nach 1: 1,05 · nach 2: 0,96 · nach 3: 0,99 · nach 4: 0,83 · nach 5: 0,77 s (Änderung 5 betrifft nur die `db`; der Unterschied 0,83/0,77 ist Streuung).

**Was übrig ist:** vor allem das Erzeugen der rund 24.000 Mobs (`regen_load`: laut Callgrind etwa 94 % Spawnen, 6 % Parsen), LZO-Entpacken der Kartenattribute, Motion-Daten und 68 ms Warten auf den nächsten Puls (`[5c-05]`).

### Gleichheitsnachweis
- Testwerkzeug außerhalb des Repos (`/tmp/5b/harness`: `zz_dump.cpp`, nur für den Vergleich in den Quellbaum kopiert, nicht eingecheckt): schreibt nach dem Start je Kern alle geladenen Daten als Text – Item-/Mob-Tabellen (Hash aller Bytes je Eintrag, damit auch die von der `db` gelieferten Protos), alle Drop-/Spezialgruppen, Mob-Gruppen, Motion-Dauern, je Sectree alle 128×128 Attributwerte samt Speicherart, Regen-Einträge, NPC-Skripte (Hash je Code/Bedingung) und registrierte NPC-Nummern (rund 41.000–43.000 Zeilen je Kern).
- **Kern 1–3: Ausgaben vor und nach den Änderungen byte-identisch** (auch zwischen zwei Läufen des alten Stands stabil); `syserr.log` beim Start identisch bis auf die Prozessnummer.
- Namenssuche zusätzlich gegen die alte lineare Suche: 172.277 Anfragen (alle Namensanfänge in drei Schreibweisen, Zahlen 0–99.999, Sonderfälle), 62.368 Treffer, **0 Abweichungen**.
- Die Lua-Quest-Zustände werden von den Änderungen nicht berührt; geprüft über die Quest-Suiten.

### Verifikation
- Release- und ASan-Build lokal erfolgreich, keine neuen Warnungen.
- Testsuiten Release und ASan: beide Kartenwechsel (`flow2b`) kommen an, `actions.py` ohne Framing-Fehler, `t2d` 51/51, `t2d16` 15/15, `q2c` ohne neue `syserr`-Zeilen, `q3c` mit der einen erwarteten Zeile (`wrong QUEST_WAIT request! : 4`), Fuzzing Handshake/Login/Spiel ohne Prozessende, Deskriptoren am Ende wie am Anfang, sauberer Stopp.
- ASan: keine Speicher- oder UB-Meldung; LeakSanitizer beim Prozessende wie in 5a (12.814 Byte/435 je Spielkern, 2.000/31 `db`).
- CI (`build`, FreeBSD clang + Windows MSVC): Läufe 51053766620 (`0dcbb76`) und 51053950184 (`ba1bd88`, Endstand) erfolgreich; Zahl der Warnzeilen wie im letzten 5a-Lauf.
- Nicht geprüft: Laufzeit unter FreeBSD und Windows; Gewinn mit echtem Datenbestand.

### Offene Punkte / Projektinhaber
- Keine Entscheidung nötig. Befunde für 5c: `[5c-11]`, `[5c-12]`.
- Nicht umgesetzt (Nutzen zu klein oder Eingriff außerhalb 5b): paralleles Laden, binäre Cache-Formate, `CTextFileLoader` mit weniger Kopien, mehrfaches Lesen derselben `motlist.txt`.

---

## Schritt 5c — Caching, Query-/Tick-Effizienz & Lastverhalten

- **Durchgang / Zeit:** 1 · 22.12.2026, ca. 15:25–17:50 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 · Performance & I/O Engineer (tiefe Kern-/Netzwerk-/DB-Arbeit, wie in WORKFLOW für diesen Fall empfohlen)
- **Branch-Prüfung vorher/nachher:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nicht verändert. Kein `git stash`/`reset`.
- **Commits:** `src@66e65d1` (`[5a-04]`), `src@446a915` (`[5c-05]`), `src@bed1e6c` (`[5c-06]`), `src@a96b036` (`[5c-07]`), `src@0f37e4c` (`[5c-03]` Code), `src@7f704e6` (`[5c-11]`), `src@f634a97` (`[5c-12]`), `src@eb15aee` (`[5c-10]`), `src@75541d3` (`[5c-05]` Nachtrag `FlushOutput`), `src@1c3f730` (`[5c-06]` MSVC-Warnung), `srv@203b062` (`[5c-03]` `log.sql` + Migration); Doku-Commit in beiden Server-Repos.
- **Client-Abgleich-Status:** keine Paket-, Struktur- oder Protokolländerung, Drahtformat unverändert → kein Client-Gegenstück, `cl:Documents/TODO.md` unverändert. Datenbankschema unverändert bis auf die freigegebene Engine-Umstellung von `log`.

### Änderungen
| Eintrag | Änderung | Stelle (Stand `src@1c3f730`) |
|---|---|---|
| `[5a-04]` | `select`-Backend beachtet `oneshot` bei `FDW_WRITE` (wie kqueue); `fdwatch_check_event` ohne zweite lineare Suche. `CLIENT_DESC` meldet die Schreibbeobachtung an, wenn Daten in den Puffer kommen (vorher dauerhafte Beobachtung aus `Connect()`, die jeden Durchlauf ein leeres Ereignis lieferte) | `libthecore/fdwatch.cpp:313` (`fdwatch_add_fd`), `:463` (`fdwatch_check_event`); `game/desc_client.cpp:99`, `:240`/`:243` (`RequestWrite`), `:271` |
| `[5c-05]` | `heart_idle` schläft nicht mehr bis zum Puls, sondern ruft eine Wartefunktion mit der Restzeit auf; Spielkern/Auth: `io_wait` → `io_loop(fdw, Restzeit)`, `db`: `DBIoWait` → `CClientManager::ProcessIO`. Pulsrechnung, `thecore_pulse`, Pulse je Sekunde und Spiellogik bleiben am Puls. EINTR ist kein Fehler mehr (vorher hätte ein Signal während `fdwatch` die Hauptschleife beendet). kqueue: Zeitlimit µs → ns korrigiert. Schalter `MAINLOOP_EVENT_WAIT` (Standard 1). Nachtrag: `DESC::FlushOutput` (Beenden) schreibt Ausgaben anderer Verbindungen, deren einmaliges Schreibereignis es abfängt (kqueue würde sie sonst verlieren) | `libthecore/heart.cpp:61`–`80`, `:107`; `heart.h`; `libthecore/fdwatch.cpp:62` (kqueue); `game/main.cpp:76`–`90` (`io_wait`), `:360` (Einschalten), `:740` (`io_loop`), `:760` (EINTR); `game/config.cpp:315`; `db/ClientManager.cpp:205` (`DBIoWait`), `:223` (Einschalten), `:2961` (`ProcessIO`); `game/desc.cpp:650`, `:686` |
| `[5c-06]` | Quest-Flags je `GD::QUEST_SAVE` als ein mehrzeiliges `REPLACE` + ein `DELETE … OR …` (je ≤ 256 Zeilen) statt einer Abfrage je Flag; Reihenfolge je Flag exakt, Namen maskiert | `db/ClientManager.cpp:473` (`QUERY_QUEST_SAVE`) |
| `[5c-07]` | `UPDATE account SET last_play=NOW()` der Auth asynchron (`DBManager::Query`) statt `DirectQuery` in der Hauptschleife | `game/db.cpp:419` |
| `[5c-03]` | `INSERT DELAYED` → `INSERT` (8 Stellen; sonst nirgends `DELAYED`). `srv:sql/log.sql` alle Tabellen InnoDB; neues `srv:sql/migration/5c_log_innodb.sql`; `3d_engine_innodb_VORSCHLAG.sql` verweist darauf | `game/log.cpp:41`, `:55`–`:197`; `srv:sql/…` |
| `[5c-11]` | `stable_priority_queue` als Binärheap mit Einfügezähler (gleiche Reihenfolge) | `game/stable_priority_queue.h` |
| `[5c-12]` | `sys_log` prüft die Stufe vor dem Formatieren (`_sys_log_enabled`) | `libthecore/log.h:10`, `:17`; `log.cpp:89`–`110` |
| `[5c-10]` | alte Profiler-Reste entfernt (`s_dwProfiler`, `thecore_profiler`, `num_events_called`, `*_bytes_written`, 18 kommentierte `PROF_UNIT`, 5 Includes) | `game/main.cpp`, `desc.cpp`, `battle.cpp`, `char_battle.cpp`, `questnpc.cpp`, `input_main.cpp`, `item.cpp`; `libthecore/main.*`, `heart.cpp`; `db/ClientManager.cpp` |

### Messaufbau
Release (RelWithDebInfo), Linux, 2 CPU-Kerne, MariaDB 10.11 auf demselben Rechner (ext4, schneller Datenträger), `PASSES_PER_SEC: 60`, `db` 60 Pulse/s, `db` + Auth + Kanal 1 Kern 1–3, `PERF_LOG: 10`. Messreihe je Stand: 60 s Leerlauf (CPU, Aufwachen des Hauptthreads je Sekunde), 30 Anmeldungen nacheinander, 20× Kartenwechsel Kern 1 ↔ Kern 2 (40 Wechsel), 30 gleichzeitige Clients 30 s (Bewegen, alle 1 s Chat mit Echo-Messung; `CONNECT_LIMIT_EXEMPT_IP` nur in der Laufzeitkopie, danach zurückgesetzt), 30 s Leerlauf danach. **Testclient mit `TCP_NODELAY`** wie der echte Client (`cl:src/EterLib/NetStream.cpp`); ohne `TCP_NODELAY` entspricht die Vorher-Reihe genau 5a (Anmeldung 357 ms), nachher misst der Testclient dann 40 ms eigene Nagle-Verzögerung zwischen `CLIENT_VERSION` und `ENTERGAME` (Anmeldung 81 ms). Vorher = `src@20cc305` (5b), nachher = Endstand. Werkzeuge und Rohdaten: `/tmp/5c` (nur Arbeitsumgebung).

### Vorher/Nachher: Antwortzeiten (Mittel / p95 in ms)
| Schritt | vorher | nachher |
|---|---|---|
| Auth `LOGIN3` → Erfolg | 66,6 / 66,8 | **11,5** / 12,8 |
| Verbindung + Handshake | 40,5 / 40,8 | **1,4** / 2,0 |
| `LOGIN2` → Charakterliste | 100,6 / 101,4 | **32,6** / 33,3 |
| Auswahl → `MAIN_CHARACTER` | 67,5 / 67,8 | **1,5** / 1,7 |
| `ENTERGAME` → im Spiel | 33,4 / 33,8 | **1,0** / 1,6 |
| **Anmeldung gesamt** (5a: 352) | 350,4 / 366,1 | **49,8** / 50,6 |
| `/warp` → `GC::WARP` (Quellkern) | 32,2 / 33,1 | **0,7** / 1,3 |
| `GC::WARP` → im Spiel (Zielkern) | 242,9 / 258,4 | **48,1** / 49,9 |
| **Kartenwechsel gesamt** (5a: 274) | 275,1 / 290,8 | **48,8** / 50,7 |

Zwischenstand nur mit `[5a-04]` + `[5c-05]` (`src@446a915`): Anmeldung 49,6 ms, Kartenwechsel 50,5 ms – der Gewinn stammt aus der Hauptschleife.

### Unter Last: 30 gleichzeitige Clients (Mittel / p95 in ms)
| Messpunkt | vorher | nachher |
|---|---|---|
| Chat-Echo (870 bzw. 840 Messungen) | 31,8 / 35,6 (max 39,4) | **4,2** / 11,2 (max 25,0) |
| Auth `LOGIN3` | 66,6 / 66,9 | 4,8 / 16,1 |
| `LOGIN2` → Charakterliste (neue Charaktere) | 141,7 / 167,0 | 65,8 / 66,7 |
| Auswahl → `MAIN_CHARACTER` | 75,5 / 85,9 | 11,8 / 13,5 |
| `ENTERGAME` → im Spiel | 33,6 / 36,3 | 2,7 / 4,6 |
| Fehler / Verbindungsabbrüche | 0 | 0 |

### Leerlauf (60 s, CPU eines Kerns / Aufwachen des Hauptthreads je s)
| Prozess | vorher | nachher |
|---|---|---|
| `db` | 0,37 % / 60 | 0,30 % / 63 |
| Auth | 0,32 % / 60 | 0,33 % / 60 |
| Kern 1 / 2 / 3 | 0,57 / 0,58 / 0,62 % / je 60 | 0,50 / 0,53 / 0,57 % / je 60 |

Kein Kreisen: im Leerlauf wacht jeder Prozess wie vorher einmal je Puls auf (`db` +3/s durch die Pakete der Kerne). Unter Last wacht Kern 1 rund 340-mal je Sekunde auf (je Paket statt je Puls). Nach der Last (30 s) gleiche Werte.

### Server-Innenzeiten
| Messpunkt | vorher | nachher |
|---|---|---|
| `LOGIN_BY_KEY` Kern ↔ `db` ohne Last / 30 Clients (`[5c-08]`) | 83 / 125 ms (p95 164) | 22–32 / 61–66 ms |
| `PLAYER_LOAD` Kern ↔ `db` ohne Last / 30 Clients | 50 / 58 ms | 0,1–1,3 / 11 ms |
| Auth-Anmeldung serverseitig (`auth.login_total`) | 49,9 ms | 11,0–12,5 ms |
| `DirectQuery` `last_play` in der Auth-Hauptschleife (`[5c-07]`) | 1,1–1,3 ms je Anmeldung (einmal 217 ms) | 0 (SQL-Thread: 1,2–1,4 ms) |
| `REPLACE INTO quest` je 10 s Warp-Test (`[5c-06]`) | 1.751–1.854 | 1 Anweisung je Speicherung (11 bei 11 Wechseln) |
| Wartezeit in der `db`-SQL-Warteschlange beim Warp-Test | 5,6 ms (p99 14) | 0,3 ms |
| Ereignis-Warteschlange push+pop bei 7.500 Elementen (`[5c-11]`, Mikrotest) | 0,94 µs | 0,22 µs |
| `sys_log(1, …)` im Release (verworfen, `[5c-12]`, Mikrotest) | 138–150 ns | 1,5 ns |

### `[5c-02]`/`[5c-03]`: Datenbank mit InnoDB (MariaDB 10.11, Testrechner)
| Messpunkt | vorher | nachher |
|---|---|---|
| Log-Zeile einzeln, eine Verbindung, 5.000 Zeilen (Median aus 3) | MyISAM + `DELAYED` 148 µs | InnoDB + `INSERT` 358 µs (MyISAM ohne `DELAYED` 107, Aria 500) |
| Log im Server `sql.log.exec` (SQL-Thread) | 0,5–0,6 ms | 0,9–1,0 ms, Warteschlange ≤ 2–3 |
| `db`-Start bis bereit (intern, 5 Läufe, Median (min–max)), `common`/`player` Aria bzw. InnoDB | Aria 0,21 (0,14–0,29) s | InnoDB 0,18 (0,15–0,23) s |
| Spieler-Speichern synthetisch, 3.000 `UPDATE player` / `REPLACE INTO item` (Median, zwei Reihen) | Aria 505–555 / 388–395 µs | InnoDB 331–344 / 342–355 µs |

Bewertung: `db`-Start gleich (Streuung), Spieler-Speichern mit InnoDB eher schneller, Log-Schreiben je Zeile langsamer (eigene Transaktion je Zeile). Die Hauptschleife ist davon nicht betroffen (SQL-Thread). Für sehr hohe Log-Last siehe `[5c-14]`. Die Messwerte hängen stark vom Datenträger ab (hier ohne Schreib-Barrieren).

### Verifikation
- **Builds:** Release, ASan und TSan lokal erfolgreich; keine neue Warnung in den geänderten Dateien (eine alte entfällt: `process_time_count`).
- **Testreihen Release** (Endstand, InnoDB-`log`; zweimal: vor und nach dem `FlushOutput`-Nachtrag): beide Kartenwechsel von `flow2b` exakt am Ziel (`dist 0,0`), `actions.py` 65 Befehle ohne Framing-Fehler, `q2c` ohne neue `syserr`-Zeilen, `q3c` mit der einen erwarteten Zeile (`wrong QUEST_WAIT request! : 4`), **`t2d` 51/51**, **`t2d16` 15/15**, Fuzzing Handshake/Login/Spiel ohne Prozessende (Spiel-Fuzzing schafft jetzt 19–28 statt 2 Sitzungen in 60 s, daher mehr erwartete `syserr`-Zeilen), Deskriptoren Start = Ende, sauberer Stopp (1,7–2,7 s).
- **Testreihen ASan/UBSan:** gleiche Reihe (Stand vor und nach dem `FlushOutput`-Nachtrag), gleiche Ergebnisse; keine ASan-/UBSan-Fehler; LeakSanitizer beim Prozessende wie bisher: Kerne je 12.814 B/435, `db` 2.016 B/32 bzw. 2.640 B/56 – dieselben zwei Wurzeln wie seit 4b (`QUERY_AUTH_LOGIN`-Login-Daten aus `t2d`, `InsertLogoutPlayer`), der indirekte Anteil wächst mit den Items im Cache der Testfigur.
- **ThreadSanitizer** (`/home/claude/build/server-tsan`, Flags nur im CMake-Cache): Leerlauf, `flow2b`, 5 Anmeldungen, 10 Kartenwechsel, 10 Clients 20 s mit Chat-Echo, `actions.py`, Beenden mit Spieler online – **keine Meldung**; Persistenzprüfung OK.
- **Persistenz und Ausfall (4c-Werkzeuge):** SIGTERM mit Spieler online → Stufe, Yang, Items, Ereignis-Flag vollständig in MariaDB (`persist.py` OK), Kerne 1,7–2,7 s, `db` 2,0 s, `FLUSH SUCCESS`; MariaDB-Ausfall 20 s im Betrieb: CPU aller Prozesse ≤ 0,5 %, `syserr` +4/+2 Zeilen wie in 4c, Ereignis-Flag sofort nach Wiederkehr in der DB, Sitzung lebt.
- **Quest-Speichern (`[5c-06]`):** 150 Zufallsläufe der alten und neuen Funktion gegen MariaDB (Doppel, Groß/Klein, End-Leerzeichen, Wert 0, 1–600 Flags je Paket) – Tabellen identisch; Quest-Szenarien (`flow2b`, `q2c`, `q3c`) mit alter und neuer `db` vom selben Datenbankstand → `player.quest` identisch.
- **Rückfallebene:** `MAINLOOP_EVENT_WAIT: 0` / `= 0` → alle Prozesse melden `0`, Anmeldung/Kartenwechsel wieder pulsgebunden (404/307 ms, gemessen während einer parallelen Übersetzung), Leerlauf 60 Aufwachen/s.
- **`log`-Migration:** frischer Import von `log.sql` (17 Tabellen InnoDB/Dynamic, keine Warnung), `5c_log_innodb.sql` auf einer Kopie der Test-`log`-DB (Zeilenzahlen aller 17 Tabellen gleich), danach auf die Test-DB angewendet; neue Logzeilen kommen an.
- **CI** (`build`, FreeBSD clang 23 + Windows MSVC): Lauf 51106987862 (`75541d3`) grün, meldete aber zwei neue MSVC-Warnungen C4267 (`EscapeString`-Länge in `[5c-06]`) → behoben in `1c3f730`; Lauf **51108896493** (`1c3f730`, Endstand des Codes) **FreeBSD und Windows grün**. Warnungen gegenüber dem 5b-Lauf 51053950184 (ohne Zeilennummern verglichen): keine neue, drei weniger (`process_time_count`, 5× C4456 aus den entfernten `profiler.h`-Includes); FreeBSD 420 → 419, Windows 846 → 841 Warnzeilen.
- **Nicht geprüft:** Laufzeit unter FreeBSD (kqueue) und Windows (`select`) – nur gebaut (⚑ Testlauf); mehr als 30 Clients; echte Netzlaufzeiten (Test auf 127.0.0.1).

### Bewusst behalten
- `[5c-04]` abgebrochene Ereignisse bleiben bis zum Termin in der Warteschlange (mit Heap O(log n), kein messbarer Nutzen).
- SQL-Ergebnisse bleiben am Puls (Spielkern-Logik) → Vorschlag `[5c-13]`.
- `[5c-09]` Ausgaben gehen sofort hinaus (mehr, kleinere `send`); bei > 100 Clients neu messen.
- `CProfiler` bleibt für den Admin-Befehl `PROFILE` → `[1b-05]`.
- Log-Zeilen weiter einzeln (kein Bündeln) → `[5c-14]`.

### Offene Punkte / Projektinhaber
- ⚑ `log`-Datenbank bestehender Installationen umstellen (`5c_log_innodb.sql`, **nach** dem Update der `game`-Programme, Backup vorher).
- ⚑ FreeBSD-/Windows-Laufzeittest der neuen Hauptschleife (Leerlauf-CPU, Anmelden, Kartenwechsel, Beenden); bei Problemen `MAINLOOP_EVENT_WAIT: 0`.
- Optional: Freigabe `[5c-13]` (SQL-Ergebnisse zwischen den Pulsen), Beobachtung `[5c-14]` (Log-Schreiblast).
- Neu für andere Schritte: `[1b-05]` (`CProfiler`/`PROFILE` ohne Inhalt). Nicht angefasst: `[4a-17]`, `[2a-14]`, `[2a-15]`, `[2b-*]`, `[4c-11]`, `[F-*]`.
- **Hinweis:** Messwerkzeuge (`/tmp/5c/tools`: `bench.sh`, `load.py` mit Chat-Echo und `TCP_NODELAY`, `idlecpu.py`, `logbench.py`, `savebench.py`, `engbench.sh`, `po.sh`, `questcmp.sh`, `tsanrun.sh`; Prüfprogramme `pq/pqtest.cpp`, `qsave/qsave.cpp`, `logtest/lt.cpp`) und Rohdaten liegen nur in der Arbeitsumgebung. Die Testkonten `perfload01–30` wurden wieder gelöscht; die Laufzeit-Konfiguration ist wiederhergestellt.

## `[F-12a]` — Kern-Fehler (Code-Korrektheit)

- **Durchgang / Zeit:** 1 · 22.12.2026, ca. 18:05–20:15 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 · Kern-/Korrektheits-Fehler (wie im Plan `[F-12]` vorgesehen)
- **Branch-Prüfung vorher/nachher:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos: nur `Documents/TODO.md` (Gegenstück `cl:[2b-09]`) über `docsync.sh`, kein Code. Kein `git stash`/`reset`.
- **Commits (`src`):** `6fb043b` `[2a-13]`, `74c920b` `[2a-14]`, `df9b008` `[2a-15]`, `af5af38` `[2b-10]`, `2a3dd4f` `[2b-09]`, `39cae74` `[2b-11]`, `fdac54f` `[2b-13]`, `f6488dd` `[2c-12]`, `dcc5d55` `[2c-13]`, `e53ad9a` `[2a-11]`, `d890aeb` `[1b-04]`, `2338111` `[1b-05]`, `59172e7` `[3d-12]`, `f180e4c` `[2a-12]`, `df83240` + `aaef484` `[4a-17]`, `4dc271d` `[2b-12]` Teil 1, `feea5ed` (drei neue CI-Warnungen aus diesem Durchgang); **`srv`:** `0c228ff` `[1e-04]`; Doku-Commit in beiden Server-Repos.
- **Client-Abgleich-Status:** kein Paket-, Struktur- oder Protokollwechsel, Drahtformat und DB-Schema unverändert. Ein Client-Gegenstück: `cl:[2b-09]` (Zielmenü-Knopf für den bewusst abgeschalteten `/vote_block_chat`) – nur im Client-TODO eingetragen, Client nicht geändert.

### Änderungen
| Eintrag | Nachweis vorher | Änderung | Stelle (Stand `src@feea5ed`) |
|---|---|---|---|
| `[2a-13]` | ASan-Prüfprogramm: Zeile ohne `:` liefert Reste der Vorzeile (`x` → `LEVEL: 120`), `PORT:13000` → `3000` | `parse_token` überspringt nur einen vorhandenen `:` und danach ein Leer-/Tabzeichen | `libthecore/utils.cpp:189` |
| `[2a-14]` | MSVC C4703; Schlüssel vor `section` dereferenziert uninitialisierten Zeiger, zweites `end` legt denselben Zeiger doppelt ab | `unique_ptr` je Abschnitt; Schlüssel außerhalb/`section` ohne `end` → `syserr` + Ladefehler, letzte offene `section` gemeldet | `game/blend_item.cpp:65` ff. |
| `[2a-15]` | `if (NULL == ch) … ch->GetName()` | Auslöser immer per `sys_log` (ohne Charakter `<system>`) | `game/cmd_general.cpp:248` |
| `[2a-11]` | `ShutdownOnFatalError` ohne Aufrufer; `g_bShutdown` erst nach der Hauptschleife gesetzt → `heartbeat`-Zweig unerreichbar | Funktion, drei Puls-Variablen, `heartbeat`-Zweig, zwei Funktoren, `extern` entfernt | `game/main.cpp:122`, `game/event.cpp` |
| `[2a-12]` | Annotation probeweise: 386 Meldungen | `_format(const char *, …)` mit `format(printf, 1, 2)`; 386 Stellen in 64 Dateien korrigiert (10× zu wenige Argumente, 7× `%s` mit Zahl, 11× überzählige, 4× Nicht-Literal, 5× Zeiger, ~350 Breiten; `time_t`/`lzo_uint` per Cast plattformfest); `_format` nutzt den ganzen Puffer | `libthecore/log.h:12`–`19`, `log.cpp:119`; Liste in TODO `[2a-12]` |
| `[2b-09]` | Rumpf nach `return;` tot; Befehl für `GM_PLAYER` freigegeben | Rumpf entfernt, Befehl bleibt registriert und wirkungslos (Client sendet ihn noch) | `game/cmd_gm.cpp:2633` |
| `[2b-10]` | clang `sometimes-uninitialized`, MSVC C4701 | ohne Koordinaten: Position des GM | `game/cmd_gm.cpp:826` |
| `[2b-11]` | clang `int-in-bool-context` | `bArg < 22`; Aufrufer übergeben nur 13/14/15–21 → Verhalten gleich | `game/input_main.cpp:1328` |
| `[2b-12]` (Teil 1) | `is_gm` `int(11)` bekam `'Y'`/`'N'` → immer 0, Strict-Modus verwarf die Zeile | `1`/`0` | `game/log.cpp:276`–`278` |
| `[2b-13]` | `items[byItemCount]` ohne Grenze (40) | weitere Zeilen → `syserr`, übersprungen | `db/ClientManagerBoot.cpp:484` |
| `[2c-12]` | clang `sometimes-uninitialized`, MSVC C4701 | `returnBool = false` | `game/questlua.cpp:77` |
| `[2c-13]` | UBSan „-4.41606e+10 is outside the range … 'int'“ | `QuestTimerPulses`: < 0/NaN → 0, > `INT_MAX` → `INT_MAX` (Spieler- und Server-Timer) | `game/questevent.cpp:13` |
| `[4a-17]` | Release `bb17db2`: Absturz Kern 1 bei entfernter Item-Vnum mit lebendem Item; +5,2 MB je `/reload p`; 1.014 `syserr`-Zeilen „duplicate vnum“ je Neuladen; NPCs behielten das alte (geleakte) `CMob` | `CMob` dauerhaft im Besitz von `CMobManager` (`m_map_pkMobStorage`), Aktualisierung an Ort und Stelle; entfernte Vnums bleiben für lebende NPCs; Gruppen frisch geladen; `CMotionManager::Build` ohne Leck (alte Sätze frei bzw. für entfernte Vnums behalten); Items mit entfernter Vnum behalten ihre Daten (`m_map_retiredProto`); `CTextFileLoader` gibt Knoten an den Pool zurück; `RebindMobProto` (ohne Wirkung) entfernt | `game/mob_manager.cpp:70`–`182`, `mob_manager.h`; `game/motion.cpp:278`, `:366`; `game/item_manager.cpp:66` ff., `item_manager.h:413`; `game/text_file_loader.cpp:21`–`44` |
| `[1b-04]` | nur die Dateien selbst nennen `CLock`/`CSemaphore` | `db/Lock.*`, `libsql/Semaphore.*` entfernt | – |
| `[1b-05]` | `CProfiler` sammelt seit 5c nichts | `game/profiler.h`, Instanz, Include, Admin-Befehl `PROFILE` entfernt | `game/input.cpp`, `game/main.cpp` |
| `[3d-12]` | `GroupSourcesByFolder` nie aufgerufen | `buildtool/` und `CMAKE_MODULE_PATH` entfernt | `CMakeLists.txt` |
| `[1e-04]` | kein C++-Rest (grep); `CMD`-Zeilen ohne Befehl, `oh.*` ohne Lua-Tabelle | `srv:share/conf/CMD` −4 Zeilen, `quest_functions` −7 `oh.*` (Quest-Objekte vorher/nachher identisch, 9.592 Dateien) | `srv@0c228ff` |
| CI-Nachtrag | Lauf 51137947853: 3 neue Warnungen (FreeBSD `fdwatch.cpp` `%d` mit `uintptr_t` – nur kqueue-Zweig, unter Linux nicht übersetzt; MSVC C4456 in meinem `motion.cpp`-Code; MSVC C4702 `OXEvent.cpp` – toter `return false;`, durch geänderte Inline-Entscheidungen jetzt gemeldet) | behoben | `libthecore/fdwatch.cpp:79`, `game/motion.cpp:366`, `game/OXEvent.cpp:112` |

### `/reload p` vorher/nachher (Laufzeitkopie: +100 Items, +20 Mobs, Mob 101 Stufe 1→2, Item 27001/Mob 102 entfernt, Originaldaten zurück; GM online mit Items 27001/27002/99050, lebende NPCs)
| Messpunkt | vorher (`bb17db2`) | nachher |
|---|---|---|
| Speicher Kern 1 (RSS) nach 1 / 6 Neuladen (Release) | +5,3 / +31,5 MB | +3,6 MB (einmalig) / +3,6 MB – danach **gleich** über 10 Neuladen |
| Item mit entfernter Vnum im Inventar | **Absturz** Kern 1 | läuft; Item behält alte Daten, `syserr` je Vnum; nach Rückkehr der Vnum normal gebunden |
| neue Vnums (Item 99050, Mob 69010) | nutzbar | nutzbar |
| `syserr` „duplicate vnum“ je Neuladen | 1.014 | 3 (echte Doppel aus `[4a-15]`) |
| NPC einer entfernten Mob-Vnum (Wolf 102) | altes `CMob` (Leck) | altes `CMob` gültig, Bewegungsdaten behalten (kein „cannot find motion“) |
| ASan/UBSan (6 + 3 Neuladen) | – | keine Meldung; LeakSanitizer beim Beenden wie vor F-12a |

### Verifikation
- **Builds:** Release, ASan/UBSan lokal (clang 18, Linux) ohne Fehler. **CI** (`build`, FreeBSD clang 23 + Windows MSVC): Lauf 51137947853 (`4dc271d`) grün, aber 3 neue Warnungen (s. Tabelle) → behoben in `feea5ed`; Lauf **51140572284** (`feea5ed`, Endstand des Codes) **FreeBSD und Windows grün**. Warnungen gegenüber dem 5c-Lauf 51108896493 (ohne Zeilennummern verglichen): **keine neue**; weg sind FreeBSD 4 (`sometimes-uninitialized` ×3, `int-in-bool-context`), Windows 6 (C4701 ×4, C4703, C4456 aus `profiler.h`); Warnzeilen FreeBSD 417 → 413, Windows 838 → 830 (gleicher Filter für beide Läufe). Die 386 Formatmeldungen aus `[2a-12]` sind behoben, bevor die Annotation wirkt (lokal 0 `-Wformat*`).
- **Testreihen Release** (`/tmp/f12a/reg.sh`, Originalkonfiguration, `db` + Auth + Kern 1–3): Stand `f180e4c` (rel1), `4dc271d` (rel2) und Endstand `feea5ed` (rel3): beide Kartenwechsel von `flow2b` am Ziel, `actions.py` 65 Befehle ohne Framing-Fehler, `q2c` ohne neue `syserr`-Zeilen, `q3c` mit der einen erwarteten Zeile (`wrong QUEST_WAIT request! : 4`; in rel2 zusätzlich 25 Zeilen „cannot create item by vnum 99050“ – Testitems aus den `/reload p`-Proben, danach aus der Test-DB gelöscht, rel3 wieder 1), **`t2d` 51/51**, **`t2d16` 15/15**, Fuzzing Handshake/Login/Spiel ohne Prozessende, Deskriptoren Start = Ende, sauberer Stopp (1,3–2,5 s). `syserr`-Meldungsarten gleich wie im 5c-Endlauf (Unterschiede nur zufällige Fuzzing-Bytes).
- **Testreihen ASan/UBSan** (Stand `4dc271d`): gleiche Reihe, gleiche Ergebnisse; **keine ASan-/UBSan-Meldung**; LeakSanitizer beim Beenden wie 5c: Kerne/Auth je 12.814 B/435 (Cube/Blend-Rohzeiger, `[4a-18]`), `db` mit den bekannten Wurzeln `QUERY_AUTH_LOGIN`/`InsertLogoutPlayer`.
- **Einzelproben:** `parse_token` und Quest-Timer-Umwandlung als Prüfprogramme (ASan bzw. UBSan, vorher/nachher); `blend.txt` mit Schlüssel vor der ersten `section` (ASan-Kern läuft, Meldung); `/mob_ld 101` ohne/mit Koordinaten; `/shutdown` als GM (Zeile „Accept shutdown command from KiTest.“, geordnetes Ende, ASan sauber); Shop mit 44 Zeilen (ASan-`db`, 4 Meldungen, danach zurückgesetzt); `loginlog2.is_gm` = 1 für die GM-Figur, mit global gesetztem `STRICT_TRANS_TABLES` wird die Zeile geschrieben (danach `NO_ENGINE_SUBSTITUTION` wiederhergestellt); `/reload p` vorher/nachher (Tabelle oben, Release + ASan); Quest-Objekte mit altem/neuem `quest_functions` identisch.
- **Nicht geprüft:** Laufzeit unter FreeBSD/Windows (nur CI-Build); `/reload p` mit mehreren Kernen gleichzeitig unter Last (nur Kern 1 mit GM online); ThreadSanitizer (keine Thread-Änderung); Vollvergleich der lokalen Linux-Warnungen (Vergleich über CI).

### Bewusst behalten
- `/vote_block_chat` bleibt als leerer Befehl registriert (Client sendet ihn, `cl:[2b-09]`).
- `/reload p`: Stufe/HP lebender NPCs ändern sich erst beim Neuerscheinen (ein vollständiges `SetProto` würde HP/Zustand aller NPCs zurücksetzen und Ereignisse doppelt starten). Daten entfernter Vnums bleiben bis zum Beenden im Speicher (nur bei lebenden Items/NPCs, klein).
- `[2b-12]` Teil 2 (Proto-Spiegel `mob_proto`/`item_proto` in der DB): Datenbedeutung → nur Vorschlag (⚑).
- Cube-/Blend-Einträge werden beim Beenden weiter nicht freigegeben (`[4a-18]`, unverändert).
- CMD-Einträge `polymorph_item`, `ma`, `mm`, `mc`: Herkunft unbekannt → nicht entfernt (`[1e-06]`).

### Offene Punkte / Projektinhaber
- ⚑ `[2b-12]` Teil 2: Größe 0 / Namensmaskierung / Spaltenlängen im Proto-Spiegel entscheiden.
- ⚑ `[1e-06]`: tote `CMD`-Einträge entfernen? ⚑ eigenes Admin-Werkzeug mit `PROFILE`? (`[1b-05]`).
- ⚑-Liste: Warnung zu `/reload p` ersetzt (jetzt sicher).
- Neu: `[2a-16]` (weitere printf-artige Funktionen ohne Prüfung, Vorschlag für `[F-12b]`), `[4a-19]` (`m_map_vid` tot), `[4a-20]` (16 Byte Login-Key beim Beenden der Auth, Beobachtung für `[F-12d]`).
- Nicht angefasst (andere Unterschritte): `[3a-08]`/`[3a-11]` (`[F-12b]`), `[2d-14]`, `[4c-11]`, `[2d-12]`/`[2d-13]`, `[5c-13]` (`[F-12c]`), lange Lastläufe (`[F-12d]`), `[4a-15]` (Datendateien, ⚑).
- **Hinweis:** Prüfprogramme und Rohdaten (`/tmp/f12a`: `reg.sh`, `reloadrun.sh`, `reloadp.py`, `protomod.py`, `mobld.py`, `h/pt.cpp`, `h/qt.cpp`, Läufe `reg_*`, `rl_*`) liegen nur in der Arbeitsumgebung. Testdaten zurückgesetzt (Shop 3, `sql_mode`, Laufzeit-Protos, `blend.txt`, Testitems mit Vnum 99050 aus der Test-DB gelöscht).

## Nachtrag `[F-12a]` — Proto-Spiegel (`[2b-12]`) und `CMD`-Einträge (`[1e-06]`)

- **Durchgang / Zeit:** Nachtrag · 22.12.2026, ca. 20:18–21:20 (Europe/Berlin)
- **Auftrag (Projektinhaber):** „2b-12 bereinige, 1e-06 prüfe genau“ – nur diese zwei Punkte.
- **Modell / Rolle:** Claude Opus 5.5 · Nachtrag zu `[F-12a]` (Kern-/Korrektheits-Fehler)
- **Branch-Prüfung vorher/nachher:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nur gelesen (kein Gegenstück, kein `docsync`). Kein `git stash`/`reset`.
- **Commits (`src`):** `df38ab5` `[2b-12]` (Code), `02d88e7` `[1e-06]` (Code); **`srv`:** `b1d535d` `[2b-12]` (Schema + Migration), `e043480` `[1e-06]` (`CMD`); Doku-Commit in beiden Server-Repos.
- **Client-Abgleich-Status:** kein Paket-, Struktur- oder Protokollwechsel. DB-Schema: nur Länge von 4 Namensspalten der Proto-Spiegel (vom Client nicht genutzt). Der Client sendet keinen der entfernten Befehlsnamen.

### Änderungen
| Eintrag | Nachweis vorher | Änderung | Stelle |
|---|---|---|---|
| `[2b-12]` Teil 2 | `db` mit `STRICT_TRANS_TABLES`: genau 1.342 abgewiesene `REPLACE` – 1.328× „Data truncated for column 'size'“, 7× „Data too long for column 'name'“, 7× „… 'locale_name'“ (1.338 Mob- + 4 Item-Zeilen). Ohne Strict-Modus: `size` = `''`, 14 Namen still gekürzt. Namen unmaskiert in `"%s"`. | `size`: 1–3 → `'SMALL'`/`'MEDIUM'`/`'BIG'`, sonst (0 = `MOBSIZE_RESERVED`, Feld leer) → `NULL`; `name`/`locale_name`/`folder` mit `CDBManager::EscapeString` maskiert, in `'…'` | `src:src/db/ClientManagerBoot.cpp:1291` (`MobSizeSQL`), `:1304` (`EscapeProtoText`), `:1309`, `:1431` |
| `[2b-12]` Schema | Proto-Namen bis 64 Byte (`CHARACTER_NAME_MAX_LEN`/`ITEM_NAME_MAX_LEN`), Spalten 24; längste Namen 30 (`*_proto.txt`) bzw. 44 Byte (`*_names.txt`) | `mob_proto.name` `varchar(64)`, `mob_proto.locale_name`, `item_proto.name`/`locale_name` `varbinary(64)` – verlängert statt gekürzt | `srv:sql/player.sql`, neu `srv:sql/migration/f12a_proto_namen_64.sql` |
| `[1e-06]` | `CMD` Z. 21/33–35 ohne Befehl in `cmd_info` (exakter Vergleich `strcasecmp`), still übergangen | 4 Zeilen entfernt; unbekannte Namen → `syserr` „CMD: unknown command '…', privilege N not applied“ | `srv:share/conf/CMD`; `src:src/game/cmd.cpp:516`/`:532` |

### Belege
- **Bedeutung von Größe 0 (`[2b-12]`):** `get_Mob_Size_Value` (`src:src/db/ProtoReader.cpp:484`) gibt 1–3 für `SMALL`/`MEDIUM`/`BIG` zurück, für alles andere 0; `EMobSizes` nennt 0 `MOBSIZE_RESERVED` (`src:src/common/length.h:457`), `MOBSIZE_*` wird im Code sonst nirgends verwendet, kein Spielcode liest die Mob-Größe (`bSize` im Spiel nur bei Items). `mob_proto.txt`: Spalte `SIZE` bei **allen 1.338** Zeilen leer. Original-Dump `player.sql`: alle 1.334 Zeilen `''` (Fehlerwert einer `enum`-Spalte). Schema: `enum('SMALL','MEDIUM','BIG') DEFAULT 'SMALL'`, `NULL` erlaubt. → `NULL` hält die Bedeutung „nicht gesetzt“; `'SMALL'` hätte einen Wert erfunden.
- **Übrige Spalten:** `set`-Spalten (`ai_flag`, `setRaceFlag`, `setImmuneFlag`, `item_proto.immuneflag`) bekommen Bitmasken – für `set` gültig; Typ/Untertyp/Flags sind `tinyint`/`int`. Im Strict-Lauf vorher gab es außer `size`/`name`/`locale_name` **keine** weitere Meldung.
- **Spiel liest die Tabellen nicht:** keine Abfrage auf `mob_proto`/`item_proto` in `game`/`db` außer diesen `REPLACE`; Protos werden nur aus `conf/*.txt` geladen; keine Quest (Quelltexte und 9.592 Objekte) nennt die Tabellen.
- **Maskierung:** vorhandene Hilfe `CDBManager::EscapeString` (direkte Verbindung `SQL_PLAYER`, `mysql_real_escape_string`), Puffer 2 × Feldgröße + 1.
- **`[1e-06]` Herkunft:** `ma`/`mc`/`mm` standen in der Upstream-Geschichte (`4e67932`, `34000c3`, `329eb74`, `916c4c0`; ebenso `origin/rtw1x1-patch-1/-2`, Dez. 2025) als Namen von `do_mob_aggresive`/`do_mob_coward`/`do_mob_map` (`HIGH_WIZARD`). Im Wurzel-Commit `main@ff37302` heißen sie `mob_aggresive`/`mon_coward`/`mob_map`; die Angabe in F-12a („nie vorhanden“) ist damit korrigiert. `polymorph_item` gab es in keiner der 5 Versionen von `cmd.cpp` (immer `polyitem`). Abkürzungen: nur `interpret_command` sucht per Präfix (beim Eintippen), `interpreter_set_privilege` vergleicht exakt.
- **`[1e-06]` keine Nutzung:** `ACMD`/`cmd_info` (210 Namen), `questlua_*` (`command()` → `interpret_command`), Quests (nur `command("cube …")`, `command("gift")`), `quest_functions`, `share/conf/*`, Client: alle `/…`-Zeichenketten in `m2dev-client` (Python) und `m2dev-client-src` (C++) – keiner der vier Namen.
- **Neu gefunden – `CMD` wird nicht geladen (`[2d-17]`, ⚑, nicht geändert):** `config_init` liest `CMD` aus dem Arbeitsordner (`src:src/game/config.cpp:1139`), `install.py` verknüpft dort kein `CMD` (auch auf `main`). Laufzeitkopie ohne Verknüpfung: 0 Zeilen „Setting command privilege“; mit Verknüpfung 48. Gegenüber `CMD` sind dadurch 34 Befehle für niedrigere Stufen offen (z. B. `/shutdown` ab `HIGH_WIZARD`), 3 strenger, 11 gleich.

### Verifikation
- **Builds:** Release und ASan/UBSan lokal (clang, Linux) ohne Fehler, keine neue Warnung in den geänderten Dateien. **CI** Lauf **51154977804** (`02d88e7`): **FreeBSD und Windows grün**; Warnungen gegenüber Lauf 51140572284 (F-12a-Endstand, ohne Zeilennummern verglichen): **keine neue, keine weg** (FreeBSD 520, Windows 837 Zeilen mit „warning“, Unterschiede nur Prozessnummern in Node-Hinweisen).
- **`[2b-12]` frischer Import** aller `srv:sql/*.sql` (MariaDB 10.11, Strict-Modus global): fehlerfrei, Spalten 64. `db` (Release) einmal mit `STRICT_TRANS_TABLES` und einmal mit `NO_ENGINE_SUBSTITUTION` (jeweils frisches `player`): **0 `syserr`-Zeilen zu SQL** (vorher 1.342); Vergleich Tabelle ↔ Dateien: 1.338/1.338 Mobs, 5.598/5.598 Items, Namen und `locale_name` byte-genau wie geladen (179 Namen mit `'`), `size` bei allen Mobs `NULL`. Einzige Abweichung zur Rohdatei: `mob_names.txt` Vnum 10097 endet auf Leerzeichen, das der CSV-Leser beim Laden abschneidet (ganze Zeile per `Trim`, `src:src/db/CsvReader.cpp:113`; nicht der Spiegel). Probe mit `\` und `'` im Namen (Laufzeitkopie, Strict-Modus): korrekt gespeichert; `"` entfernt bereits der CSV-Leser. Danach Laufzeit-Protos zurück (md5 = Repo).
- **Migration:** auf der zurückgespielten Test-DB (alte Spalten 24) `f12a_proto_namen_64.sql` ausgeführt – Zeilenzahl gleich (1.358/5.848), danach `db` ohne Fehler.
- **Volle Testreihen im Strict-Modus** (`/tmp/f12a2/reg.sh`, `db` + Auth + Kern 1–3, global `STRICT_TRANS_TABLES`): Release (`df38ab5`) und ASan/UBSan: beide Kartenwechsel von `flow2b` am Ziel, `actions.py` 65 Befehle ohne Framing-Fehler, `q2c` ohne neue `syserr`-Zeilen, `q3c` mit der einen erwarteten Zeile, **`t2d` 51/51**, **`t2d16` 15/15**, Fuzzing Handshake/Login/Spiel ohne Prozessende, Deskriptoren Start = Ende, sauberer Stopp. **Kein SQL-Fehler** in einem `syserr` (weder „query failed“ noch „mysql_query error“); `log.loginlog2`, `log.log`, `log.command_log` geschrieben. ASan/UBSan: keine Meldung; LeakSanitizer beim Beenden wie in F-12a (Kerne/Auth je 12.814 B/435, `db` 2.000 B/31 mit den bekannten Wurzeln). → keine weiteren Strict-Modus-Fehler gefunden, daher kein neuer TODO-Eintrag dazu.
- **`[1e-06]`:** Release-Kern 1 + Auth mit vorübergehend verknüpfter `CMD` (danach entfernt): alte Datei → genau 4 Meldungen (`polymorph_item`, `ma`, `mm`, `mc`), 48 gesetzte Stufen; neue Datei → 0 Meldungen, dieselben 48 Stufen (Zeilen identisch).
- **Abschlusslauf** (Endstand `02d88e7`, `sql_mode=NO_ENGINE_SUBSTITUTION` wiederhergestellt): gleiche Reihe, gleiche Ergebnisse (`t2d` 51/51, `t2d16` 15/15, Fuzzing ohne Prozessende).
- **Nicht geprüft:** MariaDB 12.3.4 im Strict-Modus (nur 10.11 in dieser Runde; 12.3.4 lief in 3d mit gleichem Ergebnis bis auf die jetzt behobenen Ursachen); Zeichensatz-Kombinationen anderer `LOCALE` (z. B. `ymir` mit `euckr`-Verbindung auf `latin1`-Spalte) – getestet nur `english` (Verbindung `latin1`); Laufzeit unter FreeBSD/Windows (nur CI-Build).

### Bewusst behalten
- Dump-Daten in `player.sql` (`size` = `''` bei 1.334 Mobs, 150 Items ohne Gegenstück in `item_proto.txt`): Import setzt eigenen `SQL_MODE`, `db` überschreibt beim Start alle Proto-Zeilen; der Spiegel löscht keine Zeilen (verhält sich wie vorher).
- Empfehlung `sql_mode=NO_ENGINE_SUBSTITUTION` (README, `sql/Readme.txt`, `db.md`) bleibt – Entscheidung zum Strict-Modus beim Projektinhaber.
- `CMD`-Stufen der umbenannten Befehle nicht neu eingetragen (würde GM-Rechte ändern) → `[2d-17]`.

### Offene Punkte / Projektinhaber
- ⚑ Bestehende DB: `srv:sql/migration/f12a_proto_namen_64.sql` einmal ausführen (Pflichtliste).
- ⚑ Strict-Modus zulassen? (`[3d-08]`, Empfehlung: Live weiter `NO_ENGINE_SUBSTITUTION`).
- ⚑ ⚠️ `[2d-17]`: `CMD` wird nicht geladen – Laden freigeben und Stufen für `mob_aggresive`/`mon_coward`/`mob_map`/`polyitem` festlegen.
- **Testumgebung:** Test-DB aus der Sicherung vom Beginn zurückgespielt und danach das Migrationsskript angewendet (Spalten 64 wie im Repo), `sql_mode` zurück auf `NO_ENGINE_SUBSTITUTION`, Laufzeit-Protos unverändert, `CMD` der Laufzeitkopie = Repo-Stand, vorübergehende `CMD`-Verknüpfungen entfernt, Hilfsdatenbank gelöscht. Rohdaten und Hilfsskripte (`/tmp/f12a2`: `dbonly.sh`, `reg.sh`, `cmdtest.sh`, `scripts/cmp.py`, Läufe `reg_*`, `cmd_*`, `ci/`) nur in der Arbeitsumgebung.

## `[F-12b]` — Warnungsbestand und Formatprüfung

- **Durchgang / Zeit:** 1 · 22.12.2026, ca. 21:10–22:48 (Europe/Berlin; eine Unterbrechung durch Neustart der Umgebung, danach am Git-Stand fortgesetzt)
- **Modell / Rolle:** Claude Opus 5.5 (im Plan war Sonnet 5.5 vorgesehen) · Warnungsbestand `[3a-08]`, `[3a-11]` und – vom Projektinhaber freigegeben – Formatprüfung `[2a-16]`
- **Branch-Prüfung vorher/nachher:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nicht berührt (kein Client-Gegenstück: Drahtformat, Pakete und Übersetzungsschlüssel unverändert). Kein `git stash`; ein eigener, noch nicht gepushter Commit per `--amend` (nur Commit-Text) korrigiert.
- **Commits (`src`):** `a3901e0`, `9c12db6` `[2a-16]`; `2951ce1` `[3a-11]`; `e42e0de` (echter Fehler Buff), `1dd3f3e`, `553f26a`, `868d2af`, `cc1b6d7` (inkl. echter Fehler Spezialgruppe), `5ec6139`, `6dc781a`, `7577e33` `[3a-08]`; Doku-Commit in beiden Server-Repos.

### Warnungen vorher/nachher (eindeutige Fundstellen eigener Code, ohne `unused-parameter`)
| Compiler | vorher | nachher | Quelle |
|---|---|---|---|
| clang 18 (Linux, frischer RelWithDebInfo-Build) | 149 | **0** | `/tmp/f12b/build-base.log` → `build-new.log` |
| clang 23.1.7 (FreeBSD-CI) | 154 | **0** | Lauf 51154977804 → **51171976686** |
| MSVC `/W4` (Windows-CI) | 483 (+2× C4005 im Connector) | **401** (C4005 weg) | dieselben Läufe |
| Formatmeldungen mit neuer Annotation (`[2a-16]`, clang 18) | 58 (+716 „kein Literal“ ohne `format_arg`) | **0** | `/tmp/f12b/fmt2.log` |

Nach Kategorie: clang `sign-compare` 60 → 0, `unused-variable`/`-but-set-variable`/`-private-field`/`-const-variable`/`-function` 46 → 0, `logical-op-parentheses` 19 → 0, `missing-field-initializers` 9 → 0, `ignored-qualifiers` 8 → 0, je 2 `reorder-ctor`, `deprecated-copy-with-user-provided-copy`, `char-subscripts`, `misleading-indentation`, `sometimes-uninitialized` → 0, je 1 `delete-non-abstract-non-virtual-dtor`, `bitwise-instead-of-logical` → 0. MSVC: C4189 22, C4101 2, C4505 1, C4146 9, C4018 8, C4389 3, C4245 11, C5054 7, C4701 6, C4458 4, C4457 2, C4459 2, C4060 1, C4554 1 → 0; C4267 255 → 252 (3 durch geänderte Typen weg), C4244 66, C4456 61, C4702 22 unverändert (bewusst behalten, s. u.).

### Echte Fehler (über Warnungen/Formatprüfung gefunden)
| Fund | Nachweis | Änderung | Stelle (Stand `src@7577e33`) |
|---|---|---|---|
| `CBuffOnAttributes::ChangeBuffValue` | `-Wunused-variable` `old_value`/`new_value`: beim Wechsel des Bonuswerts zwischen zwei Werten ≠ 0 (`POINT_ENERGY`, `POINT_COSTUME_ATTR_BONUS` über `BuffOnAttr_ValueChange`, `char.cpp` Z. 3672) wurde nur der alte Anteil abgezogen, der neue nie gutgeschrieben; `Off()` zog später den neuen Anteil erneut ab → Werte dauerhaft zu niedrig | `ApplyPoint(new_value - old_value)` wie in `AddBuffFromItem`/`RemoveBuffFromItem` | `game/buff_on_attributes.cpp:116` |
| `GiveItemFromSpecialItemGroup` | MSVC C4701: `bSuccess` uninitialisiert zurückgegeben, wenn eine `Pct`-Gruppe nichts zieht (`GetMultiIndex` → 0; in den Daten z. B. Azrael's Chest 50186, Gruppe 53501) | `bSuccess = false`: Kiste bleibt, Meldung „nichts erhalten“ wie bei jedem Fehlschlag (vorher zufällig: Kiste ggf. ohne Inhalt verbraucht) | `game/char_item.cpp:7028` |
| `LC_TEXT("Attack :name[%s] Vnum[%d] …")` | Format: `%s` bekam `type->type` (`uint8_t`) → Zugriff auf Adresse 0–255, **Absturz** (nur `test_server`, vom Client auslösbar) | Name + Vnum übergeben | `game/input_main.cpp:1766` |
| Testausgabe „DAM … HP …“ | `-Wformat-extra-args`: drittes `%s` fehlte, „deathblow“ wurde nie angezeigt | `%s` ergänzt (sichtbare Textänderung nur `test_server`) | `game/char_battle.cpp:2357/2367` |
| Text als Formatstring | 22× `ChatPacket(type, buf)` / `DirectQuery(szQuery)`: ein `%` in Namen, Übersetzungen oder Abfragen wäre als Format gelesen worden | `"%s", buf` – Inhalt sonst byte-gleich | u. a. `pvp.cpp`, `guild_war.cpp`, `char_change_empire.cpp`, `questlua_pc.cpp` |
| `ChatPacket`/`SendNotice` (Härtung) | `vsnprintf` liefert die ungekürzte Länge: über 512 bzw. 255 Zeichen wurden Bytes hinter dem Puffer gesendet bzw. geschrieben; im aktuellen Code/Daten kein Auslöser gefunden | auf den Puffer gekürzt, negative Länge → nichts senden | `game/char.cpp:3990`, `game/desc.cpp:906`, `db/ClientManager.cpp:3094` |

### Änderungen ohne Verhaltensänderung
| Eintrag | Änderung | Nachweis |
|---|---|---|
| `[2a-16]` | `M2_PRINTF_FORMAT` an 16 Funktionen (Liste TODO `[2a-16]`; Methoden mit `this` als Index 1), `M2_FORMAT_ARG` an `locale_find`; Breiten `long`/`time_t`/`size_t` → `%ld`/`%lld`/`%zu`, bei `LC_TEXT` `(int)` am Argument (Schlüssel der Übersetzung bleibt) | 0 Formatmeldungen; Übersetzungen der genutzten Schlüssel passen (Ausnahme `[2a-17]`) |
| `[3a-11]` | `OS_*` → `M2_OS_*` (alle vier, 79 Stellen) | Rücktausch byte-gleich; Präprozessor 198/198 identisch; C4005 weg |
| `[3a-08]` ungenutzt | Variablen/Felder/Konstanten/`FN_cube_print` entfernt; Aufrufe mit Nebenwirkung behalten (`Summon`, `CQuestManager::GetPC`) | – |
| `[3a-08]` Vorrang | Klammern nach tatsächlichem Vorrang (19 Stellen, Absicht je Stelle geprüft), `|` → `||` | – |
| `[3a-08]` Vorzeichen | 39 Zählschleifen `size_t`; Bereichsprüfungen `x < 0 ||` ergänzt = bisheriges Verhalten; implizite Umwandlungen ausdrücklich; `-(int) x` statt Minus auf `DWORD` | – |
| `[3a-08]` Sonstiges | `const`-Rückgaben, Initialisierungsreihenfolge, `= default`-Kopierkonstruktoren, `final`, `INVALID_SOCKET`, `INVALID_MARK_ID` als `constexpr DWORD`, Enum-Casts, verdeckende Namen umbenannt, Einrückung, `switch` ohne `case` (Rumpf lief nie) entfernt, `default: return` in `do_stat_*` | – |

### Verifikation
- **Builds:** clang 18 Release und ASan/UBSan (Debug) lokal ohne Fehler und **ohne Warnung**; Debug-Build zeigte einen Fehler aus meinem Commit `1dd3f3e` (`count` nur im `assert`) → `5ec6139`. **CI** (`build`): Lauf 51164517438 (`2951ce1`), 51168979406 (`868d2af`) und **51171976686 (`7577e33`, Endstand Code): FreeBSD/clang 23 und Windows/MSVC grün**; gegenüber 51154977804 keine neue Warnung (Vergleich ohne Zeilennummern), Zwischenlauf 51168979406 zeigte 5 neue C4267 aus den `size_t`-Zählern → `6dc781a`.
- **Daten-Dump (`/tmp/5b/harness`, Kern 1–3):** geladene Daten vorher (`7a3961a`) und nachher (`7577e33`) **byte-identisch** (42.479 / 43.361 / 40.768 Zeilen), `syserr` beim Start gleich.
- **Testreihen Release** (`/tmp/f12b/reg.sh`, Originalkonfiguration, `db` + Auth + Kern 1–3), vorher (`7a3961a`) und nachher: `flow2b` beide Kartenwechsel am Ziel, `actions.py` 65 Befehle ohne Framing-Fehler, `t2d` 51/51, `t2d16` 15/15, `q2c` ohne neue `syserr`, `q3c` nur die bekannte Zeile `wrong QUEST_WAIT request! : 4`, Fuzzing (Handshake/Login/Spiel, Seed 4) alle Prozesse am Leben, geordnetes Beenden; Dateideskriptoren/Threads vor und nach gleich. Unterschiede nur zufallsbedingt (NPC-Spawns: `CHARACTER_ADD` 141/132, Fuzz-Nutzlasten in `syserr`), Meldungsarten in `syserr` gleich.
- **Testreihen ASan/UBSan:** nachher dieselbe Reihe, gleiche Ergebnisse, **keine ASan-/UBSan-Meldung**; LeakSanitizer beim Beenden wie bisher (Kerne/Auth je 12.814 B/435, `db` 2.016 B/32 – bekannte Wurzeln `[4a-18]`/Login). Vorher (`7a3961a`, ASan) identisch: gleiche Ergebnisse, keine Meldung, LeakSanitizer exakt gleich.
- **Nicht geprüft:** Laufzeit unter FreeBSD/Windows (nur CI-Build); `ChangeBuffValue` und Pct-Kiste ohne Treffer nicht zur Laufzeit nachgestellt (kein Testwerkzeug für Kostüm-/Energie-Boni bzw. erzwungene Zufallsziehung; Nachweis per Codeanalyse); MSVC-Formatprüfung (MSVC hat keine).

### Bewusst behalten
- MSVC C4267 (252) / C4244 (66): Breitenumwandlungen, Werte durch Protokoll/Daten begrenzt; pauschale Casts würden künftige echte Verluste verdecken → je Stelle passende Typen in einem eigenen Durchgang.
- MSVC C4456 (61): verdeckte lokale Namen in Unterblöcken; die 24 nicht-trivialen (nicht `it`/`buf`/`i`/`iter`) gesichtet, kein Fehler.
- MSVC C4702 (22): unerreichbarer Code hinter absichtlich abgeschalteten Upstream-Funktionen (Gildenkasse, MR-8 Pferdeskill, `blend_item`) – Entfernen gehört zur Dead-Code-Bereinigung.
- Eine lokale Abschaltung: `-Wmissing-field-initializers` nur um `stb_image_write.h` (Fremdbibliothek). `[[maybe_unused]]` mit Kommentar: `CDynamicPool::Clear` `count`, Gruppenkennungen in `item_manager.h`, `CHARACTER_MANAGER::dummy1`.
- Übersetzungsschlüssel unverändert (auch wo Code und `locale_string.txt` sich unterscheiden → `[2b-14]`).

### Offene Punkte / Projektinhaber
- ⚑ `[2b-14]`: 79 Spielertexte ohne Übersetzung (Texte liefern bzw. Schlüssel angleichen); ⚑ `[2a-17]`: Droprate-Anzeige (`%.1f` mit Ganzzahl, Übersetzung `%. 1f`).
- Neu (nicht geändert): `[2a-18]` `StringSplit` mit festem 30er-Feld, `[2a-19]` Windows `socket_t < 0` nie wahr, `[2c-14]` `party.check_item` Argumentprüfung verdreht, `[2d-18]` `pc.give_award*` setzt Quest-Texte unmaskiert in SQL.
- Nicht angefasst (andere Unterschritte): `[2d-17]` (⚑), `[2d-14]`, `[4c-11]`, `[2d-12]`/`[2d-13]`, `[5c-13]` (`[F-12c]`), Lastläufe (`[F-12d]`).
- **Hinweis:** Prüfwerkzeuge und Rohdaten (`/tmp/f12b`: `reg.sh`, `wx.py`, `lx.py`, `ppcmp.sh`, `syn.sh`, `lcuse.py`, Läufe `reg_*`, `dump_*`, CI-Logs) liegen nur in der Arbeitsumgebung.

## `[F-12c]` — Sicherheit und Stabilität

- **Durchgang / Zeit:** 1 · 22.12.2026, ca. 23:00 – 23.12.2026, ca. 00:25 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 (wie im Plan) · `[2d-14]`, `[4c-11]` (mit `[2a-19]`), `[5c-13]` (freigegeben 22.12.2026), Vorschläge `[2d-12]`/`[2d-13]`. Auf Anweisung („Nur f12c, die Punkte behandeln wir danach“) **nicht** angefasst: `[2d-17]`, `[2b-14]`, `[2a-17]`, `[2a-18]`, `[2c-14]`, `[2d-18]`.
- **Branch-Prüfung vorher/nachher:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Client-Repos nur gelesen (`[2d-14]`: Login-/Netzwerk-Code), kein Client-Gegenstück (Drahtformat und Pakete unverändert). Kein `git stash`, kein `reset`.
- **Commits (`src`):** `b08ff10` `[2a-19]`; `3a017f6` `[4c-11]`; `eca8a19` `[2d-14]`; `7e0ffaa` `[5c-13]`; Doku-Commit. **(`srv`):** `e16d487` `[4c-11]` (`start.py`/`stop.py`); `e40758f` `[2d-14]` (`share/conf/game.txt`); Doku-Spiegel.

### Änderungen
| Eintrag | Befund | Änderung | Stelle (Stand `src@7e0ffaa`) |
|---|---|---|---|
| `[2d-14]` | Nach dem Schlüsseltausch konnte eine Verbindung beliebig lange in der Auth-/Login-Phase bleiben (Pings beantworten reichte) | Zeitlimit je Phase ab `SetPhase`: `AUTH_PHASE_TIMEOUT` 60 s, `LOGIN_PHASE_TIMEOUT` 60 s, `SELECT_PHASE_TIMEOUT` 0 (aus); nur Client-Verbindungen; Log `NETGUARD: … phase … closing` | `game/desc.cpp:400`, `:483`; `game/desc_manager.cpp:231`; `game/net_guard.h:32`; `net_guard.cpp` (Schlüssel, Startzeile); `srv:share/conf/game.txt` |
| `[4c-11]` | Windows: kein Konsolen-Handler, `stop.py` mit `taskkill /F` → Spieler ungespeichert, `db`-Caches nicht geleert | `SetConsoleCtrlHandler`: `CTRL_C`/`CTRL_BREAK` → `shutdowned`; `CTRL_CLOSE`/`CTRL_SHUTDOWN` → `shutdowned`, Handler wartet; `CTRL_LOGOFF` unverändert. `start.py`: `CREATE_NEW_PROCESS_GROUP`; `stop.py`: `CTRL_BREAK_EVENT` über Hilfsprozess (`AttachConsole`), Warten wie Unix, `taskkill /F` nur nach Frist/ohne Signal mit Warnung, `is_running` per `OpenProcess`/`WaitForSingleObject` | `libthecore/signal.cpp:26`, `:48`; `srv:start.py`, `srv:stop.py` |
| `[2a-19]` | Windows: `socket_t` vorzeichenlos, `m_fdAccept < 0` nie wahr; `socket_tcp_bind` gab `int` zurück (Kürzung des `SOCKET`, MSVC C4244) | `socket_t`-Rückgabe, Prüfungen gegen `INVALID_SOCKET`; Grenze 65500 nur Unix | `libthecore/socket.cpp:132`, `:141`, `:196`, `:217`, `:269`; `socket.h:12`; `game/desc_manager.cpp:87`, `:126`; `db/ClientManager.cpp:154` |
| `[5c-13]` | SQL-Ergebnisse nur am Puls: jede SQL-Runde wartete bis zu einen Puls | Weck-Socketpaar (`libthecore/wakeup.*`), `CAsyncSQL::SetResultNotify` → `thecore_wakeup_signal` nach jedem `ReturnQuery`-Ergebnis; Verarbeitung im Hauptthread am Ende von `io_loop` (Kerne/Auth) bzw. `ProcessIO` (`db`); Schalter `MAINLOOP_SQL_WAKE` | `libthecore/wakeup.cpp`; `libsql/AsyncSQL.cpp:310`; `game/main.cpp:86`, `:307`, `:755`, `:835`; `db/ClientManager.cpp:214`, `:250`, `:3017`, `:3079`; `db/DBManager.cpp`, `db/Main.cpp` |

**`[2d-14]` – Client-Verhalten (nur gelesen):** `cl:src/UserInterface/AccountConnector.cpp` sendet `LOGIN3` sofort bei `PHASE_AUTH` (`__AuthState_RecvPhase`), trennt nach `AUTH_SUCCESS` selbst (`__AuthState_RecvAuthSuccess`), nach `LOGIN_FAILURE` nicht (`__AuthState_RecvAuthFailure` ruft nur `OnLoginFailure`); `cl:assets/root/intrologin.py` zeigt die Meldung, ein neuer Versuch ruft `Connect` (neue Verbindung, `CNetworkStream::Connect` → `Clear`). Kern: `PythonNetworkStreamPhaseLogin.cpp` sendet `LOGIN2` sofort in `SetLoginPhase`; bei Verbindungsende ruft `OnRemoteDisconnect` → `SetLoginPhase` (Login-Fenster neu). Charakterauswahl: keine Zeitbegrenzung im Client. → Grenzen 60/60 s schneiden keine normale Anmeldung ab, die Auswahl bleibt unbegrenzt.

**`[5c-13]` – Spiellogik-Sicherheit:** Die Ergebnisse laufen weiter nur im Hauptthread (kein neuer Thread greift auf Spielobjekte zu), an derselben Stelle wie die Paketverarbeitung seit 5c (nach den Netzwerkereignissen eines `io_loop`-Durchlaufs, nie in einem Puls oder Paket-Handler; kein Wiedereintritt: `io_loop` wird aus keinem Handler aufgerufen). Geprüfte Handler: Spielkern/Auth `QID_AUTH_LOGIN` (Verbindung über Login-Schlüssel, `SetLoginPending(false)`), `QID_SAFEBOX_SIZE`, `QID_LOTTO`, `QID_HIGHSCORE_REGISTER`/`_SHOW`, `QID_BLOCK_CHAT_LIST` (Charakter über PID), `FuncQuery`/`FuncAfterQuery` (Gildendaten/-ränge, Messenger-Liste), `QID_SPAM_DB`; `db` alle `QID_*` in `AnalyzeQueryResult` (Spieler-/Item-/Quest-/Affect-Laden, `QID_LOGIN_BY_KEY`, Lager, Speichern). Keiner hängt von der Pulsnummer oder davon ab, dass `event_process`/`CHARACTER_MANAGER::Update` unmittelbar vorher lief; die Reihenfolge „Paket vor/nach Ergebnis“ war seit 5c schon in beiden Richtungen möglich. `LOGIN_BY_KEY`/Spielerladen der Kerne laufen über `DG`-Pakete der `db` (schon seit 5c zwischen den Pulsen), die `db` selbst wird jetzt ebenfalls früher fertig. Signale werden zusammengefasst (Atomic, höchstens ein Byte bis zum Leeren; erst leeren, dann neu scharf schalten – die andere Reihenfolge hätte das Wecken dauerhaft verlieren können).

### Messungen `[5c-13]` (Release, Linux, 2 CPU-Kerne, MariaDB 10.11 lokal, 60 Pulse/s, `db` + Auth + Kern 1–3, `PERF_LOG: 10`; Messreihe wie 5c: `/tmp/f12c/bench.sh`; vorher = `c85f9e3`, nachher = `7e0ffaa`)
| Schritt (Mittel / p95 in ms) | vorher | nachher |
|---|---|---|
| Auth `LOGIN3` → Erfolg (30 nacheinander) | 3,9 / 16,4 | **1,2** / 1,9 |
| `LOGIN2` → Charakterliste | 24,8 / 25,3 | **1,3** / 1,7 |
| Anmeldung gesamt bis im Spiel | 34,0 / 47,2 | **7,5** / 10,9 |
| Kartenwechsel gesamt (40) | 48,8 / 50,0 | **28,1** / 30,0 |
| unter 30 Clients: Auth | 10,6 / 15,1 | **1,4** / 1,8 |
| unter 30 Clients: `LOGIN2` → Charakterliste (neue Charaktere) | 58,1 / 63,5 | **2,7** / 4,5 |
| unter 30 Clients: Auswahl → `MAIN_CHARACTER` | 13,0 / 16,3 | **1,4** / 2,1 |
| Chat-Echo unter Last (870) | 3,6 / 9,0 | 3,9 / 9,2 (gleich, Streuung) |
| Fehler / Abbrüche | 0 | 0 |

| Server-Innenzeit (`PERF`) | vorher | nachher |
|---|---|---|
| `login.db_login_by_key` Kern ↔ `db`, ohne Last / 30 Clients | 23–25 / 58 ms | **0,9–1,2 / 2,1–2,6 ms** |
| `auth.login_total` | 2,6–8,1 ms (p95 bis 20) | **0,8–1,0 ms** |

| Leerlauf 60 s (CPU % eines Kerns / Aufwachen des Hauptthreads je s) | vorher | nachher |
|---|---|---|
| `db` | 0,38 / 63,0 | 0,37 / 63,2 |
| Auth | 0,32 / 60 | 0,35 / 60 |
| Kern 1 / 2 / 3 | 0,52 / 0,58 / 0,57 / je 60 | 0,52 / 0,57 / 0,65 / je 60 |
| 30 s nach der Last | 0,37 / 0,33 / 0,57 / 0,63 / 0,60 | 0,33 / 0,37 / 0,57 / 0,57 / 0,67 |

Bewertung: Leerlauf unverändert (Unterschiede ±0,08 % = Streuung, gleiche Zahl Aufwachen – kein Kreisen). Der Rest beim Kartenwechsel (28 ms) ist nicht SQL-bedingt (Zielkern-Laden/Client-Ablauf, außerhalb dieses Schritts).

### Tests `[2d-14]` (`/tmp/f12c/t2d14.py`, Release)
| Fall | Grenze | Ergebnis |
|---|---|---|
| Auth: `KEY_RESPONSE` fehlt (`HANDSHAKE_TIMEOUT`, unverändert) | 5 s | zu nach 5,0 s |
| Auth: nach Schlüsseltausch untätig (Pings beantwortet) | `AUTH_PHASE_TIMEOUT: 5` | zu nach 5,0 s |
| Auth: nach `LOGIN_FAILURE` offen gelassen (wie der Client) | 5 s ab Phasenbeginn | zu nach 5,0 s |
| Auth: normale Anmeldung | 5 s | `AUTH_SUCCESS` |
| Kern: Login-Phase ohne `LOGIN2` | `LOGIN_PHASE_TIMEOUT: 5` | zu nach 5,0 s |
| Kern: Charakterauswahl untätig | `SELECT_PHASE_TIMEOUT: 8` | zu nach 8,0 s |
| vollständige Sitzung, 15 s im Spiel | – | offen |
| Standardwerte: Auth untätig | 60 s | zu nach 60,0 s |
| Standardwerte: Charakterauswahl 200 s (länger als `PING_EVENT_SECOND_CYCLE` 180 s) | aus | offen |
Kurze Werte nur in der Laufzeitkopie (`CONFIG` Auth/Kern 1), danach entfernt (Vergleich mit der Sicherung: gleich).

### Vorschläge (nur Analyse, Entscheidung Projektinhaber ⚑)
- **`[2d-12]` Admin-Schnittstelle:** Optionen (A) Passwortpflicht für alle Befehle außer `IS_SERVER_UP` (klein, ~1 h, Werkzeuge senden zuerst die Passwortzeile), (B) eigener Admin-Port `ADMIN_PORT` nur auf `127.0.0.1`, gleiche Rahmung, immer mit Passwort; Spielport dann nur `IS_SERVER_UP` (mittel, ~½–1 Tag, Werkzeuge ändern nur den Port), (C) Verschlüsselung (nicht empfohlen). **Empfehlung B** (mit A auf dem Admin-Port). Nebenbefund aus dem Code: Admin-Sitzungen bleiben in der Handshake-Phase und fallen unter `HANDSHAKE_TIMEOUT` (5 s) – nicht getestet. Einzelheiten TODO `[2d-12]`.
- **`[2d-13]` P2P:** (A) Betrieb über privates Netz/VPN + Firewall (kein Code), (B) `P2P_SECRET` mit Challenge-Response (`crypto_auth`, libsodium) vor `GG::SETUP`, neue `GG`-Pakete nur zwischen Servern, alle Kerne gleichzeitig aktualisieren, ohne Schlüssel bisheriges Verhalten + Warnung (mittel, ~½–1 Tag), (C) Strom verschlüsseln (nicht empfohlen). **Empfehlung:** ein Rechner → B optional, mehrere Rechner → A Pflicht, B empfohlen. Einzelheiten TODO `[2d-13]`.

### Verifikation
- **Builds:** clang 18 Release, ASan/UBSan und TSan lokal ohne Fehler; Release **ohne Warnung**; ASan/TSan (Debug, `assert` aktiv) nur die bekannte, nicht von hier stammende `-Wsign-compare` in `db/ProtoReader.cpp:204`. **CI** (`build`) Lauf **51188411139** (`7e0ffaa`, Endstand Code): **FreeBSD/clang 23 und Windows/MSVC grün**; Warnungen gegenüber F-12b-Lauf 51171976686 (ohne Zeilennummern verglichen): FreeBSD 0 → 0, MSVC **401 → 400** (C4244 `SOCKET` → `int` in `socket.cpp` weg, `[2a-19]`), **keine neue** – auch nicht in den nur unter Windows übersetzten Teilen (`signal.cpp`-Handler, `wakeup.cpp`-TCP-Paar).
- **Testreihen Release** (`/tmp/f12c/reg.sh`, Originalkonfiguration, `db` + Auth + Kern 1–3): `flow2b` beide Kartenwechsel am Ziel, `actions.py` 65 Befehle ohne Framing-Fehler, **`t2d` 51/51**, **`t2d16` 15/15**, `q2c` ohne neue `syserr`, `q3c` nur `wrong QUEST_WAIT request! : 4` (bekannt), Fuzzing Handshake/Login/Spiel (Seed 4) alle Prozesse am Leben, geordnetes Beenden 2,0–2,1 s; `syserr`-Meldungsarten gleich wie F-12b (`reg_new_rel`). Deskriptoren je Prozess +2 (Weck-Paar: Kerne 15 → 17, Auth 12 → 14, `db` 22 → 24), Start = Ende.
- **Testreihen ASan/UBSan:** dieselbe Reihe, gleiche Ergebnisse, **keine ASan-/UBSan-Meldung**, Meldungsarten gleich wie F-12b; LeakSanitizer beim Beenden wie bisher (Kerne/Auth je 12.814 B/435, `db` 2.032 B/33 – bekannte Wurzeln `QUERY_AUTH_LOGIN`/`InsertLogoutPlayer`, indirekter Anteil schwankt mit dem Item-Cache).
- **ThreadSanitizer** (`/tmp/f12c/tsanrun.sh`, alle Prozesse mit Weck-Socket): Leerlauf, `flow2b`, 5 Anmeldungen, 10 Kartenwechsel, 10 Clients 20 s mit Chat-Echo (0 Fehler), `actions.py`, Beenden mit Spieler online (Persistenz OK) – **keine Meldung**.
- **Persistenz/Ausfall (4c-Werkzeuge, Release):** SIGTERM mit Spieler online → Stufe, Yang, Items, Ereignis-Flag vollständig in MariaDB (`persist.py` OK), Kerne 1,6–1,8 s, `db` 2,0 s; MariaDB-Ausfall 18 s im Betrieb: CPU 0,3–0,7 % (5c: 0,2–0,6 %), `syserr` +4 (`db`)/+2 (Kern 1) wie in 4c/5c, Ereignis-Flag 0,5 s nach Wiederkehr in der DB, Sitzung lebt.
- **Rückfallebenen:** `MAINLOOP_SQL_WAKE: 0`/`= 0` → alle Prozesse melden `MAINLOOP_SQL_WAKE: 0`, `LOGIN2` 26,4 ms (= Stand 5c); `MAINLOOP_EVENT_WAIT: 0`/`= 0` → `MAINLOOP_SQL_WAKE: 0` (kein Paar), Anmeldung 401 ms (= vor 5c). Laufzeitkonfiguration danach aus der Sicherung wiederhergestellt (Vergleich gleich).
- **`stop.py`/`start.py` Unix-Pfad:** alte (`srv@367a25b`) und neue `stop.py` mit derselben `pids.json` gegen laufende Server: Ausgabe zeilengleich, alle Prozesse geordnet beendet (je 5× `SQL threads stopped`), Dauer 6,7 s beide; `start.py` unter Unix unverändert (nur Windows-Zweig neu), Syntax geprüft (`py_compile`).
- **Nicht geprüft:** Windows-Laufzeit (Konsolen-Handler, `stop.py`-Hilfsprozess, TCP-Weckpaar, `INVALID_SOCKET`-Pfade) – nur im CI übersetzt → ⚑ Prüfschritte; FreeBSD-Laufzeit (kqueue mit Weck-Socket) – nur gebaut; mehr als 30 Clients (`[F-12d]`).

### Bewusst behalten
- `SELECT_PHASE_TIMEOUT` standardmäßig aus (Spieler dürfen in der Charakterauswahl bleiben; die Verbindung ist dort schon angemeldet und je Konto einmalig).
- `LOADING`-Phase ohne eigenes Limit (nicht angefragt; langsame Rechner laden lange).
- `heartbeat`/`MainLoop` verarbeiten SQL-Ergebnisse weiter am Puls (Ergebnisse ohne Wecken, z. B. vor dem Einrichten des Paars oder mit `MAINLOOP_SQL_WAKE: 0`).
- `LogManager` ohne Wecken (keine `ReturnQuery`-Ergebnisse, die die Hauptschleife auswertet).
- Unix-Verhalten von `stop.py` unverändert (auch: kein hartes Beenden nach der Frist, nur Warnung).

### Offene Punkte / Projektinhaber
- ⚑ Windows-Test `[4c-11]`/`[2a-19]`/`[5c-13]` (Prüfschritte in der TODO-Liste oben).
- ⚑ Entscheidungen `[2d-12]` (Admin-Port/Passwortpflicht) und `[2d-13]` (P2P-Geheimnis).
- Beobachtung (nicht geändert, gehört nicht zu diesem Schritt): Debug-Builds (ASan/TSan, `assert` aktiv) melden eine Warnung `-Wsign-compare` in `db/ProtoReader.cpp:204` (`assert(_countof(arSubType) > type_value …)`); Release/CI ohne Warnung.
- Nicht angefasst: `[2d-17]`, `[2b-14]`, `[2a-17]` (⚑ offen), `[2a-18]`, `[2c-14]`, `[2d-18]` – auf Anweisung nach diesem Schritt; Lastläufe → `[F-12d]`.
- **Hinweis:** Prüfwerkzeuge und Rohdaten (`/tmp/f12c`: `bench.sh`, `reg.sh`, `t2d14.py`, `tsanrun.sh`, `stoppy/`, Läufe `bench_*`, `reg_*`, `tsan`, CI-Logs) liegen nur in der Arbeitsumgebung.


## Einzelauftrag `[2a-17]` — Droprate-Anzeige

- **Durchgang / Zeit:** 1 · 23.12.2026, ca. 09:00–10:00 (Europe/Berlin)
- **Modell / Rolle:** Claude Sonnet 5.6 · nur `[2a-17]` (Anweisung „2a-17 ausführen“). Nicht angefasst: `[2b-14]`, `[2c-14]`, `[2d-12]`, `[2d-13]`, `[2d-17]`, `[2d-18]`, `[2a-18]`.
- **Branch-Prüfung:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`). Client-Repos nur gelesen.
- **Commits:** `src@1b620b1` (Code), `srv@f46c04d` (Texte); Doku-Commit und Spiegel.

### Befund (aus Code und Daten)
- Werte 117/118 (`POINT_MALL_ITEMBONUS`/`GOLDBONUS`, `APPLY_` 67/68) sind **Prozentboni**, gedeckelt auf 100 (`CHARACTER::PointChange`). Yang: `iGoldPercent += iGoldPercent * Wert / 100` (`char_battle.cpp`, `RewardGold`). Client: `1 + Wert/100`, Tooltip „multiplied with %.1f“ (`cl:assets/root/uiaffectshower.py`). Der Kommentar „x/10배“ passt nicht dazu.
- Item-Bonus: in der Drop-Berechnung auskommentiert → `[2a-21]`.
- `item_proto.txt`: kein Item mit Mall-Item-/Gold-Bonus; die Frisur-Quests vergeben diese Boni nicht. Sichtbar wird der Text nur über `/hair` bzw. `/costume` bei anderweitig gesetztem Bonus. Der Client parst den Chat-Text nicht → kein Client-Gegenstück.

### Änderung
- `src:src/game/cmd_general.cpp` Z. 1603–1613: neue `FN_format_point` – für die beiden Mall-Boni `(100 + Wert) / 100.0` als `double`, sonst unverändert; Aufrufe Z. 1636 (`/hair`) und Z. 1675 (`/costume`). `LC_TEXT`-Schlüssel unverändert.
- `srv:share/locale/english/locale_string*.txt` Z. 908/911: `%. 1f` bzw. `% 1f` → `%.1f` in `locale_string.txt` (wird geladen) und 12 weiteren Sprachdateien (`de`/`pl` waren schon richtig). Kein weiteres Vorkommen dieses Musters.

### Sichtbarer Text (`/hair`, Linux)
| Bonus | vorher | nachher |
|---|---|---|
| Item 20 | `Chance to find an Item %.0 1f` | `Chance to find an Item 1.2` |
| Item 5 | `Chance to find an Item %.0 1f` | `Chance to find an Item 1.1` (gerundet von 1,05, eine Nachkommastelle wie im Client) |
| Yang 50 | `Chance to find Yang %.0 1f` | `Chance to find Yang 1.5` |
| Gegenprobe Monster 10 | `Strength against monsters + 10%` | unverändert |

(Danach folgt jeweils unverändert das Ablaufdatum.) Ohne Übersetzung (Korea-Pfad) zeigt der Schlüssel `…%.1f배` denselben Faktor.

### Verifikation
- Lokale Builds Release und ASan/UBSan ohne Warnung. CI `build` Lauf **51287329749** (`1b620b1`): FreeBSD/clang 23 und Windows/MSVC grün; Warnungsmenge gleich wie Lauf 51188411139.
- Test: GM-Testcharakter mit `AFFECT_HAIR` (Punkt 117/118/53) und Quest-Flag `hair.limit_time` in der Test-DB, `/hair`, Release und ASan/UBSan; Testzeilen danach entfernt.
- Regression Release und ASan/UBSan (`db`, Auth, Kern 1–3): `flow2b`, `actions.py`, `t2d all` (51/51); **keine UBSan-Meldung**; LeakSanitizer meldet beim Beenden Lecks wie in früheren Läufen.
- Nicht geprüft: `/costume` mit Mall-Bonus (über Item-Attribute nicht erreichbar: Attribute sind `APPLY_*`-Nummern → `[2a-20]`), Windows-/FreeBSD-Laufzeit.

## Einzelauftrag `[2d-17]` — GM-Rechtedatei `CMD` wird geladen

- **Durchgang / Zeit:** 1 · 23.12.2026, ca. 09:35–10:30 (Europe/Berlin)
- **Auftrag (Projektinhaber):** „2d-17 lasse CMD aktiv gelten, passe an wir bauen ja später noch genau an unsere bedürfnissse um“ – `CMD` muss geladen werden; die vier Befehle ohne `CMD`-Zeile `mob_aggresive`, `mon_coward`, `mob_map`, `polyitem` bekommen `GOD` (wie `/mob`, `/item`); Feinanpassung später mit `[F-02]`.
- **Modell / Rolle:** Claude Opus 5.5 · nur `[2d-17]`. Nicht angefasst: `[2d-12]`, `[2d-13]`, `[2a-20]`, `[2a-21]`, `[2b-14]`, F-12d.
- **Branch-Prüfung vorher/nachher:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Kein `git stash`/`reset`. Client-Repos nicht berührt (kein Client-Gegenstück: Befehle und Pakete unverändert).
- **Commits:** `src@f808435` (Code), `srv@3f9a5d3` (`CMD`), `srv` Vorlage `preset/gm.md` und Doku-Commits in beiden Repos (Spiegel identisch).

### Änderungen
| Stelle | Änderung |
|---|---|
| `src:src/game/config.cpp` Z. 362–440 (neu `LoadCommandPrivileges`), Aufruf Z. 1236 | liest zuerst `conf/CMD` (Pfad wie `conf/game.txt`, relativ zum Kern-/Auth-Ordner, in dem `install.py` `conf` → `share/conf` verknüpft), sonst `CMD` im Arbeitsordner (Rückfall für bestehende Einrichtungen). `syslog`: `CMD: loaded <datei> - N lines, M privileges set, K unknown` (auch auf stdout); liegt zusätzlich eine `CMD` im Arbeitsordner: `CMD: CMD in working directory ignored, conf/CMD is used`; keine Datei: `syserr` `CMD: neither conf/CMD nor CMD found - command privileges from code (cmd_info) apply` (nicht fatal). Syntax und Zeilenverhalten unverändert (Syntaxfehler → `exit(1)` wie bisher). |
| `src:src/game/cmd.cpp` Z. 516–534, `cmd.h` Z. 19 | `interpreter_set_privilege` liefert `bool` (gesetzt/unbekannt) für die Zählung; Meldung `CMD: unknown command …` aus `[1e-06]` unverändert. |
| `srv:share/conf/CMD` Z. 32–35 | `mob_aggresive GOD`, `mon_coward GOD`, `mob_map GOD`, `polyitem GOD` (nach `advance GOD`, Reihenfolge nach Rang wie in der Datei); übrige 48 Zeilen unverändert → 52 Zeilen. |
| `srv:preset/gm.md` | Hinweis „wird nicht geladen“ ersetzt; Spalte „Heute“ geprüft (alle Befehlszeilen = Code + `CMD`), die vier Befehle auf `GOD` (Vorschlagsspalte SGM entsprechend „–“); Hinweis zu `WIZARD` (`[2d-19]`). |
| `install.py` | **bewusst unverändert**: eine Lösung (Code liest `conf/CMD`); `conf/` ist in jedem Kern-/Auth-Ordner schon verknüpft (Windows: Junction), bestehende Installationen brauchen keinen neuen Lauf. |

**Auth:** `game_auth` durchläuft dieselbe `config_init` und lädt `CMD` ebenfalls (Log 52/0); dort gibt es keine Charaktere und keine Chat-Befehle – ohne Wirkung, aber harmlos und einheitlich.

### Rechtetabelle vorher / nachher
„vorher“ = Stufe aus `cmd_info` (galt, weil `CMD` nie geladen wurde; Nachweis F-12a: 0 Zeilen „Setting command privilege“). „nachher gemessen“ = Zeilen „Setting command privilege: … -> N“ im `syslog` von Kern 1 (Release; ASan/UBSan, Auth und Kern 2/3 identisch: je 52, 0 unbekannt). Alle anderen 156 Befehle behalten ihre Code-Stufe.

| Befehl | vorher wirksam (Code `cmd_info`) | `CMD` | nachher wirksam (gemessen) | Änderung für GMs |
|---|---|---|---|---|
| `notice` | HIGH_WIZARD | LOW_WIZARD | LOW_WIZARD | lockerer |
| `invisible` | LOW_WIZARD | WIZARD | WIZARD | strenger |
| `warp` | LOW_WIZARD | WIZARD | WIZARD | strenger |
| `polymorph` | LOW_WIZARD | WIZARD | WIZARD | strenger |
| `transfer` | LOW_WIZARD | HIGH_WIZARD | HIGH_WIZARD | strenger |
| `priv_empire` | HIGH_WIZARD | HIGH_WIZARD | HIGH_WIZARD | – |
| `purge` | WIZARD | HIGH_WIZARD | HIGH_WIZARD | strenger |
| `kill` | HIGH_WIZARD | HIGH_WIZARD | HIGH_WIZARD | – |
| `ipurge` | HIGH_WIZARD | HIGH_WIZARD | HIGH_WIZARD | – |
| `dc` | LOW_WIZARD | HIGH_WIZARD | HIGH_WIZARD | strenger |
| `who` | IMPLEMENTOR | HIGH_WIZARD | HIGH_WIZARD | lockerer |
| `user` | HIGH_WIZARD | HIGH_WIZARD | HIGH_WIZARD | – |
| `setskill` | LOW_WIZARD | HIGH_WIZARD | HIGH_WIZARD | strenger |
| `level` | LOW_WIZARD | HIGH_WIZARD | HIGH_WIZARD | strenger |
| `stun` | LOW_WIZARD | HIGH_WIZARD | HIGH_WIZARD | strenger |
| `slow` | LOW_WIZARD | HIGH_WIZARD | HIGH_WIZARD | strenger |
| `pull_monster` | LOW_WIZARD | HIGH_WIZARD | HIGH_WIZARD | strenger |
| `item` | GOD | GOD | GOD | – |
| `mob` | HIGH_WIZARD | GOD | GOD | strenger |
| `set` | IMPLEMENTOR | GOD | GOD | lockerer |
| `weaken` | GOD | GOD | GOD | – |
| `full_set` | LOW_WIZARD | GOD | GOD | strenger |
| `item_full_set` | LOW_WIZARD | GOD | GOD | strenger |
| `attr_full_set` | LOW_WIZARD | GOD | GOD | strenger |
| `all_skill_master` | LOW_WIZARD | GOD | GOD | strenger |
| `group` | HIGH_WIZARD | GOD | GOD | strenger |
| `grrandom` | HIGH_WIZARD | GOD | GOD | strenger |
| `priv_guild` | HIGH_WIZARD | GOD | GOD | strenger |
| `horse_level` | HIGH_WIZARD | GOD | GOD | strenger |
| `setskillother` | HIGH_WIZARD | GOD | GOD | strenger |
| `advance` | GOD | GOD | GOD | – |
| `mob_aggresive` | HIGH_WIZARD | GOD | GOD | strenger (neu in CMD) |
| `mon_coward` | HIGH_WIZARD | GOD | GOD | strenger (neu in CMD) |
| `mob_map` | HIGH_WIZARD | GOD | GOD | strenger (neu in CMD) |
| `polyitem` | HIGH_WIZARD | GOD | GOD | strenger (neu in CMD) |
| `shutdown` | HIGH_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `private` | IMPLEMENTOR | IMPLEMENTOR | IMPLEMENTOR | – |
| `use_item` | LOW_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `tdex` | LOW_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `tstr` | LOW_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `tint` | LOW_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `tcon` | LOW_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `mob_ld` | HIGH_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `setqf` | LOW_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `delqf` | LOW_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `effect` | LOW_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `getqf` | LOW_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `affect_remove` | LOW_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `reset_subskill` | HIGH_WIZARD | IMPLEMENTOR | IMPLEMENTOR | strenger |
| `reload` | IMPLEMENTOR | IMPLEMENTOR | IMPLEMENTOR | – |
| `saveati` | IMPLEMENTOR | IMPLEMENTOR | IMPLEMENTOR | – |
| `flush` | IMPLEMENTOR | IMPLEMENTOR | IMPLEMENTOR | – |
Summe: **38 strenger** (34 bisherige + 4 neue Zeilen), **3 lockerer** (`notice`, `who`, `set`), **11 gleich**.

**Je Rang (Code → `CMD`):** `LOW_WIZARD` verliert 24 Befehle (`invisible`, `warp`, `polymorph`, `transfer`, `dc`, `setskill`, `level`, `stun`, `slow`, `pull_monster`, `full_set`, `item_full_set`, `attr_full_set`, `all_skill_master`, `use_item`, `tdex`, `tstr`, `tint`, `tcon`, `setqf`, `delqf`, `effect`, `getqf`, `affect_remove`), gewinnt `notice`; `WIZARD` verliert 22 (wie `LOW_WIZARD` ohne `invisible`/`warp`/`polymorph`, dazu `purge`), gewinnt `notice`; `HIGH_WIZARD` verliert 27 (`mob`, `full_set`, `item_full_set`, `attr_full_set`, `all_skill_master`, `group`, `grrandom`, `priv_guild`, `horse_level`, `setskillother`, `mob_aggresive`, `mon_coward`, `mob_map`, `polyitem`, `shutdown`, `use_item`, `tdex`, `tstr`, `tint`, `tcon`, `mob_ld`, `setqf`, `delqf`, `effect`, `getqf`, `affect_remove`, `reset_subskill`), gewinnt `who`; `GOD` verliert 13 (`shutdown`, `use_item`, `tdex`, `tstr`, `tint`, `tcon`, `mob_ld`, `setqf`, `delqf`, `effect`, `getqf`, `affect_remove`, `reset_subskill`), gewinnt `who`, `set`; `IMPLEMENTOR` unverändert.

### Verifikation
- **Builds:** Release und ASan/UBSan lokal (clang 18) ohne Warnung. **CI** `build` Lauf **51292919119** (`f808435`): FreeBSD/clang 23 und Windows/MSVC **grün**; Warnungen gegenüber Lauf 51287329749 (ohne Zeilennummern verglichen) **identisch** (clang 0; MSVC 399 eindeutige Stellen in beiden Läufen; die 9 Meldungen in `config.cpp` sind die bekannten C4456 aus `config_init`, nur um 86 Zeilen verschoben).
- **Laden (Laufzeitkopie wie `install.py`, `conf` → `share/conf`):** Auth, Kern 1–3 je `CMD: loaded conf/CMD - 52 lines, 52 privileges set, 0 unknown`, 0 Meldungen „CMD: unknown“ (Release und ASan). Fallunterscheidung (Kern 1, Release): beide Dateien → `conf/CMD` + Hinweis „ignored“; nur `CMD` im Kernordner → `CMD: loaded CMD - 52 …`; keine → `syserr`-Warnung, 0 gesetzte Stufen, Kern läuft.
- **Wirksame Stufen gemessen** (GM-Testcharakter, Rang über `common.gmlist` der Test-DB, Kern 1 je Rang neu gestartet; „erlaubt“ = Zeile `COMMAND: …` im `syslog`, sonst abgelehnt):

| Befehl | `LOW_WIZARD` | `WIZARD`¹ | `HIGH_WIZARD` | `GOD` | `IMPLEMENTOR` |
|---|---|---|---|---|---|
| `/notice` | ja | ja | ja | ja | ja |
| `/warp` | **nein** | **ja** | ja | ja | ja |
| `/invisible` | – | ja | – | – | – |
| `/who` | nein | nein | ja | ja | ja |
| `/setqf` | **nein** | nein | nein | nein | ja |
| `/full_set` | nein | nein | nein | ja | ja |
| `/mob_map` | nein | nein | **nein** | **ja** | ja |
| `/polyitem`, `/mob_aggresive`, `/mon_coward` | nein | nein | nein | ja | ja |
| `/shutdown` | nein | nein | **nein** | nein | **ja** (am Ende ausgeführt: „Accept shutdown command“, Kern beendet) |

¹ `WIZARD` nur mit vorübergehend erweiterter Spalte `gmlist.mAuthority` (Test-DB, danach zurückgesetzt) prüfbar → `[2d-19]`.
  Gegenprobe **vorher** (ohne `CMD`, entspricht dem alten Stand): `LOW_WIZARD` → `/setqf`, `/warp`, `/full_set` erlaubt, `/notice` abgelehnt; `HIGH_WIZARD` → `/shutdown` (ausgeführt), `/mob_map`, `/polyitem`, `/setqf`, `/full_set` erlaubt, `/who` abgelehnt.
- **Regression** Release und ASan/UBSan (`db`, Auth, Kern 1–3): `flow2b` (beide Kartenwechsel am Ziel), `actions.py` 65 Befehle ohne Framing-Fehler – **keiner abgelehnt** (alle 56 verschiedenen Befehlsnamen mit `COMMAND`-Zeile; der Testcharakter ist `IMPLEMENTOR`, Rang nicht geändert), **`t2d all` 51/51**, **`t2d16` 15/15**, sauberer Stopp; `syserr` Release = ASan (bis auf Prozessnummer und Zufallsadresse des P2P-Abweisungstests). ASan/UBSan: keine Laufzeitmeldung; LeakSanitizer beim Beenden wie bisher (Kerne/Auth je 12.814 B/435, `db` 1.984 B/30).
- **Nicht geprüft:** Laufzeit unter Windows/FreeBSD (nur CI-Build; Windows nutzt für `conf` eine Junction, `fopen("conf/CMD")` gleich).

### Hinweise für den Live-Server
- Nach dem Tausch von `game` gelten die `CMD`-Stufen sofort; im `syslog` jedes Kerns `CMD: loaded conf/CMD - 52 lines, 52 privileges set, 0 unknown` prüfen. GMs verlieren Rechte (Liste oben, ⚑).
- Eine früher von Hand in einen Kernordner gelegte `CMD` wird ignoriert, solange `conf/CMD` existiert (Hinweis im `syslog`).
- `CMD` darf keine Leerzeile und nur die Ränge `LOW_WIZARD`, `WIZARD`, `HIGH_WIZARD`, `GOD`, `IMPLEMENTOR`, `DISABLE` enthalten – sonst beendet sich `game` beim Start (Verhalten unverändert, wirkte bisher nur nicht).
- Rang `WIZARD` ist über `gmlist` nicht vergebbar (`[2d-19]`) – `/warp`, `/invisible`, `/polymorph` damit praktisch ab `HIGH_WIZARD`.

### Testumgebung
- Test-DB: `common.gmlist` vor dem Test gesichert; Rang des Testcharakters nur vorübergehend geändert, Spalte nur vorübergehend erweitert – danach Tabelle aus der Sicherung zurückgespielt (Dump identisch, Testcharakter wieder `IMPLEMENTOR`). Charakterzustand des Testcharakters durch die GM-Befehle verändert wie bei jedem `actions.py`-Lauf.
- Laufzeitkopie: `share/conf/CMD` = Repo-Stand (52 Zeilen), keine `CMD` in Kernordnern. Rohdaten und Hilfsskripte (`/tmp/2d17`: `lvl.py`, `core1.sh`, `reg.sh`, `table.py`, Läufe `reg_rel`, `reg_asan`, `levels_*.txt`, `ci/`) nur in der Arbeitsumgebung.

## Einzelauftrag `[2d-12]` — Admin-Port (Variante B)

- **Durchgang / Zeit:** 1 (nach Sitzungsneustart fortgesetzt) · 23.12.2026, ca. 10:10–11:15 (Europe/Berlin)
- **Auftrag (Projektinhaber):** „2d-12 für die admin-schnittstelle für variante B aus“ – eigener Admin-Port nur lokal, immer mit Passwort; ist er gesetzt, beantwortet der Spielport nur `IS_SERVER_UP`; gleiche `CG::TEXT`-Rahmung (Werkzeuge ändern nur den Port); Fernzugriff per SSH-Tunnel.
- **Modell / Rolle:** Claude Opus 5.5 · nur `[2d-12]`. Nicht angefasst: `[2d-13]` (zurückgestellt), `[2d-19]`, `[2a-20]`, `[2a-21]`, `[2b-14]`, F-12d.
- **Branch-Prüfung vorher/nachher:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Kein `git stash`/`reset`. Client-Repos nur gelesen.
- **Commits:** `src@6d20c88` (Code), `src@7d15464` (Windows-Korrektur: `inet_addr` statt `inet_pton`, CI-Lauf 51299391158 scheiterte unter MSVC mit C3861), `srv@f0d835c` (`install.py`), Doku-Commits in beiden Repos (Spiegel identisch).

### Ablauf einer Admin-Sitzung (neu)
1. Werkzeug verbindet sich mit `127.0.0.1:<ADMIN_PORT>` (lokal oder durch einen SSH-Tunnel) und bekommt dieselbe Begrüßung wie auf dem Spielport (`PHASE` + `KEY_CHALLENGE`; kein Schlüsseltausch nötig oder möglich).
2. `IS_SERVER_UP` geht ohne Passwort. Für alles andere ist die **erste Zeile das Passwort** (Antwort `UNKNOWN` wie bisher), danach beliebig viele Befehle in derselben Verbindung (`USER_COUNT`, `DELETE_AWARDID …`, `NOTICE …` …).
3. Ohne/mit falschem Passwort: `UNKNOWN`, weitere Zeilen ignoriert, Trennung nach 1 s. Nicht-`TEXT`-Pakete und Frames > 1.024 Byte → Trennung.
4. Ende durch das Werkzeug oder nach `ADMIN_IDLE_TIMEOUT` (60 s) ohne Zeile; `HANDSHAKE_TIMEOUT` (5 s) gilt auf dem Admin-Port nicht.

### Änderungen
| Stelle | Änderung |
|---|---|
| `src:src/game/config.cpp` Z. 82–93 (Variablen), Z. 202–265 (`AdminPort_ParseConfigToken`), Z. 288–293 (Startlog), Aufrufe Z. 607 (`game.txt`) und Z. 1246 (`CONFIG`); `config.h` Z. 84–91 | neue Schlüssel `ADMIN_PORT` (nur `CONFIG`; in `game.txt` ignoriert + Hinweis auf stdout), `ADMIN_BIND_IP`, `ADMIN_BIND_ALLOW_REMOTE`, `ADMIN_IDLE_TIMEOUT`, `ADMIN_MAX_CONNECTIONS`, `ADMIN_CONNECT_RATE_LIMIT`. `syslog` beim Start: `ADMIN_PAGE: admin port <ip>:<port> (…)` bzw. ohne `ADMIN_PORT` einmalig `ADMIN_PAGE: HINT: admin lines are accepted on the game port (ADMIN_PORT not set); recommended: …`. |
| `src:src/game/main.cpp` Z. 71, 566–592, 646–651, 787–791 | Listen-Socket `admin_socket` in `start()` nach Spiel-/P2P-Port: Adresse prüfen (`inet_addr`; ungültig, keine `127.x`-Adresse ohne `ADMIN_BIND_ALLOW_REMOTE`, gleich `PORT`/`P2P_PORT`, Port belegt → `syserr` „admin port not opened“, Kern läuft weiter, Spielport bleibt auf `IS_SERVER_UP` beschränkt); im selben `fdwatch` wie Spiel-/P2P-Port (gilt für epoll/kqueue/`select`, ereignisgesteuerte Schleife aus 5c/`[F-12c]` unverändert); `io_loop` nimmt an (`AcceptAdminDesc`); `destroy()` entfernt und schließt. |
| `src:src/libthecore/socket.cpp` Z. 132–176, 204–207; `socket.h` Z. 13 | `socket_tcp_bind_exact`: bindet genau die Adresse auf allen Plattformen (das bisherige `socket_tcp_bind` nimmt unter Linux/Windows für Nicht-Loopback-Adressen `INADDR_ANY` – Verhalten für Spiel-/P2P-Port unverändert). |
| `src:src/game/desc_manager.cpp` Z. 162–224 (`AcceptAdminDesc`), Z. 255–256, Z. 307–315; `desc_manager.h` Z. 30–31, 79–84 | Accept auf dem Admin-Port ohne die Grenzen je IP des Spielports, dafür `ADMIN_MAX_CONNECTIONS` und `ADMIN_CONNECT_RATE_LIMIT` (je Prozess, 10-s-Fenster, `syserr` einmal je Fenster); Zähler beim Schließen; `DestroyClosed`: Leerlauf-Zeitlimit statt Handshake-Ablauf. |
| `src:src/game/desc.cpp` Z. 67–68, 169–171, 230–233, 509–518; `desc.h` Z. 173–179, 230–231 | `DESC::SetAdminPort/IsAdminPort`, `TouchAdminActivity`, `IsAdminIdleExpired`; keine Pings auf dem Admin-Port; `IsInputRateLimited` bleibt für Admin-Port-Sitzungen auch nach dem Passwort wahr (Paket-/Byte-Rate, 1.024-Byte-Grenze, unvollständige Frames). |
| `src:src/game/input.cpp` Z. 319–325, 387–429, 737–743 | `HandleText`: Admin-Port → Passwort vor jedem Befehl außer `IS_SERVER_UP` (auch `USER_COUNT`, `CHECK_P2P_CONNECTIONS`, `PACKET_INFO`, `DELETE_AWARDID`); Spielport bei gesetztem `ADMIN_PORT` → nur `IS_SERVER_UP`, sonst `UNKNOWN` + Trennung (auch mit richtigem Passwort); `ADMINPAGE_IP` und Passwortvergleich in konstanter Zeit unverändert; Logzeilen mit `(admin port)` bzw. `(game port, ADMIN_PORT set)`. `CInputHandshake::Analyze`: auf dem Admin-Port nur `CG::TEXT`. |
| `srv:install.py` | `CONFIG` jedes Prozesses mit `ADMIN_PORT` (Auth 13000, Kerne `13000 + Kanal·10 + Kern`) und `ADMIN_BIND_IP: 127.0.0.1` → Variante B im ausgelieferten Aufbau aktiv. Ports ohne Überschneidung mit 11xxx/12xxx/9000/3306 (Tabelle STRUKTUR Kap. 1, geprüft mit einem Probelauf von `install.py` in einer Kopie: 14 Admin-Ports, keine Dopplung). |

**Bewusst so entschieden:** `ADMINPAGE_IP` gilt auch auf dem Admin-Port (Standard `127.0.0.1`; ein SSH-Tunnel liefert `127.0.0.1` als Absender) – ohne Passwort **oder** ohne `ADMINPAGE_IP` bleibt die Schnittstelle wie bisher aus (nur `IS_SERVER_UP`). Gleiche Begrüßung wie auf dem Spielport, damit Werkzeuge nur den Port ändern. `share/conf/game.txt` nicht geändert (Standardwerte im Code, Datei enthält Zugangsdaten). Geprüft, nichts zu ändern: `start.py`/`stop.py`/`clear.py`/`perms.py` senden keine Admin-Zeilen (Signale/PIDs); im Client kommt `CG::TEXT` nur in der Namenstabelle vor (`cl:src/EterLib/NetStream.cpp` Z. 288), er sendet keine Admin-Zeilen.

### Konfiguration
| Schlüssel | Standard | Wo |
|---|---|---|
| `ADMIN_PORT` | 0 = aus (`install.py`: 13000 / 13xxx) | nur `CONFIG` |
| `ADMIN_BIND_IP` | `127.0.0.1` | `CONFIG`/`game.txt` |
| `ADMIN_BIND_ALLOW_REMOTE` | 0 | `CONFIG`/`game.txt` |
| `ADMIN_IDLE_TIMEOUT` | 60 s (5–3600) | `CONFIG`/`game.txt` |
| `ADMIN_MAX_CONNECTIONS` | 8 (1–64) | `CONFIG`/`game.txt` |
| `ADMIN_CONNECT_RATE_LIMIT` | 50 je 10 s (0 = aus) | `CONFIG`/`game.txt` |

### Verifikation
- **Builds:** Release und ASan/UBSan lokal (clang 18) ohne neue Warnung. **CI** `build` Lauf **51304154508** (`7d15464`): FreeBSD/clang 23 und Windows/MSVC **grün**; clang 0 Warnungen, MSVC 399 eindeutige Stellen, ohne Zeilennummern **identisch** mit Lauf 51292919119. (Lauf 51299391158 auf `6d20c88`: FreeBSD grün, Windows C3861 `inet_pton` → behoben in `7d15464`.)
- **`tadmin.py` (neu, 38 Prüfungen) Release und ASan/UBSan je 38/38** (Testaufbau `db` + Auth + Kanal 1 Kern 1–3 mit `ADMIN_PORT` wie `install.py`; Kern 1 zum Testen mit `ADMIN_IDLE_TIMEOUT: 12`, `ADMIN_MAX_CONNECTIONS: 3`, `ADMIN_CONNECT_RATE_LIMIT: 20`): Admin-Port `IS_SERVER_UP` ohne Passwort → `YES`; `USER_COUNT`, `DELETE_AWARDID`, `NOTICE`, `CHECK_P2P_CONNECTIONS`, `PACKET_INFO` ohne Passwort → `UNKNOWN`, Folgezeile ignoriert, getrennt; falsches Passwort → `UNKNOWN` + Trennung; mit Passwort `USER_COUNT`, `DELETE_AWARDID` („Sent to DB cache …“), `CHECK_P2P_CONNECTIONS`, `EVENT` und Auth-Admin-Port 13000 ausgeführt; **`NOTICE` mit Passwort erscheint beim eingeloggten Testclient** (GC `CHAT`); Sitzung über 14 s mit Pausen von 7 s offen (kein `HANDSHAKE_TIMEOUT`); Leerlauf → Trennung nach 12 s; 4. Verbindung bei Grenze 3 sofort geschlossen, danach wieder erreichbar; Verbindungsrate greift (≥ 5 von 26 abgewiesen); `PONG` und 3.000-Byte-Frame → Trennung; Passwort in keinem Log. Spielport/Auth-Port mit `ADMIN_PORT`: `IS_SERVER_UP` → `YES`, `USER_COUNT`/`DELETE_AWARDID`/`CHECK_P2P_CONNECTIONS`/`PACKET_INFO` und das richtige Passwort → `UNKNOWN` + Trennung; normales Login unverändert.
- **Bindung:** `ss -ltnp`: `127.0.0.1:13000`, `:13011`, `:13012`, `:13013` (nur Loopback), über `192.0.2.2:13011` nicht erreichbar, Spielport dort erreichbar. Varianten an Kern 1 (Release und ASan): `ADMIN_BIND_IP: 192.0.2.2` → abgewiesen (`syserr`), kein Admin-Port, Spielport weiter nur `IS_SERVER_UP`; dazu `ADMIN_BIND_ALLOW_REMOTE: 1` → `LISTEN 192.0.2.2:13011` (genau diese Adresse, nicht `0.0.0.0`) + Warnung; `ADMIN_PORT: 11011` (= `PORT`) → nicht geöffnet; `ADMIN_PORT` nur in `game.txt` → ignoriert (Hinweis auf stdout), Hinweiszeile im `syslog`, altes Verhalten.
- **SSH-Tunnel nachgestellt** (kein `ssh` in der Testumgebung): `socat` auf `192.0.2.2:23011` → `127.0.0.1:13011` (wie `ssh -L`, Absender beim Kern `127.0.0.1`): Passwort + `USER_COUNT` → Zahlen; ohne Passwort → `UNKNOWN` + Trennung.
- **Ohne `ADMIN_PORT`** (bisheriger Aufbau): **`t2d all` 51/51** Release und ASan – t2d unverändert, keine Erwartung angepasst.
- **Regression mit `ADMIN_PORT`** Release und ASan/UBSan: `flow2b` (beide Kartenwechsel am Ziel), `actions.py` 65 Befehle ohne Framing-Fehler, `t2d16` 15/15, Fuzzing Handshake/Auth/Login/Spiel (Seed 12, je 45–60 s; Spielphase unter ASan einzeln wiederholt, weil im Gesamtlauf die vorangehende Login-Fuzzrunde 127.0.0.1 für 60 s gesperrt hatte – `NETGUARD … blocked for logins`, erwartetes Verhalten) – Server lebt, sauberer Stopp. ASan: keine Speicherfehler; LeakSanitizer beim Beenden wie bisher (Kerne 12.814 B/435; Auth zeitabhängig zusätzlich `CLoginKey` aus `DESC_MANAGER::CreateLoginKey`, wenn kurz vor dem Stopp Logins liefen – auch ohne `ADMIN_PORT`, nicht `[2d-12]`). **UBSan-Fund (nicht `[2d-12]`, nicht geändert):** Fuzzing der Spielphase → `signed integer overflow` in `src:src/game/input_main.cpp` Z. 2909 (`GuildSub_ChargeGSP`, `offer * 100` vor der Bereichsprüfung) → neu `[2a-22]`.
- **Nicht geprüft:** Laufzeit unter Windows/FreeBSD (nur CI-Build), echtes `ssh -L` (nur mit `socat` nachgestellt).

### Hinweise Betrieb
- **Werkzeuge umstellen:** Host `127.0.0.1`, Port `ADMIN_PORT` des Kerns (z. B. 13011) bzw. Auth 13000; erste Zeile = `ADMINPAGE_PASSWORD`, dann die Befehle. Reine Statusabfragen (`IS_SERVER_UP`) dürfen auf dem Spielport bleiben.
- **Fernzugriff (SSH-Tunnel):** `ssh -N -L 13011:127.0.0.1:13011 benutzer@server` (mehrere Ports: mehrere `-L`), dann im Werkzeug `127.0.0.1:13011`. Die Admin-Ports nie in der Firewall öffnen; `ADMIN_BIND_ALLOW_REMOTE` nur für eine interne/VPN-Adresse.
- **Bestehende Installation:** `install.py` neu ausführen (löscht `channels/` samt Logs) oder `ADMIN_PORT`/`ADMIN_BIND_IP` von Hand in jede `CONFIG`; im `syslog` `ADMIN_PORT: listening on 127.0.0.1:13xxx` prüfen. Rückweg: `ADMIN_PORT` entfernen → altes Verhalten.
- Ohne `ADMINPAGE_PASSWORD` bleibt die Schnittstelle aus (nur `IS_SERVER_UP`) – Passwort ≥ 16 Zeichen setzen (⚑ TODO).

### Testumgebung
- Laufzeitkopie: `CONFIG`-Dateien vorher gesichert und nach jedem Lauf zurückgesetzt (`/tmp/2d12/cfg.sh off`, mit Sicherung verglichen); `game.txt` nur für die Variante „`ADMIN_PORT` in `game.txt`“ vorübergehend um eine Zeile ergänzt und aus der Sicherung zurückgespielt. Testpasswort nur in der Laufzeitkopie, nicht im Repo, nicht in Logs. Werkzeuge und Rohdaten (`/tmp/2d12`: `tadmin.py`, `tadmin_probe.py`, `reg.sh`, `extra.sh`, `cfg.sh`, Läufe `reg_rel_on/off`, `reg_asan_on/off`, `extra_server*`, `asan_final`, `ci/`) nur in der Arbeitsumgebung.

## `[F-12d]` — Lange Belastungsläufe

- **Durchgang / Zeit:** 1 (nach einem Neustart der Arbeitsumgebung um ca. 15:40 fortgesetzt) · 23.12.2026, ca. 11:10–16:47 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 (wie im Plan) · Lastläufe Release/ASan+UBSan/TSan, Fuzzing aller Phasen und des Admin-Ports, dazu die freigegebenen Einträge `[2a-22]` und `[2a-20]`. Nicht angefasst (Entscheidung Projektinhaber/später): `[2a-21]`, `[2a-18]`, `[2c-14]`, `[2d-18]`, `[2d-19]`, `[2b-14]`, `[2d-13]`, Features.
- **Branch-Prüfung vorher/nachher:** beide Server-Repos auf `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, lokal und auf `origin`). Kein `git stash`, kein `reset`. Client-Repos nicht benötigt (kein Client-Gegenstück: Drahtformat unverändert).
- **Commits (`src`):** `45b5a61` `[2a-22]`; `b5c0d80` `[2a-20]`; `e40ccba` `[2a-23]` (`/weaken`, neu); `76dda0b` `[2a-22]` Nachtrag (ohne zusätzliches `return`, MSVC-Warnung); Doku-Commit. **(`srv`):** nur Doku-Spiegel.

### Testaufbau
- **Rechner:** Linux, 2 CPU-Kerne, 8 GB RAM, kein Swap; MariaDB 10.11 lokal; `db` + Auth + Kanal 1 Kern 1–3 (Reich 1/2/3), 60 Pulse/s; Release-, ASan/UBSan- und TSan-Build (clang 18, Flags nur im CMake-Cache).
- **Laufzeitkopie** (nur Arbeitsumgebung, danach aus der Sicherung zurückgespielt, Vergleich gleich): `ADMIN_PORT` wie `install.py` (13000 / 13011–13013, `127.0.0.1`), `CONNECT_LIMIT_EXEMPT_IP: 127.0.0.1` (Lastclients), `PERF_LOG: 60` (Kerne/Auth) bzw. `PERF_LOG = 60` (`db`). Fuzzer kommen von `127.0.0.2`/`127.0.0.3` und unterliegen damit allen NETGUARD-Grenzen.
- **Testkonten:** 500 Konten `f12d001`–`f12d500` + 3 Fuzz-Konten, Charaktere beim ersten Login vom Client angelegt (Reich = Nummer mod 3 + 1 → gleichmäßig auf Kern 1–3), `f12d001`–`f12d024` als `HIGH_WIZARD` in `common.gmlist` (für `/warp`). Zufallspasswort nur in der Arbeitsumgebung (Datei mit Rechten 600), nie ausgegeben. Test-DB vorher gesichert (`mysqldump`) und am Ende vollständig zurückgespielt.
- **Werkzeuge** (Arbeitsumgebung `/tmp/f12d`, nicht im Repo; aufgebaut auf `m2client.py`, `load.py`, `flow2b.py`, `fuzz.py`, `tadmin.py`):
  - `bots.py` – je Prozess 40 Clients (Threads, `TCP_NODELAY` wie der Client): Auth → Kern-Login → Charakter anlegen/auswählen (Port aus `LOGIN_SUCCESS4` wie der Client) → im Spiel 20–240 s gemischte Aktionen (Bewegung, Chat, Flüstern, Angriff auf Mobs in Sicht, Party-Einladung/-Antwort/-Austritt, Handel starten/annehmen/abbrechen, NPC-Laden öffnen + Kauf, Quest-Dialoge mit zufälligen Antworten, Item-Benutzung, `CHARGE_GSP`), GM-Bots `/warp` zwischen Kern 1–3 mit Neuverbindung; Abbrüche in **jeder** Phase (vor dem Handshake, nach `LOGIN3`, nach `LOGIN2`, nach Auswahl, nach `ENTERGAME`, im Spiel per RST, nach `GC::WARP` ohne Neuverbindung), Abmelden zu 30 % per RST. Statistik je Minute (Zähler, Fehler, Latenzen Auth/Anmeldung/Kartenwechsel).
  - `gm.py` – KiTest (IMPLEMENTOR) im Dauerbetrieb: 37 GM-Befehle zufällig (`/mob`, `/purge`, `/item`, `/costume`, `/state`, `/notice`, `/weaken`, `/polymorph`, `/horse_*`, `/eventflag` …), Gildenpakete in `KiGuild` (`CHARGE_GSP` auch mit Überlaufwerten, Kommentare), Kartenwechsel wie der Client, teils mit Befehlen im Fenster nach `GC::WARP`; **`/reload q` und `/reload p` alle 5 min** (TSan-Teil C alle 100 s).
  - `adm.py` – Admin-Port 13000/13011–13013: `IS_SERVER_UP`, Passwort + `USER_COUNT`, `CHECK_P2P_CONNECTIONS`, falsches Passwort, Befehl ohne Passwort, Spielport nur `IS_SERVER_UP`; jede Antwort wird gegen das erwartete Verhalten aus `[2d-12]` geprüft.
  - `fuzz2.py` – Fuzzer für Handshake, Auth, Login, Charakterauswahl, Spiel und Admin-Port: gültiger Header + Zufallsinhalt (teils mit Überhang bis 900 Byte), Länge < 4, zu kurz für die Struktur, zu lang/unvollständig/65535, unbekannte Header, mehrere Frames je Sendung, reiner Müll, Admin-Port mit Text bis 1.100 Byte und Nicht-`TEXT`-Paketen; 30 % der Sitzungen enden per RST; nach jeder Sitzung Lebendprüfung aller 5 Prozesse, das letzte Sitzungsprotokoll wird bei Ausfall gesichert.
  - `mon.py` (alle 10 s RSS, fds, CPU, Threads je Prozess + Verbindungen), `soak.sh`/`fzcamp.sh`/`stopload.sh`/`tsan.sh` (Abläufe), `eval.py`/`trend.py`/`perf.py` (Auswertung), `repro.py` (Nachstellen der Funde), `reg.sh` (Regression).

### Wie viele Clients trägt der Rechner? (Release, je 4–5 min, alle Aktionen + GM + Admin + Fuzzer)
| Clients gleichzeitig | Server + MariaDB CPU (von 200 %) | Auth Ø | Anmeldung Ø / max | Kartenwechsel Ø | Fehler | Puls-Verzug (p95) |
|---|---|---|---|---|---|---|
| 150 | ca. 22 % | 1,7 ms | 48 ms / 88 ms | – ¹ | 0 | 1 |
| 300 | ca. 45 % | 2,7 ms | 62 ms / 574 ms | 56 ms | 0 | 1 |
| 496 (500 gestartet) | ca. 67 % | 45 ms | 565 ms / 4,4 s | 343 ms | 0 | 1 |

¹ Messfehler im Werkzeug (Wartezeit 0,2 s mitgezählt), danach behoben.
Bewertung: Bei 500 Clients ist der Rechner ausgelastet – die simulierten Clients (Python, Load 60+) brauchen den Rest der zwei Kerne, die Latenzen steigen deshalb; die Server selbst bleiben im Takt (`tick.pulses_per_loop` p95 = 1). **Für die Dauerläufe gewählt: 250 Clients (Release), 150/100 (ASan), 30 (TSan, Speichergrenze).** 300 Clients liefen ohne Einbußen.

### Lauf 1 – Release, 63,6 min, 250 Clients (2 Abschnitte à 30 min ohne Neustart)
| Prozess | RSS Start → Ende (MB) | Steigung (ab 5. min) | fds | CPU (eines Kerns) | Threads |
|---|---|---|---|---|---|
| `db` | 42,8 → 50,6 | 2,6 MB/h (Cache füllt sich: `item_entries` 1.302 → 1.525, `player_entries` 172 → 253, ab ca. 15 min konstant) | 24 | 0,9 % | 11 |
| Auth | 21,1 → 21,4 | 0,2 MB/h | 15–16 | 1,3 % | 5 |
| Kern 1 | 545,5 → 551,0 | 3,1 MB/h | 39–111 (je nach Verbindungen) | 10,4 % | 6 |
| Kern 2 | 527,7 → 531,7 | 1,7 MB/h | 39–111 | 10,1 % | 6 |
| Kern 3 | 428,8 → 434,7 | 3,0 MB/h | 44–107 | 10,5 % | 6 |
| MariaDB | 136,2 → 145,2 | 8,3 MB/h (Pufferpool) | 134 | 2,3 % | 43 |

- **Durchsatz:** 6.950 Sitzungen ohne Abbruch durch den Server bis auf 6 („closed by server“ bei gezielten Abbruchtests), 5.469 Kartenwechsel (alle 9 Kern-Kombinationen), 1.457 Abbrüche in allen Phasen, 2.059 RST-Abmeldungen; ~844.000 Bewegungen, 187.000 Chat, 94.000 Flüstern, 126.000 Angriffe, 54.000 Handel- und 54.000 Party-Anfragen, 6.300 Ladenkäufe, 43.000 Quest-Klicks; GM 2.622 Befehle, 234 Kartenwechsel, je 10× `/reload q` und `/reload p`; Admin-Port 1.130 Prüfungen **alle wie erwartet**; Fuzzer 276.594 Frames in 14.290 Sitzungen.
- **Latenzen** (Mittel, je Abschnitt): Auth 2,2–2,3 ms, Anmeldung bis im Spiel 51,5–51,8 ms, Kartenwechsel 49,1–49,5 ms. Höchstwerte (Anmeldung 0,57/1,05 s, Kartenwechsel 1,4/1,7 s) fallen in die Minuten mit `/reload q` bzw. `/reload p` (siehe Beobachtungen).
- **Server-Innenwerte** (`PERF`, erstes → letztes Viertel): `tick.pulses_per_loop` Mittel 1 durchgehend; `event.queue_size` Kern 1 9.095 → 9.104, Kern 2 8.099 → 8.107, Kern 3 6.533 → 6.484, Auth 808 → 869 (**kein Wachstum**); `sql.player`/`sql.log.queue_depth` der Kerne Mittel 1, Maximum 3–9; `login.db_login_by_key` Mittel 1,5–1,7 ms. `tick.work` steigt von 0,6 auf 0,8–0,9 ms je Puls (Anteil `CHARACTER_MANAGER::Update`): die Clients laufen per Zufallsweg vom Dorf weg (nach 1 h Ø 60–80 m, bis 330 m) und wecken dabei mehr Monster-Zustandsmaschinen; die Zahl der Monster bleibt gleich (`/get_mob_count` nach dem Lauf 2.911/2.841/2.874, frisch gestartet 2.925/2.842/2.861) → begrenzt, kein Leck.
- **`syserr`:** nur erwartete Meldungen (Fuzzer: unbekannte Header/Längen, NETGUARD; Clients: Quest-Antworten außerhalb des Bereichs, `PARTY Remove - Cannot find [0]` in der `db` durch `PARTY_REMOVE` mit PID 0, fehlende Übersetzungen `[2b-14]`). **Kein Absturz, kein Hänger.**
- **Beenden mit 250 Spielern online** (`stopt.sh`, SIGTERM): Kerne 2,6–2,8 s, Auth 1,8 s, `db` 2,0 s; `persist.py` (Stufe, Yang, 9 neue Items, Ereignis-Flag kurz vor dem Stopp) **vollständig in MariaDB**. (Erster Versuch: Item fehlte, weil KiTests Inventar nach den GM-Läufen voll war – Testartefakt, Inventar geleert, Wiederholung OK.)

### Lauf 2 – ASan + UBSan, 51,3 min (26,4 min mit 150 Clients + 24,9 min mit 100 Clients und 4 Fuzzern)
- Gleiche Mischung wie Release, dazu im zweiten Abschnitt 3 zusätzliche Fuzzer (je eigener Seed) – **ASan-Fuzzing gesamt 461.492 Frames in 18.548 Sitzungen**; Clients: 2.923 Sitzungen, 4.563 Kartenwechsel, 661 Abbrüche; GM 2.179 Befehle, je 8× `/reload q`/`p`; Admin-Port 929 Prüfungen alle wie erwartet.
- **Keine ASan- und keine UBSan-Meldung** (nach den Fixes unten). Puls-Verzug p95 = 1; RSS unter ASan nicht aussagekräftig (Quarantäne), fds/Threads konstant.
- **LeakSanitizer beim Beenden:** Kerne und Auth je **12.814 B / 435** (= bekannter Grundstock, unverändert gegenüber F-12c), `db` 120.928 B / 972: Wurzeln nur `QUERY_AUTH_LOGIN` (`CLoginData`, 161 Objekte) und `InsertLogoutPlayer` (`TLogoutPlayer`, 104) – Einträge der Login-/Logout-Tabellen, die beim Beenden nicht freigegeben werden; **je Konto ein Eintrag** (161 ≈ Zahl der benutzten Konten bei > 3.000 Anmeldungen), also begrenzt und kein Laufzeitleck (bisher 2.032 B / 33 bei 33 Konten). `[4a-20]` (`CreateLoginKey`) trat diesmal nicht auf (Stopp > 2 min nach der letzten Anmeldung).

### Lauf 3 – ThreadSanitizer (`db`, Auth, Kern 1–3), 25,5 min in 4 Teilen + 11 min Erstversuch
| Teil | Dauer | Clients | Inhalt | TSan |
|---|---|---|---|---|
| Erstversuch | 11 min | 80 | Last ohne GM + MariaDB-Ausfall 18 s | keine Meldung; danach Kern 1 ohne Meldung beendet (14:43), Speicher des Rechners mit 3 TSan-Kernen (je ~2 GB) erschöpft – vermutlich OOM (Protokoll durch Neustart der Arbeitsumgebung verloren), Abschnitt verworfen |
| A | 7 min | 30 | Last + Fuzzer + Admin, **MariaDB-Ausfall 18 s** (`outage.py`) | keine |
| B | 7 min | 30 | Last + GM-Client + Fuzzer + Admin | keine |
| C | 5,5 min | 30 | wie B, `/reload q`/`p` alle 100 s (3×/2×) | keine |
| D | 3,5 min | 30 | Last, dann **geordnetes Beenden mit 30 Spielern online** + `persist.py` | keine |

- Ausfall unter TSan: CPU im Ausfall 0,8–3,8 %, Ereignis-Flag sofort nach Wiederkehr in der DB, Sitzung lebt; Anmeldungen warten während des Ausfalls (max. 14,8 s), 4 Client-Zeitüberschreitungen, danach normal.
- Beenden (Teil D): Kerne 2,8–3,8 s, Auth 1,8 s, `db` 1,9 s, Persistenz **OK**.

### Funde und Fixes
| Eintrag | Befund (Beleg) | Fix | Vorher → nachher |
|---|---|---|---|
| `[2a-22]` | UBSan: `input_main.cpp:2909:25: runtime error: signed integer overflow: 30000000 * 100 cannot be represented in type 'int'` in `CInputMain::GuildSub_ChargeGSP` (nachgestellt: Gildenmeister KiTest sendet `CHARGE_GSP` mit 30.000.000 / `INT_MAX`) | `offer` wird vor der Multiplikation auf `0 … INT_MAX/100` geprüft, ungültig → gleiche Meldung „zu wenig Geld“ wie bisher (`src:src/game/input_main.cpp` Z. 2910–2914); gültige Werte unverändert (`CGuild::ChargeSP` rechnet danach ohne Überlauf). Nachtrag `76dda0b`: ohne zusätzliches `return` (sonst MSVC C4267 +1) | UBSan-Meldung → keine (`repro.py gsp`; der GM-Client sendet in allen ASan-Läufen Überlaufwerte) |
| `[2a-20]` | **Absturz durch Spielerbefehl** nachgestellt: Frisur-Kostüm 45002 mit Attributen `APPLY_STR` 7 / `APPLY_MAX_HP` 500 (nur Test-DB) → `/costume` → ASan `SEGV on unknown address 0x000000000000 … snprintf … FN_format_point<short> cmd_general.cpp:1611 … do_costume :1675`; Release: Kern 1 sofort beendet. Ursache: `APPLY_STR` (5) als `POINT_HP` gelesen → kein Text → `NULL`-Format | `do_costume` schlägt über `aApplyInfo[bType].bPointType` nach (wie `CHARACTER::ApplyPoint`, mit Grenze `MAX_APPLY_NUM`); `FN_format_point` liefert ohne Text eine leere Zeichenkette, solche Zeilen entfallen (`src:src/game/cmd_general.cpp` Z. 1605–1623, 1684–1689). `FN_hair_affect_string` (`/hair`, Affekt speichert schon `POINT_*`) ist damit ebenfalls gegen `NULL` geschützt | Absturz → Ausgabe „Strength +7“, „Hit Points +500“; Attribute ohne Text (`APPLY_IMMUNE_STUN`, `APPLY_CURSE_PCT`) werden ausgelassen, kein Absturz (ASan) |
| `[2a-23]` **neu** | **Absturz im Lasttest** (ASan, Kern 1): `cmd_gm.cpp:2205:20: runtime error: member call on null pointer of type 'SECTREE'` → `SEGV … SECTREE::ForEachAround<FuncWeaken> … do_weaken`. Ursache: nach `CHARACTER::WarpSet` (GC::WARP) ist der Charakter bis zum Verbindungsende ohne Sektor; ein GM, der in diesem Fenster `/weaken` schickt (verzögerter/veränderter Client), bringt den Kern zum Absturz (Release-Rauchtest: Kern 1 nach ~1 min weg). Nur GM-Stufe `GOD`; unter den Befehlen der einzige ungeprüfte `ch->GetSectree()->` (grep `cmd*.cpp`) | `do_weaken` bricht ohne Sektor ab (`src:src/game/cmd_gm.cpp` Z. 2205–2211) | Absturz → `repro.py weaken`: `/weaken`, `/weaken all`, `/state`, `/purge`, `/mob` nach `GC::WARP` ohne Absturz; danach über 5.300 GM-Befehle (davon ~430 im Fenster nach `GC::WARP`) in allen Läufen ohne Meldung |

Kein weiterer Fund aus ASan/UBSan/TSan oder Fuzzing.

### Beobachtungen (nicht geändert, `[5c-15]`)
- **`/reload q` blockiert den Kern ~1,4 s** (Release; ASan 1,5–1,7 s): `pkt.main.Chat` max 1,43 s, `boot.quest.NPC_Set` 0,6 s – alle Spieler dieses Kerns stehen so lange (Puls-Verzug bis 87). Erwartet für ein vollständiges Neuladen; im Betrieb nur bei Bedarf und möglichst in ruhigen Zeiten.
- **`/reload p`**: die `db` spiegelt dabei alle Protos erneut (`MirrorMobTableIntoDB`/`MirrorItemTableIntoDB`, ~6.900 `REPLACE`) über die Spieler-Verbindung – `sql.player.queue_depth` kurz bis 6.908, Speichervorgänge warten bis 0,6 s, nach < 1 min abgebaut; auf den Kernen ~0,24 s zum Einlesen der neuen Tabellen.
- **Massen-Abmeldung** (alle 250–500 Clients in derselben Sekunde): ein Durchlauf `io.destroy_closed` bis 0,12 s (250) bzw. 0,39 s (500) – Speichern/Abbauen der Charaktere im Hauptthread, danach normal.

### Verifikation
- **Builds:** clang 18 Release, ASan/UBSan, TSan ohne neue Warnung (Debug-Builds weiter nur die bekannte `-Wsign-compare` in `db/ProtoReader.cpp:204`). **CI `build`:** Lauf 51310040645 (`b5c0d80`) grün, FreeBSD 0, MSVC 400 (eine neue C4267 durch das zusätzliche `return` in `[2a-22]`) → behoben in `76dda0b`; Lauf **51319514243** (`76dda0b`, Endstand Code): **FreeBSD/clang 23 und Windows/MSVC grün, clang 0 Warnungen, MSVC 399** eindeutige Stellen, ohne Zeilennummern **identisch** mit Lauf 51304154508 (`[2d-12]`).
- **Regression** (Endstand Code, `reg.sh`; Teil A Originalkonfiguration ohne `ADMIN_PORT`, Teil B mit `ADMIN_PORT` wie in `[2d-12]`): 
| Prüfung | Release | ASan/UBSan |
|---|---|---|
| `flow2b` (beide Kartenwechsel am Ziel) | OK | OK |
| `actions.py` 65 Befehle, Framing-Fehler | 0 | 0 |
| `t2d.py all` | **51/51** | **51/51** |
| `t2d16.py` | **15/15** | **15/15** |
| `q2c` / `q3c` | keine neue `syserr` / nur bekanntes `wrong QUEST_WAIT request! : 4` | gleich |
| Fuzzing `fuzz.py` Handshake/Login/Spiel (Seed 4, je 60 s) | alle Prozesse am Leben | gleich |
| MariaDB-Ausfall 18 s (`outage.py`) | CPU 0,3–0,8 %, Ereignis-Flag sofort nach Wiederkehr in der DB, Sitzung lebt | CPU 0,5–1,9 %, gleich |
| SIGTERM mit Spieler online (`persist.py`) | **OK**, Kerne 2,0 s, `db` 2,1 s | **OK**, Kerne 2,2–3,2 s, `db` 2,1 s |
| `tadmin.py` (mit `ADMIN_PORT`) | **38/38** | **38/38** |
| ASan/UBSan-Meldungen | – | **keine**; LeakSanitizer Kerne/Auth 12.814 B/435, `db` 2.064 B/35 bzw. 848 B/10 (bekannte Wurzeln) |


### Offene Punkte / Projektinhaber
- Keine neue Entscheidung nötig. `[2a-23]` ist behoben; Beobachtungen `[5c-15]` ohne Handlungsbedarf (Hinweis Betrieb zu `/reload`).
- TSan lief mit 30 Clients (3 TSan-Kerne brauchen je ~1,5–2 GB; mit 80 Clients reichte der Speicher des Testrechners nicht). Für längere TSan-Läufe mehr RAM oder nur einen Kern unter TSan.
- Grenze des Testrechners: Bei 500 Clients begrenzt die Client-Simulation, nicht der Server. Echte Spielerzahlen erst im Live-Betrieb (STRUKTUR 4.7, Grenzwerte prüfen).
- Weiter offen (nicht Teil von F-12d): `[2a-21]`, `[2a-18]`, `[2c-14]`, `[2d-18]`, `[2d-19]`, `[2b-14]` (→ `[F-04]`), `[2d-13]` (zurückgestellt), Windows-Prüfschritte (⚑).
- **Hinweis:** Werkzeuge und Rohdaten (`/tmp/f12d`: Läufe `run_*`, `reg_*`, `repro_*`, `tsan2`, `asan_end`, CI-Logs) liegen nur in der Arbeitsumgebung.

## Einzelauftrag `[3b-09]` + Gildensymbol-Prüfung (Client-Audit Punkt 5)

- **Zeit / Modell:** 23.12.2026, ca. 22:00–23:10 (Europe/Berlin; eine Unterbrechung durch Neustart der Arbeitsumgebung, danach fortgesetzt) · Claude Opus 5.5 (Unteragent)
- **Auftrag (Projektinhaber):** Abarbeitung der Client-Audit-Liste der Reihe nach („Ja mach weiter … bis dahin erledigen wir die anderen dinge“), Punkt 5 `[3b-09]` + `[2d-c2]` **mit Server**. Nicht bearbeitet: `[2d-c4]`, `[2d-c5]`, `[2a-14]`, `[2b-15]`, libsodium/FreeType, Schlüsseltausch.
- **Branch-Prüfung:** nur `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, Client `cl-src` `1fa22c8`, `cl` `565a4a0`; lokal und `origin`). Kein `git stash`, kein `reset`.
- **Commits (`src`):** `81c8b80` stb + Warnungsunterdrückung entfernt; `d94f10f` Symbol-Prüfung (3 Dateien, +249/−5); `def45c8` EOI-Regel; Doku separat. **(`srv`):** nur Doku-Spiegel. Client: `cl-src@eeabd1c`, `@d253566`, `@77981ca`.

### `[3b-09]` stb
- `include/stb_image.h` **v2.30 → v2.34** (2026-11-19), `include/stb_image_write.h` **v1.16 → v1.19** – unverändert aus `github.com/nothings/stb` HEAD `21866938dc8288aec83f31bb02e655a0d3847cd7` (11.12.2026), Versionszeilen geprüft. Alte Kopien byteweise gleich Upstream `013ac3b`/`1ee679c` → keine lokalen Änderungen; weiterhin byteweise gleich mit `cl-src:extern/include`. Keine weiteren Kopien in den Repos.
- Server nutzt stb nur in `src/game/MarkImage.cpp` (`stbi_load` auf eigene `mark/*.tga`, `stbi_write_tga`); Schalter nur `STB_IMAGE_IMPLEMENTATION`/`STB_IMAGE_WRITE_IMPLEMENTATION`, API passt unverändert. Die F-12b-Unterdrückung `-Wmissing-field-initializers` um `#include "stb_image_write.h"` ist entfallen (mit 1.16 nachgewiesen 2 Warnungen, mit 1.19 keine).
- Änderungen 2.31–2.34 / 1.17–1.19: Fehlerbehebungen in JPEG (fehlerhafte Marker), GIF, BMP (Abmessungsprüfung), PNG/BMP (uninitialisierte Paletten), TGA/HDR/PNM, PIC entfernt, Writer (JPEG-Absturz, int-Überlauf, Größenprüfung). Neu `stbi_info2*`, `*_strided`; `stride` von `stbi_write_png*` jetzt `ptrdiff_t` (hier nicht genutzt).

### `[2d-c2]` Server-Gegenstück: Gildensymbole
- **Vorher:** `GuildSymbolUpload` (`src/game/input_login.cpp`) speicherte 1–64 KB beliebiger Daten (nach Leiter- und Landprüfung) und verteilte sie per `SYMBOL_DATA` an jeden Client, der sie als Textur lädt (DDS → stb → D3DX).
- **Was der Client hochlädt:** `uiuploadmark.SymbolSelectDialog` zeigt nur `upload/*.jpg`, verlangt 64 × 128; `CGuildMarkUploader::__LoadSymbol` sendet den rohen Dateiinhalt. Daher erlaubt: **nur JPEG, 64 × 128**.
- **Regeln** (`src/game/GuildSymbolCheck.h`, gleiche Datei wie `cl-src:src/UserInterface/GuildSymbolCheck.h`; nur Markerstruktur, **kein Dekodieren**, keine Speicheranforderung): `FF D8 FF` am Anfang; Segmentlängen ≥ 2 und innerhalb der Daten; genau ein SOF, nur **SOF0/SOF1/SOF2**; 8 Bit; 1 oder 3 Komponenten, passende Segmentlänge, Abtastfaktoren 1–4, Tabellen-Nr. ≤ 3; **Breite 64, Höhe 128**; SOS mit 1 ≤ Ns ≤ Komponenten und passender Länge, danach Daten; **letzte zwei Byte EOI `FF D9`**; ≤ 64 KB. Bewusst nicht `stbi_info_from_memory`: das würde stb im Server auf fremde Daten (DQT/DHT) loslassen.
- **Upload** (`input_login.cpp` Z. 802–815): ungültig → `syserr` „GuildSymbolUpload: guild N: symbol rejected (Grund, Größe, B×H), connection closed“ (keine Daten), Verbindung getrennt, nichts gespeichert. Reihenfolge: Größe → Leiter → Land → Format.
- **Laden beim Start** (`MarkManager.cpp` Z. 418 ff., `LoadSymbol`): ungültige gespeicherte Symbole werden verworfen („stored symbol dropped“), `fread` und Größenfeld geprüft (vorher `resize` auf jede Zahl aus der Datei, ungeprüfte `fread`).
- **Gildenzeichen** (`MARK_UPLOAD`): feste 16 × 12 RGBA-Pixel, kein Decoder – unverändert. `SaveBlockFromCompressedData` (`lzo1x_decompress_safe`) im Server nicht von Netzdaten erreicht. Wire-Format unverändert.

### Verifikation
- **Build:** Release und ASan/UBSan (clang 18) **0 Warnungen**. **CI** `51443953346` (Commit `def45c8`) grün: FreeBSD clang 23 **0 Warnungen**, MSVC **399** (wie vorher, keine neue in `GuildSymbolCheck.h`/geänderten Zeilen); vorher `51440903468` (`d94f10f`) ebenso.
- **Laufzeit** (Test-MariaDB, `db` + Auth + Kanal 1 Kern 1–3; Ablauf `/tmp/stb5/reg5.sh`, nur Arbeitsumgebung: Land 1 vorübergehend Gilde 2, vorbereitete `guild_symbol.tga`, danach zurückgesetzt):
  - `t2d16.py` erweitert **26/26** (Release und ASan, Stand `def45c8`): alte 15 Fälle (`c2` geprüft jetzt: Leiterprüfung bestanden, PNG-Daten wegen Format abgelehnt) + abgelehnt, getrennt, Datei unverändert: falsche Magic (PNG), 65535 × 65535, 128 × 64, abgeschnitten im Kopf, Bilddaten abgeschnitten (ohne EOI), DDS, SOF9 (arithmetisch); angenommen und gespeichert: baseline, progressiv; `SYMBOL_CRC` liefert das gespeicherte Symbol Byte für Byte.
  - Ladeprüfung `tload.py` **6/6** (Release und ASan): gespeichertes PNG (Gilde 1) und 65535 × 65535 (Gilde 6) beim Start verworfen und nicht mehr ausgeliefert, gültige (Gilde 3, 5) unverändert ausgeliefert.
  - Regression: `tadmin.py` 38/38, `flow2b` (Kernwechsel OK), `actions.py` 65 Befehle ohne Rahmenfehler, Fuzzer handshake/auth/login/game „alive“ (Release und ASan); `t2d.py all` **51/51** (Release, Stand `d94f10f` – die EOI-Regel berührt nur die Symbolprüfung).
  - ASan/UBSan: **keine Meldung**, LeakSanitizer nur der bekannte Grundbestand (Kerne/Auth 12.814 B/435 bzw. 12.862 B/438, `db` 2.512 B/48 mit denselben Wurzeln `CItemCache`/`CClientManager` wie im Lauf `[2d-12]`); keine Fundstelle in `MarkManager`/`GuildSymbol*`.
- **Client** (Einzelheiten `cl-src:Documents/DONE.md` „Audit-Punkt 5“): Host-Testgerüst mit echter Prüfung + stb 2.34 unter ASan/UBSan 33/33 und 300.000 Mutationen ohne Meldung; Client-CI `51443907639` grün (2 bekannte Fremdwarnungen).
- **Zurückgesetzt:** Laufzeit-Binaries aus der Sicherung (Vergleich gleich), `CONFIG` wie vorher, `guild_symbol.tga` entfernt, `land.guild_id` von Land 1 wieder 0.

### Offene Punkte
- ⚑ Nach dem Update `syserr` auf „stored symbol dropped“ prüfen; betroffene Gilden müssen neu hochladen (Liste oben).
- Befund, nicht geändert: `GuildSymbolUpload` schreibt in `syslog` 4 Byte des Pakets als Hex (`c_pData[7..10]`, vorzeichenerweitert, z. B. `FFFFFFD8`) – nur Kosmetik.
- Client-Restpunkt `cl-src:[2d-c6]` (D3DX-Rückfall in der Ladekette, tote Bildcode-Reste).

---

## Einzelauftrag libsodium 1.0.23 (Client-Audit Punkt 6)

**Auftrag (Projektinhaber):** Client-Audit-Liste der Reihe nach, Punkt 6 (`[3b-10]` + `[3b-11]`). Hier der Server-Anteil: libsodium gemeinsam mit dem Client. Nicht bearbeitet: `[2d-c1]`, `[2d-c4]`–`[2d-c6]`, `[2a-14]`, `[2b-15]`, Punkt 8.

| | vorher | nachher |
|---|---|---|
| libsodium (`vendor/libsodium`) | 1.0.22 (`77e1ce5`) | **1.0.23** (`b31e160`) |

### Quellen und Echtheitsprüfung
- **libsodium 1.0.23:** `github.com/jedisct1/libsodium`, Tag `1.0.23-RELEASE` (Commit `b31e16007ab367999aa20228e6e47bb069dd0693`). Release-Tarball `libsodium-1.0.23.tar.gz` (SHA-256 `7a43b975…7adf4`): Minisign-Signatur gültig (Schlüssel `RWQf6LRCGA9i53mlYecO4IzT51TGPpvWucNSCh1CBM0QTaLn73Y7GFO3`; dieser Schlüssel stammt aus dem Wissensstand des Bearbeiters, nicht aus einem heute abgerufenen Dokument – die Upstream-Seite nennt inzwischen einen Post-Quantum-Schlüssel, dessen Signaturdatei auf dem gesperrten `download.libsodium.org` liegt), `src/` des Tarballs deckt sich mit dem Tag (nur ggf. zusätzliche `Makefile.in`). GPG-Signaturen (Tag, `.sig`) nicht prüfbar (öffentlicher Schlüssel nicht beschaffbar).
### Änderungen 1.0.22 → 1.0.23 (ChangeLog und Quell-Diff gelesen)
- Enthält 1.0.22-stable: AVX-512 für ChaCha20/Salsa20, schnellere Curve25519-/Ed25519-Inversion und `sodium_memcmp`, zusätzliche Schutzmaßnahmen gegen vom Compiler erzeugte bedingte Sprünge, `sodium_misuse()` ruft den Handler nicht mehr unter der Sperre. 1.0.23: ML-DSA-44 und SLH-DSA (neues Verzeichnis `crypto_pqsign`), SHA-256 mit SHA-NI/ARM-SHA. Keine Sicherheitsmeldung genannt.
- **API/ABI:** nur Ergänzungen (Bibliotheksversion 26.4 → 26.5, statisch gelinkt). `crypto_kx`, `crypto_auth`, `crypto_generichash`, XChaCha20(-Poly1305) unverändert – **keine Wire- und keine Pack-Formatänderung**.
- Lokale Patches: **keine** (alter Baum = Tag `1.0.22-RELEASE` plus erzeugtes `version.h`), `src/` in beiden Repos unverändert aus dem Tag, Client = Server byteweise.

### Änderungen (`srv-src@809be3f`)
- `vendor/libsodium/src/` neu aus dem Tag; `include/sodium/version.h` = 1.0.23 / 26.5.
- `vendor/libsodium/CMakeLists.txt`: Version, `crypto_pqsign` in der Quellliste, zwei neue `configure.ac`-Prüfungen nachgebildet: `HAVE_SHAINTRIN_H` (`-msha`) und `HAVE_XGETBV_ASM` (Linux: beide erfolgreich).
- Kein eigener C++-Code geändert.

### Verifikation
- Release und ASan/UBSan gebaut; alle **103** Upstream-Tests (`test/default`) gegen die neue Release-Bibliothek fehlerfrei.
- Known-Answer-Test mit dem echten `SecureCipher.cpp` (feste Seeds/Nonces): Ausgaben 1.0.22 ↔ 1.0.23 **byteweise gleich** (einzige Differenz: Versionszeile); der Client-`SecureCipher` liefert dieselben Ausgaben. Test-CPU mit AVX2, AVX-512F, SHA-NI.
- Laufzeit mit Test-MariaDB, Release und ASan/UBSan: `flow2b`, `actions` (65), `t2d16` 26/26, `tadmin` 38/38, Ladeprüfung 6/6, `t2d.py all` 51/51, Fuzzer. Keine `runtime error`-/AddressSanitizer-Fehlermeldung; LeakSanitizer meldet beim Beenden Lecks in der bisher bekannten Größenordnung.
- Server-CI `51479527102` grün: FreeBSD/clang 23 ohne Warnung, MSVC **399** (C4267 249, C4244 67, C4456 61, C4702 22 – unverändert).

---

## Nachtrag Client-Audit — Server-Gegenstücke `[2d-c4]`, `[2d-c5]` und `[2a-18]`

**Auftrag (Projektinhaber, 24.12.2026 01:46):** „Ich geh schlafen du hast volle Berechtigungen, prüfe und passe alles an was notwendig ist an Client und Server …“. In diesem Durchgang nur die drei kleinen Server-Korrekturen, je ein Commit. Nicht angefasst: `[2a-21]`, `[2c-14]`, `[2d-18]`, `[2d-19]`, `[5c-15]` und alles Weitere (nur Befunde). Modell / Rolle: Claude Opus 5.5.

| Punkt | Commit | Dateien |
|---|---|---|
| `[2d-c4]` Reitername im Shop-Paket | `src@e36346d` | `src/game/shopEx.cpp` Z. 80–83 |
| `[2d-c5]` `WAR_SCORE` 4 statt 8 Byte | `src@98b6994` | `src/game/guild_war.cpp` Z. 20–23, 82, 97, 104, 111, 209, 216–217; `src/game/war_map.cpp` Z. 641, 647–648 |
| `[2a-18]` `StringSplit` mit `std::vector` | `src@e7d19dd` | `src/db/ProtoReader.cpp` Z. 9, 27–56, 7 Aufrufer |

### `[2d-c4]` – `CShopEx::AddGuest` las hinter dem Reiternamen
- **Befund bestätigt:** `memcpy(pack_tab.name, shop_tab.name.c_str(), SHOP_TAB_NAME_MAX)` kopierte immer 32 Byte aus dem `std::string`. Nachgestellt mit einer **nur in der Laufzeitkopie** angelegten `locale/english/shop_table_ex.txt` (NPC 20368 „Peddler“, einziger NPC mit `on_click = 1` ohne normalen Shop; drei Reiter mit 4, 19 und 31 Zeichen): ASan-Build vor der Korrektur → **`heap-buffer-overflow` READ of size 32** in `CShopEx::AddGuest` `shopEx.cpp:80` („0 bytes after 20-byte region“, Name mit 19 Zeichen), Kern beendet. Kurze Namen (≤ 15 Zeichen, im `std::string` selbst gespeichert) lesen unbemerkt fremde Bytes aus der Reiter-Struktur und senden sie an den Client.
- **Korrektur:** Feld nullen, höchstens `SHOP_TAB_NAME_MAX - 1` Zeichen kopieren – der Name ist immer nullterminiert, die Leitungsgröße bleibt 32 Byte (Client liest seit `cl-src:[2a-13]` ohnehin abgeschlossen). Die Ladeprüfung `shop_manager.cpp` Z. 397 lässt weiterhin nur Namen < 32 Zeichen zu.
- **Nachher (ASan):** `GC::SHOP`/`START_EX` 5.269 Byte, 3 Reiter: „Kurz“ + 28 Null-Bytes, „TabMitNeunzehnZeich“ + 13, 31 × „A“ + 1 – jeweils alles Null; keine ASan-Meldung. Testdatei danach entfernt.
- **Gleiches Muster gesucht** (`grep` nach `memcpy(…c_str()…)`/`.data()` mit fester Länge in `src/`): **keine weitere Stelle** (nur `libthecore/ring_buffer.h` mit korrekter Länge).

### `[2d-c5]` – Gilden-Unterpaket `WAR_SCORE`
- **Befund bestätigt:** `guild_war.cpp` (`SendEnemyGuild`, `SetWarScoreAgainstTo`) und `war_map.cpp` (`SendScorePacket`) setzten `length` mit `sizeof(long)` und schrieben 8 Byte (Linux x64); `SetWarScoreAgainstTo` und `SendScorePacket` lasen dabei 8 Byte aus einem `int` (4 Byte fremder Speicher auf der Leitung). Der Client liest `TPacketGCGuildWarPoint` = `uint32_t`, `uint32_t`, `int32_t lPoint` (`cl-src:src/UserInterface/Packet.h` Z. 2225–2229) = 12 Byte.
- **Korrektur:** Punktestand als `int32_t` (`sizeof(int32_t)`), Werte stammen aus `int` (`GetWarScoreAgainstTo`, `TeamData::iScore`) – gleicher Wertebereich, kein Abschneiden. `static_assert` auf 12 Byte Nutzlast (`guild_war.cpp` Z. 23). **Windows:** unter MSVC ist `long` 4 Byte – Windows-Serverbuilds sendeten schon bisher richtig, nur Linux/FreeBSD x64 waren betroffen.
- **Nachweis zur Laufzeit** (Release, Test-DB vorübergehend: zweite Gilde „KiGuild2“ für KiEmp2, Leiterpunkte 1000, Ereignisflag `guild_war_test`): `/war KiGuild2` (KiTest) + `/war KiGuild` (KiEmp2, Kern 2) → Feldkrieg beginnt (`GC::GUILD` `WAR` Zustand 6 auf beiden Seiten); nach erneutem Einloggen von KiTest zwei `WAR_SCORE`-Pakete **`length=17`, Nutzlast 12 Byte** (`gain=2 opp=3 score=0` und umgekehrt), Testclient ohne Rahmenfehler. Der Pfad bei Punkteänderung (`SetWarScoreAgainstTo`, Z. 209–217) und der Kriegskarten-Pfad (`war_map.cpp`) wurden nicht ausgelöst (bräuchte einen Spielerkill im Feldkrieg bzw. eine Kriegskarte) – dort gleiche Änderung, abgesichert über den `static_assert` und den gemeinsamen Kopf.
- **Gleiches Muster gesucht:** `sizeof(long)` in `src/` außerhalb Fremdcode nur noch `db/Cache.cpp` Z. 72/77 – keine Leitungsdaten, aber falscher Vergleich → neu **`[2a-24]`** (nicht geändert). Alle übrigen Gilden-Unterpakete schreiben `uint32_t`/`DWORD`/feste Strukturen; `long`-Felder gibt es noch in `common/building.h` (`TLand`, `TObject`) – nur `game` ↔ `db` (gleiche Plattform), an den Client geht `TLandPacketElement` mit festen Typen.

### `[2a-18]` – `StringSplit` ohne festes Feld
- **Befund:** `new string[30]` ohne Grenze (mehr als 30 Teile überschreiben den Heap). Korrektur am TODO-Text: die Aufrufer gaben das Feld mit `delete []` frei – kein Leck.
- **Korrektur:** Rückgabe `std::vector<std::string>`, die sieben Aufrufer laufen über `size()` statt fest 30, `delete[]` entfällt. Gleiches Verhalten: leere Teile entfallen, jedes Teil wird getrimmt, die Suche bricht am ersten leeren Eintrag ab (wie vorher am ersten nicht belegten Feldelement). Mehr als 30 Teile werden jetzt vollständig ausgewertet (vorher undefiniert); die aktuellen Daten haben höchstens 8 (`item_proto.txt`) bzw. 5 (`mob_proto.txt`) Teile je Feld.
- **Nachweis byte-identisch:** `db` vorher (`HEAD` vor dem Commit) und nachher je einmal mit geleerten Tabellen gestartet (Spiegelung `MirrorItemTableIntoDB`/`MirrorMobTableIntoDB`), danach `SELECT * … ORDER BY vnum`: `item_proto` 5.748 Zeilen (MD5 `ecdafced…3aad`), `mob_proto` 1.338 Zeilen (MD5 `50a1d58e…404e`) – **vorher = nachher = ASan-Build**; die Flag-Spalten sind belegt (z. B. `antiflag` 56, `flag` 18, `ai_flag` 17 verschiedene Werte). Zusätzlich alte und neue Funktion nebeneinander (ASan/UBSan) über alle 6.732 Text-Feldwerte beider Dateien und Randfälle (leer, `||`, `A| |B`, Leer-/Tabzeichen, doppelte Flags, 29 Teile) mit beiden Trennzeichen: 13.464 Fälle, **0 Abweichungen**. Die Tabellen danach aus der Sicherung zurückgespielt.

### Prüfung
- **Builds:** clang 18 Release und ASan/UBSan ohne neue Warnung (Debug-Builds weiter nur die bekannte `-Wsign-compare` in `db/ProtoReader.cpp`, jetzt Z. 207 statt 204 – nur verschoben).
- **Laufzeit-Regression** (`/tmp/stb5/reg5.sh`, Release und ASan/UBSan): `tadmin.py` 38/38, `flow2b` (Kernwechsel OK), `actions.py` 65 Befehle ohne Rahmenfehler, `t2d16.py` 26/26, Ladeprüfung `tload.py` 6/6, Fuzzer handshake/auth/login/game „alive“, `t2d.py all` **51/51** – jeweils Release **und** ASan/UBSan. ASan/UBSan: **keine** `runtime error`-/AddressSanitizer-Fehlermeldung; LeakSanitizer genau der bekannte Grundbestand wie im Lauf libsodium 1.0.23 (Kerne 12.814 B/435, Auth 12.862 B/438 bzw. 13.022 B/448, `db` 1.968 B/29 bzw. 1.216 B/25).
- **CI `build`** Lauf **51484026374** (`e7d19dd`): FreeBSD/clang 23 und Windows/MSVC **grün**; clang 0 Warnungen; MSVC je Datei und Warnungscode **identisch** mit Lauf 51479527102 (dokumentiert 399 eindeutige Stellen; in `ProtoReader.cpp` nur Zeilen verschoben).
- **Zurückgesetzt:** Test-DB `player`/`common` aus der Sicherung vor dem Gildenkrieg-Test (Gilde 3, Mitglied, Grade, Leiterpunkte, Ereignisflag entfernt), `item_proto`/`mob_proto` aus der Sicherung vor dem ersten Spiegel-Lauf, `shop_table_ex.txt` aus der Laufzeitkopie entfernt; Laufzeit-Binaries = Release-Build `e7d19dd`.
- `main` unverändert: `srv-src` `ff37302`, `srv` `baece27`, `cl-src` `1fa22c8`, `cl` `565a4a0`.

### Offene Punkte
- Neu `[2a-24]` (`db/Cache.cpp`, `sizeof(long)`-Vergleich und `%lu`-Ausgabe der Sockel) – Befund, nicht geändert.
- Laufzeitnachweis des `WAR_SCORE`-Pfads bei Punkteänderung (Kill im Feldkrieg) steht aus; beim nächsten Client-Test mit zwei Spielern in verfeindeten Gilden mitprüfen.

## Nachtrag — SQL-Maskierung (`DetailLoginLog`, `[2d-18]`, Durchsicht) und `[2a-24]`

**Auftrag (Projektinhaber, Nachtlauf 24.12.2026, „prüfe und passe alles an was notwendig ist an Client und Server“):** neuer Fund `DetailLoginLog` (Client-Versionstext ungeschützt in SQL), vollständige Durchsicht aller SQL-Formatstrings mit `%s` in `game`/`db`, `[2d-18]` (`pc.give_award`), `[2a-24]` (`CItemCache::OnFlush`). Nicht bearbeitet: `[2a-21]`, `[2c-14]`, `[2d-19]`, `[5c-15]`, `[2d-13]`, Features. Client: nur Doku (`cl:[A-02]`-Hinweis).

**Commits (`ki`):** `src@82be99f` (`[2d-20]`), `src@1e5ec05` (`[2d-18]` give_award), `src@f12a2ac` (`[2a-24]`), `src@8b9e6f9` (`[2d-18]` Durchsicht); Client-Doku `cl-src@774ff44`, `cl@02b378b`.

### 1. `[2d-20]` (neu) — `DetailLoginLog`: Client-Versionstext in SQL
- **Befund:** `LogManager::DetailLoginLog` (`src:src/game/log.cpp`) setzte `ch->GetDesc()->GetClientVersion()` als `'%s'` in `INSERT INTO loginlog2 … client_version` ein. Der Text kommt unverändert aus `CG::CLIENT_VERSION` (`CInputProcessor::Version`, `src:src/game/input.cpp`; Handler in `input_login.cpp` `HandleVersion` und `input_main.cpp` `HandleClientVersion`, nur mit Charakter) und wird im `DESC` gespeichert. Aufruf aus `CInputDB::DetailLog` (`input_db.cpp` Z. ~2260) bei `DG::NEED_LOGIN_LOG`, nur Locale Europa/YMIR/Korea (Testumgebung: ja). Zusätzlich: `timestamp[33]` wurde ohne erzwungenes NUL in einen `std::string` kopiert (Lesen über das Feld-/Paketende hinaus).
- **Erreichbarkeit:** `NEED_LOGIN_LOG` kommt direkt nach `PLAYER_LOAD_SUCCESS` (gleicher DB-Puffer), also bevor der Client nach der Charakterwahl eine Version senden kann. Ein präparierter Text greift beim **nächsten** Laden in derselben Verbindung: Version im Spiel senden → `/phase_select` → anderen Charakter wählen. Dieser Wechsel scheitert derzeit an `db` (`PLAYER_LOAD_ERROR … IsPlay 1`, neu `[2b-17]`, auf `main` gleich). Für die Reproduktion wurde `CLoginData::IsPlay` im laufenden Test-`db` per `gdb` (Haltepunkt, Rückgabe 0, danach gelöst; `/tmp/n5/isplay.gdb`) nur für diesen Ladevorgang übersprungen – der verwundbare `game`-Pfad blieb unverändert. Sobald `[2b-17]` behoben ist, ist der Weg ohne Hilfsmittel offen.
- **Reproduziert (vorher, Release `72cfcb9`):** Testskript `/tmp/n5/inj.py` (Konto 3, zweiter Testcharakter in Slot 1), Version im Spiel `x'),('INJ',1,NOW(),9,9,9,9,'x` (29 Zeichen):
  `5524 INVALID … pid 238 client_version 'x'` **und zusätzlich** `5525 INJ is_gm 1 channel 9 account_id 9 pid 9` – eine vom Client bestimmte zweite Zeile in `log.loginlog2`.
- **Fix:** `DetailLoginLog` maskiert mit `m_sql.EscapeString` (Log-Verbindung, seit `[4c-05]` threadsicher; Puffer `__escape_hint`, Hauptthread) – `src:src/game/log.cpp` Z. 284–296. `CInputProcessor::Version` – `src:src/game/input.cpp` Z. 268–298: beide Felder nur bis zur Feldgröße (`strnlen`, höchstens 32 Zeichen), Versionstext nur `[0-9A-Za-z._-]` (sonst `syserr` „VERSION: invalid characters …, ignored“, gespeicherter Wert bleibt), Dateiname (frei umbenennbare `.exe`) nur fürs Log, Sonderzeichen dort als `?`.
- **Nachher:** (a) gleicher Ablauf → `syserr` „invalid characters“, Zeile `5527 … client_version 1215955205` (vorheriger gültiger Wert), keine zweite Zeile; (b) Prüfbuild **ohne** Zeichenfilter (nur lokal, nicht committet, danach zurückgebaut) → `5529 … client_version` = `x'),('INJ',1,NOW(),9,9,9,9,'x` wörtlich, keine zweite Zeile (Maskierung allein wirkt); (c) 33 Byte `A` ohne NUL → 32 Zeichen gespeichert; (d) `1215955205-42-abcdef0` (Format `cl:[A-02]`) mit Dateiname `Metin2 Client (2).exe`: `VERSION CHECK 1215955205 1215955205 … 1215955205-42-abcdef0`, Verbindung nach 14 s noch offen (keine Versionsabweichung), Log `Metin2?Client??2?.exe`.

### 2. `[2d-18]` — `pc.give_award` / `pc.give_award_socket`
- **Reproduziert (vorher):** Testquest `n5award` (nur Laufzeitkopie, `when login`, per `/setqf` ausgelöst; `/tmp/n5/q/`, `/tmp/n5/award.py`): `why` = `n5a', 1 from DUAL union select 'n5inj', 27001, 9, now(), 'n5b', 1 from DUAL #` → **zwei** Zeilen in `item_award`, eine davon für das fremde Login `n5inj` (Item 27001 ×9); Sockel `"(select count(*) from account.account)"` → `socket0 = 4` (Unterabfrage ausgeführt).
- **Fix** (`src:src/game/questlua_pc.cpp` Z. 2650–2668 und 2673–2720): `why` (auf 128 Zeichen = `varchar(128)` begrenzt) und `login` mit `DBManager::EscapeString`; bei `_socket` Argumente 4–6 `lua_isnumber` (Zahl oder Zahl als Text, wie bisher in Quests üblich), Wert auf den `int`-Bereich begrenzt (NaN → 0), als `%d` (Spalten `int(11)`); `vnum` jetzt `%u` (war `DWORD` mit `%d`).
- **Nachher:** `why` wörtlich gespeichert, keine Fremdzeile; Sockel-Unterabfrage → `syserr` „QUEST give award call error : wrong argument“, keine Zeile; `"11", 22, "-33"` → 11/22/−33; `1e20, -1e20, "7.9"` → 2147483647/−2147483648/7. Keine Quest im Bestand ruft die Funktionen auf.

### 3. Durchsicht aller SQL-Formatstrings mit `%s` (`src/game`, `src/db`)
Vorgehen: Skript (`/tmp/n5/sweep/extract.py`) sammelt jede Anweisung, deren Zeichenkettenliterale ein SQL-Schlüsselwort, `INTO`/`FROM`/`SET` und `%s` enthalten (170 Stellen, auch mehrzeilig und `snprintf` in Puffer); dazu jede weitere Zeile mit `'%s'`/`=%s`/`(%s` (22 Stellen außerhalb davon: Logtexte, `HackLog`-Hinweise, Quest-Flag-Stapel `ClientManager.cpp` Z. 566, Spieler-Speichern `ClientManagerPlayer.cpp` Z. 108/166/919, Wettbeteiligung `GuildManager.cpp` Z. 1355/1467). Zusätzlich nach per `+`/`<<` zusammengesetztem SQL gesucht (keins außer Z. 566). **107** der 170 Stellen haben als `%s` nur `GetTablePostfix()`/`get_table_postfix()` (Konfiguration) neben Zahlen – unkritisch. Die übrigen:

| Stelle (Stand nach Fix) | `%s`-Argument | Herkunft | Bewertung |
|---|---|---|---|
| `game/log.cpp` Z. 289 `DetailLoginLog` | `client_version` | **Client** | **gefixt** `[2d-20]` |
| `game/questlua_pc.cpp` Z. 2658/2710 `give_award(_socket)` | `why`, Sockel | **Quest** | **gefixt** `[2d-18]` |
| `game/log.cpp` Z. 58 `ItemLog`, Z. 87 `CharLog` | `how` | Konstanten, aber **Quest** `item_log`/`char_log` (`questlua_global.cpp` Z. 312/332) | **gefixt** (2. Puffer `__escape_text`) |
| `game/log.cpp` Z. 176 `GoldBarLog` | `hint` | Itemname (Datei; `item_names_fr.txt` „Lingot d'or“ → Abfrage brach) + Spieler-IDs | **gefixt** |
| `game/questlua.cpp` Z. 222/244, `game/db.cpp` Z. 514 | Tafelname | **Quest** `highscore.show/register` | **gefixt** |
| `db/ClientManagerPlayer.cpp` Z. 1241/1272/1294/1301 | Tafelname | Datei (`LC_TEXT` „Fishing Event 'Carp'“, Apostroph) | **gefixt** |
| `db/ClientManagerEventFlag.cpp` Z. 57 | Ereignisflag-Name | **GM** `/eventflag`, **Admin** `EVENT`, **Quest** `game.set_event_flag` | **gefixt** |
| `game/log.cpp` Z. 58/87/120/196/205, `ip` | IP-Text | Adresse der Verbindung (`DESC::GetHostName`, numerisch vom Server) | unkritisch |
| `game/log.cpp` Z. 120 `HackLog` | Login, Name, Host, Grund | Login per `FN_IS_VALID_LOGIN_STRING` (nur Buchstaben/Ziffern), Name `check_name`, Grund maskiert | geprüft |
| `game/log.cpp` Z. 101 `LoginLog`, Z. 176 `szHow` | `'LOGIN'`/`'LOGOUT'`, Art | Konstanten | unkritisch |
| `game/log.cpp` Z. 196 `ChangeNameLog`, 237/242 `LevelLog` | Namen | `check_name` | geprüft |
| `game/log.cpp` Z. 205 `GMCommandLog`, 214 `RefineLog`, 223 `ShoutLog` | Befehl/Itemname/Text; GM-Name; `how` | bereits maskiert; Name `check_name`; `how` Konstanten | geprüft |
| `game/log.cpp` Z. 249 `BootLog` | Hostname | Konfiguration | unkritisch |
| `game/log.cpp` Z. 268 `QuestRewardLog` | Questname | Dateiname der Quest | unkritisch |
| `game/input_auth.cpp` Z. 224/241 | Login, Passwort | Client, **bereits maskiert** (+ Login-Zeichenprüfung) | geprüft |
| `game/guild.cpp` Z. 77, `guild_manager.cpp` Z. 84 | Gildenname | Client, `check_name` | geprüft |
| `game/guild.cpp` Z. 87 | Rangnamen | `LC_TEXT` „Leader“/„Member“ (Datei; in allen 15 Sprachen ohne Apostroph) | Datei, unverändert |
| `game/guild.cpp` Z. 682/831/1048 | Fähigkeiten, Rangname, Kommentar | maskiert; Name `check_name` | geprüft |
| `game/guild.cpp` Z. 1059 | Charaktername | `check_name` | geprüft |
| `game/messenger_manager.cpp` Z. 54/502/570/602 | Namen | Client (`MESSENGER` REMOVE, `/messenger_auth`): Abbruch, wenn maskiert ≠ Original | geprüft |
| `game/questlua_pc.cpp` Z. 2042/2071 `pc.change_name` | neuer Name | Quest-Eingabe, `check_name` | geprüft |
| `db/ClientManager.cpp` Z. 566/572 Quest-Flags | Quest-/Flagname | maskiert | geprüft |
| `db/ClientManager.cpp` Z. 678/876 | `'SAFEBOX'`/`'MALL'` | Konstanten | unkritisch |
| `db/ClientManager.cpp` Z. 986 | Lager-Passwort | Client, maskiert | geprüft |
| `db/ClientManager.cpp` Z. 1991/1993 `BlockChat` | Name | GM/Admin, maskiert | geprüft |
| `db/ClientManager.cpp` Z. 3577 | Server-IP | Kern-Anmeldung (`GG`/DB-Peer) | unkritisch |
| `db/Cache.cpp` Z. 146 | Spalten/Werte | intern aus Zahlen gebaut | unkritisch |
| `db/ClientManagerBoot.cpp` Z. 1318/1370/1439/1467 | Proto-Namen | Datei, maskiert (`EscapeProtoText`); Spaltenname Konfiguration | geprüft |
| `db/ClientManagerHorseName.cpp` Z. 9 | Pferdename | Quest-Eingabe, `check_name` (`questlua_horse.cpp` Z. 231) | geprüft |
| `db/ClientManagerLogin.cpp` Z. 469/473/501 | neuer Name | Client `CHANGE_NAME`, `check_name` (`input_login.cpp` Z. 181) | geprüft |
| `db/ClientManagerPlayer.cpp` Z. 78/108 | `ip` | Server | unkritisch |
| `db/ClientManagerPlayer.cpp` Z. 166/919 | Fertigkeiten/Schnellleiste | maskiert | geprüft |
| `db/ClientManagerPlayer.cpp` Z. 860/863/893 | Charaktername | Client, `check_name` (`input_login.cpp` Z. 372) | geprüft |
| `db/ClientManagerPlayer.cpp` Z. 1170 | Charaktername | aus der DB | unkritisch |
| `db/GuildManager.cpp` Z. 1156/1165/1290/1355/1467 | Login | Kontotabelle (Login-Zeichenprüfung) | geprüft |
| `db/HB.cpp` Z. 82 | Tabellen-/DB-Name | Konfiguration | unkritisch |

Hinweis: Mit den Mehrbyte-Locales `sjis`/`big5`/`gb2312` (nicht im Einsatz) ließe `check_name` zweite Bytes `0x5C` (`\`) zu; maskierte Stellen sind davon nicht betroffen, nur über `check_name` geprüfte. **Reproduziert (vorher, ASan-Build vom Stand vor diesem Auftrag) und nachher (Release mit allen Fixes)** mit Testquest `n5sweep` (`/tmp/n5/sweep.py`): `char_log(0, "n5inj', 'n5hint2', '9.9.9.9') #", "n5hint")` → vorher Zeile mit `hint` `n5hint2`, `ip` `9.9.9.9` (vom Aufrufer bestimmt), nachher `how` wörtlich, `hint` `n5hint`, `ip` `127.0.0.1`; `game.set_event_flag("n5ev', 'x', 77) #", 1)` → vorher Zeile `szName n5ev, szState x, lValue 77`, nachher Name wörtlich, Wert 1; `highscore.register/show("n5' OR '1'='1")` → vorher `board='n5' OR '1'='1'`, nachher `board='n5\' OR \'1\'=\'1'` (Tabelle fehlt → `[2b-16]`).

### 4. `[2a-24]` — `CItemCache::OnFlush`
- **Fix** (`src:src/db/Cache.cpp` Z. 70–79, 101–109): leerer Vergleichspuffer `decltype(p->alSockets)` + `static_assert` (12 Byte statt `sizeof(long)*3` = 24); Ausgabe `%u` mit `uint32_t`. **Negative Sockel:** als Zweierkomplement gespeichert (−1 → 4294967295), wie das 32-Bit-Original mit `long`/`%lu`; `CreateItemTableFromRes` liest mit `str_to_number(int32_t)` (`strtol` → `int`) wieder den negativen Wert.
- **Gemessen** (`/tmp/n5/sock.py`, `/set_socket` auf Item 10001737, danach `db` beendet): vorher (ASan-Build vom Stand vor diesem Auftrag) `1234/-5/-1` → `REPLACE … 1234, 18446744073709551611, 18446744073709551615` → gespeichert `1234/4294967295/4294967295` (−5 wird nach dem Laden −1); mit `sql_mode=STRICT_TRANS_TABLES` `999/-7/-1` → „Out of range value for column 'socket1'“, **Item nicht gespeichert** (Wert blieb 1234). Nachher: `1234/4294967291/4294967295` (ohne Strict) bzw. `999/4294967289/2147483647` (Strict, ohne Fehler); Rundlauf: nur `socket0` geändert → `REPLACE … 5, 4294967289, 2147483647` (−7 korrekt geladen und wieder geschrieben). Test-DB danach `NO_ENGINE_SUBSTITUTION`, Sockel 0/0/0.
- Gleiches Muster mit `%ld` in `QUERY_ITEM_SAVE` (Lager/Itemshop) → neu `[2a-25]` (nur gelesen).

### Prüfung
- **Builds:** clang 18 Release (`/home/claude/build/server`) und ASan/UBSan (`/home/claude/build/server-asan`) ohne Warnung.
- **Laufzeit-Regression** (`/tmp/stb5/reg5.sh`, Ergebnisse `/tmp/stb5/reg_n5_{rel,asan}_{on,off}/`), jeweils Release **und** ASan/UBSan: `tadmin.py` 38/38, `flow2b` (Kernwechsel hin und zurück OK), `actions.py` 65 Befehle ohne Rahmenfehler, `t2d16.py` 26/26, `tload.py` 6/6, Fuzzer handshake/auth/login/game „alive“, `t2d.py all` **51/51**. In allen `syserr`: 0 „query failed“, 0 „VERSION: invalid“. ASan/UBSan: keine `runtime error`-/AddressSanitizer-Fehlermeldung; LeakSanitizer genau der bekannte Grundbestand (Kerne 12.814 B/435, Auth 12.862 B/438 bzw. 13.022 B/448, `db` 1.968 B/29 bzw. 1.216 B/25).
- **Speicherpfad Items** (`/tmp/4c/persist.py`, Stufe/Yang/Item/Ereignisflag ändern, Server bei offener Sitzung beenden): Release und ASan/UBSan **OK**; `QUERY_FLUSH` schreibt ein neues Item ohne Sockel/Boni ohne Sockelspalten (Vergleich jetzt über 12 Byte).
- **CI `build`** Lauf **51500290155** (`8b9e6f9`): FreeBSD/clang 23 und Windows/MSVC **grün**; clang 0 Warnungen; MSVC je Datei und Warnungscode und Anzahl je Datei/Code **identisch** mit Lauf 51484026374 (dort 399 dokumentiert).
- **Zurückgesetzt:** Testquests `n5award`/`n5sweep` aus der Laufzeitkopie entfernt; Testcharakter `KiInj` (pid 238, Slot 1 von Konto 3) samt Logzeilen gelöscht; `log.loginlog2` ohne die Injektions-/Testzeilen von pid 238; `item_award` leer wie vorher; Quest-/Ereignisflags `n5*` und die `log.log`-Testzeilen gelöscht; Sockel des Testitems 0/0/0; `sql_mode` wieder `NO_ENGINE_SUBSTITUTION`; Konto 3 nach `persist.py` aus der Sicherung (Stufe 30, Yang, Items, Flag `kitest4c`); Laufzeit-Binaries = Release-Build `8b9e6f9`; `CONFIG` ohne `ADMIN_PORT` (wie vorher).
- `main` unverändert: `srv-src` `ff37302`, `srv` `baece27`, `cl-src` `1fa22c8`, `cl` `565a4a0`.

### Offene Punkte
- Neu `[2a-25]` (`QUERY_ITEM_SAVE`, Sockel `%ld` in `unsigned`-Spalten), `[2b-16]` (Tabelle `highscore` fehlt), `[2b-17]` (Charakterwechsel per `/phase_select` scheitert an `IsPlay`) – Befunde, nicht geändert.
- `[2b-02]` (Escaping-Prüfung aus Schritt 2b) war unvollständig – mit dieser Durchsicht ersetzt.
- Mehrbyte-Locales mit `check_name` (siehe Hinweis unter 3.) – nur relevant, falls `sjis`/`big5`/`gb2312` je genutzt werden.

## Nachtrag — Charakterwechsel (`[2b-17]`) und `[2a-25]`

**Auftrag (Projektinhaber, Nachtlauf 24.12.2026, „prüfe und passe alles an was notwendig ist an Client und Server“):** `[2b-17]` Charakterwechsel per `/phase_select` scheitert (`PLAYER_LOAD_ERROR … IsPlay 1`), dazu `[2a-25]` (Sockel in `QUERY_ITEM_SAVE`). Nicht bearbeitet: `[2b-16]` (Entscheidung Projektinhaber), `[2a-21]`, `[2c-14]`, `[2d-19]`, `[5c-15]`. Client: keine Änderung nötig.

**Commits (`ki`):** `src@166950b` (`[2b-17]`), `src@ab985d8` (`[2a-25]`).

### 1. Ablauf im echten Client (nur gelesen)
- Systemmenü „Charakter wechseln“: `cl:assets/root/uisystem.py` Z. 77–80 `__ClickChangeCharacterButton` → `net.ExitGame()`; `cl-src:src/UserInterface/PythonNetworkStream.cpp` Z. 29–39: bei Ping-Verbindung **Chat `/phase_select`**, sonst `/logout`. Kein weiteres Paket.
- Server (`src:src/game/cmd_general.cpp` `do_cmd`/`timed_event`): 3 s (im Kampf 10 s) Countdown, dann `GD::VALID_LOGOUT` (nur Kontonummer), `CHARACTER::Disconnect` (speichert), `DESC::SetPhase(PHASE_SELECT)` → `GC::PHASE`.
- Client: `PythonNetworkStreamPhaseSelect.cpp` Z. 7–28 `SetSelectPhase` → Auswahlfenster mit der zwischengespeicherten Liste; „Start“ → `introselect.py` `StartGame` → `introloading.py` Z. 128–129 `net.SendSelectCharacterPacket(slot)` → **`CG::CHARACTER_SELECT`** (`PythonNetworkStreamPhaseSelect.cpp` Z. 52–66). Genau diese Folge (Chat `/phase_select`, `GC::PHASE` 3 abwarten, `CG::CHARACTER_SELECT`, `CLIENT_VERSION`, `ENTERGAME`) spielt das Testskript `/tmp/n6/sw.py` nach.

### 2. Ursache (`[2b-17]`)
- `db` setzt `CLoginData::SetPlay(true)` beim Laden (`QUERY_PLAYER_LOAD` Cache-Pfad bzw. `RESULT_PLAYER_LOAD`, `src:src/db/ClientManagerPlayer.cpp` Z. 237–246/665–672) und lehnt jedes weitere Laden des Kontos ab, solange `IsPlay` gilt. Zurückgesetzt wird nur in `DeleteLogonAccount` (`ClientManagerLogin.cpp` Z. 56–59, über `GD::LOGOUT` aus `DESC::Destroy`, also nur beim **Schließen der Verbindung**) und in `RemovePeer` (Kern getrennt, `ClientManager.cpp` Z. ~2601). `/phase_select` hält die Verbindung → kein `LOGOUT`; `GD::VALID_LOGOUT` → `ResetLastPlayerID` setzt nur die letzte PID zurück. Folge: Auswahl erscheint, jedes `CHARACTER_SELECT` → `PLAYER_LOAD_FAILED`, `game` antwortet dem Client nicht (kein `MAIN_CHARACTER`).
- Warum der Kernwechsel (Warp) funktioniert: dort schließt der Client die Verbindung (`LOGOUT` → `SetPlay(false)`) und meldet sich am neuen Kern mit `LOGIN_BY_KEY` neu an.
- **Herkunft:** `git log -S IsPlay`/`-S SetPlay`: nur `4e67932` (base init) und `4a943ed` („removed billing“, entfernte lediglich `SendLoginToBilling`-Aufrufe neben `SetPlay`). Keiner unserer Schritte (2c/2d/4a/4c/5c/F-12) hat `IsPlay`/`SetPlay`/den Ablauf von `/phase_select` verändert; `main` verhält sich gleich (im Vorbericht geprüft). Einen weiteren Upstream-Stand zum Vergleich gibt es im Repo nicht – Aussage nur für `base init`.
- **Vorher reproduziert** (Release-Build vom Stand `8af24d3`, `/tmp/n6/before.txt`): A→Auswahl→B **FAIL**, A→Auswahl→A **FAIL**, `db`-Log `PLAYER_LOAD_ERROR: LoginData … IsPlay 1`; Gold-Änderung direkt vor dem Wechsel erst nach Ablauf des Caches in der DB.

### 3. Fix (`src@166950b`)
- **`game`** (`src:src/game/cmd_general.cpp` Z. 307–325): Konto-ID und PID vor `Disconnect` merken (`ch` wird dort zerstört); **nach** `Disconnect` – also nach `PLAYER_SAVE`, `ITEM_SAVE`, Quest- und Affekt-Speicherung auf derselben `db`-Verbindung – neues Paket `GD::PLAYER_RETURN_TO_SELECT` (`0x905D`, `src:src/common/packet_headers.h` Z. 447; `TPacketGDPlayerReturnToSelect { dwAID, dwPID }`, `src:src/common/tables.h` Z. 1039–1045), dann `SetPhase(PHASE_SELECT)`. Nur `game`↔`db`, **kein Client-Protokoll**.
- **`db`** (`src:src/db/ClientManager.cpp` Z. 2551–2556 Verteiler mit Größenprüfung, Z. 3816–3855 `PlayerReturnToSelect`): Login-Daten zum Konto suchen; **nur der Kern, auf dem das Konto angemeldet ist** (`GetConnectedPeerHandle() == peer`), darf freigeben (sonst `syserr`, ignoriert); Spieler-Cache des verlassenen Charakters `Flush()` + `UpdateItemCacheSet` (schreibt in die DB, **Cache bleibt bestehen und maßgeblich**, wie `UpdatePlayerCache` bei Ablauf); dann `SetPlay(false)`.
- **Warum ohne Duplikat-/Rollback-Risiko:**
  - Reihenfolge: `db` verarbeitet die Pakete eines Kerns der Reihe nach (`ProcessPackets`); alle Speicherpakete aus `Disconnect` stehen **vor** der Freigabe, das nächste `PLAYER_LOAD` kommt erst danach (Client wählt erst nach `GC::PHASE`). Erneutes Laden desselben Charakters liest Spieler und Items aus dem aktualisierten Cache; der zusätzliche Flush läuft über `m_mainSQL` wie jeder Cache-Flush (gleiche Warteschlange wie die Ladeabfragen).
  - Doppel-Login: unverändert über `m_map_kLogonAccount` (`LOGIN_BY_KEY` → `LOGIN_ALREADY`) – die Anmeldung bleibt in der Auswahl bestehen.
  - Doppeltes Laden: `IsPlay` wird mit dem ersten `PLAYER_LOAD` wieder gesetzt; ein zweites `CHARACTER_SELECT` (Lade-Phase nutzt denselben Eingabeprozessor) wird weiterhin abgelehnt; zusätzlich prüft `CInputDB::PlayerLoad` `GetCharacter()`/`FindPC`.
  - Fremder Kern kann kein Konto freigeben (Kern-Prüfung).
- **Restpunkt (neu `[2b-18]`, nicht geändert):** Affekte speichert `db` per `AsyncQuery` (eigene Verbindung), gelesen werden sie per `ReturnQuery` – keine Reihenfolge-Garantie zwischen beiden Verbindungen; besteht genauso beim Kernwechsel/Neu-Login. Nur Affekte, keine Items/Yang. Im Test nicht beobachtet.

### 4. `[2a-25]` (`src@ab985d8`)
- `CClientManager::QUERY_ITEM_SAVE` (Lager/Itemshop ohne Cache, `src:src/db/ClientManager.cpp` Z. 1407/1415–1419): Sockel `%u` aus `uint32_t` statt `%ld` aus `long` – wie `[2a-24]`.
- **Gemessen** (`/tmp/n6/sb.py`: Lagerverwalter 9005 über die Quest, `/safebox_password`, `CG::SAFEBOX_CHECKIN`, `/set_socket` −5/−1/7, Abmelden; Test-DB `NO_ENGINE_SUBSTITUTION`): vorher `SAFEBOX 0 0 7` (negative Werte verloren), nachher `SAFEBOX 4294967291 4294967295 7`. **Rundlauf:** Lager neu geladen (`CreateItemTableFromRes`, `str_to_number(int32_t)`), Item ins Inventar ausgelagert, `/phase_select` (Cache-Flush aus `[2b-17]`) → `INVENTORY 4294967291 4294967295 7` – `game` hatte −5/−1 im Speicher. Strict-Modus nicht erneut gemessen (gleiche Schreibweise wie `[2a-24]`, dort ohne Fehler gemessen).

### Prüfung
- **Testskript `/tmp/n6/sw.py`** (Konto 3, zweiter Charakter in Slot 1), Release und ASan/UBSan je **15/15 PASS**: A→Auswahl→B→Auswahl→A; A→Auswahl→A; Gold +1234 und Item direkt vor dem Wechsel: **sofort in der DB** (z. B. Gold 817897 → 819131, Items 2 → 3) und beim erneuten Laden 819131 / 3 `ITEM_SET`; A→B→A schnell hintereinander; zweimal `CHARACTER_SELECT` direkt nacheinander → genau ein `MAIN_CHARACTER` (`db`: einmal `PLAYER_LOAD_ERROR … IsPlay 1`, gewollt); Trennen in der Auswahl → Neuanmeldung + B laden OK.
- **Zweite Anmeldung desselben Kontos** – Verhalten vorher dokumentiert und unverändert: in der Auswahl `auth` OK, `LOGIN2` → `ALREADY`, bestehende Verbindung sofort getrennt (`DESC::DisconnectOfSameLogin` → `PHASE_CLOSE`); im Spiel ebenso `ALREADY`, bestehende Verbindung nach Hinweis und 5 s getrennt (`DelayedDisconnect(5)`); danach normale Anmeldung OK.
- **Regression** (`/tmp/n6/regall.sh`, `/tmp/stb5/reg_n6_{rel,asan}_{on,off}/`), Release **und** ASan/UBSan: `tadmin.py` 38/38, `flow2b` (Kernwechsel hin und zurück OK), `actions.py` 65 Befehle ohne Rahmenfehler, `t2d16.py` 26/26, `tload.py` 6/6, Fuzzer handshake/auth/login/game „alive“, `t2d.py all` **51/51**; `/tmp/4c/outage.py` (MariaDB 20 s gestoppt: Sitzung lebt, Abfragen kommen nach) und `/tmp/4c/persist.py` **OK**. ASan/UBSan: keine `runtime error`-/AddressSanitizer-Fehlermeldung; LeakSanitizer nur die bekannten Fundstellen (Kerne 12.814 B/435, Auth 12.830–13.022 B/436–448; `db` 2.080 B/36 bzw. 1.328 B/32 – gleiche Fundstellen wie bisher (`InsertLogoutPlayer`, `CreateItemCacheSet`, `QUERY_AUTH_LOGIN` beim Beenden), Umfang abhängig von der Zahl gecachter Items/abgemeldeter Spieler). Kein Fund in `PlayerReturnToSelect`.
- **Builds:** Release (`/home/claude/build/server`) ohne Warnung; ASan-Build: einzige Warnung `ProtoReader.cpp:207` `-Wsign-compare` (Datei unverändert, nur wegen `tables.h` neu übersetzt; in CI nicht gemeldet). TSan nicht gelaufen: keine neuen Threads/gemeinsamen Daten, die Freigabe läuft im `db`-Hauptthread.
- **CI `build`** Lauf **51508168166** (`ab985d8`): FreeBSD/clang 23 und Windows/MSVC **grün**; clang 0 Warnungen; MSVC 396 verschiedene Warnstellen, je Datei und Warnungscode **identisch** mit Lauf 51500290155 (dort 399 dokumentiert, nicht darüber).
- **Zurückgesetzt:** Test-DB `player`/`account` aus der Sicherung vor diesem Auftrag (`/tmp/n6/db_before.sql`: Testcharakter `KiSwB` und Lager von Konto 3 entfernt, Gold/Items wie vorher), `sql_mode` `NO_ENGINE_SUBSTITUTION`; Laufzeit-Binaries = Release-Build `ab985d8`; Server gestoppt.
- `main` unverändert: `srv-src` `ff37302`, `srv` `baece27`, `cl-src` `1fa22c8`, `cl` `565a4a0`.

### Offene Punkte
- Neu `[2b-18]` (Affekte: Speichern über `AsyncQuery`, Laden über `ReturnQuery` – Reihenfolge nicht garantiert).

## Nachtrag — Reihenfolge Affekte speichern/laden (`[2b-18]`)

**Auftrag (Projektinhaber, Nachtlauf 24.12.2026, „prüfe und passe alles an was notwendig ist an Client und Server“):** `[2b-18]` – Affekte werden in `db` über eine andere SQL-Verbindung gespeichert als geladen. Nachstellen, kleinstmöglicher Fix, alle weiteren `AsyncQuery`-Schreib-/Lesepaare prüfen. DB-Schema und Drahtformat unverändert. Nicht bearbeitet: `[2b-16]`, `[2a-21]`, `[2c-14]`, `[2d-19]`, `[5c-15]`. Client: keine Änderung nötig (nur `db`).

**Commit (`ki`):** `src@f41090c`.

### 1. Ursache
- `CDBManager` hat je Slot drei Verbindungen mit eigenem Thread bzw. synchron: `m_mainSQL` (`ReturnQuery`, Ergebnis an den Hauptthread), `m_asyncSQL` (`AsyncQuery`, ohne Ergebnis), `m_directSQL` (`DirectQuery`, synchron). Jede Warteschlange arbeitet strikt der Reihe nach (`CAsyncSQL::ChildLoop`/`ExecuteFrontQuery`), **zwischen** den Verbindungen gibt es keine Reihenfolge.
- Affekte: `QUERY_ADD_AFFECT` (`REPLACE INTO affect`) und `QUERY_REMOVE_AFFECT` (`DELETE FROM affect …`) liefen über `AsyncQuery`; geladen wird über `ReturnQuery` `QID_AFFECT` (`src:src/db/ClientManagerPlayer.cpp` Z. 315, 344, 399). `game` schickt die Affekt-Pakete beim Ändern (`char_affect.cpp` Z. 37/625) und beim Abmelden alle (`SaveAffect`, Z. 347–371) **vor** dem nächsten `PLAYER_LOAD` (bei `/phase_select` auf derselben Verbindung; beim Kernwechsel/Neu-Login nimmt `db` das Laden erst nach dem `LOGOUT` des alten Kerns an, siehe `[2b-17]` Abschnitt 2) – `db` reiht sie in dieser Reihenfolge ein, aber in zwei verschiedene Warteschlangen.
- Folge: Ist die Async-Verbindung im Rückstand (Last, gesperrte Zeilen, nach einem DB-Ausfall verbinden sich beide Threads unabhängig neu), liest das Laden den alten Stand. Ein entfernter Affekt kommt zurück und wird beim nächsten `SaveAffect` **wieder** geschrieben (dauerhaft); ein neuer fehlt.

### 2. Nachgestellt (`/tmp/n7/race.py`, Release, Konto 3 / Charakter in Slot 0)
- Verzögerung der Schreibverbindung realistisch nachgebildet: eine dritte MariaDB-Sitzung hält die `affect`-Zeilen des Charakters per `BEGIN; SELECT … FOR UPDATE; SLEEP(12)` – schreibende Abfragen warten, lesende ohne Sperre (`QID_AFFECT`) lesen den letzten bestätigten Stand. Kein Eingriff in den Code.
- Ablauf: Affekt 200/0 (`AFFECT_MOV_SPEED` auf `POINT_NONE`, ohne Wirkung) in die DB → Charakter laden (Affekt da) → Sperre → `/affect_remove 200 0` → `/phase_select` → **derselbe** Charakter → Affekte beim Laden (`GC::AFFECT_ADD`) sammeln → nach Sperre und nach erneutem Abmelden DB prüfen. Kontrolle ohne Sperre.
- **Vorher** (Release `cccd42a`, `/tmp/n7/race_before12.txt`): ohne Sperre 4/4 PASS; **mit Sperre FAIL** – geladen `[(215, 0), (200, 0), (515, 6)]` (entfernter Affekt wieder da), DB nach der Sperre 0 Zeilen, **nach dem nächsten Abmelden wieder 1 Zeile**.
- **Nachher** (`/tmp/n7/race_after12.txt`): mit Sperre geladen `[(215, 0), (515, 6)]`, DB 0/0 → 4/4 PASS. `MAIN_CHARACTER` kommt unverändert nach 6,5 s (Spieler aus dem Cache); die Affekte kommen erst, nachdem die Sperre gelöst ist – das Laden wartet jetzt korrekt hinter dem Schreiben.

### 3. Fix (`src@f41090c`)
- Neu `CDBManager::OrderedQuery(query, slot)` (`src:src/db/DBManager.h` Z. 46–49, `src:src/db/DBManager.cpp` Z. 189–196): `m_mainSQL[slot]->AsyncQuery(query)` – Schreiben **ohne** Ergebnis in **derselben** FIFO wie `ReturnQuery` (bei `bReturn == false` wird kein Ergebnis in die Ergebnis-Warteschlange gestellt, `AsyncSQL.cpp` `ExecuteFrontQuery`).
- `QUERY_ADD_AFFECT`/`QUERY_REMOVE_AFFECT` verwenden `OrderedQuery` (`src:src/db/ClientManagerPlayer.cpp` Z. 1218–1222 und 1233). Damit auch die Chat-Sperre für Offline-Spieler (`CClientManager::BlockChat`, `ClientManager.cpp` Z. 1983–2019, ruft `QUERY_ADD_AFFECT`).
- Abfragetexte, Schema und Pakete unverändert. Verhalten bei DB-Ausfall wie bisher: die Abfrage bleibt vorn in der Warteschlange und wird wiederholt (im TSan-Ausfalltest beobachtet: `DELETE FROM affect …` wartete auf `m_mainSQL`, nach Wiederkehr geschrieben).
- Verworfen: Sperre/Barriere „Async-Warteschlange leeren vor `QID_AFFECT`“ – bräuchte Zähler je PID über zwei Threads und verzögerte das Laden ohnehin um dieselbe Zeit; Affekte im Spieler-Cache – größerer Umbau.

### 4. Kosten für die Hauptwarteschlange (aus der `[F-12d]`-Messung, Release, 250 Clients, 32 min, `PERF_LOG`, `/tmp/f12d/run_rel_s1/perf_db.log`)
| Größe (je Minute, Mittel) | Wert |
|---|---|
| `REPLACE INTO affect` | 222,7 Abfragen, Ø 896 µs |
| `DELETE FROM affect …` | 225,4 Abfragen, Ø 713 µs |
| zusammen | ≈ 448 Abfragen (≈ 7,5/s), ≈ 0,36 s Arbeit |
| alle Abfragen `player` (Haupt + Async) | ≈ 3.184 Abfragen, 1,46 s Arbeit |
| davon Hauptwarteschlange vorher (ohne Affekt-Schreiben und Proto-`replace` aus `/reload p`) | ≈ 1,0 s (≈ 1,7 % eines Threads) |
| Hauptwarteschlange nachher | ≈ 1,35 s (≈ 2,3 % eines Threads) |
- `sql.player.queue_depth` in diesem Lauf p95 2–4, max 7. Bei ≈ 2,3 % Auslastung verlängert sich die mittlere Wartezeit einer Ladeabfrage rechnerisch um ≈ 0,02 ms – nicht messbar gegenüber 50 ms Anmeldung. (Die Werte für Haupt- und Async-Verbindung tragen in `PERF` denselben Namen; die Aufteilung ist aus den Abfragearten gerechnet.)
- Einziger echter Unterschied: Hängt ein Affekt-Schreibvorgang (Zeilensperre, Ausfall), wartet jetzt auch das Laden – genau das ist die gewünschte Reihenfolge.

### 5. Weitere `AsyncQuery`-Schreibvorgänge in `db` (alle geprüft)
| Schreiben (`m_asyncSQL`) | Gelesen von | Bewertung |
|---|---|---|
| Affekte `QUERY_ADD_AFFECT`/`QUERY_REMOVE_AFFECT`, `BlockChat` | `QID_AFFECT` (`m_mainSQL`) | **behoben** (oben) |
| `QUERY_PLAYER_DELETE`: `quest`, `affect`, `guild_member`, `myshop_pricelist`, `messenger_list` (`ClientManagerPlayer.cpp` Z. 1157–1171) | – | Spieler vorher synchron gelöscht, PID wird nicht wieder geladen; `messenger_list` liest `game` selbst. Nicht relevant |
| `QUERY_ITEM_DESTROY` mit PID 0 (`ClientManager.cpp` Z. 1687) | Item-/Lager-Laden (`m_mainSQL`) | Nur Items ohne letzten Besitzer (nie aufgehobene Boden-Items, Lager-/Itemshop-Items); beim Schließen des Lagers werden Items mit `SetSkipSave` zerstört (`safebox.cpp` Z. 40–43, kein `ITEM_DESTROY`). Kein Ablauf gefunden, der ein so gelöschtes Item später per PID wieder lädt. Nicht nachverfolgt: ob ein zeitbegrenztes Item **im geöffneten Lager** abläuft und dabei `ITEM_DESTROY` mit PID 0 sendet (dann könnte es beim sofortigen Wiederöffnen noch einmal erscheinen) – offener Punkt, niedrig. Unverändert |
| `GuildRemoveMember`/`GuildDisband`: `REPLACE INTO quest … 'guild_manage','withdraw_time'` (`ClientManagerGuild.cpp` Z. 76/112) | `QID_QUEST` (`m_mainSQL`) | Das Flag liest kein Code (`game` nutzt `guild_manage.new_withdraw_time`, `guild.cpp` Z. 1009/2085, `input_main.cpp` Z. 2489/2786). Nicht relevant |
| `GuildRemoveMember`/`GuildDisband`: `DELETE FROM guild_member …` (`ClientManagerGuild.cpp` Z. 74/116), dazu `guild`, `guild_grade`, `guild_comment` | `GuildAddMember` per **`DirectQuery`** (`m_directSQL`), Gilden lädt `game` selbst | **Gleiches Muster, andere Verbindung** (async gegen synchron, nicht gegen `m_mainSQL`): sofortiger Wiedereintritt kann am `UNIQUE`-Schlüssel `pid` scheitern → neu **`[2b-19]` ⚑** (Optionen dort). Nicht geändert: der saubere Fix braucht den Umbau von `GuildAddMember` |
| `SetEventFlag` (`ClientManagerEventFlag.cpp` Z. 63) | nur beim Start (`DirectQuery`, Z. 13); laufend gilt die Tabelle im Speicher | Nicht relevant |
| `UpdateLand` (`ClientManager.cpp` Z. 1971) | nur beim Start; laufend `m_vec_kLandTable` | Nicht relevant |
| Proto-Spiegel `mob_proto`/`item_proto` (`ClientManagerBoot.cpp` Z. 1421/1461/1489) | nicht gelesen | Nicht relevant |
| `RequestChargeCash` (`account`, `SQL_ACCOUNT`, `ClientManager.cpp` Z. 3873) | `game` (eigene Verbindung) | Nicht `db`-intern, unverändert |
| `highscore` (`ClientManagerPlayer.cpp` Z. ~1273–1302) | – | `[2b-16]` (nicht Teil dieses Auftrags) |

### Prüfung
- **Nachstellung** `/tmp/n7/race.py` (mit/ohne Sperre): Release vorher 6/8 (2 FAIL = Befund), nachher **8/8**; ASan/UBSan **8/8**; TSan **8/8**.
- **TSan** (`db`, Auth, Kern 1–3, `/tmp/n7/tsanrun.sh`): `race.py` 8/8, `sw.py` 14/14, `load.py warp 5` (10 Kartenwechsel, Ø 26,9 ms), `actions.py` (keine Rahmenfehler), `outage.py` (MariaDB 15 s gestoppt: Affekt-`DELETE` wartete auf `m_mainSQL` und wurde nach der Wiederkehr geschrieben, Sitzung lebt), geordnetes Beenden + `persist.py` OK – **keine TSan-Meldung**.
- **Regression** (`/tmp/n7/regall.sh`, `/tmp/stb5/reg_n7_{rel,asan}_{on,off}/`), Release **und** ASan/UBSan: `tadmin.py` 38/38, `tload.py` 6/6, `flow2b` ohne Fehler, `actions.py` 65 Befehle ohne Rahmenfehler, `t2d16.py` 26/26, Fuzzer handshake/auth/login/game „alive“, `t2d.py all` **51/51**, `sw.py` **15/15**, `race.py` 8/8, `outage.py` (20 s, Sitzung lebt), `persist.py` OK. ASan/UBSan: keine Laufzeitmeldung; LeakSanitizer beim Beenden je Prozess byte-gleich mit dem Stand vor dem Auftrag (`reg_n6_asan_*`: `db` 2.080 B/36 bzw. 1.328 B/32, Kerne 12.814 B/435).
- **Builds:** Release und ASan ohne neue Warnung; TSan-Build: einzige Warnung `ProtoReader.cpp:207` `-Wsign-compare` (Datei unverändert, bekannt).
- **CI `build`** Lauf **51516217141** (`f41090c`): FreeBSD/clang 23 und Windows/MSVC **grün**; clang 0 Warnungen; MSVC 396 verschiedene Warnstellen, je Datei und Warnungscode **identisch** mit Lauf 51508168166.
- **Zurückgesetzt:** Test-DB `player`/`account` aus `/tmp/n6/db_before.sql` (Stand vor `[2b-17]`/diesem Auftrag), `sql_mode` `NO_ENGINE_SUBSTITUTION`; Laufzeit-Binaries = Release-Build `f41090c`; Server gestoppt.
- `main` unverändert: `srv-src` `ff37302`, `srv` `baece27`, `cl-src` `1fa22c8`, `cl` `565a4a0`.

### Offene Punkte
- Neu `[2b-19]` ⚑ (Gildenmitglied: `DELETE` asynchron, `INSERT` synchron – Entscheidung Projektinhaber, Optionen im Eintrag).
- Niedrig: `ITEM_DESTROY` mit PID 0 für ein im geöffneten Lager ablaufendes Item nicht nachverfolgt (siehe Tabelle).
- `game` liest `affect` für `/block_chat_list` direkt aus der DB (`cmd_gm.cpp` Z. 2635, eigene Verbindung) – reine Anzeige, unverändert.


## Einzelauftrag — Gildensymbol auch als PNG/TGA (Transparenz)

- **Zeit / Modell:** 24.12.2026, ca. 10:00–11:30 (Europe/Berlin) · Claude Opus 5.5 (Unteragent)
- **Auftrag (Projektinhaber, 24.12.2026):** „Warum gildenlogo nurnoch jpg? Um transparente Logos zu nutzen bzw freistehende benötigt es png, bmp oder tga“ → Vorschlag angenommen („Ja umsetzen“): Das Gildensymbol (64 × 128, Fahne Rasse 14200, `CG::GUILD_SYMBOL_UPLOAD`) nimmt zusätzlich **PNG und TGA mit Alphakanal** an. **BMP nicht** (kein verlässlicher Alphakanal). Das Gildenzeichen (16 × 12, `MARK_UPLOAD`) bleibt unverändert.
- **Branch-Prüfung:** nur `ki` in `m2dev-server-src` (Code) und `m2dev-server` (Doku-Spiegel); `main` unverändert (`ff37302` / `baece27`, lokal und `origin`). Client-Gegenstück: `cl-src:Documents/DONE.md` „Einzelauftrag — Gildensymbol PNG/TGA mit Transparenz“.
- **Commit:** `src@504b151` (3 Dateien, +504/−120; der größte Teil ist die eingerückte JPEG-Prüfung in `GuildSymbolCheck.h`).

### Prüfregeln (`src/game/GuildSymbolCheck.h`, byteweise gleich mit `cl-src:src/UserInterface/GuildSymbolCheck.h`)
Format nach den ersten Bytes, für alle: genau **64 × 128**, **≤ 64 KB**, keine Dekodierung (weder Huffman noch Deflate), nur Grenzen-geprüftes Lesen ohne Speicheranforderung.

| Format | angenommen | abgelehnt |
|---|---|---|
| **JPEG** (`FF D8 FF`) | unverändert: Segmente mit Längenfeld bis SOS, ein SOF0/SOF1/SOF2, 8 Bit, 1/3 Komponenten, Abtastfaktoren 1–4, EOI am Ende | wie bisher |
| **PNG** (8-Byte-Signatur) | jeder Chunk: Länge ≤ 2³¹−1 und innerhalb der Daten, Typ aus Buchstaben, **CRC-32 korrekt**; IHDR zuerst (13 Byte), Tiefe/Farbtyp nach Spezifikation: Grau 1/2/4/8/16, RGB 8/16, Palette 1/2/4/8, Grau+Alpha 8/16, RGBA 8/16 (16 Bit zugelassen – stb 2.34 wandelt beim Laden in 8 Bit); Kompression/Filter 0, Interlace 0 oder 1 (Adam7, stb kann beides); PLTE (Palette: Pflicht, vor IDAT, ≤ 2^Tiefe Einträge; RGB/RGBA optional); tRNS (Palette ≤ Einträge, Grau 2 Byte, RGB 6 Byte) vor IDAT; IDAT-Chunks zusammenhängend, erster mit gültigem zlib-Kopf (Deflate, Fenster ≤ 32 KB, Prüfbits, kein Wörterbuch); unbekannte Hilfs-Chunks (z. B. `tEXt`, `gAMA`); IEND leer und zuletzt | **APNG** (`acTL`/`fcTL`/`fdAT`), Apple `CgBI`, unbekannte kritische Chunks, falsche CRC, Chunk über das Ende, **Daten nach IEND**, fehlendes IEND/IDAT, IHDR nicht zuerst/doppelt, unzulässige Tiefe/Farbtyp-Paare, tRNS bei Alpha-Formaten oder vor PLTE, PLTE bei Grau |
| **TGA** (Byte 1 = 0, Byte 2 = 2 oder 10) | 18-Byte-Kopf, keine Farbtabelle (Spezifikation 5 Byte = 0), Typ **2** (Truecolor) oder **10** (Truecolor RLE), **24 oder 32 Bit**, Alpha-Bits 0 (bzw. 0/8 bei 32 Bit), Ursprung oben/unten und links/rechts (stb 2.34 spiegelt beides), ID-Feld innerhalb der Daten; Typ 2: Pixeldaten genau 64·128·Bpp/8; Typ 10: RLE-Pakete einzeln mit Grenzen geprüft, **genau 8192 Pixel**, kein Paket über das letzte Pixel; danach nichts oder **TGA-2.0-Fuß** („TRUEVISION-XFILE.“, Erweiterungs-/Entwicklerbereich-Versatz 0 oder dazwischen, Erweiterungsbereich 495 Byte) | Typ 1/9 (Farbtabelle), 3/11 (Grau), 8/15/16 Bit, RLE-Über-/Unterlauf, abgeschnitten, Daten ohne Fuß dahinter, Interleave-Bits |

Neue Ergebniswerte `RESULT_BAD_CRC` („bad chunk CRC“), `RESULT_TRAILING_DATA` („data after the image end“); `SInfo` hat jetzt `format` (`FormatText`: JPEG/PNG/TGA/–) und `alpha`. Texte geändert: „not a JPEG/PNG/TGA (magic)“, „unsupported image type“, „bad image header“, „bad marker/segment/chunk“, „no image header/data“.

### Server-Stellen
- `src/game/input_login.cpp` Z. 802–820 (`GuildSymbolUpload`): Prüfung wie bisher vor dem Speichern; `syserr` bei Ablehnung jetzt mit Format: „GuildSymbolUpload: guild N: symbol rejected (<Grund>, format <PNG|TGA|JPEG|->, <Größe> bytes, <B>x<H>), connection closed“; Erfolgs-Log „GuildSymbolUpload Do Upload … format PNG (alpha)“.
- `src/game/MarkManager.cpp` Z. 455–463 (`LoadSymbol`): ungültige gespeicherte Symbole werden mit Format verworfen („stored symbol dropped (<Grund>, format …)“).
- **Speicherung unverändert:** alle Symbole als Rohdaten in einer Datei (`GUILD_SYMBOL_FILENAME` = `guild_symbol.tga` – Behälter mit Anzahl/Gilde/Größe/Daten, unabhängig vom Format, keine Endung je Symbol). Bisher gespeicherte JPEGs bleiben gültig. **Wire-Format unverändert** (`SYMBOL_DATA` liefert die Bytes wie hochgeladen).

### Verifikation
- **Build:** Release und ASan/UBSan (clang 18) **0 Warnungen**. **CI `51555818692`** (Commit `504b151`) **grün**: FreeBSD clang 23 **0 Warnungen**, MSVC **396** verschiedene Warnstellen (wie die letzten Läufe; keine in `GuildSymbolCheck.h`, die in `MarkManager.cpp`/`input_login.cpp` sind die bekannten, um 2–3 Zeilen verschoben).
- **Laufzeit** (Test-MariaDB, `db` + Auth + Kanal 1 Kern 1–3, `/tmp/stb5/reg5.sh`; Beispielbilder `/tmp/sym2/img2` aus `/tmp/sym2/mkimg.py`, nur Arbeitsumgebung), **Release und ASan/UBSan** gleich:
  - `t2d16.py` **51/51** (vorher 26): abgelehnt, getrennt, gespeichertes Symbol unverändert: BMP, PNG 65 × 128, **APNG**, **Chunklänge über das Ende**, **falsche CRC**, **Daten nach IEND**, PNG abgeschnitten, **TGA Typ 1/3/9**, **TGA 16 Bit**, **RLE-Überlauf**, **RLE zu kurz**, TGA abgeschnitten, TGA 128 × 64 und die 7 alten JPEG-Fälle; angenommen, gespeichert und per `SYMBOL_CRC` **Byte für Byte gleich** ausgeliefert: JPEG baseline/progressiv, **PNG RGBA**, **PNG Palette+tRNS**, **TGA 32 Bit**, **TGA 32 Bit RLE**, TGA 24 Bit mit TGA-2.0-Fuß; Upload-Log nennt jeweils Format und „(alpha)“.
  - Ladeprüfung `tload.py` **11/11**: gespeichert BMP (Gilde 1), JPEG 65535 × 65535 (6), **APNG (9)**, **TGA-RLE zu kurz (10)** beim Start verworfen mit Format im `syserr`, nicht ausgeliefert; **PNG RGBA (7)**, **TGA RLE (8)** und die JPEGs (3, 5) unverändert ausgeliefert.
  - Regression: `tadmin.py` 38/38, `flow2b` (Kernwechsel OK), `actions.py` 65 Befehle ohne Rahmenfehler, Fuzzer handshake/auth/login/game „alive“; `t2d.py all` **51/51** (Release); `/tmp/n6/sw.py` **15/15** (14 Standardfälle + `second2`, Release).
  - ASan/UBSan: **keine Meldung**; LeakSanitizer nur der bekannte Grundbestand (Kerne/Auth 12.814 B/435 bzw. 12.862 B/438, `db` 2.512 B/48 – wie im Lauf `[2d-c2]`), keine Fundstelle in `MarkManager`/`GuildSymbol*`.
- **Client** (Einzelheiten `cl-src:Documents/DONE.md`): Host-Testgerüst mit echter Prüfung + stb 2.34 (ASan/UBSan, clang und GCC) 233/233, 300.000 PNG- und 300.000 TGA-Mutationen ohne Meldung, alles Angenommene von stb als 64 × 128 dekodiert oder sauber abgelehnt; Client-CI `51555695138` grün.
- **Zurückgesetzt:** Land 1 wieder ohne Gilde, `guild_symbol.tga` entfernt, `CONFIG` wie vorher (`reg5.sh`); Test-DB `player`/`account` aus `/tmp/n6/db_before.sql` zurückgespielt (`sw.py` legt einen Testcharakter an; Stand nach den Tests gesichert in `/tmp/sym2/db_after_tests.sql`), `sql_mode` `NO_ENGINE_SUBSTITUTION`; Laufzeit-Binaries = Release-Build `504b151`; Test-MariaDB danach beendet (lief vorher nicht).

### Offene Punkte
- ⚑ **Projektinhaber:** neuer Client-Build nötig (Server nimmt PNG/TGA an; ein **alter Client** würde ein PNG/TGA-Symbol anderer Gilden beim Empfang verwerfen und zeigt dann kein Symbol – kein Absturz). Siehe Client-TODO zum Sichttest.
- Restrisiko (Client, nicht Server): ein strukturell gültiges PNG kann Deflate-Daten enthalten, die beim Laden bis ≈ 64 MB auspacken (stb begrenzt die Ausgabe nicht); im Test 138 ms (ASan), Bild danach leer/transparent. Eintrag im Client-TODO.

## Einzelauftrag — `[2b-19]` (B), `[2b-16]` (A), `[2c-14]`

- **Zeit / Modell:** 24.12.2026, ca. 14:10–15:45 (Europe/Berlin) · Claude Opus 5.5 (Unteragent)
- **Auftrag (Projektinhaber, 24.12.2026 14:08):** „2b-19 Variante B / 2b-16 Variante A / 2c-14 Korrigiere“ – je ein eigener Commit. `[2a-21]` (Raten-Funktion) folgt in einem eigenen Lauf und ist hier **nicht** angefasst.
- **Branch-Prüfung:** nur `ki` in `m2dev-server-src` (Code, Doku) und `m2dev-server` (SQL, Doku-Spiegel); `main` unverändert (`ff37302` / `baece27`, lokal und `origin`; Client-Repos `1fa22c8` / `565a4a0` nicht berührt). Kein Client-Gegenstück nötig (Paketformate unverändert).
- **Commits:** `src@d932293` `[2b-19]` (4 Dateien, +66/−13) · `src@18b3fac` `[2c-14]` (1 Datei, +33/−8) · `srv@ffa32b6` `[2b-16]` (3 Dateien, +66) · Doku `src`/`srv` (dieser Abschnitt).

### `[2b-19]` Variante B – Gildenmitglied: Einfügen und Löschen in einer Warteschlange
**Vorher:** `GuildAddMember` fügte per `DirectQuery` (`m_directSQL`, synchron) ein, `GuildRemoveMember`/`GuildDisband` löschten per `AsyncQuery` (`m_asyncSQL`) – zwei Verbindungen ohne gegenseitige Reihenfolge, `guild_member.pid` ist `UNIQUE`.

**Geändert** (`src/db/ClientManagerGuild.cpp`):
- `GuildAddMember` (Z. 25–44): `INSERT` per `ReturnQuery(…, QID_GUILD_ADD_MEMBER, 0, Kopie des Pakets)` auf `m_mainSQL`.
- `RESULT_GUILD_ADD_MEMBER` (Z. 46–65): bei `uiSQLErrno != 0` (z. B. Duplicate entry) `syserr` „GuildAddMember failed: guild G pid P (errno N)“ und **keine** Weiterleitung; sonst der bisherige `SELECT` der Mitgliedsdaten per `ReturnQuery(QID_GUILD_ADD_MEMBER_DATA)` – gleiche Warteschlange, sieht also den `INSERT` und jeden davor eingereihten Austritt.
- `RESULT_GUILD_ADD_MEMBER_DATA` (Z. 67–99): wie bisher Zeile lesen und `DG::GUILD_ADD_MEMBER` an alle Kerne weiterleiten; ohne Zeile die bisherige Meldung „Query failed when getting guild member data“.
- `GuildRemoveMember` (Z. 101–116) und `GuildDisband` (Z. 136–160): alle Abfragen per `OrderedQuery` (`[2b-18]`) statt `AsyncQuery`; die Abfragen eines Vorgangs bleiben untereinander in Reihenfolge (beim Auflösen `REPLACE INTO quest … SELECT … FROM guild_member` vor dem `DELETE FROM guild_member`).
- `src/db/QID.h` Z. 37–38 `QID_GUILD_ADD_MEMBER`, `QID_GUILD_ADD_MEMBER_DATA`; `src/db/ClientManager.cpp` Z. 2676–2685 (`AnalyzeQueryResult`, vor der Peer-Prüfung: die Antwort geht an alle Kerne, nicht nur an den anfragenden); `ClientManager.h` Z. 219–220.

**Spielseite:** keine Änderung nötig. `CGuild::RequestAddMember` (`src/game/guild.cpp` Z. 147) schickt nur `GD::GUILD_ADD_MEMBER` und wartet schon immer auf `DG::GUILD_ADD_MEMBER` (`CInputDB::GuildAddMember` → `CGuild::AddMember`); Gründung (`CGuild::CGuild` → `RequestAddMember(master)`) ebenso. Gemessen (ASan-Build): `db` empfängt → Kern meldet `GUILD: AddMember` nach **1–2 ms**, auch während die Async-Verbindung hängt. Doppelte Annahme einer Einladung: zweiter `INSERT` scheitert wie bisher, jetzt ohne Weiterleitung.

**Übrige Schreiber/Leser von `guild_member` geprüft:**

| Stelle | Verbindung | Bewertung |
|---|---|---|
| `game` `CGuild::SaveMember` (`guild.cpp` Z. 1601–1612: Rang, Beitrag, General) | eigene Verbindung des Kerns | erst nachdem der Kern das Mitglied über `DG::GUILD_ADD_MEMBER` kennt, also nach dem `INSERT`; ein `UPDATE` nach dem Austritt trifft 0 Zeilen – unkritisch |
| `game` `CGuild::Load` (`guild.cpp` Z. 657, beim Start bzw. `DG::GUILD_LOAD`) | eigene Verbindung | neue Gilde: der Leiter kommt zusätzlich per `DG::GUILD_ADD_MEMBER`, `AddMember` behandelt doppelte Einträge – wie vorher |
| `db` `CGuildManager::ChangeMaster` (`GuildManager.cpp` Z. 1192/1195) | `DirectQuery` | nur für Mitglieder, die der Kern kennt (nach dem `INSERT`) |
| `db` `GetGuildMemberCount`/`GetAverageGuildMemberLevel` (Z. 957–988, Gildenkrieg) | `DirectQuery`, lesend | höchstens kurz veralteter Wert, kein Schreibkonflikt |
| `db` Charakter löschen (`ClientManagerPlayer.cpp` Z. 1162) | `AsyncQuery` | `pid` wird nie wiederverwendet (AUTO_INCREMENT) – kein Wiedereintritt möglich, unverändert |
| `game` `char_change_empire.cpp` Z. 61 | lesend | unverändert |

**Kosten:** Gilden-Ein-/Austritte und Auflösungen sind selten (Spieleraktion); die Hauptwarteschlange bekommt je Eintritt 2 kurze Abfragen, je Austritt 2, je Auflösung 5 – nicht messbar gegenüber `[2b-18]`. Kehrseite wie bei `[2b-18]`: hängt `m_mainSQL` (Sperre, langsame Platte), warten Eintritte mit allen anderen Ladevorgängen.

**Nachgestellt** (`/tmp/d1/race19.py`, Arbeitsumgebung; Testaufbau `/tmp/d1/setup.sh`: KiEmp2 vorübergehend Reich 1 neben KiTest, als GM eingetragen, `guild_withdraw_delay` während `rm` 0 – Test-DB hat 1 = 1 Tag Sperre). Rückstau der Async-Verbindung wie im Betrieb: dritte MariaDB-Sitzung hält alle Zeilen von `player.mob_proto` per `SELECT … FOR UPDATE` (8 s), dann `/reload p` (≈ 1.100 `REPLACE` per `AsyncQuery`). Szenarien: `rm` = KiTest lädt KiEmp2 in Gilde 2 ein, wirft ihn hinaus und lädt ihn sofort wieder ein; `dis` = KiEmp2 `/makeguild`, `/deleteguild`, sofort `/makeguild`; `gl` = wie `dis`, Sperre auf der `guild`-Zeile der aufgelösten Gilde (hält nachher die Hauptwarteschlange auf).

| Fall | vorher (`ki@0a792f8`) | nachher |
|---|---|---|
| `rm` ohne Rückstau | OK | OK |
| `rm` mit Rückstau | `INSERT` scheitert (Duplicate), `SELECT` findet noch die **alte** Zeile → Spiel meldet Mitglied; nach dem verspäteten `DELETE` **fehlt die Zeile** – Spiel und DB uneinig, nach Neustart ist der Spieler nicht mehr in der Gilde | Zeile da, Spiel meldet Mitglied, kein `syserr` |
| `dis` ohne Rückstau | OK | OK |
| `dis` mit Rückstau | Leiter der neuen Gilde **nicht** in `guild_member`, Spiel kennt ihn nicht, `syserr` „Query failed when getting guild member data“ | sofort (1,6 s Testraster) Leiter, alte Gilde vollständig gelöscht |
| `gl` (Sperre auf `guild`-Zeile) | wie `dis` mit Rückstau | Einfügen wartet hinter dem Löschen (≈ Sperrdauer), danach Leiter, kein `syserr` |
| **Summe** | **23 PASS / 9 FAIL** | **32 / 32 PASS** (Release, ASan/UBSan, TSan) |

### `[2b-16]` Variante A – Tabelle `highscore`
- `srv:sql/player.sql` Z. 275–303 (zwischen `guild_war_reservation` und `horse_name`, im Stil des Dumps): `board varchar(20) NOT NULL DEFAULT ''`, `pid int(10) unsigned NOT NULL DEFAULT 0`, `value int(11) NOT NULL DEFAULT 0`, **`PRIMARY KEY (board, pid)`**, InnoDB, latin1.
- Herleitung aus allen Abfragen: `db` `QUERY_HIGHSCORE_REGISTER`/`RESULT_HIGHSCORE_REGISTER` (`src/db/ClientManagerPlayer.cpp` Z. 1237–1311: `SELECT value … WHERE board=… AND pid=…`, `INSERT`/`REPLACE INTO highscore VALUES('%s', %u, %d)`), `game` `highscore.register` (`questlua.cpp` Z. 228–247 + `db.cpp` Z. 514 `REPLACE`) und `highscore.show` (Z. 209–226: `ORDER BY h.value … LIMIT 10`, Verbund mit `player.id`). `board` max. 20 Zeichen (`TPacketGDHighscore.szBoard[21]`, Quest-Seite begrenzt auf 20), `value` vorzeichenbehaftet (`%d`), `pid` wie `player.id`. Ohne den Schlüssel `(board, pid)` würde `REPLACE` jede Verbesserung als neue Zeile anlegen.
- Bestehende Datenbanken: **`srv:sql/migration/2b16_highscore.sql`** (`CREATE TABLE IF NOT EXISTS`, ändert keine Daten, bei laufendem Server und mehrfach möglich; Kopf im Stil der übrigen Migrationen); `srv:sql/Readme.txt` nennt das Skript. Frischer Import von `player.sql` in eine leere Datenbank: 32 Tabellen, `highscore` wie oben.
- **Test** (Release; Test-Quest `ki_d1_party` nur in der Laufzeitkopie, danach entfernt; `/tmp/d1/hs16.py`): **vorher** (Test-DB ohne Tabelle) 19 × „Table 'player.highscore' doesn't exist“ (`db` 12, Kern 7), keine Zeile. **Nachher** (Migration 2× bei laufendem Server): `highscore.register("KiD1'Brett", v, 1)` mit 100 → 50 → 150: Zeile 100, bleibt 100, wird 150 (Tafelname mit Apostroph, maskiert); Angel-Event-Bestenliste: dasselbe Paket wie `fishing.cpp` (`GD::HIGHSCORE_REGISTER`, Tafel = LC_TEXT „Fishing Event 'Great Zander'“ auf 20 Zeichen „Fishing Event 'Great“) über eine Testverbindung zum `db`-Port – höher-besser 3100/2900/3300 → 3300, niedriger-besser 2500/2700/2400 → 2400; `highscore.show` führt den `SELECT … ORDER BY h.value DESC LIMIT 10` aus (MariaDB-General-Log); **0 Zeilen in `syserr`**. Das Angeln selbst wurde nicht gespielt (Fisch 5/6 ist zufallsabhängig) – geprüft ist der `db`-Pfad mit genau diesem Paket.
- Dabei gefunden: `[2a-26]` (`fishing.cpp` setzt `cDir` nicht – Sortierrichtung der Angel-Bestenliste zufällig), `[2c-15]` (`highscore.show` verwirft das Ergebnis, der Spieler sieht nichts).

### `[2c-14]` – `party.check_item` / `party.remove_item`
- **Absicht:** Beide Funktionen stehen nicht im koreanischen Original, sie kamen im Wurzel-Commit `main@ff37302` neu hinzu (Lambdas, `std::all_of`). Der Rumpf prüft bzw. entfernt bei **jedem** Gruppenmitglied `count` Stück (ohne Gruppe beim Aufrufer); `quest_functions` nennt sie, keine Quest nutzt sie. Die Bedingung `!lua_isnumber(L, 1) || lua_isnumber(L, 2)` war verdreht (fehlendes `!`).
- **Geändert** (`src/game/questlua_party.cpp`): gemeinsame Prüfung `party_item_args` (Z. 391–416) für `party_check_item` (Z. 418) und `party_remove_item` (Z. 449): `vnum` muss eine Zahl ≥ 1 sein; `count` **optional, Standard 1** (wie `pc.remove_item(vnum)` bzw. `CHARACTER::RemoveSpecifyItem(vnum, count = 1)`); angegeben muss es eine Zahl ≥ 1 sein – `0`, negativ, Text oder über 2³²−1 → `false` (vorher wurde z. B. −1 ungeprüft in `uint32_t` umgewandelt). `nil` als zweites Argument gilt als „nicht angegeben“.
- **Test** (Test-Quest `ki_d1_party`, nur Laufzeitkopie, danach entfernt; `/tmp/d1/party14.py`; KiTest 5 Stück Trank 27003, KiEmp2 2 Stück, Gruppe per `PARTY_INVITE`):

| Aufruf | vorher | nachher allein (5) | nachher Gruppe (5 + 2) |
|---|---|---|---|
| `check_item(v)` | true (Anzahl 0) | true | true |
| `check_item(v, 1/2)` | **false** | true | true |
| `check_item(v, 3)` | **false** | true | false (KiEmp2 zu wenig) |
| `check_item(v, 5)` / `(v, 6)` | false / false | true / false | false / false |
| `check_item(v, nil)` | true | true | true |
| `check_item(v, "x")` | **true** | false | false |
| `check_item("x")`, `(v, 0)`, `(v, -1)` | false | false | false |
| `remove_item(v, 1)`, danach `remove_item(v)`, `remove_item(v, 0)` | false, false, false – nichts entfernt | – | true, true, false: KiTest 5 → 4 → 3, KiEmp2 2 → 1 → 0, danach `check_item(v)` false |

- Dabei gefunden: `[2c-16]` – `party.remove_item` ist nicht „alles oder nichts“ (bricht beim ersten Mitglied mit zu wenig ab, frühere haben schon abgegeben).

### Verifikation
- **Build:** Release, ASan/UBSan und TSan (clang 18) ohne Warnung. **CI `51597037758`** (Commit `18b3fac`) **grün**: FreeBSD clang 23 **0 Warnungen**, MSVC **396** verschiedene Warnstellen – dieselben wie im Lauf zu `[2b-18]` (Vergleich ohne Zeilennummern identisch; keine neue in `ClientManagerGuild.cpp`/`questlua_party.cpp`).
- **Eigene Tests** Release, ASan/UBSan und TSan je gleich: `race19.py` 32/32, `party14.py` wie Tabelle, `hs16.py` wie oben. **TSan:** keine Meldung (db/Auth/Kern 1, inkl. Beenden). **ASan/UBSan:** keine Laufzeitfehler; LeakSanitizer nur der bekannte Grundbestand (Kern/Auth 12.814 B/435, `db` Anmelde-/Abmelde-Reste beim Beenden), keine Fundstelle in Gilden-/Highscore-/Party-Code.
- **Regression** (Test-DB zurückgesetzt + Migration `2b16`, `db` + Auth + Kanal 1 Kern 1–3; `/tmp/d1/regall.sh`), **Release und ASan/UBSan gleich:** `reg5.sh` an: `tload.py` 11/11, `tadmin.py` 38/38, `flow2b.py` (Kernwechsel hin/zurück OK), `actions.py` „alive after 65 commands“, `t2d16.py` 51/51, Fuzzer handshake/auth/login/game „alive“; `reg5.sh` aus: `t2d.py all` 51/51; `/tmp/n7/race.py` (`[2b-18]`, Affekte) 8/8; `/tmp/n6/sw.py` 15/15; `/tmp/4c/outage.py` (MariaDB-Ausfall 20 s: Sitzung lebt, Event-Flag nach 0,5 s in der DB, `syserr` +3/+0/+2/+0/+0 wie `[2b-18]`); `/tmp/4c/persist.py` OK. SQL-Fehler in `syserr` nur während des absichtlichen Ausfalls. LeakSanitizer byte- und zahlgleich mit dem Lauf zu `[2b-18]` (z. B. `reg5` an: `db` 2.080 B/36, Kerne/Auth 12.814 B/435 bzw. 12.862 B/438).
- **Zurückgesetzt:** Test-DB `player`/`common`/`account`/`log` aus dem Stand vor dem Auftrag (`/tmp/d1/db_before.sql`) zurückgespielt und danach **`2b16_highscore.sql` angewendet** (die Test-DB entspricht damit einer migrierten bestehenden Datenbank); Test-Quest aus der Laufzeitkopie entfernt; Laufzeit-Binaries = Release-Build `18b3fac`; Test-MariaDB danach beendet (lief vorher nicht).

### Offene Punkte
- ⚑ **Projektinhaber:** bestehende Datenbank einmal `srv:sql/migration/2b16_highscore.sql` ausführen (Pflichtliste TODO). `[2b-19]`/`[2c-14]`: nur `db` bzw. `game` tauschen, kein Protokoll- oder Datenbankwechsel.
- Neu (nicht geändert): `[2a-26]`, `[2c-15]`, `[2c-16]` (TODO).

## Feature `[2a-21]` — Grundbonus +50 % (Yang, EXP, Drop) mit Anzeige

- **Durchgang / Zeit:** 1 · 24.12.2026, ca. 15:40–17:30 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 (Unteragent) · nur `[2a-21]`. Nicht angefasst: `[2a-26]`, `[2c-15]`, `[2c-16]`, `[2d-c1]`; `[F-07]`/`[F-08]` nur mit Hinweis im TODO.
- **Auftrag (Projektinhaber, 24.12.2026):** „2a-21 Die Items soll es nicht im Shop geben, diese Werte sollen standardmäßig 50% erhöht sein und in der Taskbsr oben links angezeigt werden. Dafür soll es 1 Icon geben und beim hover über dieses Icon soll in Listenform aufgeführt sein, was betroffen ist (Yang, EXP, Drop)“ und „Addieren, Events sollen gesondert angezeigt werden“.
- **Branch-Prüfung:** alle vier Repos nur auf `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`).
- **Commits:** `src@239b2a8` (Code, 9 Dateien, +338/−12), `srv@706dda4` (`game.txt`, 3 Zeilen), `cl@7c43d255` (Python + 17 Sprachdateien); Doku je Repo separat. `cl-src`: kein Code.

### Befund (vorher)
- **EXP** (`GiveExp`, `char_battle.cpp`): `× (100 + PRIV_EXP_PCT)/100`, viel später `× mob_exp/100` – zwei Faktoren.
- **Yang** (`CHARACTER::RewardGold`): Dropchance `MobRankStats.iGoldPercent` (20/20/25/30/50/100 %) `× (100 + PRIV_GOLD_DROP)/100` (nur Spieler) `× mob_gold_pct/100`, danach Mall-Punkt, Premium ×2, Deckel 100 %, Stufenabstand. Menge getrennt über `mob_gold` (`GetMobGoldAmountRate`).
- **Drop** (`ITEM_MANAGER::GetDropPct`): `iDeltaPercent × mob_item/100`, priv im Nenner `iRandRange = 4.000.000 · 100 / (100 + PRIV_ITEM_DROP + Unique-Doppelitem 100)`. Mall-Itembonus weiter auskommentiert.
- **Client:** kein Paket für priv/Event-Flags – Anzeige bisher nur als Notice beim Login (`_send_bonus_info`) bzw. beim Setzen.

### Umsetzung
- **`src/game/base_bonus.h/.cpp` (neu):** `g_aiBaseBonusPct` (Standard 50), `BaseBonus_ParseConfigToken` (Z. 21, `BONUS_EXP_PCT`/`BONUS_GOLD_PCT`/`BONUS_DROP_PCT`, 0–1000, sonst begrenzt + Meldung), `BaseBonus_GetSum` (Z. 83), `BaseBonus_BuildInfo`/`SendInfo`/`BroadcastInfo`/`SendInfoByPID` (Z. 163–207), `BaseBonus_IsRateEventFlag` (Z. 209).
- **Summe je Rate (100 = normal):** `100 + Grundbonus + priv + (Event-Flag − 100)`; Event-Flag ≤ 0 → 0 (Abschalten wie bisher). Grundbonus nur für Spieler; priv wie bisher (Yang nur Spieler).
- **Anwendung:** `char_battle.cpp` Z. 557–559 (Yang), Z. 2463–2465 (EXP; `int64`-Zwischenrechnung) und Z. 2576 (alter `mob_exp`-Faktor entfernt); `item_manager.cpp` Z. 884–890 (`iDeltaPercent` nur noch auf 0 bei Abschaltung), Z. 902 (Nenner = Summe + Doppelitem). Übrige Faktoren unverändert (Stufenabstand, Gruppen-EXP-Verteilung, Deckel `NextExp/10`, `AdjustExpByLevel`, Ringe/Premium/Hochzeit/Mall-Punkte, Yang-Deckel 100 %, Yang-Menge `mob_gold`, Yang-Explosion `PRIV_GOLD10_DROP`).
- **Konfiguration:** `config.cpp` Z. 608 (`game.txt`) und Z. 1251 (`CONFIG` je Kern überschreibt); `srv:share/conf/game.txt` neu `BONUS_EXP_PCT: 50`, `BONUS_GOLD_PCT: 50`, `BONUS_DROP_PCT: 50`. Kein Neuladen zur Laufzeit.
- **`/state`** (`cmd_gm.cpp` Z. 1024–1036): `MALL: … ITEM: n% GOLD: n%` (vorher `ITEMx%d GOLDx%d` mit Wert/10) und neue Zeile `RATES: EXP n% (base +b%) GOLD … DROP …`.
- **Mall-Items** (`MALL_ITEMBONUS`/`MALL_GOLDBONUS`): Code unverändert (nicht verkauft).

| Rate | vorher | nachher |
|---|---|---|
| EXP | `E · (100+p)/100 · F/100` | `E · (100 + B + p + (F−100))/100` |
| Yang-Chance | `G · (100+p)/100 · F/100` | `G · (100 + B + p + (F−100))/100` |
| Item-Chance | `D · F/100 · (100+p+U)/100` | `D · (100 + B + p + (F−100) + U)/100` |

(`B` Grundbonus, `p` priv, `F` Event-Flag `mob_exp`/`mob_gold_pct`/`mob_item`, `U` Unique-Doppelitem 0/100; danach jeweils die übrigen Faktoren.)
**Beispiele (Monster 451, 515 EXP, Stufenabstand 94 % → Grundwert 484):** nur Grundbonus 726 (+50 %); Grundbonus + `/priv_empire 0 4 50` 968 (+100 %; vorher ohne Grundbonus 726); Grundbonus + `mob_exp 150` 968 (vorher 726); alles 0 → 484 wie vorher. Yang-Chance Rang 0: 20 → 30 → 40 %, Item-Chance (×10⁻⁴ %) 94 → 141 → 188.

### Protokoll / Client-Anzeige
- **Entscheidung:** kein neues GC-Paket. Der Server schickt einen **Server-Befehl** über das vorhandene Chat-Paket (`CHAT_TYPE_COMMAND`, wie `DayMode`, `ConsoleEnable`): `BonusInfo <exp> <gold> <drop> <events>`; `<events>` = `-` oder `<rate>:<quelle>:<wert>:<restsekunden>` mit Komma (rate `exp|gold|drop|goldamt|gold10`, quelle `all|empire|guild|char|flag`). Grund: der Client hat für priv/Event-Flags kein Paket; der Text-Weg braucht keine Änderung an `PacketReadLimit`/Längentabelle, ist in Länge begrenzt (Server `CHAT_MAX_LEN` 512, Client-Puffer 1.024 mit Kürzung seit `cl:[2a-13]`), höchstens 8 Einträge (< 300 Zeichen).
- **Gesendet:** `ENTERGAME` (`input_login.cpp` Z. 563, auch nach jedem Kartenwechsel); priv-Änderung (`priv_manager.cpp` Z. 125/145/191/205/220/236; Ablauf kommt vom `db` als Wert 0); Raten-Event-Flags `mob_exp`/`mob_item`/`mob_gold`/`mob_gold_pct` (+ `_buyer`) (`questmanager.cpp` Z. 1512). Gilden-Ein-/Austritt erst beim nächsten Kartenwechsel.
- **Kompatibilität:** Server und Clients zusammen aktualisieren. Ein alter Client spielt weiter, zeigt kein Symbol und schreibt `Unknown Server Command BonusInfo …` in `syserr.txt`.
- **Client** (`cl:assets/root/`): `game.py` Z. 1930/1941 (`__BonusInfo`: Zahlen geprüft, höchstens 16 Einträge, fehlerhafte verworfen, Restsekunden → Ende über `app.GetGlobalTimeStamp()`); `uiaffectshower.py` Z. 78–224 (`BonusInfoImage`), Z. 1077 (`AffectShower.SetBonusInfo`), Z. 1200–1216 (ganz links in der Affekt-Leiste, `AffectShower` steht bei (10, 10)). Symbole aus vorhandenen Bildern: Grundbonus `d:/ymir work/ui/skill/common/affect/exp_bonus_p_on.sub` (goldene Flamme, `SkillCommon.dds` 160/0, bisher nur PC-Bang-EXP), Events `…/affect/critical.sub` (rot-goldener Stern, 64/0, sonst nur Mall-Krit-Punkt). Tooltip Grundbonus: „Server-Bonus (dauerhaft)“, „Yang +50 %“, „EXP +50 %“, „Drop +50 %“. Event-Symbol nur bei laufendem Event: je Zeile Quelle + Wert („Reichsbonus: EXP +50 %“), darunter die Restzeit („noch …“, Format `localeInfo.SecondToDHM`) bei bekanntem Ende (sekündlich beim Überfahren), am Ende „Gesamt mit Server-Bonus“ je betroffener Rate (Event-Flag 0 → −100 %). Texte `BONUS_*` in allen 17 `locale_game.txt` (de deutsch, sonst englisch); fehlt ein Schlüssel, englischer Ersatztext im Code. Reichsbonus (`/priv_empire`) wird wie ein Event im Event-Symbol geführt.

### Verifikation
- **Builds:** Release und ASan/UBSan (clang 18) ohne neue Warnung (ASan-`db`: bekannte `ProtoReader.cpp:207`). **CI `51613533011`** (`239b2a8`) **grün**: FreeBSD clang 23 0 Warnungen, MSVC 399 verschiedene Warnstellen wie Lauf `51597037758` (Vergleich ohne Zeilennummern gleich; einzig `guild.h(220)` C4267 einmal mehr, weil `base_bonus.cpp` `guild.h` einbindet – gleiche Stelle).
- **Messung** (`/tmp/r21/bonus.py`, Arbeitsumgebung; KiTest Stufe 30, Feld Karte 1 (460000, 950000); je Runde 5 × `/mob 451`, `/reset`, `/weaken`, ein Angriff, 4 s bis zum Tod; EXP aus `GC::PLAYER_POINT_CHANGE`; Chancen über einen **vorübergehenden** Messlog in einem eigenen Release-Build, der je Kill alte und neue Formel nebeneinander ausgibt – nicht im Commit): Werte siehe Beispiele oben; `BonusInfo` beim Login `50 50 50 -`, nach `/priv_empire 0 4 50 1` sofort `exp:all:50:3600`, nach Reichsbonus Yang/Drop `gold:empire:50:…`, `drop:empire:50:…`, Reichsbonus für Reich 2 ändert nichts für Reich 1, Entfernen → wieder `-`; `mob_exp/mob_gold_pct/mob_item 150` → `…:flag:50:0`, `mob_gold 200` → `goldamt:flag:100:0`, Flags 0 → Summe 0 (EXP 0, Chancen 0 wie vorher), `BONUS_*_PCT: 0` → alle Werte wie das alte Programm. `/state`: `RATES: EXP 150% (base +50%) …`, mit priv/Event 200 %.
- **Client-Logik** (`/tmp/r21/harness_py.py`, echtes `uiaffectshower.py` + `game.py`-`__BonusInfo` mit Ersatzmodulen für `ui`/`app`/`uiToolTip`, echte `locale_game.txt` en/de): Symbole, Reihenfolge, Tooltip-Texte, Restzeit, Summen, Ausblenden ohne Event, fehlerhafte Einträge verworfen. `py_compile` und `pyflakes`: keine neuen Meldungen (`uiaffectshower.py` 3 → 0, `game.py` 13 → 13).
- **Regression** (`/tmp/r21/regall.sh`, Test-DB vorher aus `/tmp/r21/db/db_before.sql`): **Release und ASan/UBSan gleich:** `reg5.sh` an: `tload.py` 11/11, `tadmin.py` 38/38, `flow2b.py` (Kernwechsel hin/zurück OK), `actions.py` „alive after 65 commands“, keine Rahmungsfehler, `t2d16.py` 51/51, Fuzzer handshake/auth/login/game „alive“; `reg5.sh` aus: `t2d.py all` 51/51; `/tmp/n6/sw.py` 15/15; `/tmp/4c/persist.py` OK. Eigener Test unter ASan/UBSan (`bonus.py` mit priv/Event-Flag an/aus): Werte wie Release. **Keine ASan-/UBSan-Laufzeitmeldung**, kein Fund in `base_bonus`/priv-Code; LeakSanitizer Kerne/Auth byte- und zahlgleich mit dem Lauf zu `[2c-14]` (12.814 B/435, 12.862 B/438 bzw. 13.022 B/448), `db` nur die bekannten Anmelde-Reste (Menge je nach Anzahl Anmeldungen). `syserr` ohne neue Meldungsart (Fuzzer-Zeilen wie zuvor). **Grenzwerte:** `BONUS_EXP_PCT: 5000` → 1000 (Meldung), `BONUS_GOLD_PCT: -3` → 0, `BONUS_DROP_PCT: abc` → 0 (Text wird wie bei allen Schlüsseln als Zahl gelesen); `BonusInfo 1000 0 0 -`, `/state` `RATES: EXP 1100%`.
- **Zurückgesetzt:** Test-DB `player`/`common`/`account`/`log` aus dem Stand vor dem Auftrag; Laufzeit-`game.txt` wie vorher; Laufzeit-Binaries = Release-Build `239b2a8`; Test-MariaDB beendet.

### Offene Punkte
- ⚑ **Projektinhaber – Test unter Windows:** Server mit neuen `game`-Programmen starten (`game.txt` mit den drei Schlüsseln), Packs `root` und `locale` neu bauen (`python pack.py --all`), einloggen: (1) oben links ganz vorn ein **goldenes Flammen-Symbol**; Maus darüber → Liste „Server-Bonus (dauerhaft) / Yang +50 % / EXP +50 % / Drop +50 %“ (englischer Client: „Server bonus (permanent)“ …). (2) Als GM `/priv_empire 0 4 50 1` → rechts daneben erscheint sofort ein **rot-goldenes Stern-Symbol**; Tooltip „Laufende Events / Event (alle Reiche): EXP +50 % / noch 59 … / Gesamt mit Server-Bonus / EXP +100 %“, Restzeit zählt herunter. (3) `/eventflag mob_exp 150` → zusätzliche Zeile „Server-Event: EXP +50 %“, Gesamt EXP +150 %. (4) `/priv_empire 0 4 0 0` und `/eventflag mob_exp 100` → Stern verschwindet, Flamme bleibt. (5) Kartenwechsel/Neuanmeldung → Symbole wieder da; Sprache umschalten → Texte in der neuen Sprache. (6) Ein Monster töten: EXP-Gewinn ≈ 1,5 × des alten Werts (`/state` zeigt `RATES: EXP 150%`). (7) `syserr.txt` ohne `BonusInfo`-Meldung. Mit `BONUS_EXP_PCT: 0` usw. (Kerne neu starten) verschwindet die Flamme.
- Hinweis `[F-07]`/`[F-08]`: Grundbonus und additive Summe bei der EXP-Abstimmung berücksichtigen; Zeitplan-Events über priv/`mob_*` erscheinen ohne weitere Client-Arbeit im Event-Symbol (TODO-Einträge ergänzt).

## Block A — kleine Fehler (`[2a-26]`, `[2c-15]`, `[2c-16]`, `[3c-11]`, `[4a-19]`)

- **Zeit / Modell:** 24.12.2026, ca. 19:10–20:35 (Europe/Berlin) · Claude Opus 5.5 (Unteragent)
- **Auftrag (Projektinhaber, 24.12.2026 19:07):** „Bearbeite A) melde dich dann wieder mit dem Rest“ – Block A = Punkte ohne Entscheidung: `[2a-26]`, `[2c-15]`, `[2c-16]`, `[3c-11]`, `[4a-19]`, dazu Doku-Korrektur `[5c-13]` (im TODO noch offen, obwohl in `[F-12c]` erledigt). Je Punkt ein Commit.
- **Branch-Prüfung:** nur `ki` in `m2dev-server-src` (Code, Doku) und `m2dev-server` (Quest, Doku-Spiegel); `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`). Client-Repos nicht berührt; kein Client-Gegenstück nötig (keine Paket-/Protokolländerung, Chatzeilen über das vorhandene `CHAT_TYPE_INFO`).
- **Commits:** `src@fa47ded` `[2a-26]` (1 Datei, +5/−1) · `src@bb271e2` `[2c-15]` (1 Datei, +15) · `src@069d3e2` `[2c-16]` (1 Datei, +23/−2) · `src@888925d` `[4a-19]` (2 Dateien, +1/−3) · `srv@2050dbd` `[3c-11]` (1 Datei, +1/−1) · Doku `src`/`srv` (dieser Abschnitt, TODO, `db.md`).

### `[2a-26]` – Angel-Event-Bestenliste: Sortierrichtung
- **Befund:** `fishing::Take` (`src/game/fishing.cpp`) legte `TPacketGDHighscore p;` ohne Initialisierung an und setzte nur `dwPID`, `lValue`, `szBoard` – `cDir` blieb ein zufälliges Stack-Byte. Die `db` (`ClientManagerPlayer.cpp` `QUERY_HIGHSCORE_REGISTER`, `pi->account_index = (cDir > 0)`) entscheidet damit „höher ist besser“ oder „niedriger ist besser“.
- **Bedeutung des Werts:** `lValue = item->GetSocket(0)`, gesetzt direkt davor mit `GetFishLength(fish_id)` = Länge in 1/100 cm (Test-Server-Meldung „…길이는 %.2fcm“ mit `/100.f`; `fishing.txt` Spalten `Length_Min/Max/Big_Catch_Max`, z. B. Fisch 5 „Large Zander“ 3030–3500, selten bis 4300; Fisch 6 „Carp“ 4000–6000/10000). Tafeln „낚시이벤트월척붕어“ („Fishing Event 'Great Zander'“, de „Beste Fischer“) und „낚시이벤트잉어“ – der größte Fang gewinnt → **`cDir = 1`**.
- **Geändert:** `src/game/fishing.cpp` Z. 671–677: `TPacketGDHighscore p{};` (auch `szBoard`-Rest und Polster genullt) und `p.cDir = 1;` mit Kommentar.
- **Test:** Das Angeln selbst ist im Testclient nicht reproduzierbar (Anbiss nach 10–40 s, Fisch 5/6 zufällig, nur mit `fishevent` > 0) – vorher/nachher daher nicht direkt beobachtbar (vorher Zufallswert). Geprüft: Release-Build ohne Warnung, und der `db`-Pfad mit genau dem Paket, das `fishing.cpp` jetzt schickt (`GD::HIGHSCORE_REGISTER`, `cDir = 1`, Tafel „Fishing Event 'Great“ = auf 20 Zeichen gekürzt): Längen 3100 → 2900 → 3300 ergeben 3100 → 3100 → 3300 (Release und ASan/UBSan, `/tmp/blkA/blka.py`).

### `[2c-15]` – `highscore.show` gibt die Bestenliste aus
- **Befund:** `highscore.show(board, order)` (`src/game/questlua.cpp` Z. 209–226; `order ≠ 0` = absteigend) schickt `SELECT h.pid, p.name, h.value FROM highscore h, player p WHERE h.board = '<maskiert>' AND h.pid = p.id ORDER BY h.value [DESC] LIMIT 10` per `ReturnQuery(QID_HIGHSCORE_SHOW, <PID des Aufrufers>)`. Der Zweig in `DBManager::AnalyzeReturnQuery` war leer (schon auf `main` und im koreanischen Original) – Name und Wert kommen also schon aus der Abfrage, die Absicht ist „Top 10 dem Aufrufer zeigen“.
- **Geändert:** `src/game/db.cpp` Z. 522–540: Spieler über `qi->dwIdent` (`FindByPID`); je Zeile `ChatPacket(CHAT_TYPE_INFO, "%u. %s - %s", Platz, Name, Wert)` – gleiche Art wie die vorhandene Ausgabe `QID_BLOCK_CHAT_LIST` direkt darunter; keine neuen Übersetzungstexte. Leere Tafel oder Spieler inzwischen offline: keine Ausgabe. SQL unverändert (Tafelname weiter maskiert, `[2d-18]`). Hinweis für Quest-Autoren: die Zeilen kommen asynchron, also **nach** dem übrigen Text desselben Quest-Aufrufs; eine Überschrift (`say`/`syschat`) davor setzen.
- **Test** (Test-Quest `ki_blka`, nur Laufzeitkopie, danach entfernt; Tafel `KiBlkA'Brett` mit Apostroph: pid 1/2/4/7 = 500/300/900/100, dazu pid 99999 ohne Charakter und eine zweite Tafel `KiBlkA`):

| Aufruf | vorher (`ki@085f15e`) | nachher (Release und ASan/UBSan) |
|---|---|---|
| `highscore.show("KiBlkA'Brett", 1)` | keine Zeile | `1. KiTest - 900`, `2. [SA]Admin - 500`, `3. Test - 300`, `4. KiEmp2 - 100` |
| `highscore.show("KiBlkA'Brett", 0)` | keine Zeile | `1. KiEmp2 - 100` … `4. KiTest - 900` |
| `highscore.show("KiBlkA_leer", 1)` | keine Zeile | keine Zeile |

pid 99999 (ohne Charakter) und die andere Tafel erscheinen nicht; 0 neue Zeilen in `syserr`.

### `[2c-16]` – `party.remove_item` alles oder nichts
- **Geändert:** `src/game/questlua_party.cpp` `party_remove_item` (Z. 449–499): mit Gruppe erst `std::all_of(... CountSpecifyItem(vnum) >= count)` über alle anwesenden Mitglieder (gleiche Regel wie `party.check_item`, Mitglieder ohne Charakter auf diesem Kern zählen als erfüllt), bei Mangel `false` **ohne** Entfernen; sonst bei allen `RemoveSpecifyItem`. Ohne Gruppe ebenso erst zählen (vorher entfernte `RemoveSpecifyItem` auch einen Teilbestand). `CountSpecifyItem` und `RemoveSpecifyItem` zählen dieselben Gegenstände (Inventar ohne die im eigenen Laden angebotenen), die Prüfung ist also verlässlich. Argumentprüfung aus `[2c-14]` unverändert.
- **Test** (gleiche Test-Quest; Trank 27003; KiTest Leiter, KiEmp2 vorübergehend Reich 1, Gruppe per `PARTY_INVITE`; `party.remove_item(v, 3)`):

| Fall | vorher (`ki@085f15e`) | nachher (Release und ASan/UBSan) |
|---|---|---|
| allein, KiTest 2 | – | `false`, KiTest 2 → 2 |
| Gruppe, KiTest 5, KiEmp2 2 | `false`, KiTest 5 → **2**, KiEmp2 2 → **0** | `false`, KiTest 5 → 5, KiEmp2 2 → 2 |
| Gruppe, KiTest 5, KiEmp2 5 | – | `true`, beide 5 → 2 |

### `[3c-11]` – `event_mob_invasion.quest` übersetzt wieder
- **Ursache:** `srv:share/locale/english/quest/event_mob_invasion.quest` Z. 88 `else (wave > 3) then` – `else` nimmt keine Bedingung, `then` ist dort ein Syntaxfehler. Die Meldung nennt den Block nach der `with`-Bedingung (`[string "startevent_mob_invasion . is_running ( )"]:9`), der Fehler liegt aber im Rumpf.
- **Geändert:** `elseif (wave > 3) then` (1 Zeile; Absicht: ab Welle 4 nichts mehr tun). Sonst nichts – die Quest bleibt **inaktiv** (nicht in `locale_list`); Inhalt (u. a. `get_wave_duration` gibt fest 10 s zurück, Kommentar „prototyping“) → `[F-06]`/`[F-08]`.
- **Übersetzt** (`make.py` in einer Kopie des Quest-Ordners mit `locale_list` = nur diese Quest; `/tmp/blkA/qc_*`):

| `qc` | vorher | nachher |
|---|---|---|
| neu (`build/server`, 3c) | `event_mob_invasion.quest:97:syntax error : [string "startevent_mob_invasion . is_running ( )"]:9: syntax error near 'then'`, Abbruch (SIGABRT), 0 Dateien | ohne Fehler, 3 Dateien (`state/event_mob_invasion`, `notarget/login`, `notarget/enter`) |
| alt (Stand vor 3c) | gleiche Meldung (`` near `then' ``), Abbruch | ohne Fehler, 3 Dateien |

Lua-5.5-Syntaxprüfung der neuen Objektdateien (`/tmp/3c/tools/parsecheck.lua` mit eingebetteter Lua 5.5.1 aus `build/server`): 3 Dateien, 0 Fehler. Die Ausgabe enthält `elseif ( wave > 3 ) then return end` wie beabsichtigt; Zahlen-Verkettung (`"…_" .. invasion_type ..`) unkritisch, da `game.get_event_flag` ganze Zahlen als Integer liefert (`m2lua_pushnumber`, STRUKTUR 4.8).

### `[4a-19]` – toter `ITEM_MANAGER::m_map_vid`
- **Verweisprüfung:** `m_map_vid`/`GetVIDMap` nur in `item_manager.h` (Deklaration, Zugriffsfunktion) und `item_manager.cpp` (`insert` in `Initialize`); keine Treffer in `src/db`, `src/qc`, den Quest-Bindungen (`questlua*.cpp`), `srv:share` (Quests/Lua) und `cl-src`. (Gleichnamig, aber andere Mitglieder: `ITEM_MANAGER::m_VIDMap` = Gegenstände nach VID, `TargetVIDMap` in `char.h` – unverändert.)
- **Geändert:** `src/game/item_manager.h` Z. 460 (Mitglied + `GetVIDMap` entfernt, Hinweiskommentar), `src/game/item_manager.cpp` `Initialize` (Zeile mit `m_map_vid.insert` entfernt).
- **Gemessen** (Release, `db` + Auth + Kanal 1 Kern 1–3, `VmRSS` 20 s nach dem Start, je 3 Läufe abwechselnd vorher/nachher; `/tmp/blkA/rss.sh`): Kern 1 518.808 → 517.292 kB (−1,5 MB), Kern 2 499.876 → 497.953 kB (−1,9 MB), Kern 3 391.285 → 389.951 kB (−1,3 MB); Auth und `db` ohne messbare Änderung (±0,2 MB). Erwartung: 5.747 Protos × 240 Byte (`sizeof(TItemTable)`) = 1,38 MB + Baumknoten.

### `[5c-13]` – nur Doku
TODO-Eintrag (Abschnitt 5c) war noch `- [ ]`, obwohl in `[F-12c]` (`src@7e0ffaa`) umgesetzt und in der Pflichtliste schon abgehakt → `- [x]`.

### Verifikation
- **Builds:** Release (`/home/claude/build/server`) und ASan/UBSan (`/home/claude/build/server-asan`, clang 18) ohne Warnung. **CI `51644946739`** (Commit `888925d`) **grün**: FreeBSD clang 23 **0 Warnungen**, MSVC **396** verschiedene Warnstellen – ohne Zeilennummern identisch mit den Läufen `51597037758`/`51613533011` (keine neue in `fishing.cpp`, `db.cpp`, `questlua_party.cpp`, `item_manager.*`; `fishing.cpp` C4456 „verdeckt `p`“ bestand schon vorher, dort Z. 671).
- **Eigene Tests** (`/tmp/blkA/blka.py`, Test-Quest `ki_blka`): Release und ASan/UBSan gleich, siehe Tabellen. **ASan/UBSan:** keine Laufzeitmeldung; LeakSanitizer nur der bekannte Grundbestand (Kerne/Auth 12.814 B/435, `db` Anmelde-/Abmelde-Reste 1.536 B/10), keine Fundstelle in Highscore-/Party-/Angel-/Item-Code.
- **Regression** (Test-DB vorher aus dem Stand vor dem Auftrag; `/tmp/blkA/regall.sh`), **Release und ASan/UBSan gleich:** `reg5.sh` an: `tload.py` 11/11, `tadmin.py` 38/38, `flow2b.py` (Kernwechsel hin/zurück OK), `actions.py` „alive after 65 commands“, keine Rahmungsfehler, `t2d16.py` 51/51, Fuzzer handshake/auth/login/game „alive“; `reg5.sh` aus: `t2d.py all` 51/51; Quest-Prüfung `q2c.py` 7/7 ohne neue `syserr`-Zeile und `q3c.py` (Flag nach Relog, Knopf-Dialog, Timer → `state3_1`) wie die 3c-Referenz (`/tmp/3c/run_finalrel`, einschließlich der dort schon vorhandenen Zeile „wrong QUEST_WAIT request! : 4“); `/tmp/n7/race.py` 8/8; `/tmp/n6/sw.py` 15/15; `/tmp/4c/outage.py` (MariaDB-Ausfall 20 s: Sitzung lebt, Event-Flag nach 0,5 s in der DB, `syserr` +3/+0/+2/+0/+0 wie zuvor); `/tmp/4c/persist.py` OK. **Keine ASan-/UBSan-Laufzeitmeldung**; LeakSanitizer byte- und zahlgleich mit dem Lauf zu `[2c-14]` (`reg5` an: `db` 2.080 B/36, Kerne/Auth 12.814 B/435 bzw. 12.862 B/438; aus: `db` 1.328 B/32, 13.022 B/448).
- **Zurückgesetzt:** Test-DB `player`/`common`/`account`/`log` aus dem Stand vor dem Auftrag (`/tmp/blkA/db_before.sql`, enthält die Tabelle `highscore` bereits) – auch der vorübergehende Testaufbau KiEmp2 (Reich/GM); Test-Quest aus der Laufzeitkopie entfernt; Laufzeit-Binaries = Release-Build `888925d`.

### Offene Punkte
- Keine Entscheidung nötig. Einsatz: nur neue `game`-Programme (alle Kerne); keine Datenbank-, Protokoll- oder Client-Änderung. `event_mob_invasion` bleibt inaktiv.

## Block B — Lua-Sandbox (`[3c-06]`), `O_CLOEXEC` (`[4b-12]`), Zugangsdaten-Warnung (`[2d-05]`)

- **Zeit / Modell:** 24.12.2026, ca. 20:45–22:30 (Europe/Berlin) · Claude Opus 5.5 (Unteragent)
- **Auftrag (Projektinhaber, 24.12.2026 20:42):** „Ja“ zu „B (`[3c-06]` Lua-Sandbox, `[2d-05]` Warnung bei Standard-Zugangsdaten), danach `[F-03]`“ – dieser Lauf nur Block B; `[4b-12]` gehört laut TODO zu `[3c-06]` (Kindprozesse erben Sockets). `[F-03]` folgt getrennt. Je Punkt ein Commit.
- **Branch-Prüfung:** nur `ki` in `m2dev-server-src` (Code, Doku) und `m2dev-server` (nur Doku-Spiegel); `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`). Client-Repos nicht berührt; kein Client-Gegenstück nötig.
- **Commits:** `src@867c947` `[3c-06]` (5 Dateien, +55/−14) · `src@a88afd6` `[4b-12]` (8 Dateien, +104/−15) · `src@0b700fa` `[2d-05]` (4 Dateien, +140/−4) · Doku `src`/`srv` (dieser Abschnitt, TODO, STRUKTUR 2/4.1/4.7/4.8, `db.md`).
- **Keine Zugangsdaten ausgegeben oder eingecheckt:** Passwörter wurden nur in einem Skript gelesen, das ausschließlich SHA-256-Werte und Ja/Nein-Ergebnisse ausgab; im Code stehen nur die beiden Hashes.

### `[3c-06]` – Lua-Sandbox für Quests
- **Bestandsprüfung vorher** (Suche nach `io.`, `os.`, `debug.`, `loadfile`, `dofile`, `require`, `package.`, `load(`, `loadstring`, `dostring`, `collectgarbage`, `getfenv`/`setfenv`, `string.dump`, `coroutine.`; in Objektdateien mit Leerzeichen um den Punkt, `qc` schreibt `os . time`):
  - `.quest`-Quellen (246) und `quest_functions`: nur `os.time` (4×) und `os.date` (4×) in `dragon_soul_daily_gift(_mgr).quest`; `quest_functions` listet nur `os.date`/`os.time`.
  - 9.592 Objektdateien der Laufzeit: genau dieselben 4× `os.time`, 4× `os.date`, sonst nichts.
  - `.lua`-Dateien (`settings.lua`, `questlib.lua`, `GFquestlib.lua`, `locale.lua`, `translate*.lua`, `oxquiz*.lua`, `BlueDragon.lua`): `dofile` 2× in `settings.lua` Z. 170/171 (lädt `BlueDragon.lua`, `GFquestlib.lua` beim Start); `coroutine.create`/`resume` je 1× (bleibt). Alle übrigen Treffer (`io.`, `package.`, `require` …) sind Text in Übersetzungen.
  - Server-C++: lädt Lua nur über `m2lua_dofile`/`m2lua_dobuffer` (`settings.lua` …, Zustandsdateien, `oxquiz`, `IsScriptTrue`, `ScriptToString`) und `luaL_loadbuffer` (Quest-Objekte `questmanager.cpp`, `ADMIN_QUEST` `cmd_gm.cpp`) – C-API, unabhängig von den Lua-Globalen. Kein C++-Code ruft `debug.traceback` o. Ä. Die Kompatibilitätsschicht setzte nur den Alias `loadstring = load` (von nichts benutzt). `qc` öffnet keine Bibliotheken (nur Syntaxprüfung) – unverändert.
- **Geändert:** `src/game/questlua_compat.cpp` `m2lua_open_libs` Z. 169–218: `io` und `debug` nicht mehr geöffnet; `os` durch eine Tabelle mit nur `time`, `date`, `clock`, `difftime` ersetzt (Z. 193–205); `load`, `loadfile` entfernt (Z. 210–215), Alias `loadstring` gestrichen (Z. 134); neue Funktion `m2lua_seal` (Z. 220–224) entfernt `dofile`, aufgerufen am Ende von `CQuestManager::InitializeLua` (`src/game/questlua.cpp` Z. 648, nach `settings.lua`/Zustandsdateien). Nur Text-Chunks: `m2lua_dofile` `luaL_loadfilex(…, "t")` (Z. 155), `m2lua_dobuffer` `luaL_loadbufferx(…, "t")` (Z. 163), `src/game/questmanager.cpp` Z. 1664/1683, `src/game/cmd_gm.cpp` Z. 2531. Deklaration `src/game/lua_incl.h` Z. 91–98. `package`/`utf8` waren schon zu.
- **Quests unverändert:** ganzer Bestand mit dem aktuellen `qc` (`build/server/bin/qc`, von Block B nicht betroffen) neu übersetzt → 9.592 Dateien, **byteweise gleich** mit den Objekten der Laufzeit (`diff -r` leer). Start mit Sandbox: `LoadSettings`/`LoadQuestlib`/`LoadTranslate`/`LoadQuestLocale` „returns 0“, 240 Zustandsdateien „returns 0“, keine neue `syserr`-Zeile.
- **Vorher/nachher** (Test-Quest `ki_blkb`, nur Laufzeitkopie, danach entfernt; `/tmp/blkB/blkb.py`):

| Prüfung | vorher (`ki@b103bc4`) | nachher (Release und ASan/UBSan) |
|---|---|---|
| `type(io)`, `type(debug)` | `table`, `table` | `nil`, `nil` |
| `os.execute`, `os.getenv`, `os.remove`, `os.exit`, `os.setlocale` | `function` (alle) | `nil` (alle) |
| `load`, `loadstring`, `loadfile`, `dofile` | `function` (alle) | `nil` (alle) |
| `package`, `require` | `nil` | `nil` |
| `os.time()`, `os.date("%Y", 86400*400)`, `os.time{2026-12-24 12:00}`, `os.clock()`, `os.difftime(10,4)` | `number`, `1971`, `1798110000`, `number`, `6.0` | gleich |
| `os.execute("touch …")` | Datei **angelegt**, Quest läuft weiter | Datei nicht angelegt; `syserr`: `LUA_ERROR: [string "ki_blkb"]:1: attempt to call a nil value (field 'execute')` |
| `io.open(…, "w")` | Datei **angelegt** | nicht angelegt; `attempt to index a nil value (global 'io')` |
| `debug.getinfo(1)` | läuft | `attempt to index a nil value (global 'debug')` |
| Kern danach | läuft | läuft (nächster NPC-Klick normal) |

### `[4b-12]` – close-on-exec für Sockets, MySQL, Logs; kein `system()` mehr
- **Geändert:** neue Funktion `socket_cloexec` (`src/libthecore/socket.cpp` Z. 361–377 Unix: `fcntl(F_SETFD, FD_CLOEXEC)`, bei schon gesetztem Flag nur ein `F_GETFD`; Z. 395–403 Windows: `SetHandleInformation(…, HANDLE_FLAG_INHERIT, 0)`, Deklaration `socket.h` Z. 20) – aufgerufen in `socket_bind` (Listen-Sockets, Z. 149), `socket_accept` (Z. 233), `socket_connect` (P2P/db, Z. 287) und für den Weck-Socket (`wakeup.cpp` Z. 105/106). MySQL: `SqlSocketCloseOnExec` (`src/libsql/AsyncSQL.cpp` Z. 109–120, `mysql_get_socket`) nach `Connect` (Z. 162) und nach **jeder** Abfrage (`DirectQuery` Z. 281, `ExecuteFrontQuery` Z. 572) – der automatische Reconnect läuft unbemerkt in `mysql_real_query`; eine erste Fassung, die nur bei geänderter Thread-ID nachzog, ließ nach dem MariaDB-Neustart 3 Verbindungen ohne Flag (gemessen), daher die Prüfung je Abfrage. Logs: `SPDLOG_PREVENT_CHILD_FD` (`vendor/CMakeLists.txt` Z. 42–44; spdlog öffnet `syserr.log` dann mit `O_CLOEXEC`, Windows nicht vererbbar), `syslog_rotate_sink.h` schreibt über `FILE*` aus `spdlog::details::os::fopen_s` statt `std::ofstream` (Z. 2, 17–26, 41–67, 141; weiter ohne Abbruch, wenn die Datei nicht aufgeht). FreeBSD: `kqueue` mit `FD_CLOEXEC` (`fdwatch.cpp` Z. 18).
- **`system()` in `MarkConvert.cpp`:** einziger Kindprozess des Servers (alte Gildenzeichen `guild_mark.idx/.tga` einmalig nach `*.removable` umbenennen, nur wenn `guild_mark.idx` existiert). Ersetzt durch `std::filesystem::remove` + `rename` (Z. 127–138; Ziel wird wie bei `mv -f`/`move /Y` ersetzt). Test: leere `guild_mark.idx` + 1-MB-`guild_mark.tga` + vorhandene alte `guild_mark.tga.removable` → „Guild Mark Converting Start/Complete“, beide umbenannt, alte Zieldatei ersetzt, `mark/` unverändert; danach entfernt. Übrig bleibt nur `fork()` + `abort()` in `core_dump_unix` (kein `exec`, unverändert).
- **Nicht geändert:** kurzlebige `fopen`-Dateien (Konfiguration, `usage.txt`, `pid`, `version.txt`, `packet_info.txt` …) – werden sofort geschlossen.
- **Vorher/nachher** (`/tmp/blkB/fdcheck.py`: alle fds aus `/proc/<pid>/fdinfo`, Flag `02000000`; `db` + Auth + Kanal 1 Kern 1–3, ein Testclient eingeloggt):

| | vorher (`ki@b103bc4`) | nachher (Release) | nachher nach MariaDB-Ausfall 20 s (`outage.py`) |
|---|---|---|---|
| `db` | 19 Sockets + 2 Logs ohne Flag | 19 Sockets + 2 Logs mit Flag | alle mit Flag |
| Auth | 9 + 2 ohne | 9 + 2 mit | alle mit |
| Kern 1 / 2 / 3 | 13 / 12 / 12 + je 2 ohne | alle mit | alle mit |
| fds > 2 ohne `O_CLOEXEC` | **75** | **0** | **0** |

  (fd 0–2 = `/dev/null`/`stdout`-Umleitung bleiben bewusst vererbbar.) ASan/UBSan-Build ebenfalls 0.

### `[2d-05]` – Warnung bei Standard-Zugangsdaten
- **Geändert:** neue Kopfdatei `src/common/credential_check.h` (113 Z.): `credcheck::WarnSqlCredentials(Eintrag, Benutzer, Passwort)` schreibt nach `syserr` **und** `syslog` `SECURITY WARNING: <Eintrag>: SQL password is <Gründe> - set your own password (Documents/db.md, section 2)` (Gründe `empty`, `shorter than 12 characters`, `equal to the user name`, `equal to the example value shipped in share/conf`) und bei Benutzer `root` `SECURITY WARNING: <Eintrag>: SQL user is root …`; `EqualsShipped` vergleicht SHA-256 (libsodium `crypto_hash_sha256`) mit den Konstanten `kShippedSqlPasswordSha256`/`kShippedAdminPagePasswordSha256` (aus `srv:share/conf/game.txt`/`db.txt` berechnet, ohne den Wert auszugeben; alle acht SQL-Einträge haben denselben Wert). Aufrufe: `src/game/config.cpp` Z. 649/674/699/724 (`ACCOUNT_SQL`, `PLAYER_SQL`, `COMMON_SQL`, `LOG_SQL`), Z. 280–287 (`ADMINPAGE_PASSWORD` gleich Beispielwert – auch bei abgeschalteter Admin-Seite), Z. 295–299 (vorhandene Warnung „< 16 Zeichen“ zusätzlich nach `syserr`); `src/db/Main.cpp` Z. 288/322/355/388 (`SQL_PLAYER`, `SQL_ACCOUNT`, `SQL_COMMON`, `SQL_HOTBACKUP`; Rückgabe von `sscanf` ausgewertet, fehlendes Feld = leer); `src/db/CMakeLists.txt` linkt `sodium`. Kein Passwort, keine Länge im Log; der Start wird nicht verhindert.
- **Vorher/nachher:** Programme vor Block B enthalten keine solche Meldung (`SECURITY WARNING` 0× in `game`/`db`), Start-`syserr` ohne Hinweis. Nachher mit den Repo-Zugangsdaten der Testumgebung (Release und ASan/UBSan gleich): `db` 4 Zeilen (`SQL_PLAYER`/`SQL_ACCOUNT`/`SQL_COMMON`/`SQL_HOTBACKUP`: „shorter than 12 characters, equal to the example value shipped in share/conf“), Auth und jeder Kern je 6 Zeilen (4 × SQL wie oben, `SECURITY WARNING: ADMINPAGE_PASSWORD is the example value shipped in share/conf/game.txt - set your own value (at least 16 characters) or remove it`, `ADMIN_PAGE: WARNING: ADMINPAGE_PASSWORD is shorter than 16 characters …`); dieselben Zeilen im `syslog`. Prüfung aller Logs/`stdout` der Laufzeit auf die Passwortwerte: **0 Vorkommen**.
- **Weitere Fälle** (Unit-Test `/tmp/blkB/ut/ut.cpp` mit der Kopfdatei, frei erfundene Testwerte): leer → `empty`; 11 Zeichen → `shorter than 12 characters`; Passwort = Benutzer → `equal to the user name`; Benutzer `root` mit starkem Passwort → nur Root-Warnung; starkes Passwort + anderer Benutzer → keine Warnung; `nullptr` → `empty`; SHA-256-Testvektoren (`""`, `"abc"`) korrekt; Repo-Werte gegen die Konstanten: gleich.

### Verifikation
- **Builds:** Release (`/home/claude/build/server`) ohne Warnung; ASan/UBSan (`/home/claude/build/server-asan`, clang 18) nur die bekannte Warnung `src/db/ProtoReader.cpp:207` (`-Wsign-compare`, schon in früheren ASan-Builds, nicht berührt). **CI** `51658477408` (Commit `a88afd6`) und **`51659603121` (Commit `0b700fa`, Stand aller drei Code-Commits) grün:** FreeBSD clang 23 **0 Warnungen**, MSVC **396** verschiedene Warnstellen – ohne Zeilennummern identisch mit Block A (`51644946739`), also keine neue in `socket.cpp`, `AsyncSQL.cpp`, `syslog_rotate_sink.h`, `MarkConvert.cpp`, `questlua_compat.cpp`, `config.cpp`, `db/Main.cpp`, `credential_check.h`.
- **Eigene Tests** (`/tmp/blkB/blkb.py`, `fdcheck.py`/`fdrun.py`, `ut/ut.cpp`): Release und ASan/UBSan gleich, siehe Tabellen.
- **Regression** (Test-DB vorher gesichert, `/tmp/blkB/db_before.sql`; `/tmp/blkB/regall.sh`), **Release und ASan/UBSan gleich:** `reg5.sh` an: `tload.py` 11/11, `tadmin.py` 38/38, `flow2b.py` (Kernwechsel hin/zurück OK), `actions.py` „alive after 65 commands“, keine Rahmungsfehler, `t2d16.py` 51/51, Fuzzer handshake/auth/login/game „alive“; `reg5.sh` aus: `t2d.py all` 51/51; Quest-Prüfung `q2c.py` 7/7 ohne neue `syserr`-Zeile, `q3c.py` (Flag nach Relog, Knopf-Dialog mit `math.mod`/`string.format`, Timer → `state3_1`) zeilengleich mit Block A; `/tmp/n7/race.py` 8/8; `/tmp/n6/sw.py` 15/15; `/tmp/4c/outage.py` (MariaDB-Ausfall 20 s: Sitzung lebt, Event-Flag nach 0,0–0,5 s in der DB, `syserr` +3/+0/+2/+0/+0 wie zuvor); `/tmp/4c/persist.py` OK. `syserr` bei `reg5` aus: je Prozess genau die neuen Warnzeilen mehr (`db` +4, Auth/Kerne je +6), der Rest nach Zeilentyp identisch mit Block A. **Keine ASan-/UBSan-Laufzeitmeldung**; LeakSanitizer byte- und zahlgleich mit Block A (`reg5` an: `db` 2.080 B/36, Auth 12.862 B/438, Kerne 12.814 B/435; aus: `db` 1.328 B/32, Auth 13.022 B/448; sw/outage: `db` 1.056 B/15), keine Fundstelle in geändertem Code.
- **Zurückgesetzt:** Test-DB `account`/`common`/`log`/`player`/`hotbackup` auf den Stand vor dem Auftrag; Test-Quest `ki_blkb` aus der Laufzeitkopie entfernt (wieder 9.592 Objektdateien, gleiche Liste wie die Repo-Übersetzung); Test-Gildenzeichendateien entfernt; `CONFIG` der Laufzeit original; Laufzeit-Binaries = Release-Build `0b700fa`. MariaDB der Testumgebung war beim Start gestoppt und wurde dafür gestartet (läuft).

### Offene Punkte
- **Projektinhaber (unverändert, ⚑-Liste):** eigene SQL-Zugangsdaten (MariaDB, `game.txt`, `db.txt`, kein `root`) und eigenes `ADMINPAGE_PASSWORD` (≥ 16 Zeichen) setzen – Claude vergibt keine Geheimnisse. Erledigt, wenn nach dem Neustart keine `SECURITY WARNING`-Zeile mehr im `syserr` steht. Ändert sich der Beispielwert im Repo, die Hash-Konstanten neu berechnen.
- Einsatz: neue `game`- und `db`-Programme (alle Prozesse). Keine Datenbank-, Protokoll-, Quest- oder Client-Änderung. Quests, die künftig Datei-/Shell-Zugriff bräuchten, gibt es nicht; neue Funktionen nur nach Prüfung freigeben (STRUKTUR 4.8).
- Nebenbefund (nicht geändert, kein Teil von Block B): `src/db/Main.cpp` liest die `SQL_*`-Zeilen mit `sscanf(" %s %s %s %s %d ")` in 64-Byte-Puffer ohne Feldbreite – eine Zeile mit einem Feld > 63 Zeichen in `db.txt` überschreibt den Stack (Konfiguration ist vertrauenswürdig, ein langes Passwort ist aber genau das, was jetzt empfohlen wird: Passwörter bis 63 Zeichen sind sicher). Kandidat für einen eigenen Eintrag.

## Feature/Fix `[F-03]` — Duplizierung von Items und Yang

**Auftrag (Projektinhaber, 24.12.2026 20:42, „Ja“ zur Reihenfolge: nach Block B `[F-03]`):** alle Wege prüfen, auf denen Items oder Yang doppelt entstehen oder behalten werden können, obwohl sie weggegeben wurden; jeden Angriff mit dem Testclient nachstellen (vorher/nachher in Spiel und DB), bestätigte Fälle klein und serverseitig beheben. Nicht bearbeitet: `db.txt`-`sscanf` (Block B, eigener Eintrag), `[2d-c1]`, Features. Client: keine Änderung nötig (`cl:[F-03]` abgehakt).

**Commits (`ki`):** `src@c6d41b1` (`db`: `ITEM_DESTROY`-Reihenfolge), `src@027b9e6` (Lager-Stapel), `src@b4e183b` (Speichern nach Handel/Laden); Prüfwerkzeug `srv:sql/check_dupes.sql`.

### 1. Angriffsfläche (gelesen)
- **Client-Pakete, die Items/Yang bewegen** (`src:src/game/input_main.cpp` Z. 3373–3430): `ITEM_USE`, `ITEM_DROP`, `ITEM_DROP2` (Item oder Gold), `ITEM_MOVE` (Verschieben/Teilen/Stapeln), `ITEM_PICKUP`, `ITEM_USE_TO_ITEM`, `ITEM_GIVE`, `EXCHANGE` (START/ITEM_ADD/ITEM_DEL/ELK_ADD/ACCEPT/CANCEL), `SHOP` (BUY/SELL/SELL2), `MYSHOP`, `SAFEBOX_CHECKIN`/`CHECKOUT`/`ITEM_MOVE`, `MALL_CHECKOUT`, `REFINE`, `DRAGON_SOUL_REFINE`, `SCRIPT_SELECT_ITEM`, `GUILD` (Ein-/Auszahlen – im Code abgeschaltet, `GuildSub_DepositMoney`/`WithdrawMoney` kehren sofort zurück), Chat-Befehle `/safebox_*`, `/mall_*`, `/cube`.
- **Gegen den Zustand geprüft:** jedes Paket wird im Hauptthread einzeln gegen den aktuellen Zustand ausgeführt; doppelte Pakete im selben Segment sehen den Zustand nach dem ersten. Sperren: `IsExchanging()` (Verschieben, Teilen, Fallenlassen, Benutzen, Geben, Lager-Verschieben), `CanHandleItem()` (Privatladen, Würfel, Drachenstein-Fenster, Kartenwechsel), gegenseitiger Ausschluss Handel ↔ Lager/Laden/Privatladen/Würfel/Veredeln, Kartenwechsel/Abmelden 10 s nach Handel/Lager/Laden (`PREVENT_PORTAL_AFTER_EXCHANGE`), `CExchange::Check` (Item noch am Platz, Gold reicht) unmittelbar vor dem Tausch, `CShop::Buy` (Item gehört noch dem Verkäufer), `IsSamePosition` bei `ITEM_MOVE`.
- **Speichern:** Items gehen bei Besitzwechsel sofort (`FlushDelayedSave`) bzw. am Pulsende an `db`; Spielerdaten (Gold) am Pulsende nur nach `Save()`, sonst per `save_event` (120 s). `db` hält beides im Cache und schreibt es unabhängig (Ablauf, `[2b-17]`, Beenden); Lager/Itemshop-Items ohne Cache direkt (`QUERY_ITEM_SAVE`, Hauptverbindung). `ITEM_DESTROY` mit „letztem Besitzer“ 0 lief als einziges Item-Schreiben über die **Async-Verbindung**.

### 2. Ergebnisse

| Bereich | Angriff | Ergebnis vorher | Ursache | Fix | Ergebnis nachher |
|---|---|---|---|---|---|
| Lager | zwei Stapel zusammenlegen (`SAFEBOX_ITEM_MOVE`), Lager schließen, nach 10 s auf **anderem Kern** öffnen; Schreibverbindung verzögert (Zeilensperre auf dem Quell-Item, wie `[2b-18]`) | **Duplikat**: Stapel 100 + 50 → nach Zusammenlegen 150, beim Öffnen auf Kern 2 **150 und 50**, ausgelagert → DB **200** (`/tmp/f03/sb_lockwarp_before.txt`) | `ITEM_DESTROY` des Quell-Items (aus der DB geladen, letzter Besitzer PID 0) per `AsyncQuery` auf eigener Verbindung, Laden des Lagers per `ReturnQuery` – keine Reihenfolge | `src:src/db/ClientManager.cpp` Z. 1686–1693: PID 0 → `OrderedQuery` (Hauptwarteschlange, `[2b-18]`) | 150 → **150**; das Laden auf Kern 2 wartet hinter dem Löschen (`sb_lockwarp_after.txt`) |
| Lager | dasselbe auf **demselben** Kern | DB lieferte das gelöschte Item zurück, `game` lehnte es nur ab, weil das Quell-Item verwaist noch im Speicher lag (`syserr` `ITEM_ID_DUP … cannot create item`) | `CSafebox::MoveItem`: Bedingung `item->GetCount() >= count` immer wahr → Quelle immer `Remove`, danach `SetCount(0)` ohne Besitzer zerstört nicht → Item bleibt bis zum Kernende im Speicher | `src:src/game/safebox.cpp` Z. 203–226: kein Platz → nichts; ganz übertragen → `Remove` + `M2_DESTROY_ITEM`; Teilmenge → Rest bleibt (`Remove`/`SetCount`/`Add`, speichert sofort) | kein `ITEM_ID_DUP`, kein verwaistes Item (`sb_lock_after.txt`) |
| Lager | Teilmenge stapeln (100 auf 150) | **Verlust** 50 (250 → 200, `sb_partial_before.txt`) | wie oben, Rest ohne Besitzer → `ITEM_DESTROY` | wie oben | 250 → **250** (150→200, Rest 50 bleibt, `sb_partial_after.txt`) |
| Handel | Handel Rüstung gegen 10.000 Yang, 2 s danach `kill -9` Kern 1, sauber beenden, DB lesen | **Verlust**: Rüstung beim Käufer, Käufer −10.000, Verkäufer **ohne** +10.000 (Summe 150.000 → 140.000, `k9_core.txt`); im selben Puls (vor `ProcessDelayedSave`) umgekehrt Item weg ohne Bezahlung möglich | `CExchange::Accept` speicherte nur den Geber von Gold, und erst am Pulsende; Empfänger erst per `save_event` | `src:src/game/exchange.cpp` Z. 554–565: nach beiden `Done()` beide `Save()` + `CHARACTER_MANAGER::FlushDelayedSave` (sofort `PLAYER_SAVE` hinter den Item-Saves) | Summe **150.000**, Rüstung beim Käufer, Gold 110.000/40.000 (`k9_core_after.txt`) |
| Privat-/NPC-Laden | Kauf | gleiche Lücke: Verkäufer (Privatladen) nie sofort gespeichert, Käufer erst am Pulsende | wie Handel | `src:src/game/shop.cpp` Z. 392–401, `shopEx.cpp` Z. 233–235: Käufer und Verkäufer sofort | `myshop.py`: 3 × `BUY` in einem Segment + Verkäufer verschiebt/lässt fallen → genau ein Kauf, Spiel = DB 107.000/43.000 |
| Handel | Annahme doppelt (2 × bzw. 3 × `ACCEPT` in einem Segment), Item/Gold ändern nach Annahme des Partners, Handelsstapel teilen/fallen lassen/benutzen/verschieben, anderen Stapel darauflegen, `/phase_select` und Trennen direkt nach Annahme | kein Duplikat (`exch_run1.txt`, `exch_run2.txt`: E1–E7 PASS) | – (Sperren s. Abschnitt 1; Darauflegen vergrößert nur, was der Partner bekommt) | – | unverändert |
| Handel | Gold: `ELK_ADD` 0xFFFFFFFF/0x80000000, Partner nahe `GOLD_MAX`, Partner bekommt während des Handels Gold | kein Yang entsteht; **Verlust** von 5.000 beim Überlauf des Empfängers | `PointChange` bricht beim Empfänger still ab | nicht geändert → `[F-03a]` | – |
| Inventar/Boden | doppelt/dreifach in einem Segment: `ITEM_MOVE` teilen/stapeln, `ITEM_DROP2`, Gold fallen lassen, `ITEM_PICKUP`, `ITEM_USE`, `SHOP` BUY/SELL2, `SAFEBOX_CHECKIN`/`ITEM_MOVE`/`CHECKOUT`, `MALL_CHECKOUT` | kein Duplikat (Summen je vnum und Gold konstant, Spiel = DB) | – | – | `dup.py` 13/13 |
| Persistenz `db` | Handel, nach 10,5 s Charakterwechsel nur beim Geber (schreibt ihn samt seiner Items), `kill -9 db` | **Duplikat** (Summe 150.000 → 160.000, Rüstung wieder beim Geber, `k9_dbflushA.txt`) | Write-back-Cache: Spieler-/Item-Caches werden unabhängig geschrieben | ⚑ `[F-03d]` (Entscheidung, Optionen im TODO) | – |

### 3. Nicht geändert (geprüft, Begründung)
- **Kernwechsel/Abmelden:** `db` nimmt das Laden erst nach dem `LOGOUT` des alten Kerns an (`[2b-17]`), alle Saves des alten Kerns stehen davor in derselben Verbindung; ein Item kann nicht zwei Kernen gehören. Handel/Laden/Lager offen sperren den Kernwechsel.
- **Veredeln, Boni, Würfel:** Material vor dem Ergebnis entfernt; Veredeln/Würfel im Handel gesperrt; Ziel-Items im Handel bei Bonus-/Stein-Items geprüft (`item2->IsExchanging()`).
- **Gilde:** Ein-/Auszahlen im Code abgeschaltet. **Ehe/Gruppe:** bewegen keine Items/Yang zwischen Spielern (Gruppe nur Aufheben-Verteilung über `PickupItem`).
- **Itemshop-Lager (`item_award`):** `db` fügt das Item synchron ein (`DirectQuery`) und markiert die Prämie im Speicher sofort als genommen (`ItemAwardManager::Taken`, `bTaken`); nachgeladen werden nur neue IDs (`id > g_dwLastCachedItemAwardID`) – keine zweite Auszahlung. Auslagern speichert sofort und schreibt den Cache (`ITEM_FLUSH`).
- `ITEM_DESTROY` mit PID 0 aus anderen Quellen (nie gespeicherte Boden-Items, ablaufende Lager-Items, offener Punkt aus `[2b-18]`) läuft jetzt ebenfalls geordnet.

### 4. Prüfwerkzeug `srv:sql/check_dupes.sql`
Nur lesend: (1) zwei Items auf demselben Platz, (2) Items ohne Charakter/Konto, (3) Anzahl 0 oder > 200, (4) nicht stapelbare Items mit identischen Boni/Sockeln (starker Hinweis auf eine Kopie), (5) Yang außerhalb 0 … `GOLD_MAX`, (6) Übersicht Gesamt-Yang und reichste Charaktere. Auf der Test-DB: (2) meldet 201 Items von Charakteren, die es nicht mehr gibt (PIDs 6–237; Herkunft nicht untersucht – die Test-DB enthält Lastest-Charaktere aus `[F-12d]`), alle übrigen Prüfungen leer.

### 5. Kosten
- `ITEM_DESTROY` (beide Wege zusammen) im `[F-12d]`-Lauf (250 Clients, `perf_db.log`): ≈ 15 Abfragen/min, Ø ≈ 1,5 ms → ≈ 25 ms/min zusätzlich in der Hauptwarteschlange (neben ≈ 1,35 s/min). Einziger Unterschied im Verhalten: hängt ein Löschen (Sperre/Ausfall), wartet auch das Laden – gewollt.
- Sofortiges Speichern nach Handel/Kauf: ein `PLAYER_SAVE` je Beteiligtem (nur Cache in `db`, keine SQL-Abfrage).

### Verifikation
- **Testskripte** (`/tmp/f03/`, Basis `/tmp/tc/m2client.py`/`qlib.py`, Clients KiTest + KiEmp2, Hilfen `f03lib.py`): `sbstack.py lockwarp|lock|partial|reloadwarp` (Lager), `exch.py`/`exch2.py` (E1–E7 Handel), `dup.py` (13 Doppel-Paket-Fälle), `myshop.py` (Privatladen), `k9.py core|dbflushA` (`kill -9`). Vorher = Release `747a9b6` (`/tmp/f03/bin_before`), nachher = Release mit den Fixes.
- `sbstack.py reloadwarp` (ohne Sperre, nur `/reload p` als Last auf der Async-Verbindung) zeigte das Duplikat vorher **nicht** – die Lücke braucht einen Rückstau von mehr als ≈ 10–25 s auf der Async-Verbindung (Wartezeit zum erneuten Öffnen bzw. Kernwechsel). Mit Zeilensperre (gleiche Technik wie `[2b-18]`) reproduzierbar.
- **Builds:** Release (`/home/claude/build/server`) und ASan/UBSan ohne Warnung; TSan nur die bekannte `ProtoReader.cpp:207` (`-Wsign-compare`, nicht berührt). **CI `build` Lauf 51677816553** (`b4e183b`): FreeBSD clang 23 und Windows MSVC **grün**; clang **0 Warnungen**, MSVC **396** verschiedene Warnstellen (wie Block B, nicht über 399).
- **Regression** (`/tmp/f03/regall.sh`, Vorlage `[2b-18]`), **Release und ASan/UBSan gleich:** `reg5.sh` an: `tload.py` 11/11, `tadmin.py` 38/38, `flow2b.py` (Kernwechsel hin/zurück OK), `actions.py` „alive after 65 commands“, keine Rahmungsfehler, `t2d16.py` 51/51, Fuzzer handshake/auth/login/game „alive“; aus: `t2d.py all` 51/51; `/tmp/n7/race.py` 8/8, `/tmp/n6/sw.py` 15/15, `dup.py` 13/13, `sbstack.py partial` OK, `/tmp/4c/outage.py` (MariaDB 20 s gestoppt: Sitzung lebt), `/tmp/4c/persist.py` OK. `syserr` nur bekannte Zeilentypen. **Keine ASan-/UBSan-Laufzeitmeldung**; LeakSanitizer nur die bekannten Fundstellen (`QUERY_AUTH_LOGIN`, `InsertLogoutPlayer`, `CreateItemCacheSet` in `db`; Kerne 12.814 B/435, Auth 12.862/13.022 B wie Block B); `db` 2.544 B/57 (an) bzw. 1.616 B/35 (aus) statt 2.080/1.328 – gleiche drei Fundstellen, Umfang wächst mit der Zahl gecachter Items/abgemeldeter Spieler (die Test-DB hat durch die F-03-Tests mehr Items); keine Fundstelle in geändertem Code.
- **TSan** (`db`, Auth, Kern 1–3, `/tmp/f03/tsanrun.sh`): `sbstack.py lockwarp` OK (Laden wartet hinter dem Löschen, 53,7 s), `partial` OK, `dup.py` 13/13, `race.py` 8/8, `outage.py` (15 s, Sitzung lebt), geordnetes Beenden + `persist.py` OK – **keine TSan-Meldung**.
- **Zurückgesetzt:** Test-DB `player`/`account` aus `/tmp/f03/db_before.sql` (Stand vor dem Auftrag; KiEmp2 wieder auf Karte 21, Test-Items/Lager entfernt), `sql_mode` `NO_ENGINE_SUBSTITUTION`; `log` enthält die Item-Log-Zeilen der Tests; Laufzeit-Binaries = Release-Build `b4e183b`; Server gestoppt.
- `main` unverändert: `srv-src` `ff37302`, `srv` `baece27`, `cl-src` `1fa22c8`, `cl` `565a4a0`.

### Offene Punkte
- Neu `[F-03a]` (Gold-Verlust beim Überlauf im Handel), `[F-03b]` (Handel hält rohe Item-Zeiger, Quest-Entfernen), `[F-03c]` (Verkauf/Gebühren ohne sofortiges Speichern), `[F-03d]` ⚑ (Handel nach `db`-Absturz verdoppelbar – Entscheidung), `[F-03e]` (Anzeige Lager-Zielstapel).
- Einsatz: neue `db`- und `game`-Programme; danach `sql/check_dupes.sql` (Pflichtliste im TODO).

## Nachtrag `[F-03]` — `db.txt`-Einlesen, `[F-03d]` (A), `[F-03a]`–`[F-03c]`

**Auftrag (Projektinhaber, 25.12.2026 01:04):** „Ja weiter und variant A passt (Vermerke Variante B als ggf. Spätere erweiterte Umbau)“. Reihenfolge: (1) `db.txt`-`sscanf` (Nebenbefund Block B), (2) `[F-03d]` Variante A zusammen mit `[F-03a]`, `[F-03b]`, `[F-03c]`. Variante B nur im TODO vermerkt (`[F-03d-B]`), nicht umgesetzt. `[F-03e]` (Anzeige im Client) nicht Teil dieses Auftrags. Je Punkt ein Commit.

**Commits (`ki`):** `src@c55f6bc` (`db.txt`/`game.txt`), `src@853fe7a` (`[F-03d]` A), `src@8c47df3` (`[F-03a]`), `src@1803d60` (`[F-03b]`), `src@90c7382` (`[F-03c]`).

### 1. `db.txt`/`game.txt`: SQL-Zeilen längengeprüft (`src@c55f6bc`)
- **Befund:** `src/db/Main.cpp` las `SQL_*` mit `sscanf(" %s %s %s %s %d ")` in vier 64-Byte-Puffer ohne Feldbreite (fehlende Felder/Port uninitialisiert); zusätzlich schrieb `CConfig::GetWord` (`src/db/Config.cpp`) jedes Wort ohne Grenze in den 256-Byte-Puffer von `LoadFile`, `GetLine` (`ITEM_ID_RANGE`) ohne Grenze und ohne Abschluss-`\0`, `GetParam` mit `sscanf("%s")` in 32-Byte-Felder. `game` (`src/game/config.cpp`) kürzte die Felder über `one_argument` still auf 63 Zeichen, der Rest rutschte ins nächste Feld; Zeilen wurden mit `fgets(…, 256)` gelesen.
- **Nachgestellt** (Laufzeitkopie `/tmp/f03b/dbrt`, `/tmp/f03b/gamert` mit Dummy-Werten bzw. eigenem Testbenutzer, echte Zugangsdaten nie gelesen/ausgegeben): alte ASan-`db` mit 100-Zeichen-Passwort → **`stack-buffer-overflow`** in `sscanf` (`Main.cpp:288`), mit 300 Zeichen schon in `LoadFile` (`Main.cpp:165` → `GetWord`); Release lief mit überschriebenem Stack weiter. Alter `game` mit 255-Zeichen-Passwort: Passwort auf 63 gekürzt, Rest als Datenbankname → `Access denied`, und dieser Passwortteil stand in `stdout` („cannot open direct sql connection … db: <Rest>“).
- **Geändert:** neue Kopfdatei `src/common/sql_config_line.h` (`sqlcfg::Parse`, `std::string` je Feld): Host ≤ 255 (MariaDB `mysql.global_priv.Host` char(255)), Benutzer ≤ 128 (MariaDB 10.11 `mysql.global_priv.User` char(128)), Passwort ≤ 255 (eigene Grenze, MariaDB nennt keine), Datenbank ≤ 64 (MariaDB-Grenze), Port 0–65535, keine Zusatzfelder; `game.txt` wie bisher mit `"…"`-Gruppierung. Fehler nennen nur das Feld (`db.txt SQL_PLAYER: Feld Passwort zu lang (hoechstens 255 Zeichen) …`, `game.txt ACCOUNT_SQL: …`) und beenden den Start. `src/db/Main.cpp` Z. 283–296 (Lambda `ParseSqlLine`, vier Aufrufe), `src/db/Config.cpp` Z. 33 (`GetWord` mit Puffergröße, zu lange Wörter zu Ende gelesen und verworfen, `syserr` `conf/db.txt: <Schlüssel> zu lang …`), Z. 100 (`GetLine` begrenzt, immer `\0`), Z. 122 (Puffer 1.024), Z. 198 (`GetParam` `%31s`, Felder vorbelegt, Index geprüft); `src/game/config.cpp` Z. 546 (Zeilenpuffer 1.024 für alle drei Lese-Schleifen von `config_init`), Z. 576–611 (Puffergrößen aus der Kopfdatei, Lambda `ParseSqlToken`), Z. 655/663/671/679. Die unbenutzten `snprintf`-Kopien mit Passwort entfallen.
- **Nachher:** Unit-Test `/tmp/f03b/ut/t_sqlcfg.cpp` (ASan/UBSan, 17 Prüfungen: Grenzen 255/256, 64/65, 128/129, fehlende Felder, Port, Zusatzfeld, `nullptr`) OK. `db` (Release und ASan): 100 Zeichen angenommen; 300 → Meldung, Ende; Zeile 1.100 Zeichen → `SQL_PLAYER zu lang (hoechstens 1023 Zeichen), Eintrag wird ignoriert` + `SQL_PLAYER not configured`; MariaDB-Testbenutzer mit **255-Zeichen-Passwort**: alle vier Verbindungen `Success`. `game`: 255 → `CommonSQL/PlayerSQL/LogSQL connected`, 300 → `game.txt ACCOUNT_SQL: Feld Passwort zu lang`, Ende. Kein Passwortwert in `syserr`/`syslog`/`stdout` (grep 0). Testbenutzer danach gelöscht.

### 2. `[F-03d]` Variante A: Handel/Laden sofort in die DB (`src@853fe7a`)
- **Geändert:** neues Paket `GD::FLUSH_TRADE_PLAYERS` (`0x905E`, `src/common/packet_headers.h` Z. 448; `TPacketGDFlushTradePlayers { uint32_t adwPID[2]; }`, `src/common/tables.h` Z. 1047). `game`: `CHARACTER_MANAGER::SaveAndFlushTrade` (`src/game/char_manager.cpp` Z. 842) speichert beide Seiten sofort (`FlushDelayedSaveItem`, `Save` + `FlushDelayedSave` wie `[F-03]`) und schickt danach das Paket; Aufrufe `exchange.cpp` Z. 621 (Handel), `shop.cpp` Z. 407 (Privat-/NPC-Laden, Käufer + Verkäufer), `shopEx.cpp` Z. 235. `db`: `CClientManager::FlushTradePlayers` (`src/db/ClientManager.cpp` Z. 3886, Verteiler Z. 2562) schreibt je PID Spieler-Cache (`Flush`) und Item-Cache (`UpdateItemCacheSet`) – nur Geändertes, über die Hauptwarteschlange (`ReturnQuery`), Cache bleibt massgeblich (wie `[2b-17]`). Reihenfolge: alle Save-Pakete stehen auf derselben Verbindung vor dem Flush-Paket.
- **Vorher/nachher:**

| Fall | vorher (`bin_item1`) | nachher |
|---|---|---|
| `k9.py dbflushA` (Waffe gegen 10.000, nach 10,5 s nur Geber `/phase_select`, `kill -9 db`) | **Duplikat**: Waffe beim Geber, Gold 110.000/50.000, Summe 150.000 → **160.000** | Waffe nur beim Käufer, 110.000/40.000, Summe **150.000** |
| `k9shop.py` (Privatladen 50 Tränke für 7.000, Verkäufer `/phase_select`, `kill -9 db`) | **Duplikat**: Stapel beim Verkäufer, 107.000/50.000, 150.000 → **157.000** | Stapel beim Käufer, 107.000/43.000, **150.000** |
| `k9.py db` (`kill -9 db` 2 s nach dem Handel) | – | Handel vollständig in der DB (konsistent) |

- **Last** (`/tmp/f03b/load.py`, `general_log` 3 s ab Annahme): vorher **0** Schreibabfragen auf `player`/`item`, nachher **3** (2 × `UPDATE player`, 1 × `REPLACE INTO item`); dazu ein 8-Byte-Paket game→db. Die Abfragen wären sonst später beim Ablauf-Flush angefallen.
- **Rest (→ `[F-03d-B]`):** keine Transaktion – stirbt `db` genau zwischen diesen Abfragen (Millisekunden), kann ein Handel noch halb geschrieben sein. ShopEx (ein Beteiligter) nur gebaut, nicht eigens nachgestellt.

### 3. `[F-03a]` Gold-Obergrenze (`src@8c47df3`)
- `CExchange::Accept` (`src/game/exchange.cpp` Z. 581–602): vor `Done` für beide Seiten Gold + Zugang < `GOLD_MAX` (gleiche Regel wie `ELK_ADD`/`PointChange`; `Done` bucht erst den Zugang), sonst `syserr` `[OVERFLOW_GOLD] exchange refused …`, Meldungen an beide (vorhandene übersetzte Texte) und Abbruch, bevor sich etwas bewegt. **E5** (`exch.py`): vorher Geber 100.000 → 95.000, Empfänger unverändert 1.999.999.000 (5.000 verloren); nachher 100.000/1.999.999.000.
- **Gleiche Lücke im Privatladen** (`/tmp/f03b/shopgold.py`: Verkäufer bekommt bei offenem Laden Gold bis 1.999.999.000, Kauf für 7.000): vorher Käufer 50.000 → 43.000, Stapel beim Käufer, Verkäufer unverändert (7.000 verloren). `CShop::Buy` (`src/game/shop.cpp` Z. 294–305) lehnt jetzt vor jeder Buchung ab (Prüfung mit dem vollen Preis), `ShopSub::GC::END` + Meldung an beide; nachher nichts gebucht.
- NPC-Verkauf prüfte schon vorher (`shop_manager.cpp`); ShopEx, Würfel, Drachenstein buchen nur ab.

### 4. `[F-03b]` Handel per Item-ID (`src@1803d60`)
- **Nachgestellt** (`/tmp/f03b/uaf.py`, ASan/UBSan): Waffe in den Handel, GM `/ipurge` (`do_item_purge` → `ITEM_MANAGER::RemoveItem` → `DestroyItem`), dann beide annehmen → **`heap-use-after-free` WRITE** in `CItem::SetExchanging` (`item.cpp:1021`) aus `CExchange::Cancel` (`exchange.cpp:617`), Kern 1 beendet. Gleicher Weg über Quest `pc.remove_item`/`RemoveSpecifyItem`, spielerseitig vermutlich `/user_horse_feed` mit Pferdefutter im Handel (nicht nachgestellt).
- **Geändert:** `CExchange` speichert Item-ID und Rastergröße (`m_adwItemID`, `m_abItemSize`, `src/game/exchange.h`); `GetExchangeItem` (`exchange.cpp` Z. 144) über `ITEM_MANAGER::Find`. `Check()` verlangt: Item existiert, liegt am gemerkten Platz beim Besitzer, ist noch im Handel; `CheckSpace` lehnt bei fehlendem Item ab; `Done` überspringt (kann nach `Check` nicht vorkommen, `syserr`); `RemoveItem`/`Cancel` überspringen zerstörte Items; Items ohne ID nicht handelbar.
- **Nachher:** beide Varianten (annehmen, abbrechen) ohne ASan-Meldung, Kern läuft, Meldung „Nicht genug Yang oder Item nicht am Platz“; `exch.py` E1–E7 und `dup.py` 13/13 unter ASan.

### 5. `[F-03c]` NPC-Verkauf, Würfel, Drachenstein sofort speichern (`src@90c7382`)
- `shop_manager.cpp` Z. 368–379 (Restmenge sofort an `db`, danach `Save` + `FlushDelayedSave`), `cube.cpp` Z. 526–535 (Gebühr Z. 528), `DragonSoul.cpp` Z. 672/842/1030 (je direkt nach der Gebühr).
- **Nachgestellt** (`/tmp/f03b/k9sell.py`: 50 Tränke an NPC 9004 verkaufen, 2 s danach `kill -9` Kern 1): vorher Stapel gelöscht, Gold in der DB 100.000 statt 100.873 (**Erlös verloren**); nachher 100.873. Würfel/Drachenstein nicht zur Laufzeit nachgestellt (keine Rezepte/Drachensteine im Testkonto), gleiches Muster.
- **Kosten:** je Aktion ein `PLAYER_SAVE` game→db (`sizeof(TPlayerTable)` 2.853 Byte, aus den Debug-Infos) plus Quest-Save; in `db` nur Cache, keine SQL-Abfrage.

### Verifikation
- **Builds:** Release ohne Warnung; ASan/UBSan nur die bekannte `ProtoReader.cpp:207` (`-Wsign-compare`, nicht berührt); TSan siehe unten. **CI `build` 51701709365** (`90c7382`, alle fünf Code-Commits): FreeBSD clang 23 und Windows MSVC **grün**; clang **0 Warnungen**; MSVC 388 verschiedene Warnstellen (Datei + Zeile + Code) gegenüber 399 beim letzten Lauf 51677816553 mit derselben Zählung – weggefallen sind `Config.cpp` C4244 (3×) und `config.cpp` C4456 (9 → 1, die entfernten verschatteten `buf`).
- **Regression** (`/tmp/f03b/regall.sh`, Vorlage `/tmp/f03/regall.sh` plus `exch.py`, `myshop.py`, `shopgold.py`, `uaf.py`), **Release und ASan/UBSan gleich:** `reg5.sh` an: `tload.py` 11/11, `tadmin.py` 38/38, `flow2b.py` (Kernwechsel hin/zurück OK), `actions.py` „alive after 65 commands“, Fuzzer 4 × „alive“; aus: `t2d.py all` 51/51; `race.py` 8/8, `sw.py` 15/15, `dup.py` 13/13, `sbstack.py partial` OK, `exch.py` 7/7, `myshop.py` PASS, `shopgold.py` PASS, `uaf.py` Kern lebt, `outage.py` (Sitzung lebt), `persist.py` OK. `t2d16.py` brach im Lauf bei „KiEmp2 auf Karte 21 → Kern 2“ ab, weil KiEmp2 für die Handelstests auf Karte 1 stand (Testaufbau, nicht der Code) – nach dem Zurücksetzen getrennt wiederholt (siehe unten). **Keine ASan-/UBSan-Laufzeitmeldung**; LeakSanitizer nur die bekannten Fundstellen (`db` `PutItemCache`/`RESULT_ITEM_LOAD`/`RESULT_COMPOSITE_PLAYER`/`QUERY_ITEM_SAVE`, wächst mit gecachten Items; Auth 12.862/13.022 B, Kerne 12.814 B/435 wie zuvor), keine in geändertem Code.
- **`t2d16.py` getrennt wiederholt** (Test-DB zurückgesetzt, KiEmp2 wieder Karte 21, `reg5.sh rel_on2`, Release): `t2d16.py` **51/51**, dazu erneut `tload.py` 11/11, `tadmin.py` 38/38, `flow2b.py` OK, `actions.py` „alive after 65 commands“, Fuzzer 4 × „alive“.
- **TSan** (`/home/claude/build/server-tsan`, `db`, Auth, Kern 1–3; `/tmp/f03b/tsan/`): `exch.py` 7/7 (Handel inkl. `FLUSH_TRADE_PLAYERS` in `db`), `myshop.py` PASS, `shopgold.py` PASS, `dup.py` 13/13, `race.py` 8/8, `uaf.py` (Kern lebt), geordnetes Beenden – **keine TSan-Meldung**.
- **Prüfwerkzeug** `srv:sql/check_dupes.sql` auf der zurückgesetzten Test-DB: (2) wie bisher 201 Items von nicht mehr vorhandenen Lastest-Charakteren, (3) ein Item mit Anzahl 0 (`40000067`, Besitzer 2) – steht schon in der Sicherung vor diesem Auftrag und in `/tmp/f03/db_before.sql`, nicht durch diese Tests entstanden; übrige Prüfungen leer.
- **Zurückgesetzt:** Test-DB `player`/`account` aus `/tmp/f03b/db_start_*.sql` (Stand vor dem Auftrag; KiEmp2 war für die Handelstests auf Karte 1, wieder Karte 21), `sql_mode` `NO_ENGINE_SUBSTITUTION`, `general_log` aus; `log` enthält die Item-Log-Zeilen der Tests; MariaDB-Testbenutzer gelöscht; Laufzeit-Binaries = Release-Build `90c7382`; Server gestoppt. MariaDB war beim Start gestoppt und wurde dafür gestartet (läuft).
- `main` unverändert: `srv-src` `ff37302`, `srv` `baece27`, `cl-src` `1fa22c8`, `cl` `565a4a0`.

### Offene Punkte
- **Einsatz:** neue `db`- und `game`-Programme **zusammen** (neues GD-Paket; alte `db` meldet `Unknown header`). Keine Datenbank-, Client- oder Konfigurationsänderung; bestehende `game.txt`/`db.txt` bleiben gültig, solange kein Feld die neuen Grenzen überschreitet und keine Zusatzfelder in der Zeile stehen.
- `[F-03d-B]` (Variante B, Transaktionen) als mögliche spätere Erweiterung im TODO; `[F-03e]` (Lager-Anzeige im Client) weiter offen.
- Würfel-/Drachenstein-Speichern nur gebaut und gelesen, nicht zur Laufzeit nachgestellt. Nebenbefund (nicht geändert): `DSManager::DoRefineStrength` zieht die Gebühr ab, bevor es bei ungültigem Ergebnis-Proto mit `INVALID DRAGON SOUL` abbricht (Datenfehler, Gebühr dann ohne Gegenwert).
- Nebenbefund (nicht geändert): `CShop::Buy` gibt bei ungültigem PC-Laden-Item `false` (= `ShopSub::GC::START`) zurück.

## Feature `[F-08]` — Wochenend-Events (doppelter Drop)

- **Durchgang / Zeit:** 1 · 25.12.2026, ca. 07:20–09:40 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 (Unteragent) · nur `[F-08]`. Nicht angefasst: `[F-07]`, `[F-04]` (deutsche Umstellung), `[F-09]`.
- **Auftrag (Projektinhaber, 25.12.2026 07:14):** „F-08 1. Passt für Uhrzeit 2. 18-20 Doppeltee Drop nur von Feldbossen, 20-22 doppelter Drop nur von Dungeon Endbossen, 22-24 doppelter Drop von Metinsteinen auf Farmmaps 3. ja 4. ja“ – angenommene Vorschläge: (1) Event-Wochenende Freitag 18:00 bis Sonntag 23:59 deutscher Zeit (Europe/Berlin, mit Sommerzeit), jedes Wochenende; (3) Ankündigung an alle Spieler bei Beginn und Ende jeder Phase + vorhandenes Event-Symbol (Stern aus `[2a-21]`) mit Restzeit; (4) alles über `game.txt`/`CONFIG` einstellbar (Tage, Zeiten, Werte, Listen), ohne neu zu übersetzen.
- **Auslegung von (2):** An jedem Event-Tag (Fr, Sa, So) drei Phasen hintereinander: **18:00–20:00 doppelter Drop nur von Feldbossen**, **20:00–22:00 nur von Dungeon-Endbossen**, **22:00–24:00 nur von Metinsteinen auf Farm-Maps**. Kein EXP-/Yang-Bonus in diesen Phasen; der Grundbonus `[2a-21]` (+50 % Yang/EXP/Drop) bleibt unverändert und gilt wie immer zusätzlich. Außerhalb der Phasen (Fr/Sa/So vor 18:00, Mo–Do) kein Wochenend-Event.
- **Branch-Prüfung:** alle vier Repos nur auf `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`).
- **Commits:** `src@2e49d2e` (Code, 12 Dateien, +1030/−8), `src@e1b8d2b` (MSVC-Warnung C4701), `srv@eb1c0b4` (`game.txt` 8 Zeilen, `CMD` 1 Zeile, `locale_string.txt` 7 Texte), `cl@997eb0ef` (Client-Anzeige, 18 Dateien); Doku je Repo separat. `cl-src`: kein Code.

### Definitionen (datengetrieben, einstellbar)

| Begriff | Regel im Code (`weekend_event.cpp`, `WeekendEvent_GetDropRolls`) | Schlüssel / Standard |
|---|---|---|
| **Feldboss** | Monster mit Typ `MONSTER` (`IsMonster()`, also kein Metinstein/NPC/Tür) und Rang `BOSS` oder `KING` (`GetMobRank() >= MOB_RANK_BOSS`, Rangnamen aus `mob_proto.txt` Spalte `RANK`: 64× `BOSS/MONSTER`, 44× `KING/MONSTER`), **nicht** in der Dungeon-Endboss-Liste, gestorben auf einer Karte der Feldboss-Kartenliste | `WEEKEND_FIELDBOSS_MAP_INDICES` = Farm-Maps + 65 |
| **Dungeon-Endboss** | Mob-Vnum in der Liste, egal auf welcher Karte (die Endbosse von Blauer Drache und Spinnendungeon 3 stehen auf normalen Karten 208/217, die übrigen in Dungeon-Instanzen) | `WEEKEND_DUNGEON_BOSS_VNUMS` = `1093 2598 2493 2092 6091 6191` |
| **Metinstein** | Typ `STONE` (`IsStone()`, in `mob_proto.txt` 70× `KING/STONE`), gestorben auf einer Farm-Map | – |
| **Farm-Map** | Kartenindex in der Liste. Dungeon-Instanzen haben Indizes ≥ 10000 (`Basis·10000 + n`) und stehen daher nie in einer Kartenliste | `WEEKEND_FARM_MAP_INDICES` |

**Herleitung der Standardlisten** (Auswertung `/tmp/f08/maps.py`: `share/locale/english/map/<karte>/{regen,stone,boss,npc}.txt` inkl. Gruppen aus `group.txt` (`g`) und `group_group.txt` (`r`), Ränge/Typen aus `share/conf/mob_proto.txt`, Kartenliste `share/locale/english/map/index`):
- **Farm-Maps (17):** alle Karten, auf denen laut Spawn-Dateien Metinsteine (Typ `STONE`) erscheinen, ohne Dungeons: `1` a1 (8001–8005), `3` a3 (8005–8007), `21` b1 (8001–8005), `23` b3 (8005–8007), `41` c1 (8001–8005), `43` c3 (8005–8007), `61` map_n_snowm_01 (8011, 8013), `62` n_flame_01 (8014), `63` n_desert_01 (8008–8010), `64` map_n_threeway (8009), `67` trent (8024, 8025), `68` trent02 (8026, 8027), `70` nusluck01 (8024, 8025), `301` CapeDragonHead (8051, 8052), `302` dawnmistwood (8054, 8056), `303` BayBlackSand (8052, 8053), `304` Mt_Thunder (8054, 8055). **Nicht** aufgenommen: `66` deviltower1 (8015 nur im Dämonenturm), `208` skipia_dungeon_boss (8031–8034 im Drachenraum), `4/24/44` Gildenkarten und `65` milgyo (in `stone.txt` nur Erzadern `r 2006/2007`, keine Metinsteine), alle übrigen Karten ohne Metinsteine.
- **Feldboss-Karten (18):** die 17 Farm-Maps + `65` metin2_map_milgyo (Hwang-Tempel, Feldbosse 791 Dunkler Anführer, 1304 Gelber Tigergeist, keine Metinsteine). Feldbosse laut Spawn-Dateien: a3/b3/c3 591 Brutaler Hauptmann, 5001 Pirat Tanaka, 5002 Hae-Tae; b1/c1 5001; 61 1901 Neunschwanz; 62 2206 Flammenkönig, 2291 Roter Drache; 63 2191 Große Wüstenschildkröte; 64 691 Oberork; 68 2307 Geisterbaum-Lord; 301 3090, 3091, 3290, 3291, 3590; 302 3390, 3391, 3890, 3891, 3905, 3906, 3910–3913; 303 3490, 3491, 3590, 3591, 3690, 3691; 304 3190, 3191, 3595, 3596, 3790, 3791. Es zählt die Regel (Rang + Karte), nicht diese Aufzählung – auch per Quest oder `/mob` erzeugte Bosse auf diesen Karten. **Nicht** als Feldboss-Karten: Spinnendungeon `71/104/217`, Affendungeons `5/25/45/107–109`, Grotte `72/73`, `208`, Dämonenturm `66`, Katakombe `216`, `351/352`, Kriegs-/`sungzi`-Karten `122–124` (1306), alle Dungeon-Instanzen.
- **Dungeon-Endbosse (6)** – jeweils der Boss, dessen Tod den Dungeon abschließt (Quellen in `srv:share/locale/english/quest/`): `1093` Sensenmann/Death Reaper (Dämonenturm, `deviltower_zone.quest` Z. 421: `when 1093.kill` → `9_done`, Ausgang), `2598` Azrael (Teufelskatakombe, `devilcatacomb_zone.quest` Z. 70 `devil_emperor`, Z. 501 Kill → Abschluss-Timer), `2493` Beran-Setaou (Blauer Drache, `dragon_lair_access.quest` Z. 320, Karte 208), `2092` Spinnenbaroness (Spinnendungeon 3, `spider_dungeon_3floor_boss.quest` Z. 432), `6091` Razador (`flame_dungeon.quest` Z. 8 `FINAL_BOSS`, Z. 726), `6191` Nemere (`snow_dungeon.quest` Z. 6 `FINAL_BOSS`, Z. 1183). Nicht aufgenommen (zur Prüfung): `2597` Charon (Zwischenboss Katakombe), Affen-Lords `5161–5163` und Königinnenspinne `2091` (Bosse auf Dungeon-Karten ohne Abschluss-Quest).

### „Doppelter Drop“ – genaue Bedeutung
- Stirbt ein passendes Monster während **seiner** Phase, wird sein **kompletter Item-Drop-Wurf** `WEEKEND_DROP_MULT`-mal (Standard 2 = ein zusätzlicher Wurf) **unabhängig** ausgeführt – nicht „jedes Item ×2“. Ein Wurf = alles, was `ITEM_MANAGER::CreateDropItem` bisher würfelte: allgemeine Drops nach Rang (`common_drop_item.txt`), `drop_item_group`, `mob_drop_item` (Kill-Gruppe, Stufen-Gruppe), Handschuh-Gruppe (Premium), `etc_drop_item`, Metin-Stein-Drop (Steine), Pferdebuch, Spezial-/Quest-Drops (`CreateQuestDropItem`). Jeder Wurf bestimmt Stufen- und Zufallsfaktoren neu (`GetDropPct`), der Grundbonus/priv/Event-Flags wirken in jedem Wurf wie bisher.
- **Einmal je Kill** wie bisher: Yang (`RewardGold`), Lotto-Eintrag, Geld-Log je Item, die nur für Korea aktiven Sonderdrops.
- Gegenstände, die eine Quest beim Tod selbst erzeugt (z. B. `game.drop_item_with_ownership` beim Blauen Drachen), werden nicht verdoppelt (kein Teil von `CreateDropItem`).
- Code: `src:src/game/item_manager.cpp` `CreateDropItemRoll` (bisheriger Inhalt, unverändert) und `CreateDropItem` (Wurf-Schleife, Lotto, Geld-Log, Korea-Teil), Wurfzahl aus `WeekendEvent_GetDropRolls`. Jeder betroffene Kill schreibt `WEEKEND_DROP: <name> vnum … map … phase … rolls n` ins `syslog`.

### Zeitplan, Zeitzone, Konfiguration
- **Uhrzeit:** `weekend_schedule.cpp` rechnet die deutsche Zeit selbst aus UTC (`get_global_time()`): MEZ (UTC+1), MESZ (UTC+2) vom letzten Sonntag im März 01:00 UTC bis zum letzten Sonntag im Oktober 01:00 UTC (EU-Regel seit 1996). Damit ist die Zeitzone des Server-Rechners (VPS/Root-Server, oft UTC) **egal**; alle Kerne schalten gleich (gleiche Systemuhr vorausgesetzt – NTP). Alternativ `WEEKEND_TIMEZONE: local` (Zeitzone des Rechners, dann muss der Host auf Europe/Berlin stehen) oder `utc`.
- **Prüfung:** jede Sekunde im `heartbeat` (nur Rechnung, keine Systemaufrufe); Wechsel → Ankündigung + `BonusInfo` an alle Spieler des Kerns. Beim Start eines Kerns mitten in einer Phase keine Ankündigung (Spieler sehen das Symbol beim Einloggen). Auth-Kern ohne Wochenend-Event.
- **Schlüssel** (`share/conf/game.txt`, neu eingetragen; `CONFIG` je Kern überschreibt; fehlende Zeile = Standard; Prüfung beim Start in `WeekendEvent_Init`, bei Fehler bleibt die Funktion auf diesem Kern **aus**, `syserr`: `WEEKEND_EVENT: Konfiguration ungueltig, Wochenend-Events auf diesem Kern AUS - <Schlüssel>: <Grund>`):

| Schlüssel | Standard | Syntax |
|---|---|---|
| `WEEKEND_EVENTS` | `1` | `1` an, `0` aus |
| `WEEKEND_DAYS` | `fri sat sun` | `mon tue wed thu fri sat sun` oder `mo di mi do fr sa so`, Trennung Leerzeichen/Komma |
| `WEEKEND_PHASES` | `18:00-20:00 fieldboss, 20:00-22:00 dungeonboss, 22:00-24:00 metin` | Einträge mit Komma: `HH:MM-HH:MM typ`, Ende bis `24:00`, keine Überschneidung, nicht über Mitternacht; Typen `fieldboss`, `dungeonboss`, `metin` |
| `WEEKEND_TIMEZONE` | `berlin` | `berlin` (= `Europe/Berlin`), `local`, `utc` |
| `WEEKEND_DROP_MULT` | `2` | Würfe je Kill 1–10 (1 = keine Wirkung, 3 = dreifach …) |
| `WEEKEND_FIELDBOSS_MAP_INDICES` | `1 3 21 23 41 43 61 62 63 64 65 67 68 70 301 302 303 304` | Kartenindizes 1–9999 |
| `WEEKEND_FARM_MAP_INDICES` | `1 3 21 23 41 43 61 62 63 64 67 68 70 301 302 303 304` | Kartenindizes 1–9999 |
| `WEEKEND_DUNGEON_BOSS_VNUMS` | `1093 2598 2493 2092 6091 6191` | Mob-Vnums |

Das Wochenende „Freitag 18:00 bis Sonntag 23:59“ ergibt sich aus `WEEKEND_DAYS` × `WEEKEND_PHASES` (kein eigener Start-/End-Schlüssel, damit sich nichts widerspricht). Änderungen wirken nach Neustart des Kerns.

### Ankündigung, Anzeige, GM-Befehl
- **Ankündigung:** jeder Kern schickt zur selben Zeit eine Notice an **seine** Spieler (`SendNotice`, kein P2P): Beginn „Weekend event: Double drop from field bosses until 20:00!“ (Ende in der Zeitplan-Zeitzone), Ende „Weekend event ended: Double drop from field bosses.“; bei `WEEKEND_DROP_MULT` ≠ 2 „3x drop“. Texte über `LC_TEXT`, Einträge in `srv:share/locale/english/locale_string.txt` (7 Schlüssel). Deutsche Texte → `[F-04]`.
- **Anzeige:** `BonusInfo` bekommt bei laufender Phase den Eintrag `wkdrop:<fieldboss|dungeonboss|metin>:<prozent>:<restsekunden>` (Prozent = zusätzliche Würfe, doppelt = 100). Neuer Client (`cl:assets/root/uiaffectshower.py`): Stern-Symbol, Zeile „Wochenend-Event: Doppelter Drop - Feldbosse“, darunter „noch 1h 23m“; nicht in der Summe EXP/Yang/Drop. Alter Client (Stand `[2a-21]`) zeigt „fieldboss: wkdrop +100%“ mit Restzeit, sonst ohne Folgen. Neu gesendet bei jedem Phasenwechsel und bei `ENTERGAME`.
- **GM-Befehl** `/weekend` (GOD, `src:src/game/cmd.cpp`, `srv:share/conf/CMD`): `status` (Zeit/Zeitzone, Tage, Phasen, aktive Phase, Restzeit, Listengrößen) · `start <fieldboss|dungeonboss|metin> [minuten 1–1440, Standard 60]` (erzwingt die Phase, mit Ankündigung) · `stop` (aus bis `auto`/Neustart) · `auto` (wieder Zeitplan). Wirkt **nur auf dem Kern**, auf dem der GM steht.

### Verifikation
- **Unit-Test Zeitplan** (`/tmp/f08/ut/test_schedule.cpp`, nicht im Repo; `weekend_schedule.cpp` allein mit clang + ASan/UBSan, feste Zeitpunkte statt Uhr): **59/59 OK**. (a) deutsche Zeit gegen Pythons `zoneinfo` `Europe/Berlin` für 2024–2030 in 363.962 Stichproben (Schritt 607 s): 0 Abweichungen bei Wochentag, Minute und UTC-Versatz; (b) Umschaltsekunden 29.03.2026 und 25.10.2026 (00:59:59/01:00:00 UTC), 2027 ebenso; (c) Phasengrenzen Fr 25.12.2026 (MEZ) 17:59:59 keine, 18:00:00 Feldbosse (Rest 7200 s), 19:59:00/19:59:59 Rest 60/1 s, 20:00:00 Dungeon-Endbosse, 21:59:59, 22:00:00 Metin, 23:59:00/23:59:59, Sa 00:00:00 keine, Sa 13:00 keine, Sa 18:30 Rest 5400 s, So 23:59:59 Metin Rest 1 s, Mo 00:00:00 keine, Mo/Do 18:00 keine; Sommer (Fr 03.07.2026, MESZ) und beide Umstellungswochenenden (So 29.03. 18:00 MESZ = 16:00 UTC, So 25.10. 18:00 MEZ = 17:00 UTC); (d) Parser: deutsche Tage, unbekannter Tag, leer, Überschneidung, über Mitternacht, unbekannter Typ, `18-20`, Beginn 24:00, Minute 60, Sortierung, angrenzende Phasen, Zahlenlisten/Bereiche, Zeitzonen; (e) `local` mit `TZ=Europe/Berlin` = `berlin` (1 Jahr stündlich).
- **Builds:** Release und ASan/UBSan (clang 18) ohne neue Warnung (ASan-`db`: bekannte `ProtoReader.cpp:207`). **CI `51743310111`** (`2e49d2e`) **grün**: FreeBSD clang 23 **0 Warnungen**; MSVC 385 eindeutige Warnstellen (249 C4267, 64 C4244, 49 C4456, 22 C4702, 1 C4701) – einzige neue Stelle `weekend_schedule.cpp(271)` C4701 (`phase` evtl. uninitialisiert) → behoben in `src@e1b8d2b` (`SPhase` mit Standardwerten). **CI `51753785002`** (`e1b8d2b`) **grün**: FreeBSD 0 Warnungen, MSVC 384 (249 C4267, 64 C4244, 49 C4456, 22 C4702) – Warnstellen je Datei gleich dem Lauf `51701709365` vor `[F-08]`, keine in `weekend_*`.
- **Laufzeit, Ankündigung/Anzeige** (Test-Client `/tmp/f08/{st,wk,listen2}.py`, Karte 1, Kern 1): `/weekend status` zeigt `time fri 07:41:53 (UTC+1, berlin)`, Tage, Phasen, Listen 17/18/6. `/weekend start fieldboss 30` → Notice „Weekend event: Double drop from field bosses until 08:11!“ + `BonusInfo 50 50 50 wkdrop:fieldboss:100:1800`; Wechsel auf `dungeonboss`/`metin` → „… ended …“ + neuer Beginn + neuer Eintrag; `stop` → „ended“ + `BonusInfo 50 50 50 -`; `auto` → Zeitplan; falsche Eingaben → Usage. **Automatischer Zeitplan** ohne GM (Kern-`CONFIG` vorübergehend `WEEKEND_PHASES: 08:21-08:22 fieldboss, 08:22-08:23 dungeonboss, 08:24-08:25 metin`): Notice und `BonusInfo` jeweils zur vollen Minute (08:21:01 Beginn Feldbosse `wkdrop:fieldboss:100:60`, 08:22:01 Ende + Beginn Dungeon-Endbosse, 08:23:01 Ende + `-`, 08:24:01 Metin, 08:25:01 Ende); zweiter Lauf mit `WEEKEND_DROP_MULT: 3` aus `CONFIG` → „3x drop …“, `wkdrop:metin:200:60`, `stderr` `WEEKEND_EVENTS: on (mult 3)`. Ungültige `CONFIG` (`WEEKEND_PHASES: 18:00-20:00 fieldboss, 19:00-21:00 metin`) → `syserr` „Konfiguration ungueltig … WEEKEND_PHASES: Phasen ueberschneiden sich“, `/weekend status` `config off`, Listen leer. Hinweis: in zwei von vier Mitschnitten fehlte beim Test-Client einmal die `BonusInfo`-Zeile neben der Notice; in allen gezielten Wiederholungen (forciert, Ablauf, Zeitplan, ASan) kam sie jedes Mal – vermutlich Mitschnitt-Artefakt, beim Windows-Test bitte mit ansehen.
- **Drop-Statistik** (vorübergehender Testbefehl `/weekend droptest <vnum> <n>` in einem eigenen Release-Build `/home/claude/build/f08test`, **nicht im Commit**: Mob an der GM-Position erzeugen und `CreateDropItem` n-mal aufrufen; GM Stufe 50, je 2.000 Aufrufe; Items je Kill):

| Karte | Phase | 591 Brutaler Hauptmann (BOSS) | 1093 Sensenmann (Endboss) | 8008 Metin der Seele (STONE) |
|---|---|---|---|---|
| 1 (Farm/Feldboss) | keine (`stop`) | 3,61 | 1,00 | 29,8 |
| 1 | fieldboss | **7,20** (Würfe 4.000) | 1,00 | 29,8 |
| 1 | dungeonboss | 3,59 | **2,00** (4.000) | 29,8 |
| 1 | metin | 3,54 | 1,00 | **59,6** (4.000) |
| 72 (Grotte, keine Liste) | keine | 3,55 | 1,00 | 29,8 |
| 72 | fieldboss / dungeonboss / metin | 3,57 / 3,54 / 3,61 | 1,00 / **2,00** / 1,00 | 29,8 / 29,8 / 29,8 |

  Faktor in der passenden Phase 1,99–2,00, sonst unverändert; der Endboss 1093 zählt nicht als Feldboss, Steine/Bosse auf Karte 72 nicht. **Echte Kills** (Release, `/mob` + `/weaken` + Angriff): 591 auf Karte 1 in `fieldboss` → `WEEKEND_DROP` je Kill (5 von 5), ohne Phase 0; ASan ebenso (3 von 3, 2 von 2 nach dem Fix).
- **ASan/UBSan eigener Test** (Release-Befehle wie oben + Kills): keine Laufzeitmeldung; LeakSanitizer Kerne 12.814 B/435 wie `[2a-21]`.
- **Regression** (`/tmp/f08/regall.sh`, Test-DB vorher/nachher aus `/tmp/f08/db_before.sql`) **Release und ASan/UBSan gleich:** `reg5.sh` an: `tload.py` 11/11, `tadmin.py` 38/38, `flow2b.py` (Kernwechsel hin/zurück OK), `actions.py` „alive after 65 commands: True“, keine Rahmungsfehler, `t2d16.py` 51/51, Fuzzer handshake/auth/login/game „alive“; `reg5.sh` aus: `t2d.py all` 51/51; `/tmp/n6/sw.py` 15/15; `/tmp/f03/dup.py` 13 Fälle ohne FAIL; `/tmp/4c/persist.py` OK. ASan/UBSan: 0 Laufzeitmeldungen, LeakSanitizer Kerne/Auth byte- und zahlgleich mit `[2a-21]` (12.814 B/435, 12.862 B/438 bzw. 13.022 B/448), `db` nur die bekannten Anmelde-Reste.
- **Zurückgesetzt:** Test-DB `account`/`common`/`player`/`log` aus dem Stand vor dem Auftrag; Kern-`CONFIG` und Laufzeit-`game.txt` wie vorher; Laufzeit-Binaries = Release-Build `e1b8d2b`, Laufzeit-`CMD`/`locale_string.txt` = Stand `srv@eb1c0b4`; Test-MariaDB beendet; Testbuild `f08test` nur in der Arbeitsumgebung.

### Offene Punkte
- ⚑ **Projektinhaber – einspielen und testen** (Pflichtliste im TODO): neue `game`-Programme aller Kerne, `game.txt`/`CMD`/`locale_string.txt` aus `srv@eb1c0b4`, Client-Packs `root`+`locale` neu (`cl@997eb0ef`). Als GM (GOD): (1) `/weekend status` → Zeit muss die deutsche Uhrzeit zeigen (`UTC+1` im Winter, `UTC+2` im Sommer) – sonst Systemuhr prüfen (NTP). (2) `/weekend start fieldboss 10` → Notice, Stern oben links „Wochenend-Event: Doppelter Drop - Feldbosse / noch 9m“; einen Feldboss auf einer Feldkarte töten (z. B. `/mob 591` auf Karte 1) → im `syslog` `WEEKEND_DROP: … rolls 2`, sichtbar mehr Drops. (3) `/weekend start dungeonboss 10` bzw. `metin 10` → Endboss/Metinstein auf Farm-Map entsprechend; Metinstein in einem Dungeon oder auf einer Nicht-Farm-Karte → kein `WEEKEND_DROP`. (4) `/weekend stop` → Ende-Notice, Stern weg; `/weekend auto`. (5) Freitag 18:00/20:00/22:00 und Sonntag 24:00 ohne GM-Eingriff: Notices auf allen Kanälen gleichzeitig.
- ⚑ **Listen prüfen** (Herleitung oben): Farm-Maps (u. a. ob `70` nusluck01 und die Startkarten `1/21/41` mit 8001–8005 gewollt sind), Feldboss-Karten (u. a. `65` Hwang-Tempel; Spinnen-/Affendungeon und Grotte bewusst ausgenommen), Dungeon-Endbosse (Charon `2597`, Affen-Lords, Königinnenspinne nicht enthalten). Änderung nur in `game.txt`.
- Deutsche Notice-Texte mit `[F-04]` (TODO-Eintrag). Der GM-Befehl wirkt je Kern; ein kanalweites Erzwingen per P2P wurde bewusst nicht gebaut (Vorschlag „keine P2P-Flut“).
- **Möglich später** (nicht beauftragt): weitere Phasen-Typen (EXP/Yang, Reichs-Bonus, Feiertage) über denselben Zeitplan.

## `[F-07b]` — EXP über 2³¹ und Maximalstufe 120

- **Durchgang / Zeit:** 1 · 25.12.2026, ca. 10:30–12:30 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 (Unteragent) · nur `[F-07b]` + Maximalstufe 120. Nicht angefasst: EXP-Balancing `[F-07]` (Entscheidung offen), Ausrüstungspfad `[F-09]`, `[F-04]`.
- **Auftrag (Projektinhaber, 25.12.2026 10:29):** „F-09 das maximal Level soll 120 sein“ – Voraussetzung `[F-07b]` aus `[F-07]`: EXP-Tabelle ab Stufe 100 > 2.147.483.647, Punkte gehen als `int32_t` an den Client.
- **Branch-Prüfung:** alle vier Repos nur auf `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`).
- **Commits:** `src@5167e68` (Code, 6 Dateien, +77/−28), `srv@81944e6` (`game.txt` 1 Zeile, `player.sql` 1 Zeile, Migration neu); Doku je Repo separat. Client: kein Code (cl-src DONE „`cl:[F-07b]`“).

### Werte der EXP-Tabelle (Stufe 99–120, `src:src/game/constants.cpp` `exp_table_common`, aktiv für `english`; `exp_table_newcibn` nur Vietnam, 2.000.000.000 je Stufe)

| Stufe | NEXT_EXP | Stufe | NEXT_EXP | Stufe | NEXT_EXP |
|---|---|---|---|---|---|
| 99 | 2.050.000.000 | 107 | 2.370.000.000 | 114 | 2.450.000.000 |
| 100 | 2.150.000.000 | 108 | 2.390.000.000 | 115 | 2.460.000.000 |
| 101 | 2.210.000.000 | 109 | 2.400.000.000 | 116 | 2.470.000.000 |
| 102 | 2.250.000.000 | 110 | 2.410.000.000 | 117 | 2.480.000.000 |
| 103 | 2.280.000.000 | 111 | 2.420.000.000 | 118 | 2.490.000.000 |
| 104 | 2.310.000.000 | 112 | 2.430.000.000 | 119 | 2.490.000.000 |
| 105 | 2.330.000.000 | 113 | 2.440.000.000 | 120 | 2.500.000.000 (nicht erreichbar) |
| 106 | 2.350.000.000 | | | | |

Größter Wert 2.500.000.000: > `INT32_MAX` (2.147.483.647) ab Stufe 100, aber < `UINT32_MAX` (4.294.967.295). Da EXP beim Erreichen von NEXT_EXP auf den Rest zurückfällt, ist auch die aktuelle EXP immer < 2.500.000.000. Alle stufenabhängigen Tabellen haben 121 Einträge (`exp_table_common`, `exp_table_newcibn`, `party_exp_distribute_table`, `aiExpLossPercents`), `GetNextExp` liefert über Stufe 120 2.500.000.000.

### Bestandsaufnahme (alle EXP-Pfade)

| Stelle | Typ / Rechnung vorher | Befund ab Stufe 100 | Jetzt |
|---|---|---|---|
| `CHARACTER::GetExp/SetExp/GetNextExp` (`char.h` Z. 632–634), `m_points.exp`, `exp_table` | `DWORD` (uint32) | ok | unverändert |
| `TPlayerTable.exp` (`common/tables.h` Z. 120), Cache, `db` Speichern `exp = %u` / Laden `str_to_number(uint32)` (`db/ClientManagerPlayer.cpp` Z. 103/490) | uint32 | ok | unverändert |
| **DB `player.exp`** (`srv:sql/player.sql`) | `int(11)` | **Fehler:** > 2.147.483.647 wird ohne Strict-Modus still gekappt (Test: 2.149.000.000 → 2.147.483.647 nach dem Speichern), im Strict-Modus scheitert das ganze `UPDATE player` (Spieler nicht gespeichert) | `int(10) unsigned` + Migration |
| `GC::PLAYER_POINTS` (`packet_structs.h` Z. 713, `int32_t points[255]`, 1.024 Byte), `GC::PLAYER_POINT_CHANGE` (`amount`/`value` `int32_t`, 17 Byte) | uint32 → int32 (Bitmuster) | Wert kommt beim Client negativ an; **Client liest EXP/NEXT_EXP aber schon vorzeichenlos** (`unsigned32` in `uitaskbar.py`, `uicharacter.py`, `uiguild.py`) → Anzeige richtig | Format unverändert, Umwandlung jetzt ausdrücklich (`static_cast<int32_t>`) |
| **`PointChange(POINT_EXP)`** (`char.cpp` Z. ~3107–3205) | `DWORD exp + int amount` | **Fehler:** Summe ≥ 2³² läuft über (Test: Stufe 100, EXP 2.149.000.000, +2.147.483.647 → EXP 1.516.351 statt Stufe 101 mit Rest 2.146.483.647); `-amount` bei `INT_MIN` undefiniert | Summe/Vergleich in `int64_t`, Rest auf `INT32_MAX` begrenzt |
| Stufenaufstieg, Rest-EXP rekursiv, `LEVEL_STEP` (Viertel `next_exp/4`) | uint32 | ok (Rest ≤ ursprünglicher Zuwachs) | unverändert |
| **`quest::PC::Reward`** (`questpc.cpp` Z. 637–650; Lua `pc.give_exp`, `pc.give_exp_perc`) | `GetExp() + value1` (uint32), `GetNextExp() - 1 - GetExp()` → `int` | **Fehler:** ab Stufe 100 ist die Begrenzung > `INT32_MAX` → negativ → EXP 0 (Test: `give_exp(3.000.000.000)` auf 116 → EXP 0) | 64 Bit, Zuwachs auf `INT32_MAX` begrenzt |
| **Lua `pc.give_exp2`** (`questlua_pc.cpp`) | `(DWORD)rint(x)` → `PointChange(int)` | **Fehler:** > `INT32_MAX` wird negativ → EXP-Verlust (Test: `give_exp2(2.500.000.000)` auf 117 → EXP 0) | Zahl auf `[INT32_MIN, INT32_MAX]` begrenzt (negativ = Abzug wie bisher) |
| **Lua `pc.give_exp_perc`** | `(DWORD)(exp_table[lev] * proc / 100)` (double) | **Fehler:** > `UINT32_MAX` undefiniert (Test 200 % von Stufe 115: 625.032.704) | auf `[0, UINT32_MAX]` begrenzt, dann wie `give_exp` |
| Lua `pc.give_exp` | `(DWORD)rint(x)` | Werte < 0 oder > `UINT32_MAX` undefiniert | auf `[0, UINT32_MAX]` begrenzt |
| Lua `pc.get_exp`/`pc.get_next_exp` | `DWORD` → `lua_Number` | ok | unverändert |
| **Todesstrafe** (`char_battle.cpp` Z. 330) | `GetNextExp() * Prozent` in uint32 | heute ok (ab Stufe 63 1 %), läuft aber bei ≥ 2 % ab NEXT_EXP 2,15 Mrd. über | Produkt in `int64_t` |
| Monster-EXP `GiveExp` (Deckel `NextExp/10` = max. 250.000.000), Gruppenverteilung (`_iExp × Stufe`, max. Mob-EXP 3.564.000 × 120), `AdjustExpByLevel` (nur > 120) | int/uint32 | ok | unverändert |
| GM `/set <name> exp <n>` (`cmd_gm.cpp`) | `(int)strtol` | auf Linux wird „2500000000“ negativ → EXP-Verlust | auf `int` begrenzt |
| Gildenspende `CGuild::OfferExp` (`guild.cpp` Z. 944–962; Client-Eingabe max. 9 Ziffern) | `int amount`, Vergleiche uint32 | ok | unverändert |
| Skillbuch (`char_skill.cpp` Z. 450/526, 20.000 EXP), Schatz-EXP (`char_item.cpp` Z. 7048) | klein | ok | unverändert |
| Logs: `LEVELUP … NEXT EXP %d`, `EXP cur %d …`, `AMOUNT < 0 %d` | `%d` | zeigten negative Zahlen | `%u`/`%lld` |
| `LogManager::LevelLog` (nur Stufe), `QuestRewardLog` (`reward_value1 int unsigned`, `%u`), `player_level tinyint` (≤ 127) | – | ok | unverändert |
| `/state` | zeigt keine EXP | – | unverändert |
| Client C++ (`PythonPlayer` `long m_alPoint[]`, `GetStatus` → `int`, `playerGetStatus` `"i"`, `playerGetEXP` `"l"`) | 32 Bit mit Vorzeichen | Bitmuster bleibt erhalten, Python maskiert | unverändert (cl-src DONE) |

### Entscheidung Protokoll
**Kein Protokollwechsel.** EXP und NEXT_EXP sind serverseitig uint32 und bleiben es; das 4-Byte-Feld transportiert das Bitmuster, der Client wandelt mit `unsigned32` zurück (seit jeher so). Damit bleiben alte und neue Clients gültig, kein Client-Update, keine Änderung an `PacketReadLimit`/Größentabellen. Ein 64-Bit-Feld wäre erst nötig, wenn ein Tabellenwert über 4.294.967.295 läge – das verhindert der Build (Narrowing in der Initialisierung von `exp_table_common`, im Test geprüft: clang bricht mit „cannot be narrowed to type 'DWORD'“ ab; Hinweis-Kommentar in `constants.cpp` Z. 61). Für `[F-07]`: Balancing-Werte ≤ 4.294.967.295.

### Maximalstufe 120
- `srv:share/conf/game.txt`: neue letzte Zeile `PLAYER_MAX_LEVEL: 120` (sonst nichts geändert). Code-Standard bleibt 99 (`src:src/game/config.cpp` Z. 128), Einlesen Z. 927 mit Begrenzung auf `PLAYER_MAX_LEVEL_CONST` = 120 (`src:src/common/length.h` Z. 39); beim Start `stderr` `PLAYER_MAX_LEVEL: 120`.
- Weitere Grenzen geprüft (grep `GetLevel() … 99/100`, `PLAYER_MAX_LEVEL`, Tabellenlängen): keine Sperre bei 99 außer `gPlayerMaxLevel`. Stufenschritt-Statuspunkte nur bis Stufe 90 (`char.cpp` Z. ~3220, Absicht wie bisher), `/level` begrenzt auf 120, `FN_should_check_exp` (Skillbücher) nutzt `gPlayerMaxLevel`. Quests mit Stufe 99/100 (`main_quest_flame_lv99/lv100`, Dungeons `< 100`) sind Inhalt, keine Grenze. DB: `player.level tinyint unsigned`, Log-Spalten `tinyint` (≤ 127) – 120 passt. Pferd, Gruppe, Gilde: eigene Stufen, unberührt. Client: Stufe als `BYTE`/`int`, keine 99-Grenze.
- `PLAYER_DELETE_LEVEL_LIMIT` (`db.txt`) unverändert.

### Geändert (Code `src@5167e68`)
- `src:src/game/char.cpp` Z. 1609–1615 `PointsPacket` (EXP/NEXT_EXP ausdrücklich als uint32-Bitmuster, Kommentar zum Client), Z. 3080 `LEVELUP … NEXT EXP %u`, Z. 3103 `POINT_NEXT_EXP`, Z. 3132–3141 Abzug (`int64_t`-Vergleich, `SetExp(0)`), Z. 3151–3168 Zuwachs (`int64_t llNewExp`, Rest auf `INT32_MAX` begrenzt, Sonderfall EXP ≥ NEXT_EXP nach Tabellenänderung), Z. 3202/3205.
- `src:src/game/char_battle.cpp` Z. 330–331 Todesstrafe in 64 Bit.
- `src:src/game/questpc.cpp` Z. 637–651 `PC::Reward` (64 Bit, Begrenzung `INT32_MAX`, Log `%u`).
- `src:src/game/questlua_pc.cpp` Z. 36–54 neu `QuestExpArg` (NaN → 0, runden, begrenzen), `pc_give_exp2` Z. 1085–1100, `pc_give_exp` Z. 1103–1121, `pc_give_exp_perc` Z. 1124–1146.
- `src:src/game/cmd_gm.cpp` Z. 1408–1417 `/set … exp` (`long long`, `std::clamp` auf `int`).
- `src:src/game/constants.cpp` Z. 61–64 Kommentar Wertebereich.
- **Server-Daten (`srv@81944e6`):** `share/conf/game.txt` + `PLAYER_MAX_LEVEL: 120`; `sql/player.sql` `player.exp int(10) unsigned NOT NULL DEFAULT 0`; neu `sql/migration/f07b_player_exp_unsigned.sql` (`ALTER TABLE player.player MODIFY exp …`, dazu `ALTER TABLE IF EXISTS player.player_deleted …` für Altinstallationen; Vorprüfung, Backup und Reihenfolge im Kopf; mehrfach ausführbar).
- Nicht geändert: Paketstrukturen, Client, EXP-Tabelle/Balancing, `GiveExp`-Bonusrechnung.

### Verifikation
- **Vorher/Nachher am echten Server** (Test-Client `/tmp/f07b/exptest.py`, GM `KiTest`, Kern 1, Laufzeit-`game.txt` vorübergehend mit `PLAYER_MAX_LEVEL: 120`; vorher = Release-Build `e1b8d2b` + alte Spalte `int(11)`, nachher = `5167e68` + Migration). Mitgeschnitten werden `PLAYER_POINTS` (immer 1.024 Byte) und `PLAYER_POINT_CHANGE` (immer 17 Byte); EXP/NEXT_EXP vorzeichenlos gelesen wie im Client.

| Fall | vorher | nachher |
|---|---|---|
| `/level 99` → NEXT_EXP | 2.050.000.000 | 2.050.000.000 |
| +2.000.000.000, +100.000.000 → Aufstieg 99→100, Rest | Stufe 100, 50.000.000, NEXT 2.150.000.000 (roh −2.144.967.296) | gleich |
| Stufe 100 auf 2.149.000.000 EXP (> `INT32_MAX`) | 2.149.000.000 (roh −2.145.967.296) | gleich |
| dann +2.147.483.647 (Summe > 2³²) | **Stufe 100, EXP 1.516.351** (Überlauf) | **Stufe 101, Rest 2.146.483.647**, NEXT 2.210.000.000 |
| Stufe 119 + 2.490.000.000 → 120 | 120, EXP 0, NEXT 2.500.000.000 | gleich |
| Stufe 120 + 2.000.000.000 | bleibt 120 / 0 (keine Stufe 121) | gleich |
| `/level 121` | 120 | 120 |
| Speichern (Abmelden, Server stoppen) bei 100 / 2.149.000.000 → DB | **2.147.483.647** (gekappt, ohne Fehlermeldung) | **2.149.000.000** |
| Neu laden → `PLAYER_POINTS` | **2.147.483.647** | **2.149.000.000** |
| Quest `pc.give_exp2(2500000000)` auf 117 (Login-Test-Quest) | **EXP 0** (Log `give exp2 -2147483648`) | 2.147.483.647 |
| Quest `pc.give_exp("f07b", 3000000000)` auf 116 | **EXP 0** (Log `add -1294967296 next -1824967296`) | 2.147.483.647 |
| Quest `pc.give_exp_perc("f07b", 115, 200)` auf 115 | **625.032.704** (undefinierte Umwandlung) | 2.147.483.647 |
| Todesstrafe Stufe 110 (EXP 2.300.000.000, Tod durch Mob 591, `/restart_here`) | – | Verlust 800.000 (`DEATH_PENALTY(KiTest) EXP_LOSS: 800000 percent 1%`; 1 % = 24.100.000, Europa-Deckel 800.000), Stufe bleibt 110 |

  Hinweis: `/set <name> exp -2147483647` zieht bei EXP > 2.147.483.647 nur diesen Betrag ab (ein Zuwachs/Abzug ist `int`) – im Test zweimal ausgeführt.
- **Migration** (Test-DB, MariaDB 10.11): Vorprüfung 0 negative Werte, Skript zweimal ausgeführt (zweiter Lauf ohne Fehler, `player_deleted` nicht vorhanden → übersprungen), Spalte `int(10) unsigned`, Werte unverändert.
- **Unit-Test** `/tmp/f07b/ut/ut_pkt.cpp` (nicht im Repo; echte Server-Header, clang 18 + ASan/UBSan): `sizeof(TPacketGCPoints)` 1.024, Feld 4 Byte, `sizeof(packet_point_change)` 17, `amount` Offset 9, `value` Offset 13 (= Client `Packet.h`, `PacketReadLimit`-Tabelle unverändert); Rückwandlung uint32 → int32 → `long` → `int` → `& 0xFFFFFFFF` für alle 22 Tabellenwerte 99–120 verlustfrei – **alle OK**. `/tmp/f07b/ut/ut_client.py`: echtes `unsigned32`/`SetExperience` aus `cl:assets/root/uitaskbar.py` mit den int32-Werten Stufe 99–120 (je EXP 0, ¼, ½, NEXT−1) – Leiste, Tooltip-Prozent, Rest-EXP **88/88 OK**. Narrowing-Schutz: Tabellenwert 4.294.967.296 → Build-Fehler (clang).
- **ASan/UBSan eigener Test** (gleiche Fälle a/b/q + Todesstrafe, 4 Tode bis zum Abzug): 12/12, 1/1, 3/3 PASS; DB nach Speichern 2.149.000.000; keine UBSan-Laufzeitmeldung; LeakSanitizer Kern 12.814 B/435, Auth 12.814 B/435 bzw. 12.830 B/436 (+16 B `CreateLoginKey`, Anmeldeschlüssel – bekannt, je Login), `db` 784 B/6.
- **Builds:** Release und ASan/UBSan (clang 18) ohne Warnung. **CI `51768817230`** (`5167e68`) **grün**: FreeBSD clang 23 **0 Warnungen**; MSVC **384** eindeutige Warnstellen (249 C4267, 64 C4244, 49 C4456, 22 C4702) – gleich dem Lauf `51753785002` vor `[F-07b]`, nur Zeilenverschiebungen in `char.cpp`/`char_battle.cpp`, keine neue Stelle.
- **Client-CI `51769065724`** (Stand `cl-src ki@446f63b`, ohne Code-Änderung) **grün**: nur die 2 Fremdwarnungen (`C4005 WIN32_LEAN_AND_MEAN` FreeType, `LNK4075`), 0 Fehler.
- **Regression** (`/tmp/f07b/regall.sh`, Test-DB vorher aus dem Stand vor dem Auftrag + Migration) **Release und ASan/UBSan gleich:** `reg5.sh` an: `tload.py` 11/11, `tadmin.py` 38/38, `flow2b.py` (Kernwechsel hin/zurück OK, `view_equip` 426), `actions.py` „alive after 65 commands: True“, keine Rahmungsfehler, `t2d16.py` 51/51, Fuzzer handshake/auth/login/game „alive“; `reg5.sh` aus: `t2d.py all` 51/51; `/tmp/n6/sw.py` 15/15; `/tmp/f03/dup.py` 13 Fälle ohne FAIL; `/tmp/4c/persist.py` OK. ASan/UBSan: 0 Laufzeitmeldungen; LeakSanitizer Kerne 12.814 B/435, Auth 12.862 B/438 bzw. 13.022 B/448, `db` nur Anmelde-Reste – wie `[F-08]`. `syserr`: nur bekannte Zeilen (`SECURITY WARNING` Beispielzugangsdaten, `LOCALE_ERROR` `[2b-14]`, Verbindungsabbau beim Stoppen).
- **Zurückgesetzt:** Test-DB `account`/`common`/`player`/`log` aus dem Stand vor dem Auftrag, **danach Migration `f07b` angewendet** (Schema = `srv:sql/player.sql`); Laufzeit-`game.txt` wie vorher (ohne `PLAYER_MAX_LEVEL`); Test-Quest `f07b_test` aus `object/` entfernt; Laufzeit-Binaries = Release-Build `5167e68`; Test-MariaDB beendet.

### Offene Punkte
- ⚑ **Projektinhaber – einspielen** (Pflichtliste im TODO): Server beenden, Backup, `srv:sql/migration/f07b_player_exp_unsigned.sql`, neue `game`-Programme (alle Kerne), `game.txt` mit `PLAYER_MAX_LEVEL: 120`. **Client: kein Update nötig.**
- ⚑ **Test unter Windows** (Server + vorhandener Client, als GM): (1) `syslog`/Konsole beim Start `PLAYER_MAX_LEVEL: 120`. (2) `/level 99` (EXP vorher 0, sonst zuerst `/set <name> exp -2147483647`), `/set <name> exp 2000000000`, `/set <name> exp 100000000` → Stufe 100, EXP-Leiste ~2 %, Charakterfenster EXP 50000000. (3) `/set <name> exp 2099000000` → EXP 2149000000, Rest 1000000, Leiste fast voll (Tooltip „EXP : 99.95%“). (4) Ausloggen, Server neu starten, einloggen → wieder 2149000000 (prüft die Migration). (5) `/level 119`, zweimal `/set <name> exp 2000000000` → Stufe 120; weitere EXP ändern nichts; `/level 121` → 120. (6) Mit Stufe 110 durch ein Monster sterben und „Hier neu starten“ → EXP sinkt um höchstens 800.000 (in 2 von 3 Fällen „Segen des Drachengottes“ ohne Verlust).
- **Für `[F-07]`:** EXP-Tabellenwerte ≤ 4.294.967.295 halten; ein einzelner EXP-Zuwachs bleibt `int` (Monster-EXP zusätzlich ≤ NEXT_EXP/10).
- **Nebenbefund** `[F-07c]` (TODO, nicht geändert): Ehe-Liebespunkte in `GiveExp` rechnen `2000*iExp` in `int` (Überlauf ab ~1,07 Mio. EXP je Monster).

## `[F-07]` — EXP-Abstimmung Variante A

- **Durchgang / Zeit:** 1 · 25.12.2026, ca. 12:00–13:15 (Europe/Berlin)
- **Modell / Rolle:** Claude Opus 5.5 (Unteragent) · nur `[F-07]` Variante A. Nicht angefasst: `[F-07c]`, `[F-09]`, `[F-04]`, `BONUS_EXP_PCT`, Quests, Client.
- **Auftrag (Projektinhaber, 25.12.2026):** „EXP Abstimmung Variante A (welche Maps sind nach Grotte eingeplant?)“; Klarstellung (TODO `[F-07]`): Mob-EXP ×4,5 für alle Mobs der Karten ab Stufe 95 inkl. 3905–3913 (Gautamakliff), Kartennamen nach dem deutschen Client.
- **Branch-Prüfung:** alle vier Repos nur auf `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`).
- **Commits:** `src@408a65e` (Code: `src/game/constants.cpp`, +25/−21), `srv@ccf2850` (Daten: `share/conf/mob_proto.txt`, 101 Zeilen, nur Spalte `EXP`); Doku je Repo separat (inkl. `srv:Documents/balancing/`). Client: keine Änderung.
- **Ausführlich (Werte je vnum, Kartennamen, Modell, Tests):** `srv:Documents/balancing/f07_exp_analyse.md` **Kap. 11**.

### Geändert
- **EXP-Tabelle** `exp_table_common` Stufe 78–98: geometrisch zwischen den unveränderten Werten 77 (165.700.000) und 99 (2.050.000.000), `round(165.700.000 × q^(L−77))`, `q = (2.050.000.000/165.700.000)^(1/22) = 1,121130` (+12,1 %/Stufe statt +43 % bei 78 und +40 % bei 91). Beispiele alt → neu: 78 236.990.000 → 185.771.240 · 85 461.760.000 → 413.590.232 · 90 743.730.000 → 732.571.681 · 91 1.041.222.000 → 821.308.082 · 95 1.524.453.130 → 1.297.567.558 · 98 2.029.047.116 → 1.828.512.319. Stufe 1–77 und 99–120 unverändert (Maximum 2.500.000.000 ≤ `UINT32_MAX`). Kommentar in `constants.cpp` Z. 65–68.
- **Mob-EXP** `mob_proto.txt` (abgerundet): ×4,5 für **alle Ränge** der Karten Kap des Drachenfeuers (`Metin2_map_CapeDragonHead`), Gautamakliff (`metin2_map_dawnmistwood`), Nephritbucht (`metin2_map_BayBlackSand`), Donnerberge (`metin2_map_Mt_Thunder`), Rotdrachen-Festung (`metin2_map_n_flame_dungeon_01`): 3001–3891 (70 vnum), 3904–3913 (10), 6001–6009, 6051, 6091 (11); Roter Wald 2311–2315 ×2; Devil's Catacomb 2501–2505 ×3,5. Beispiele: 3101 1.296 → 5.832, 3005 22.533 → 101.398, 3596 422.585 → 1.901.632, 3905 394.915 → 1.777.117, 6091 422.585 → 1.901.632, 2311 1.069 → 2.138, 2501 739 → 2.586.
  - **Über die vnum-Bereiche der Analyse hinaus** (Regel „alle Mobs der Karten“): 3904 *Captain Hooks* (Donnerberge), 6051 *Ignitor*, 6091 *Razador* (Rotdrachen-Festung) – ⚑ Bestätigung. Nicht geändert: 3901–3903 (nirgends gespawnt), Metin-Steine (Typ STONE), Dungeon-Ziele, NPCs.
  - Nebenwirkung: 6002–6004 spawnen auch in der Yongbi-Wüste (4 Gruppen) und geben dort ebenfalls ×4,5.
- **Wo die Daten liegen:** Tabelle nur im C++-Code (kein Konfig-Wert, Locale `english`); Mob-EXP in `mob_proto.txt` → `db` (Start) → `player.mob_proto` (Spiegel) → `game`. `srv:sql/player.sql` (alter Datenstand) wird beim Start überschrieben, nicht geändert. Client-`mob_proto` hat eine EXP-Spalte, die der Client nicht auswertet (`cl-src` nur `PythonNonPlayer.h` Z. 71) → kein Abgleich nötig.
- **Doku/Modell:** `srv:Documents/balancing/f07_calc.py` (neu `--ref-src`/`--ref-srv`: liest `constants.cpp`/`mob_proto.txt` nur lesend aus einem git-Stand; `VARIANT_A` um 3904–3913, 6051, 6091 ergänzt; Schutz gegen doppelte Anwendung), `f07_ausgabe_variante_a.txt`, `f07a_exp_table.png`, `f07a_kumuliert.png`; Analyse: neues Kap. 11, Kartennamen korrigiert (Nebelwald → Gautamakliff, Drachenfeuer-Kap → Kap des Drachenfeuers, Feuerdungeon → Rotdrachen-Festung). STRUKTUR 4.12 (wo die Balancing-Werte liegen).

### Modell vorher → nachher (jetzt = Grundbonus +50 %, mittel, solo; Schätzung, Annahmen unverändert)

| Band | 1 → 75 | 75 → 90 | 90 → 99 | 99 → 105 | 105 → 110 | 110 → 120 |
|---|---|---|---|---|---|---|
| Stunden vorher | 323 | 938 | 1.331 | 2.887 | 5.632 | 97.158 |
| Stunden nachher | 323 | **607** | **850** | **1.131** | **1.251** | **21.558** |

Kumuliert (mittel): 90 1.261 → 930 h, 99 2.592 → 1.780 h, 105 5.478 → 2.911 h, 110 11.111 → 4.162 h, 120 108.269 → 25.720 h (Profi: 110 2.877 → 1.078 h, 120 27.952 → 6.642 h). Gegenprobe: alte Daten + `--variante A` im Speicher = identische Ausgabe wie die umgesetzten Dateien; alte Daten ohne A = identisch mit `f07_ausgabe.txt`.

### Überlauf
Größte Mob-EXP 1.901.632 (`uint32`); `LVDELTA` ≤ 342,3 Mio., Gruppenbonus ≤ 456,4 Mio. (`int`), `GiveExp` in `long long`, Deckel `NextExp/10` – kein Überlauf. **`[F-07c]`** (Liebespunkte `2000*iExp` in `int`, Grenze 1.073.741): durch Könige/Razador (mit Grundbonus 2,67–2,85 Mio. je Kill) jetzt bei jedem Königs-Kill verheirateter Spieler mit Partner online; nur Liebespunkte, keine EXP – nicht behoben (eigener Schritt), TODO ergänzt.

### Verifikation
- **Build** Release ohne Warnung. **CI `51780733340`** (`src@408a65e`) **grün:** FreeBSD clang 23 **0 Warnungen**; MSVC **384** eindeutige Warnstellen (wie `51768817230`).
- **Laufzeit vorher/nachher** (Kern 1, GM `KiTest`, `/tmp/f07a/f07atest.py`): Stufengrenzen 77→78, 90→91, 98→99 (NEXT_EXP neu 185.771.240 / 821.308.082 / 2.050.000.000; NEXT−1 kein Aufstieg) und 12 Kills (3101, 3005, 3705, 3904, 3907, 3909, 6001, 6008, 2311, 2315, 2501, 2505 auf eigener Stufe): EXP = Mob-EXP × 150 % exakt, z. B. 3101 1.944 → **8.748**, 2311 1.603 → **3.207**, 2501 1.108 → **3.879** – vorher 21/21, nachher **21/21 PASS**. Bosse/Könige: GM ohne Waffe macht 0 Schaden; geprüft über die `db`-Spiegelung `player.mob_proto`: alle 101 vnum = Datei.
- **Bestandsspieler:** DB Stufe 91 / 900.000.000 EXP (> neue NEXT 821.308.082) → nächster Zuwachs: Stufe 92, Rest 78.691.919.
- **Regression:** `reg5.sh` an (`tload` 11/11, `tadmin` 38/38, `flow2b` ok, `actions` 65 ok, `t2d16` 51/51, Fuzzer alive), `t2d.py all` 51/51, `sw.py` 15/15, `dup.py` 13 ohne FAIL, `exptest.py` a 12/12 / b 1/1 (Erwartungen unverändert; q nicht ausgeführt – Test-Quest entfernt).
- **Zurückgesetzt:** Laufzeit `/tmp/rt` (Binaries, `mob_proto.txt`, `CONFIG`), Test-DB `player` aus dem Abzug vom Auftragsbeginn, Test-MariaDB beendet.

### Offene Punkte
- ⚑ **Einspielen:** neue `game`-Programme (alle Kerne) + neue `mob_proto.txt`, `db` und Kerne neu starten. Kein DB-Skript, kein Client-Update. Danach Level-Dauer mit Testspielern messen (Modell = Schätzung) und ggf. `BONUS_EXP_PCT` (Variante B) einstellen.
- ⚑ **Bestätigen:** 3904, 6051, 6091 mit ×4,5.
- `[F-07c]` vor Live-Betrieb der Karten ab Stufe 95; Stufe 110 → 120 bleibt lang (neue Inhalte `[F-06]`).

## `[F-07c]` — Überlauf der Ehe-Liebespunkte

Stand 25.12.2026, Freigabe Projektinhaber („2. ja“ auf „Soll ich als Nächstes `[F-07c]` beheben?“). Code: `src@4f8e06b`.

### Ursache
`GiveExp` (`src:src/game/char_battle.cpp`, alt Z. 2599): `DWORD dwUpdatePoint = 2000*iExp/to->GetLevel()/to->GetLevel()/3;`. `iExp` und `GetLevel()` sind `int`, `2000*iExp` lief deshalb ab **1.073.742 EXP je Kill** über (undefiniertes Verhalten; UBSan am alten Programm: `char_battle.cpp:2599:30: signed integer overflow: 2000 * 2852448 cannot be represented in type 'int'`). Die x86-Programme brachen um: falsche, meist viel zu kleine oder **negative** Punkte; negative Punkte wurden als großer `DWORD` übergeben und **zogen** Liebespunkte ab.

### Beabsichtigte Formel (unverändert)
Punkte je Kill = 2000 × EXP / Stufe / Stufe / 3 (ganzzahlig, `iExp` = tatsächlich gutgeschriebene EXP), mit `PREMIUM_MARRIAGE_FAST` bei einem der Partner × 3. 100.000.000 = 100 %; `GetMarriagePoint` rechnet `love_point / 1000000` mit höchstens 30 (Premium 40) Punkten an.

### Änderung
- Neu `src:src/game/marriage_point.h`: `CalcKillLovePoint` (64 Bit, begrenzt auf `LOVE_POINT_MAX` = 2.000.000.000) und `AddLovePoint`. Die Obergrenze ist die bisher in `TMarriage::Update` fest eingetragene, kein neues Balancing.
- `char_battle.cpp` ruft `CalcKillLovePoint` auf.
- `marriage.cpp` (`TMarriage::Update`): `love_point += point` in `int`/`DWORD` hätte ab rund 147 Mio. Punkten auf einen vollen Stand ebenfalls übergelaufen, erst danach griff der Deckel. Jetzt Summe in 64 Bit, dann Deckel. Mit der heutigen EXP-Tabelle war das **nicht erreichbar** (Vorsorge an derselben Stelle).
- Geprüft, keine Änderung nötig: Ablage `love_point` (`int` in `game`/`db`, Spalte `marriage.love_point` `int(11) unsigned`), Pakete `GD/DG::MARRIAGE_UPDATE` (`INT iLovePoint`), `GetMarriagePoint` (Tage × Punkte, Ergebnis höchstens 100), Client-Paket (`uint8_t` Prozentwert). Protokoll, DB und Client unverändert.

### Vorher/nachher (Punkte je Kill, ohne Premium; mit Premium jeweils × 3)
| EXP je Kill | Stufe | vorher | nachher |
|---|---|---|---|
| 100.000 | 99 | 6.802 | 6.802 |
| 1.000.000 | 99 | 68.020 | 68.020 |
| 1.073.741 | 99 | 73.036 | 73.036 |
| 1.073.742 | 99 | −73.036 | 73.036 |
| 2.852.448 (6091) | 108 | 40.292 | 163.034 |
| 2.665.675 (3905) | 110 | 28.550 | 146.869 |
| 4.136.049 (6091) | 99 | −10.809 | 281.335 |

### Tests
- Einzeltest (`/tmp/f07c/test.cpp` gegen die alte Formel, ASan/UBSan): 61.709.233 Prüfungen, 0 Fehler – Stufe 1–120, mit/ohne Premium: ohne Überlauf identisch (Punkte und Endstand), darüber exakt, nie negativ, gedeckelt, monoton.
- Laufzeit (`/tmp/f07c/love.py`): KiTest und KiEmp2 per Testzeile in `marriage` verheiratet (kein GM-Befehl zum Verheiraten vorhanden, nur `/break_marriage`), gleiche Karte, Kill per `/mob` + `/weaken`, `love_point` nach dem Ausloggen aus der DB gelesen. Für 3905/6091 waren in der Laufzeitkopie von `mob_proto.txt` Verteidigung und Schaden auf 0/1 gesetzt, damit die GM-Testfigur sie töten kann (EXP unverändert; danach zurückgesetzt). Alt: 2/5 (alle Königs-Kills falsch); neu Release und ASan/UBSan: 5/5, keine UBSan-Meldung.
- Regression Release und ASan/UBSan: flow2b ok, `actions.py` 65, `t2d.py all` 51/51, `tadmin.py` 38/38, `reg5.sh` on (t2d16 51/51, tload 11/11, Fuzzing: Server lebt) und off, `sw.py` 15/15, `dup.py` 13/13, `exptest.py` a 12/12, b 1/1, q 3/3, `f07atest.py nachher` 21/21 (mit aktueller `mob_proto`). Unter ASan/UBSan keine AddressSanitizer- oder Laufzeitfehler; die LeakSanitizer-Zusammenfassungen beim Beenden bleiben.
- CI `ki` (Lauf 51797109988): FreeBSD clang und Windows MSVC grün, clang 0 Warnungen, MSVC 384 (unverändert).

### Offene Punkte
- Bereits durch den Überlauf verfälschte Liebespunkte in einer Live-DB lassen sich nicht rekonstruieren.
- Hinweis (nichts geändert): Die korrekte Formel gibt bei sehr hohen EXP viele Punkte – am EXP-Deckel `NextExp/10` auf Stufe 99 13,9 Mio. je Kill (Premium 41,8 Mio.), ein König rund 150.000–280.000. Ob das so gewollt ist, wäre eine Balancing-Frage.
- `PREMIUM_MARRIAGE_FAST` nur im Einzeltest geprüft, nicht zur Laufzeit.

## `[F-04a]` — Mehrsprachigkeit je Spieler (Grundlage)

Stand 25.12.2026 · Claude Opus 5.5 (Unteragent) · nur `[F-04a]` (nicht `[F-09]`, `[F-02]`, kein Balancing). Entscheidungen Projektinhaber 25.12.2026: „F-04 der Server soll auf mehreren sprechen verfügbar sein, wobei deutsch und Englisch primär genutzt werden“, „Clientsprache in Login Interface wählbar (bei Änderung Client Neustart)“. Bestandsaufnahme, Entwurf, Abdeckung und Textliste: **`srv:Documents/uebersetzung/f04a_mehrsprachigkeit.md`**.
- **Branch-Prüfung:** nur `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`).
- **Commits:** `src@7c6a8ee` (Server-Code, 27 Dateien), `src@0a26948` (MSVC-Warnung), `srv@c826da6` (Texte + 2 neue `game.txt`-Zeilen), `cl-src@2991960` (Client-C++), `cl@dc8ddc74` (Client-Python + 17 Sprachdateien), Doku.

### Bestand vorher (Kurzfassung)
Ein Kern = eine Sprache: `common.locale` `LOCALE=english` → `locale/english/locale_string.txt` in eine Map, `LC_TEXT` = `locale_find`; die vorhandenen `locale_string_<xx>.txt` (14 Sprachen, u. a. `de`) und `translate_<xx>.lua` wurden nie geladen. Client: Sprache aus `config/locale.cfg`, 17 Sätze, Sprachwahl im Login-Fenster mit Live-Wechsel schon vorhanden; `CG::LOGIN2` ohne Sprache.

### Umsetzung Server
- **Protokoll:** `CG::LOGIN2` mit optionalem 8-Byte-Anhang `TPacketCGLogin2Language` (`src:src/game/packet_structs.h` Z. 221 ff.); registrierte Mindestlänge bleibt 39 → alte Clients unverändert (Standardsprache). Auswertung `input_login.cpp` Z. 147–166 (nur bei `m_iPacketLen ≥ 47`, nur Buchstaben, unbekannt → Standard), `syslog` `LOGIN_BY_KEY: … lang de (client: de)`. Sprache je Verbindung `DESC::m_bLanguage` (`desc.h` Z. 151/249, `desc.cpp` Z. 91), `CHARACTER::GetLanguage` (`char.h` Z. 742).
- **Sprachen laden:** `locale.cpp` neu (eine Tabelle je Sprache, `locale_text.h`): `LOCALE_LANGUAGES` / `LOCALE_DEFAULT_LANGUAGE` (`config.cpp` Z. 655/1242, beide Konfig-Durchläufe), `en` = Locale-Datei, sonst `locale_string_<xx>.txt` daneben; Platzhalterprüfung je Eintrag (`LoadFile` Z. ~297, `syserr` „LOCALE_PLACEHOLDER“), BOM wird übersprungen; `locale_service.cpp` Z. 380 ruft `locale_text::Load`.
- **Auflösung:** Rückfall Spielersprache → Englisch → `@0949`+Schlüssel (fester Puffer je Schlüssel statt gemeinsamem `static`-Puffer; `LOCALE_ERROR` einmal je Schlüssel). `ScopedLanguage` um jedes Client-Paket (`input.cpp` Z. 220) und jede DB-Antwort mit Verbindung (`input_db.cpp` Z. 2236). `CHARACTER::ChatPacket` → neu `ChatPacketV` (`char.cpp` Z. ~3992–4040): `LC_TEXT`-Format bzw. `"%s"`-Argument (LC_TEXT-Zeiger oder Mehrsprachen-Text) in der Empfängersprache. Gruppe je Mitglied (`party.cpp` Z. 362), Gilden-Leiterpunkte (`guild_war.cpp` Z. 736), Duell-Anfrage inkl. System-Flüstern (`pvp.cpp` Z. 201).
- **Mehrsprachen-Text** (`ESC "ML"` + je Sprache `0x1F code 0x1D text`): `locale_text::BuildAll`/`AllLanguages`/`Select`, Makro `LC_TEXT_ALL` (Platzhalter beim Kompilieren geprüft, `LC_TEXT`-Argumente wie `EMPIRE_NAME` je Sprache). `BroadcastNotice` (`cmd_gm.cpp` Z. 1168), P2P-Empfang bis 4 KB (`input_p2p.cpp` Z. 118). Umgestellt: Wochenend-Event (`weekend_event.cpp` Z. 119), Burgkrieg (`castle.cpp` 6), Gildenkrieg (`guild_manager.cpp` 6), Privilegien (`priv_manager.cpp` 4), Dreiwege-Krieg (`threeway_war.cpp` 3), Kampfarena (`BattleArena.cpp` Z. 246), Drachenhort (`DragonLair.cpp` Z. 94), Shutdown (`cmd_general.cpp` Z. 217/234), Flaggen (`char_state.cpp` Z. 159/1161).

### Texte (alle „ungeprüft“)
- `locale_string.txt`: 64 neue Einträge aus `2b14_fehlende_texte.csv`, 6 Datei-Schlüssel an den Code angeglichen (Nr. 21–23, 56, 57, 70), 3 ungenutzte Einträge mit falschen Platzhaltern korrigiert → 838 Einträge.
- `locale_string_de.txt`: dieselben Angleichungen/Korrekturen, 58 neue Texte (6 unklare Zeilen Nr. 9–11, 14, 39, 63 nur Englisch → Rückfall), 7 Wochenend-Texte, **`%.2c` → `%.2f`** (Angeltext, eindeutiger Platzhalterfehler) → 832 Einträge.
- Prüfliste: neue Spalte „Status“ (`2b14_fehlende_texte.csv/.md`). `check_placeholders.py` kann jetzt `--locale-string` (Server-Dateien direkt): en/de **0 Fehler** (vorher 9/10), je 1 Warnung (Schlüssel `세금이 %d %로 설정되었습니다` mit eigenem `%`, ungenutzt).
- `share/conf/game.txt`: `LOCALE_LANGUAGES: en de`, `LOCALE_DEFAULT_LANGUAGE: en` (nur angehängt).

### Tests
- `/tmp/f04a/f04atest.py` (3 Kerne, Release und ASan/UBSan je **16/16**): de/en je Spieler (`/dice`, neuer Text), P2P-Notice Kern 1 de / Kern 2 en mit übersetztem Reichsnamen, Notice ohne Argumente, kein Steuerzeichen beim Client, Kernwechsel, Wochenend-Start/-Ende je Sprache auf einem Kern, im de-Kontext erzeugter Text kommt beim en-Spieler englisch an, **alter Client ohne Anhang** und unbekannte Sprache → Englisch.
- Paketgrößen Client/Server (`/tmp/f04a/cl/`): 39/39, Anhang 8/8, gesamt 47, `static_assert` Feldlänge.
- Start: `LocaleService … (en: 838 texts)`, `(de: 832 texts)`, `languages: en de (default en)`; `syserr` ohne `LOCALE_PLACEHOLDER`/`LOCALE_ERROR` nach allen Testreihen.
- Regression Release und ASan/UBSan: `flow2b.py` ok (Kernwechsel hin/zurück, `view_equip` 426; der Zusatzteil `create` scheitert an der schon angelegten Testfigur – Testvoraussetzung, nicht Teil der Standardreihe), `actions.py` 65 („alive after 65 commands: True“), `t2d.py all` 51/51, `reg5.sh` on (`tload.py` 11/11, `tadmin.py` 38/38, `t2d16.py` 51/51, Fuzzing: Server lebt) und off (`t2d.py all` 51/51), `sw.py` 14/14 + `second2` 1/1, `dup.py` 13/13, `exptest.py` a 12/12, b 1/1, `f07atest.py nachher` 21/21 mit aktueller `mob_proto` (Laufzeitkopie vorübergehend ersetzt, danach zurück; je Lauf blieb ein Kill ohne EXP-Paket – Release 3907, ASan 2311 –, Einzelwiederholung PASS: Zeitverhalten des Tests), `fuzz.py` handshake/login/game (Seed 4, je 60 s): Server lebt. ASan/UBSan: keine AddressSanitizer- oder Laufzeitfehler; LeakSanitizer-Zusammenfassungen beim Beenden unverändert (gleiche Anzahl Einträge wie bei `[F-07c]`). Laufzeitkopie (`game.txt`, Textdateien, `mob_proto.txt`) danach wiederhergestellt, Test-MariaDB gestoppt.
- **CI `ki`** (Lauf 51811357169, `src@0a26948`): FreeBSD clang und Windows MSVC grün, clang **0** Warnungen, MSVC **384** (unverändert; der erste Lauf 51808869049 zeigte 385 – `MIN(size_t, …)` in `ChatPacketV`, behoben in `src@0a26948`). Client-CI 51808836795 grün (2 Fremdwarnungen).

### Offene Punkte
- ⚑ Einspielen (alle Kerne, `game.txt`-Zeilen, Client-Build + Packs), Windows-Test des Neustarts, Durchsicht der ungeprüften Texte → Pflichtliste TODO.
- Folgeschritte `[F-04b]` Quest-Texte, `[F-04c]` Item-/Mob-Namen, `[F-04d]` weitere Sprachen, `[F-04e]` Restfälle (TODO).

## `[F-04b]` — Quest-Texte je Spielersprache

Stand 25.12.2026 · Claude Opus 5.5 (Unteragent) · nur `[F-04b]` (nicht `[F-04c]`–`[F-04e]`, kein Balancing). Entscheidung Projektinhaber 25.12.2026 18:20: „Mach erst die quest texte“. Bestandsaufnahme, Entwurf, Textänderungen und Tests: **`srv:Documents/uebersetzung/f04b_quest_texte.md`**, Befundliste `f04b_pruefliste.csv`, Prüfskript `check_translate.py`.
- **Branch-Prüfung:** nur `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`). **Kein Client-Commit** (nicht nötig: der Client zeigt Quest-Texte so an, wie der Server sie schickt; Sprache kommt seit `[F-04a]` im Login-Paket).
- **Commits:** `src@5acfca9` (Server-Code, 8 Dateien), `src@000cb10` (MSVC-Umwandlungen), `srv@eb81179` (Texte, `questlib.lua`, `check_translate.py`), Doku.

### Bestand vorher (Kurzfassung)
Quests verweisen auf `gameforge.<quest>.<schlüssel>` (`translate.lua`) und `locale.*` (`quest/locale.lua`); `qc` übernimmt den Ausdruck unverändert, ausgewertet wird **zur Laufzeit** im einen Lua-Zustand des Kerns – nur `quest/locale.lua` kopiert beim Laden. Geladen wurde nur `translate.lua` → alle Spieler sahen Englisch. Texte an viele Spieler (`notice_all` über P2P, `notice_in_map`, `say_in_map`, `d.notice`, `notice_multiline`, Gruppe, Monster-Sprüche) wurden einmal ausgewertet. Textdateien UTF-8 wie Client und `locale_string_de.txt`. Fehler in den Dateien: 33 englische Einträge `{}` statt Text (9 davon Formate aktiver Quests → Lua-Fehler), 3 englische Formate mit zu vielen Platzhaltern (Lua-Fehler), 56 französische Texte in `translate_de.lua` (`flame_dungeon`, „Annuler“).

### Umsetzung Server
- **`quest_language.cpp/.h`** (neu, `lang::Load` aus `InitializeLua`, `questlua.cpp` Z. 624, `EndLoad` Z. 662): `translate.lua` = `en`/Rückfall, für jede weitere Sprache aus `LOCALE_LANGUAGES` `translate_<xx>.lua` (fehlt → `syserr`, Englisch), Untertabellen mit `__index` auf Englisch; `quest/locale.lua` je Sprache. **Ein Lua-Zustand** (kein Zustand je Sprache: Quests/Timer/Dialoge bleiben gemeinsam). Globale `gameforge`/`locale` = Stellvertreter, `__index` wählt die Textsprache: `ScopedTextLanguage` > `CQuestManager::GetCurrentCharacterPtr()` (auch nach `pc.select`/`begin_other_pc_block`) > `locale_text::GetCurrentLanguage()`. Zugriffe beim Laden der Zustandsdateien: 0. Speicher je Kern 4,6 MB Lua für en+de+`locale`×2+Rücksuche (15.387 Texte).
- **`RunState`** (`questlua.cpp` Z. 875): `ScopedLanguage(Textsprache)` um jede Fortsetzung → `LC_TEXT` in Quest-Funktionen auch bei Quest-Timern/Login-Ereignissen in der Spielersprache.
- **Viele Empfänger** (`lang::ToMulti`): bekannter Text oder Ergebnis eines der letzten 32 `string.format`-Aufrufe mit bekanntem Format (C-Hülle um die 5.0-Schicht; Argumente, die Texte sind, werden mitübersetzt) → Mehrsprachen-Text `[F-04a]`. Umgestellt: `notice_all` (`questlua_global.cpp` Z. 870, P2P), `notice_in_map` (Z. 1149), `say_in_map` (Z. 976) und `d.say_diff_by_item_group` (`questlua_dungeon.cpp` Z. 1283; Skript je Empfänger, `SendScriptByLanguage` `questlua.cpp` Z. 118), `d.notice` (`questlua_dungeon.cpp` Z. 35), `party.chat`/`syschat` (`questlua_party.cpp` Z. 208/156), `notice_multiline` (Z. 42) (`srv:…/quest/questlib.lua`, `multilang_lines`), Monster-/NPC-Sprüche (`char.cpp` Z. 6165 `MonsterChat`, gleiche Zufallszeile, je Zuschauer). `ChatPacketV` (`char.cpp` Z. 4030): leere Fassung eines Mehrsprachen-Texts wird nicht gesendet.
- Eine Sprache / alter Client / unbekannte Sprache: unverändert bzw. Englisch. Sandbox `[3c-06]` unverändert (alles vor `m2lua_seal`, nur Text-Chunks).

### Texte
- `translate.lua`: 14 sprachneutrale Einträge `{}` → Wert aus Deutsch; `hair._011/_012` englisch ergänzt; 3 Formate an die Aufrufstelle angepasst (`guild_war_bet._80_say`, `levelup._90_sayReward`, `questscroll5._150_sayReward`; ungeprüft).
- `translate_de.lua`: 56 französische `flame_dungeon`-Texte auskommentiert (Englisch als Rückfall, Übersetzung offen → `[F-04b-1]`), `locale.cancel` „Abbrechen“, `main_quest_flame_lv99._430_say` „Level %d“, 2 fehlende Einträge (`pre_event_heavens_cave`, ungeprüft).
- **Abdeckung:** en 8.560 Texte; de 8.521 eigene, von den englischen Schlüsseln fehlen in de 56 (alle `flame_dungeon`). `check_translate.py`: **en 0 Fehler, de 0 Fehler** (vorher en 13 – 10 × `{}` statt benutztem Text, 3 Formate mit zu vielen Platzhaltern –, de 0; 379 Formate gegen 974 Aufrufstellen geprüft), 182 Warnungen zur Durchsicht.

### Tests
- `/tmp/f04b/f04btest.py` mit Laufzeit-Testquest (nur in `/tmp/rt`, mit dem neuen `qc` übersetzt, danach entfernt), A `de` Kern 1, B `en` Kern 2: Release **33/33**, ASan/UBSan **33/33** – NPC-Menü, `say_title`/`say`/`select` je Sprache, `notice_all` über P2P je Sprache, `notice_multiline` (2 Zeilen de/1 Zeile en), Reichsname im Format übersetzt, unbekannter Text unverändert, Server-Timer, `say_in_map`/`notice_in_map` auf derselben Karte je Sprache, alter Client und `xx` → Englisch, keine Steuerzeichen.
- `/tmp/f04b/mchat.py`: derselbe NPC-Spruch beim de-Zuschauer deutsch, beim en-Zuschauer englisch (Release und ASan OK).
- Regression Release: `f04atest.py` 16/16 (mit `WEEKEND_DAYS: sat sun` in der Laufzeitkopie, weil am Testabend Freitag 18–20 Uhr das echte Wochenend-Event lief und den Test störte – ohne die Zeile 14/16, beide Fehlschläge im Wochenend-Teil), `flow2b` wie bei `[F-04a]` (Kernwechsel/`view_equip` 426 ok, Zusatzteil `create` scheitert an der vorhandenen Testfigur), `actions.py` 65, `t2d.py all` 51/51, `reg5.sh` on (`tload` 11/11, `tadmin` 38/38, `t2d16` 51/51, Fuzzing: Server lebt) und off (`t2d` 51/51), `sw.py` 14/14 + `second2` 1/1, `dup.py` 13/13, `exptest.py` a 12/12, b 1/1, `f07atest.py nachher` 20/21 (Kill 3907 ohne EXP-Paket wie bei `[F-04a]`, Einzelwiederholung 10/10), `fuzz.py` handshake/login/game: Server lebt. `syserr` ohne `LUA`/`QUEST_LANGUAGE`/`LOCALE_*`.
- Regression **ASan/UBSan**: `f04atest.py` 16/16, `f04btest.py` 33/33, `mchat.py` OK, `flow2b` wie Release, `actions.py` 65, `t2d.py all` 51/51, `reg5.sh` on (`tload` 11/11, `tadmin` 38/38, `t2d16` 51/51, Fuzzing: Server lebt) und off (`t2d` 51/51), `sw.py` 14/14 + `second2` 1/1, `dup.py` 13/13, `exptest.py` a 12/12, b 1/1, `f07atest.py nachher` 21/21, `fuzz.py` handshake/login/game: Server lebt. Keine AddressSanitizer- oder UBSan-Laufzeitfehler; LeakSanitizer-Zusammenfassungen beim Beenden wie in früheren Läufen (Kerne 12.814/435, 12.862/438, 13.022/448 Byte/Allokationen; `db` Login-Daten 1.344–2.112 Byte je nach Zahl der Anmeldungen, `db` unverändert), kein Eintrag aus `quest_language.cpp`.
- **CI `ki`** (Lauf 51831289549, `src@000cb10`): FreeBSD clang und Windows MSVC grün, clang **0** Warnungen, MSVC **378** (vorher 384; entfallen durch den ersetzten Code von `say_in_map`/`FSayDungeonByItemGroup`; erster Lauf 51826092422 auf `src@5acfca9` 382 mit 4 neuen C4267 → behoben).
- Laufzeitkopie (`game.txt`, Text-, `questlib.lua`-, `mob_proto.txt`-Dateien, Testquest-Objekte) danach wiederhergestellt, Test-MariaDB gestoppt.

### Offene Punkte
- ⚑ Einspielen (alle Kerne, 3 Dateien aus `srv@eb81179`), Test im Spiel, Durchsicht der Befundliste → Pflichtliste TODO.
- `[F-04b-1]` deutsche `flame_dungeon`-Texte, englische Textbefunde; `[F-04b-2]` verkettete Ansage, OX-Quiz, 2 Quest-Fehler (`[F-06]`); `[F-04c]` Namen, `[F-04d]` weitere Sprachen (`check_translate.py --lang xx`).

---

## `[F-04b-1]` — Razador-Dungeon-Texte deutsch

Stand 25.12.2026 · Claude (Unteragent) · nur `[F-04b-1]`. Entscheidung Projektinhaber 25.12.2026 21:22: „Übersetzen“.

- **Branch-Prüfung:** nur `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`). Kein Code, kein Client-Commit.
- **Commits:** `srv@ba43899` (Texte, Prüfliste, `f04b_quest_texte.md`), Doku.
- **Geändert:** `srv:share/locale/english/translate_de.lua` – die 56 auskommentierten französischen Zeilen durch deutsche Einträge aus dem Englischen ersetzt (Kommentare entfernt, Französisch bleibt im Git-Verlauf); UTF-8, Zeilenenden und Reihenfolge unverändert. `f04b_pruefliste.csv`: die 56 Zeilen `W-MISSING` → `UNGEPRUEFT`.
- **Festlegungen:** NPC an einen Spieler „du“, Aufgaben/Ansagen an die Gruppe „ihr“ (wie `snow_dungeon`); „Rotdrachenfestung“ wie in den Flammen-Quests (Client-Kartenname: „Rotdrachen-Festung“); „Level“, „Passierschein“, „Anführer“, „Einlass erbeten“; Namen wie `mob_names_de.txt`/`item_names_de.txt`: Schlund des Am-heh, Stele der Isfet, Schicksalsschloss, Metin des Fegefeuers, Ignator, Razador, Goldenes Zahnrad, Stein der Maat. „destroyed“ bei Razador/Ignator → „besiegt“.
- **Zeilenumbrüche:** Anzahl `[ENTER]` wie im Englischen, Lage an den deutschen Satz angepasst; der Tippfehler `[ENTE]` in `_260_say` ist als `[ENTER]` geschrieben. Platzhalter: nur `_180_notice` (`%d`). Randleerzeichen wie im Englischen.
- **Gleicher Wortlaut bei abweichendem Englisch:** Der Server findet bei Ansagen die anderen Sprachen über den Wortlaut. Ein zunächst wortgleiches `_050`/`_600` ließ den englischen Spieler den Text von `_600` sehen (im Test gefunden); `_600_say` und `_580_notice` (sonst gleich `snow_dungeon._470_say`) sind deshalb anders formuliert.
- **Prüfung:** `check_translate.py` (en, de): 0 Fehler; de 8.577 Texte; `W-MISSING de` 56 → 0; übrige Warnungen unverändert (55 `W-ARGS en`, 1 `W-CALL en`, 8 `W-INTSTR de`, 35 `W-PH de`, 10 `W-SAME de`, 17 `W-TYPE en`), keine neuen Arten.
- **Laufzeittest** (Release, Laufzeitkopie, vorher `ninja` – nur `db` neu gelinkt): Start-Log aller 3 Kerne `de: … (8577 texts, missing ones in English)`; kein `LUA`-/`QUEST_LANGUAGE`-Eintrag in `syserr`. Nur dort eingesetzte Testquest schickt alle 56 Texte als Ansage: de-Spieler 56/56 deutsch, en-Spieler (anderer Kern) 56/56 englisch. `f04btest.py` 33/33. Laufzeitkopie zurückgesetzt, Test-MariaDB beendet. Nicht getestet: der Dungeon selbst im Spiel und die Darstellung im Windows-Client (Zeilenlänge).
- **Nur gemeldet, nicht geändert:** `flame_dungeon._640_notice` ist in `translate_de.lua` englisch (keine Quest benutzt ihn); `_300`, `_340`, `_390`, `_410`, `_620_say` sind in en und de `{}`; die ersten vier übergibt `flame_dungeon.quest` trotzdem an `say` (`_300_say` auch an `notice_multiline`) – Wirkung nicht getestet, mit `[F-06]` prüfen.

| Schlüssel (`flame_dungeon.`) | Englisch | Deutsch (ungeprüft) |
|---|---|---|
| _020_select | Please enter | Eintreten |
| _030_select | Maybe later | Vielleicht später |
| _040_notice | You can only go through the maw of the Am-heh, [ENTER]if you have completed the Quest for Level 103. | Du kannst den Schlund des Am-heh nur durchschreiten,[ENTER]wenn du die Quest für Level 103 abgeschlossen hast. |
| _050_notice | The waiting period for the reentry in the[ENTER]Red Dragon Fortress has not expired. | Die Wartezeit bis zum Wiedereintritt in die[ENTER]Rotdrachenfestung ist noch nicht abgelaufen. |
| _060_say | The waiting period for the reentry in the[ENTER]Red Dragon Fortress has not expired. | Die Wartezeit bis zum Wiedereintritt in die[ENTER]Rotdrachenfestung ist noch nicht abgelaufen. |
| _070_notice | Only a group can attack the Red Dragon[ENTER]Fortress. Also you need a passage ticket[ENTER]for the entery. | Nur eine Gruppe kann die Rotdrachenfestung[ENTER]angreifen. Außerdem benötigst du für den Eintritt[ENTER]einen Passierschein. |
| _080_say | I can let you enter only,if you in[ENTER]If you have a passage ticket. | Ich kann dich nur eintreten lassen, wenn du[ENTER]einen Passierschein besitzt. |
| _090_notice | The Level of all group members must [ENTER]to be 100. Otherwise I cannot let you pass [ENTER] | Alle Gruppenmitglieder müssen mindestens Level 100[ENTER]sein. Sonst kann ich euch nicht passieren lassen.[ENTER] |
| _100_say | I let you enter when all [ENTER]members of the group are at least Level 100. | Ich lasse euch erst passieren, wenn alle Mitglieder[ENTER]der Gruppe mindestens Level 100 besitzen. |
| _110_npcChat | Red Dragon Fortress | Rotdrachenfestung |
| _120_say | Would you like to enter the Red Dragon Fortress? | Möchtet ihr die Rotdrachenfestung betreten? |
| _130_select | Please enter | Eintreten |
| _140_select | Maybe later | Vielleicht später |
| _150_say | Only the leader of the group can ask for admittance | Nur der Anführer der Gruppe kann Einlass erbeten. |
| _160_say | I estimate your courage, but without group[ENTER]you cannot come in here.[ENTER]Create a strong group and speak[ENTER]me as a group leader in. | Ich schätze deinen Mut, doch ohne Gruppe[ENTER]kommst du hier nicht hinein.[ENTER]Bilde eine starke Gruppe und sprich mich[ENTER]als Gruppenanführer an. |
| _170_notice | At the end of the time the group from the [ENTER]fortress is tele-put up. | Nach Ablauf der Zeit wird die Gruppe aus der[ENTER]Festung teleportiert. |
| _180_notice | Remaining time: %d Minute(n) | Verbleibende Zeit: %d Minute(n) |
| _190_notice | Your time has expired. At ten seconds you are tele-put up [ENTER]teleports before the fortress gates. | Eure Zeit ist abgelaufen. In zehn Sekunden werdet ihr[ENTER]vor die Tore der Festung teleportiert. |
| _200_notice | At ten seconds the group from the [ENTER]Red Dragon Fortress is tele-put up. | In zehn Sekunden wird die Gruppe aus der[ENTER]Rotdrachenfestung teleportiert. |
| _210_npcChat | Maw of the Am-heh arouse | Schlund des Am-heh erwecken |
| _220_say | Only the leader may the Maw of the Am-heh [ENTER]arouse! | Nur der Anführer darf den Schlund des Am-heh[ENTER]erwecken! |
| _230_say | The Maw of the Am-hehwas aroused. Now nobody more comes in [ENTER]- or out. | Der Schlund des Am-heh wurde erweckt. Nun kommt[ENTER]niemand mehr hinein – oder hinaus. |
| _240_say | The gates of the Red Dragon Fortress shut for [ENTER]one hour. | Die Tore der Rotdrachenfestung schließen sich für[ENTER]eine Stunde. |
| _250_notice | Remaining time: 60 minutes(n) | Verbleibende Zeit: 60 Minute(n) |
| _260_say | Task: Venture into the Demon's Ring [ENTE] and emerge the victor. | Aufgabe: Wagt euch in den Ring der Dämonen[ENTER]und geht als Sieger hervor. |
| _270_say | All demons were not defeated yet. | Noch sind nicht alle Dämonen besiegt. |
| _280_sayTitle | Remaining: | Verbleibend: |
| _290_say | Task: Find the Golden Cog Wheel and use it to[ENTER]trigger the hidden mechanism in the [ENTER]Isfet Stele. | Aufgabe: Findet das Goldene Zahnrad und löst damit[ENTER]den verborgenen Mechanismus in der[ENTER]Stele der Isfet aus. |
| _310_say | The mechanism in the Stele Isfet can only[ENTER]with the gold Cog Wheel are released. Return [ENTER]if the task was fulfilled. | Der Mechanismus der Stele der Isfet lässt sich nur[ENTER]mit dem Goldenen Zahnrad auslösen. Kehrt zurück,[ENTER]sobald die Aufgabe erfüllt ist. |
| _320_notice | Task: Defeat Ignitor, Guardian of the Ember. | Aufgabe: Besiegt Ignator, den Wächter der Glut. |
| _330_say | Ignator was not defeated yet. Strengt to you in [ENTER]or will conceive from his eternal damnation [ENTER]. Returns if the task became full [ENTER]. | Ignator ist noch nicht besiegt.[ENTER]Strengt euch an, sonst trifft euch seine ewige[ENTER]Verdammnis. Kehrt zurück, sobald die Aufgabe[ENTER]erfüllt ist. |
| _350_say | Task: Search for the Maat Stones and[ENTER]place them on the seven Isfet Steles[ENTER]in the correct order. | Aufgabe: Sucht die Steine der Maat und setzt sie[ENTER]in der richtigen Reihenfolge auf die sieben[ENTER]Stelen der Isfet. |
| _360_say | If you turn the Maat Stones on the wrong [ENTER]Stele in, he breaks. | Setzt ihr einen Stein der Maat in die falsche[ENTER]Stele ein, zerbricht er. |
| _370_say | Psychotics is human! Therefore, chooses wise to solve the [ENTER]puzzle. Returns if the task [ENTER]was fulfilled. | Irren ist menschlich! Wählt daher weise, um das[ENTER]Rätsel zu lösen. Kehrt zurück, sobald die[ENTER]Aufgabe erfüllt ist. |
| _380_say | Task:Only those who shy not from the singing heat will,[ENTER]be able to defeat the Purgatory Fire Metin. | Aufgabe: Nur wer die sengende Hitze nicht scheut,[ENTER]kann den Metin des Fegefeuers bezwingen. |
| _400_say | Let the Purgatory Fire Metin become ash. [ENTER]returns if the task was fulfilled. | Lasst den Metin des Fegefeuers zu Asche werden.[ENTER]Kehrt zurück, sobald die Aufgabe erfüllt ist. |
| _420_notice | All demons were defeated. | Alle Dämonen wurden besiegt. |
| _430_notice | Visits the Maw of the in heh to open another [ENTER]to fate castle. | Sucht den Schlund des Am-heh auf, um ein weiteres[ENTER]Schicksalsschloss zu öffnen. |
| _440_notice | The Stele of the Isfet was destroyed. | Die Stele der Isfet wurde zerstört. |
| _450_say | This Golden Cog Whee lwas a forgery and was destroyed [ENTER]. If the original thinks. | Dieses Goldene Zahnrad war eine Fälschung und wurde[ENTER]zerstört. Findet das Original. |
| _460_notice | Ignator, guard of the glow, was destroyed. | Ignator, der Wächter der Glut, wurde besiegt. |
| _470_say | This was a wise choice. If the next [ENTER]Stele destroys now. | Das war eine weise Wahl. Zerstört nun die nächste[ENTER]Stele. |
| _480_say | This was a wise choice. If the next [ENTER]Stele destroys now. | Das war eine weise Wahl. Zerstört nun die nächste[ENTER]Stele. |
| _490_say | Wrong order. Besides, the Maat Stones was destroyed [ENTER]. | Falsche Reihenfolge. Außerdem wurde der Stein der[ENTER]Maat zerstört. |
| _500_say | This was a wise choice. If the next [ENTER]Stele destroys now. | Das war eine weise Wahl. Zerstört nun die nächste[ENTER]Stele. |
| _510_say | This was a wise choice. If the next [ENTER]Stele destroys now. | Das war eine weise Wahl. Zerstört nun die nächste[ENTER]Stele. |
| _520_say | This was a wise choice. If the next [ENTER]Stele destroys now. | Das war eine weise Wahl. Zerstört nun die nächste[ENTER]Stele. |
| _540_notice | The Metin of the purgatory has been destroyed. | Der Metin des Fegefeuers wurde zerstört. |
| _550_notice | Razador was destroyed. | Razador wurde besiegt. |
| _560_notice | All fighters are teleported up at one minute from the [ENTER]Blazing Purgatory. | Alle Kämpfer werden in einer Minute aus dem[ENTER]lodernden Fegefeuer teleportiert. |
| _570_notice | To go by the Maw of the Ame-heh, your leader at least Level 104 must possess [ENTER]. | Um den Schlund des Am-heh zu durchschreiten, muss[ENTER]euer Anführer mindestens Level 104 sein. |
| _580_notice | Your strength is not sufficient yet to go by the [ENTER] Maw of the Ame-heh. Return, as long as [ENTER]you has reached at least Level 104. | Deine Stärke reicht noch nicht aus, um den[ENTER]Schlund des Am-heh zu durchschreiten. Komm wieder,[ENTER]sobald du mindestens Level 104 erreicht hast. |
| _590_say | You have stayed longer than five minutes before the gates of the [ENTER]Red Dragon Fortressand now cannot stamp in [ENTER]more. | Du hast dich länger als fünf Minuten vor den Toren[ENTER]der Rotdrachenfestung aufgehalten und kannst[ENTER]nicht mehr eintreten. |
| _600_say | The waiting period for the reentry in the [ENTER]Red Dragon Fortress and has not run off yet. | Die Wartezeit für den Wiedereintritt in die[ENTER]Rotdrachenfestung ist noch nicht vorbei. |
| _610_say | Attention! To enter into the Red Dragon Fortress, [ENTER]needs every member of the group a [ENTER]access pass. The following players carry at present [ENTER]NOBODY on themselves: | Achtung! Um die Rotdrachenfestung zu betreten,[ENTER]braucht jedes Mitglied der Gruppe einen[ENTER]Passierschein. Folgende Spieler haben derzeit[ENTER]KEINEN bei sich: |
| _630_say | Attention! To enter into the  Red Dragon Fortress, [ENTER]must have reached every member of the group Level 100 [ENTER]. The following players have reached at present [ENTER]NOT the Level: | Achtung! Um die Rotdrachenfestung zu betreten,[ENTER]muss jedes Gruppenmitglied Level 100 erreicht[ENTER]haben. Folgende Spieler haben derzeit[ENTER]NICHT das Level: |

## `[F-05a]` — Passwörter mit Argon2id

Stand 25.12.2026 · Claude Opus 5.5 (Unteragent) · nur `[F-05a]` (Server + Datenbank; **nicht** Registrierung im Client `[F-05b]`, nicht Website, nicht `[F-02]`). Entscheidung Projektinhaber 25.12.2026 21:54: „Setze die Passwort-Speicherung um, da auf dem Dev Server ja zuerst nicht viele Konten existieren. Gelten die Anpassungen dann direkt für neu erstellte Konten?“ Grundlage: Vorschlag `[3b-03]`, `Documents/db.md` Abschnitt 4.
- **Branch-Prüfung:** nur `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`). Kein Client-Code (Protokoll unverändert).
- **Commits:** `src@193fc96` (Server-Code, 12 Dateien), `srv@a972d6e` (Schema, Migration, 5 neue `game.txt`-Zeilen, `sql/Readme.txt`), Doku.

### Bestand vorher (`ki` bis `src@991a5c3`)
- **Login:** `CInputAuth::Login` kopierte das Passwort (`src:src/game/input_auth.cpp` Z. 171), maskierte es (Z. 214) und schickte es im SQL-Text: `SELECT PASSWORD('<pw>'),password,social_id,… FROM account WHERE login='…'` (Z. 242). `DBManager::AnalyzeReturnQuery` (`db.cpp` Z. 249 ff.) verglich beide Spalten mit `strcmp` (Z. 375) und legte das Klartext-Passwort in `TAccountTable.passwd` der Auth-Verbindung ab (Z. 426). Zweig `CHANNEL_SERVICE_LOGIN` (Login mit `[`, Z. 225: `SELECT '<pw>',password …` = Klartextvergleich) war unerreichbar – `FN_IS_VALID_LOGIN_STRING` lässt `[` nie zu.
- **Folgen:** doppeltes SHA1 ohne Salz; Klartext im General-/Slow-Query-Log, in der Prozessliste und in `AsyncSQL`-Fehlerzeilen (`syserr`, Abfragetext vollständig); `PASSWORD()` fehlt in MySQL 8.
- **Weitere Stellen (nur dokumentiert, nicht geändert):** `db`: `CreateAccountTableFromRes` (`src:src/db/ClientManagerLogin.cpp` Z. 208–240, `strcmp` gegen `account.password`) wird nie erreicht (`QID_LOGIN` nur mit `account_index ≥ 1`); `db` setzt `passwd` der Kerne fest auf `"TEMP"` (`ClientManager.cpp` Z. 1337/1863), Kerne senden es in `GD::LOGOUT`/`PLAYER_CREATE` weiter (`desc.cpp` Z. 135, `input_login.cpp` Z. 447) – kein echtes Passwort. Lager-Passwort `player.safebox.password` (Klartext, eigener Vergleich in `db`) und Charakter-Löschcode (letzte 7 Ziffern von `social_id`, erscheint im Kern-`syslog` bei `PlayerDelete`, `input_login.cpp` Z. 472) → `db.md` Abschnitt 4. Keine GM-/Admin-Befehle legen Konten an; `install.py` legt keine Konten an; `srv:sql/account.sql` enthält eine Zeile `admin` mit Altformat-Hash. `log.loginlog`/`loginlog2` enthalten kein Passwort.
- **Client:** sendet `CG::LOGIN3` mit `pwd[PASS_MAX_NUM + 1]`, `PASS_MAX_NUM = 16` (`cl-src:src/UserInterface/AccountConnector.cpp` Z. 126–133, `Packet.h` Z. 442), Eingabefeld `PW_LIMIT_COUNT = 16` (`cl:assets/uiscript/uiscript/loginwindow.py` Z. 16) – Server `PASSWD_MAX_LEN = 16`, unverändert.

### Umsetzung
- **Hash:** libsodium (vendor 1.0.23) `crypto_pwhash_str_alg(…, crypto_pwhash_ALG_ARGON2ID13)`, `crypto_pwhash_str_verify`, `crypto_pwhash_str_needs_rehash`. Standard **opslimit 2, memlimit 64 MiB** (= `INTERACTIVE`, Empfehlung von libsodium für interaktive Logins; String `$argon2id$v=19$m=65536,t=2,p=1$…`, 97 Zeichen). Gemessen hier (2 Kerne): t=2/64 MiB 61–71 ms, t=1/64 MiB 42–45 ms, t=2/19 MiB 15 ms, t=4/64 MiB 111–120 ms.
- **`src:src/common/password_hash.h`** (neu, ohne Zustand, thread-sicher; auch vom Werkzeug genutzt): Formaterkennung (`$argon2id$`, `$argon2i$`, `*`+40 Hex), eigene SHA-1 (libsodium hat keine) für `PASSWORD()` = `*`+HEX(SHA1(SHA1(pw))), Vergleich `sodium_memcmp`, `Verify()` → OK / OK_REHASH / WRONG / UNSUPPORTED; alle Zwischenpuffer `sodium_memzero`.
- **`src:src/game/input_auth.cpp`** `Login` (Z. 133 ff.): Abfrage nur `SELECT password,social_id,id,status,… FROM account WHERE login='…'` (Z. 231); Gegendruck vor der Abfrage: Warteschlange voll → `FULL` (Z. 205); Passwortfeld im Eingangspuffer wird am Ende des Handlers gelöscht (Z. 143); toter `CHANNEL_SERVICE_LOGIN`-Zweig und `Login_IsInChannelService` entfernt.
- **`src:src/game/db.cpp`** `QID_AUTH_LOGIN` (Z. 404 ff.): legt `SAuthPasswordJob` an (Hash, Passwort, Kontodaten, Login-Schlüssel, Adresse), `FreeAuthLoginInfo` löscht die Paketkopie (Z. 247), `authpw::Submit` (Z. 493; Warteschlange voll / Grenze je IP → `FULL`). `FinishAuthLogin` (Z. 298, Hauptthread): Upgrade-`UPDATE account SET password='<neu>' WHERE id=… AND password='<alt>'` (Z. 313, auch wenn der Client schon getrennt hat), falsches Passwort → `RecordLoginFailure` mit der gespeicherten Adresse (zählt auch nach Trennung) + `WRONGPWD`, unbekanntes Format → `syserr` + `WRONGPWD`, danach unverändert `NOTAVAIL`/`ALREADY`/Status/`BLKLOGIN`/Erfolg; `r.passwd` bleibt leer. `CheckAccountPasswordColumn` (Z. 258): Spaltenbreite aus `information_schema`; < 127 → kein Upgrade + `syserr`. `ProcessAuthPasswordResults` am Ende von `DBManager::Process` (Z. 148).
- **`src:src/game/auth_password.h/.cpp`** (neu): Worker-Pool (`std::thread`, Mutex/Condition-Variable), Eingangs-/Ausgangswarteschlange, Zähler je Adresse (nur Hauptthread), Benachrichtigung über `thecore_wakeup_signal` (Atomic wie `CAsyncSQL::SetResultNotify`); `Start`/`Stop` in `main.cpp` (Z. 328/345: Start nach dem Weck-Socket, Stopp vor dem SQL-Leeren und vor `destroy()`; nicht gestartete Worker → Auth beendet sich mit Meldung). Schlüssel (`config.cpp` Z. 665/1256, beide Durchläufe): `AUTH_PASSWORD_OPSLIMIT` 2 (1–10), `AUTH_PASSWORD_MEMLIMIT_MB` 64 (8–1024), `AUTH_PASSWORD_THREADS` 2 (1–16; mehr als CPU-Kerne → `syserr`-Hinweis), `AUTH_PASSWORD_QUEUE` 256 (1–4096), `AUTH_PASSWORD_PER_IP` 4 (0 = aus, bis 64; `CONNECT_LIMIT_EXEMPT_IP`/`PROXY_IP` ausgenommen). Außerhalb der Grenzen → Grenzwert + `syserr`, keine Zahl → Standard + `syserr`. `static_assert` Feldgrößen = `length.h`.
- **`src:src/libsql/AsyncSQL.cpp`** `QueryForLog` (Z. 244): Werte nach `password=` in Fehler-, Langsam-, `QUERY_FLUSH`- und „not written“-Zeilen als `***`.
- **Werkzeug `pwhash`** (`src:src/pwhash/main.cpp`, Target in `src/CMakeLists.txt`, Warnstufe wie die eigenen Targets): Hash, `--sql <login> [--delete-code …]` (INSERT), `--update <login>`, `--verify`, `--opslimit`/`--memlimit-mb`; Passwort ohne Echo (zweimal) bzw. aus stdin, nie als Argument; prüft Länge 1–16, Login `a–z0–9` 2–30, Hinweis bei < 8 Zeichen/Nicht-ASCII. Python-Weg verworfen: eine libsodium-Bindung ist auf dem Zielsystem nicht sicher vorhanden; das Werkzeug wird mit dem Server gebaut (FreeBSD/Windows-CI).
- **`m2dev-server`:** `sql/account.sql` Spalte `password varchar(255) CHARACTER SET ascii COLLATE ascii_bin` (Z. 28); **`sql/migration/f05a_account_password_argon2id.sql`** (neu, idempotent, Backup-Hinweis, Kontrollabfrage nur mit Anzahlen); `share/conf/game.txt` 5 neue Zeilen `AUTH_PASSWORD_*` (angehängt); `sql/Readme.txt` Abschnitt 4 (Konten mit `pwhash` anlegen).
- **Neue Konten:** gelten sofort mit Argon2id, wenn sie mit `pwhash` (oder später Website/Client-Registrierung im gleichen Format) angelegt werden. Konten, die weiter mit `PASSWORD()` angelegt werden, funktionieren und werden beim ersten Login umgestellt.

### Tests (Testwerkzeug `/tmp/f05a/t05a.py`, eigene Konten `f05*`, eigene Testpasswörter; MariaDB 10.11 Testdatenbank)
- **Altformat lokal = MariaDB:** eigene SHA-1 gegen FIPS-Testvektoren (inkl. 1 Mio. × `a`) und `PASSWORD()` der Testdatenbank für 68 Passwörter (Länge 1–64, Sonderzeichen, Blockgrenzen 55/56/64) – 0 Abweichungen.
- **Ohne Migration** (Spalte `varchar(45)`): Startmeldung „too narrow (width 45, need 127)“, Altformat-Login OK, **kein** Upgrade (Hash bleibt Altformat), zweiter Login OK, falsches Passwort `WRONGPWD`.
- **Migration** zweimal ausgeführt (idempotent) → `varchar(255) ascii ascii_bin`, Startmeldung „width 255 – old hashes are upgraded“.
- **Release 26/26:** Altformat-Login → Hash in der DB `$argon2id$` m=65536,t=2 → zweiter Login mit Argon2id OK, Hash danach unverändert; falsches Passwort Argon2id und Altformat → `WRONGPWD`, Altformat bleibt nach Fehlversuch; **neues Konto mit `pwhash --sql`** → Login OK, falsche Groß-/Kleinschreibung `WRONGPWD`; `$argon2i$`-Konto OK + auf Argon2id umgestellt; Argon2id t=1/16 MiB → OK + `needs_rehash` auf t=2/64 MiB; unbekanntes Format → `WRONGPWD` + `syserr`; unbekannter Login `NOID`; Status `BLOCK` mit richtigem Passwort → `BLOCK`, mit falschem → `WRONGPWD` (Status wird nicht verraten); 16-Zeichen-Passwort mit `'`, `\`, `"` und Leerzeichen über `pwhash --update` → OK; **Trennung während der Prüfung** (12 ms nach dem Senden): richtiges Passwort → „client gone“, Hash trotzdem umgestellt, kein Absturz; falsches Passwort → als Fehlversuch gezählt; 10 Fehlversuche (davon 5 mit Trennung) → 11. Versuch `BLOCK`, andere Adresse frei; Grenze je IP: 10 gleichzeitige Logins einer Adresse → 4+ OK, Rest `FULL`, danach normaler Login dieser Adresse OK (`FULL` zählt nicht).
- **Last (Release, 2 Kerne, 2 Worker):** 200 gleichzeitige Logins (50 Quelladressen) **200/200 OK in 6,7 s** (≈ 30/s), Antwortzeit p50 3,3 s, p95 6,2 s, max 6,5 s (Warteschlange); währenddessen Kern 1 `STATE_CHECKER` p50 0,7 ms / max 6,2 ms, Auth-Schlüsseltausch neuer Verbindungen p50 0,7 ms / max 31,6 ms (Hauptschleife bleibt frei). `AUTH_PASSWORD_QUEUE: 16` (nur Laufzeit-`CONFIG`): 100 gleichzeitig → 43 OK, 57 `FULL`. `AUTH_PASSWORD_THREADS: 99` → auf 16 begrenzt + `syserr`; mit 16 Workern auf 2 Kernen wartete der Schlüsseltausch bis 1,4 s → Hinweis bei mehr Workern als Kernen ergänzt. Ungültiger Wert `abc` → Standard + `syserr`.
- **Kein Klartext:** MariaDB-General-Log während aller Tests (vorübergehend eingeschaltet): in den 8.990 Zeilen der 21 Server-Verbindungen **0** Treffer für jedes der 17 Testpasswörter (auch maskierte Form), **0** × `PASSWORD(`; 505 Konto-Abfragen `SELECT password,social_id…`, 12 Upgrade-`UPDATE`s (enthalten nur Hashes). `syslog`/`syserr`/`stdout` von Auth, `db`, 3 Kernen: 0 Treffer für Testpasswörter, 0 × `$argon2id$`/`$argon2i$`.
- **ThreadSanitizer** (`/home/claude/build/server-tsan`): `t05a.py func` 26/26 und 60 gleichzeitige Logins 60/60 – **keine TSan-Meldung**.
- **Werkzeug:** Hash 97 Zeichen `m=65536,t=2,p=1`, `--verify` OK/FALSCH/Altformat OK, Login- und Längenprüfung, `--memlimit-mb 4` abgelehnt.
- **Regression Release:** `flow2b` (Kernwechsel/`view_equip` 426 ok; Zusatzteil `create` scheitert wie seit `[F-04a]` an der vorhandenen Testfigur), `actions.py` 65 („alive after 65 commands: True“), `t2d.py all` 51/51, `sw.py` 14/14 + `second2` 1/1, `dup.py` 13/13, `f04atest.py` 16/16 und `f04btest.py` 33/33 (Laufzeitkopie wie bei `[F-04b]` vorbereitet: Text-/`translate*.lua`-/`questlib.lua`-Dateien aus `srv:ki`, `LOCALE_LANGUAGES`/`LOCALE_DEFAULT_LANGUAGE`, **`WEEKEND_DAYS: sat sun`** – Freitagabend lief das echte Wochenend-Event –, Testquest mit dem neuen `qc`; ohne diese Vorbereitung scheitern beide an fehlenden Texten), `reg5.sh` on (`tload` 11/11, `tadmin.py all` 38/38, `t2d16` 51/51, `flow2b`, `actions` 65, Fuzzing handshake/auth/login/game: Server lebt) und off (`t2d.py all` 51/51), `fuzz.py` handshake/auth/login/game: Server lebt. Die Testkonten der Regression (Altformat) wurden dabei beim ersten Login auf Argon2id umgestellt und melden sich weiter an.
- **ASan/UBSan** (`/home/claude/build/server-asan`, Debug): `t05a.py func` **26/26** (Trennung 0,5 s nach dem Senden, weil Konto-Abfrage und Argon2id im Debug-/ASan-Build viel langsamer sind), 20 gleichzeitige Logins 20/20 (≈ 2,4 s je Prüfung im ASan-Build; Kern max 11,7 ms, Auth-Schlüsseltausch max 21,9 ms); Regression wie Release: `flow2b` (wie oben), `actions.py` 65, `t2d.py all` 51/51, `sw.py` 14/14 + `second2` 1/1, `dup.py` 13/13, `f04atest.py` 16/16, `f04btest.py` 33/33, `reg5.sh` on (`tload` 11/11, `tadmin` 38/38, `t2d16` 51/51, Fuzzing: Server lebt) und off (`t2d` 51/51), `fuzz.py` handshake/auth/login/game: Server lebt. **Keine** AddressSanitizer-/UBSan-Laufzeitfehler; LeakSanitizer meldet beim Beenden nur die bekannten Reste (`Cube_load`, `Blend_Item_load`, Login-Schlüssel `CreateLoginKey` – gleiche Funde schon in `[F-04b]`), nichts aus dem neuen Code. Ein erster ASan-Durchlauf scheiterte nur an der Testreihenfolge: nach einem abgebrochenen Lasttest (Client-Zeitlimit 30 s) rechneten die Worker noch die verwaisten Aufträge ab, `flow2b`/`actions` liefen in ihr 15-s-Zeitlimit (siehe Offene Punkte).
- **CI `ki`** (Lauf 51850419708, `src@193fc96`): FreeBSD clang und Windows MSVC grün, clang **0** Warnungen, MSVC **378** (Warnungsmenge ohne Zeilennummern identisch mit Lauf 51831289549); `pwhash` auf beiden gebaut (FreeBSD nur Basissystem-Bibliotheken).

### Offene Punkte
- ⚑ Einspielen: Migration (Backup vorher), `game` + `pwhash`, Start-Log prüfen, neue Konten nur noch mit `pwhash`, eigenes Passwort für `admin` (Pflichtliste TODO).
- `[F-05b]` Registrierung im Client; Website im gleichen Format; Altformat-Zweig nach einer Übergangsfrist entfernen (`[3b-03]` Punkt 6).
- Beobachtung: Aufträge von Clients, die vor Beginn der Prüfung getrennt haben, werden trotzdem gerechnet (Fehlversuch zählt, Hash wird umgestellt). Begrenzt durch `AUTH_PASSWORD_QUEUE`/`AUTH_PASSWORD_PER_IP`; eine spätere Verbesserung wäre, solche Aufträge zu überspringen (kein Orakel für Angreifer, weil keine Antwort kommt) – nicht umgesetzt.
- Lager-Passwort (`player.safebox.password`, Klartext) und Charakter-Löschcode im Kern-`syslog` (`input_login.cpp` Z. 472) – eigene Punkte, nur dokumentiert (`db.md` Abschnitt 4).
- Testumgebung: Laufzeitkopie (`game.txt`, Text-/`translate`-/`questlib.lua`-Dateien, Testquest-Objekte, Auth-`CONFIG`) wiederhergestellt; Testkonten `f05*` gelöscht, die vier Testkonten wieder mit ihren ursprünglichen (Altformat-)Hashes; Migration auf der Test-DB bleibt angewendet (alte und neue Programme laufen damit); General-Log aus, Test-MariaDB gestoppt.

## `[F-05b]` — Registrierung im Client

Stand 26.12.2026 · Claude Opus 5.5 (Unteragent) · nur `[F-05b]` (Server + Client; **nicht** die Website/den Mailer `[W-01]`, nicht das Lager-Passwort). Auftrag Projektinhaber 26.12.2026 20:04: „Füge die Registrierung im Client hinzu.“ – für die (getrennte) Website: „Account auf Website = Spieleaccount. Jede email Adresse darf nur 1x verwende werden, Accounts müssen vor der Nutzung per Mail bestätigt werden.“ Grundlage `[F-05a]` (Argon2id, Worker), `[2d-10]` (Login-Sperre), `[F-04a]` (Sprache).
- **Branch-Prüfung:** nur `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`).
- **Commits:** Server-Code `src@b9445f5` (18 Dateien, +857/−3) und `src@d745f93` (`pwhash --confirm` nur `type='verify'`); Schema/SQL `srv@7f10901` (Migration, `account.sql`, Readme Abschnitt 5), `srv@efb5b0f` (6 Zeilen `game.txt`), `srv@bcfe933` (Readme); Client `cl-src@2bb7df9`, `cl@fb14328d`; Doku (u. a. Vertrag `db.md` 4a früh: `src@107920a`/`srv@7540360`, Ergänzung `src@0cf6028`/`srv@db91078`).

### Bestand vorher
- Konten nur von Hand (`pwhash --sql`, `[F-05a]`). `account.email` `varchar(64) NOT NULL DEFAULT ''` ohne Index, von keinem Server-Code gelesen/geschrieben; `status` `varchar(8)` (`OK`, `BLOCK`, …), jeder Wert ≠ `OK` geht nach richtigem Passwort als Login-Fehler an den Client (`db.cpp` `FinishAuthLogin`). `social_id` leer = Charaktere nie löschbar (`ClientManagerPlayer.cpp` Z. 1004 vergleicht die letzten 7 Ziffern).
- Auth-Verbindung: `PHASE_HANDSHAKE` (`CInputHandshake`, unbekannte Header nur `syserr`) → Schlüsseltausch → `PHASE_AUTH` (`CInputAuth`, nur `PONG`/`LOGIN3`). Paketgrößen: `CPacketInfoCG` (Mindestlänge je Header), vor dem Login höchstens 1024 Byte (`NETGUARD_MAX_PREAUTH_PACKET_LEN`).

### Entwurf und Entscheidungen
- **Pakete:** `CG::ACCOUNT_REGISTER` `0x010D` (125 Byte, Felder NUL-terminiert, inkl. Sprache für die Mail), `GC::ACCOUNT_REGISTER_RESULT` `0x010E` (9 Byte: Ergebniscode + Löschcode). Nur in `CInputAuth` registriert → erst nach dem Schlüsseltausch, verschlüsselt. Ergebniscodes statt Freitext (Texte im Client).
- **Regeln** `src:src/common/account_rules.h` (auch Client `uiregister.py`, Website): Login 4–16 `a-z0-9` (bisherige Login-Prüfung erlaubt 2–30; für **neue** Konten bewusst 4–16, kurze Namen sind leicht zu erraten, 16 passt ins Login-Feld des Clients mit 19); Passwort **8–16** druckbares ASCII mit Buchstabe + Ziffer, ohne Login-Namen – Obergrenze 16 wegen `CG::LOGIN3`/`PASSWD_MAX_LEN` (längere Passwörter = Protokolländerung für Login **und** Registrierung in Client und Server); E-Mail trim + klein, 6–64, Syntax wie `db.md` 4a (nur ASCII, Spalte `ascii`).
- **Bestätigungsstatus:** `account.status = 'UNCONF'` (passt in `varchar(8)`, nutzt den vorhandenen Weg „Status ≠ OK → Login-Fehler“). Gesperrte Konten werden beim Bestätigen nicht entsperrt (`WHERE status='UNCONF'`). Schalter `REGISTER_EMAIL_CONFIRM` (Standard 1; 0 = neue Konten `OK`, `UNCONF` darf sich anmelden).
- **Token:** Der Server erzeugt **keinen** Token; er legt nur eine Zeile `account_mail_queue` (`type='verify'`) an. Der Mailer der Website erzeugt den Token (32 Zufallsbytes, 64 Hex) beim Versand und speichert nur SHA-256 in `account_verification` (24 h) – der Klartext existiert nur im Mailer-Speicher und in der Mail. (Alternative „Klartext in der Warteschlange bis zum Versand“ verworfen: Datenbank-Lesezugriff hätte dann für offene Mails gereicht.) Vertrag vollständig in `db.md` Abschnitt 4a.
- **Auskunft:** „Name vergeben“/„E-Mail vergeben“ werden gemeldet (Benutzbarkeit; Name verrät nichts Neues, weil der Login schon `NOID` meldet); begrenzt durch Rate-Limits; Alternative ohne Auskunft dokumentiert, nicht umgesetzt.
- **Rate-Limits** (neue Schlüssel, nur Speicher): `REGISTER_IP_ATTEMPTS` 10 je `REGISTER_IP_WINDOW` 600 s (alle Anfragen), `REGISTER_IP_ACCOUNTS` 3 neue Konten je Adresse in 24 h, `REGISTER_GLOBAL_PER_MINUTE` 30 gültige Anfragen gesamt, dazu Login-Sperre der Adresse (`[2d-10]`) und die Argon2id-Grenzen (`AUTH_PASSWORD_QUEUE`/`_PER_IP`, `[F-05a]`); `REGISTER_ENABLE` zum Abschalten.
- **Löschcode:** zufällig 7 Ziffern (`randombytes_uniform`) in `social_id`, im Ergebnis-Paket einmal an den Client.

### Umsetzung (Server)
- **`src:src/game/account_register.cpp/.h`** (neu): `HandleRequest` (Z. 233; eine Registrierung je Verbindung `DESC::IsRegisterUsed`, Schalter, Rate-Limits, Prüfung, Reservierung von Login/E-Mail gegen gleichzeitige Anfragen, Gegendruck wie der Login), `QID_REGISTER_CHECK` `SELECT login, email FROM account WHERE login=… OR email=…` (Z. 168) → `OnCheckResult` (Z. 368, Client weg → kein Hash) → Argon2id im Worker → `OnHashDone` (Z. 432, Client weg → kein Konto; `INSERT INTO account SET … password='…' …` Z. 467, Form `password='…'` wegen der Log-Maskierung) → `OnInsertResult` (Z. 472; 1062 → erneute Prüfung für die genaue Antwort; Erfolg → `INSERT INTO account_mail_queue …` Z. 498, Zähler „Konten je Adresse“). `ParseConfigToken` (Z. 182), `LogConfig` (Z. 221, Grenzen + Start-Log). `static_assert` für Feldgrößen und Wire-Größen 125/9.
- **`src:src/game/auth_password.h/.cpp`:** Job-Felder `bRegister`, `dwHandle`, `szEmail`, `szLanguage` (Z. 42 ff.); Worker hasht bei `bRegister` nur (Z. 76). **`db.cpp`:** `ProcessAuthPasswordResults` verteilt an `accreg::OnHashDone` (Z. 298), `QID_REGISTER_CHECK`/`INSERT` (Z. 521/525), `FinishAuthLogin` lässt `UNCONF` nur bei `REGISTER_EMAIL_CONFIRM: 0` durch (Z. 364). **`input_auth.cpp`** Handler (Z. 131), **`packet_info.cpp`** Z. 96, **`packet_structs.h`** Z. 239 ff., **`common/packet_headers.h`** Z. 57/161, **`common/length.h`** `EMAIL_MAX_LEN`, **`desc.h`** Z. 189, **`config.cpp`** Z. 670/1265 (beide Durchläufe), **`main.cpp`** Z. 337.
- **`pwhash --confirm <login>`** (`src:src/pwhash/main.cpp` Z. 283): gibt die zwei SQL-Zeilen zum Bestätigen aus (Status `UNCONF` → `OK`, offene `verify`-Mails `cancelled`), kein Passwort.
- **`m2dev-server`:** `sql/migration/f05b_account_registration.sql` (neu, idempotent: E-Mail `NULL` statt leer, trim/klein, Doppelte → `NULL` außer kleinster `id`, jeder geänderte Wert in `account_email_f05b_backup`, eindeutiger Index `email`, Tabellen `account_mail_queue`/`account_verification` mit Fremdschlüssel `ON DELETE CASCADE`), `sql/account.sql` (Schema + Beispielzeilen `email` `NULL`), `share/conf/game.txt` (6 Zeilen `REGISTER_*` angehängt), `sql/Readme.txt` Abschnitt 5.
- **Client:** siehe `cl-src`-DONE „`cl:[F-05b]` — Registrierung im Login-Fenster“ (Knopf, Fenster, Vorprüfung, `CAccountConnector::ConnectForRegister`, 26 Texte in 17 Sätzen, Login-Fehler `UNCONF`).
- **Nachtrag Website (`[W-01]`, parallel):** Die Website legt in `account_mail_queue` zusätzlich `pwreset`, `email_change`, `email_notice` an (Tokens in eigener Tabelle `web_tokens`). Der Server legt nur `verify` an und liest/löscht keine Zeilen; `type` ist `varchar(16)` ohne Liste – verträglich. `pwhash --confirm` storniert seitdem nur `verify`-Zeilen (`src@d745f93`); `db.md` 4a ergänzt.

### Tests (Testwerkzeug `/tmp/f05b/t05b.py`, eigene Konten `f5b*`, eigene Testpasswörter; MariaDB 10.11 Testdatenbank, Migration vorher an einer Kopie mit unsauberen Daten geprüft)
- **Migration** an einer Kopie mit Großbuchstaben, Rand-Leerzeichen, Leerwert und zwei Doppelten: zweimal ausgeführt, Ergebnis gleich (2 Adressen, 4 `NULL`, 6 gesicherte Werte `normalized`/`duplicate`), Index angelegt; danach auf der Testdatenbank (4 Konten, alle `email` leer → `NULL`, Status unverändert `OK`). `account.sql` frisch importiert: fehlerfrei.
- **Regeln:** C++ (`account_rules.h`) und Python (`uiregister.py`) gegen dieselben 39 Fälle – 0 Abweichungen.
- **Release `t05b.py all` 47/47** (+ `global` 1/1, `fuzz` 2/2): Registrierung OK (Status `UNCONF`, E-Mail trim/klein, `social_id` = gemeldeter Code, `$argon2id$`, Warteschlange `verify`/`pending`, kein Token vom Server); Name doppelt (andere Schreibweise), E-Mail doppelt (andere Schreibweise), Name eines alten Kontos; 12 ungültige Eingaben (Login zu kurz/lang/`_`/`'`, Passwort zu kurz/ohne Ziffer/ohne Buchstabe/enthält Login, E-Mail ohne `@`, ohne TLD, mit `'`, `..`), Byte `0xE4` im Passwort, Felder ohne NUL; Login vor Bestätigung `UNCONF`, falsches Passwort dabei `WRONGPWD` (Status nicht verraten); `pwhash --confirm` → `OK`, Mail `cancelled`, Login OK (auch Name groß geschrieben); zweite Registrierung auf derselben Verbindung → Verbindung zu, kein zweites Konto; Paket **vor dem Schlüsseltausch** (unverschlüsselt) → keine Antwort, kein Konto, `syserr` „Handshake phase does not handle packet 269“; Rahmen 60 < 125 → zu, Länge 2000 > 1024 → zu, Rahmen 145 (Rest) → OK; Trennung direkt nach dem Senden → kein Konto; Rate-Limits: 10 Anfragen/Adresse dann `RATE_LIMIT`, 3 Konten/Adresse dann `RATE_LIMIT`, Adresse mit Login-Sperre → `RATE_LIMIT`, global 30/min (34 Anfragen: 30 OK, 4 `RATE_LIMIT`); 6× gleichzeitig gleicher Name → 1 OK/5 `LOGIN_TAKEN`, 6× gleiche E-Mail → 1 OK/5 `EMAIL_TAKEN`; Fuzzing 300 Registrierungs-Rahmen (Zufallsinhalt, Zufallslänge bis 1100, Teil-NUL, zwei Pakete hintereinander): kein Rahmenfehler, kein Konto, Server lebt.
- **Kein Klartext:** MariaDB-General-Log des Laufs (111.054 Zeilen, 38 `INSERT INTO account SET`, nur Hash): 0 Treffer für jedes Testpasswort; `syslog`/`syserr`/`stdout` von Auth, `db`, Kern 1: 0 Testpasswörter, 0 × `$argon2`, keine Test-E-Mail-Adresse im Auth-`syslog`.
- **Regression Release:** `t05a.py func` 26/26, `flow2b` (Kernwechsel/`view_equip` 426 ok; Zusatzteil `create` scheitert wie seit `[F-04a]` an der vorhandenen Testfigur), `actions.py` 65 („alive after 65 commands“), `t2d.py all` 51/51, `sw.py` 14/14 + `second2` 1/1, `dup.py` 13/13, `f04atest.py` 16/16, `f04btest.py` 33/33 (Laufzeitkopie wie bei `[F-05a]` vorbereitet: Texte/`translate*.lua`/`questlib.lua` aus `srv:ki`, `LOCALE_LANGUAGES`, `WEEKEND_DAYS: tue` – Samstagabend lief sonst das echte Wochenend-Event –, Testquest mit dem neuen `qc`), `fuzz.py` handshake/auth/login/game: Server lebt, `reg5.sh` on (`tload` 11/11, `tadmin` 38/38, `t2d16` 51/51, `flow2b`, `actions`, Fuzzing: Server lebt) und off (`t2d` 51/51). `syserr`: nur erwartete Fuzzing-/Test-Meldungen, keine SQL-Fehler.
- **Server-CI `ki`** (Lauf 51996782381, `src@b9445f5`): FreeBSD clang und Windows MSVC grün, clang **0** Warnungen, MSVC-Warnungsmenge ohne Zeilennummern **identisch** mit Lauf 51850419708 (gleiche Anzahlen, bisher als 378 gezählt); Endstand mit `pwhash`-Nachtrag und Doku: Lauf 52007106713 (`src@f146f82`) ebenso grün, clang 0, MSVC-Menge identisch. **Client-CI** 51997413349 grün, nur die 2 Fremdwarnungen.
- **ASan/UBSan** (`/home/claude/build/server-asan`, Debug): `t05b.py all` **49/49** (zusätzlich Wettlauf mit der „Website“: Konto mit derselben E-Mail direkt per SQL angelegt, während Argon2id rechnet → Fehler 1062 → Antwort `EMAIL_TAKEN`, kein zweites Konto), `fuzz` 2/2, `global` 1/1 (im ASan-Build gleichzeitig gesendet: 30 OK, 4 `RATE_LIMIT`; nacheinander dauern 34 Anfragen dort über eine Minute, das gleitende Fenster lässt dann zu Recht mehr durch), `t05a.py func` 26/26; Regression wie Release: `flow2b` (wie oben), `actions` 65, `t2d` 51/51, `sw` 14/14 + `second2` 1/1, `dup` 13/13, `f04atest` 16/16, `f04btest` 33/33, Fuzzing: Server lebt, `reg5.sh` on (`tload` 11/11, `tadmin` 38/38, `t2d16` 51/51, Fuzzing) und off (`t2d` 51/51). **Keine** AddressSanitizer-/UBSan-Laufzeitfehler; LeakSanitizer meldet beim Beenden nur die bekannten Reste (`Cube_load`, `Blend_Item_load`, `CreateLoginKey`, `db`-Caches – wie `[F-05a]`), nichts aus dem neuen Code.
- **ThreadSanitizer** (`/home/claude/build/server-tsan`): `t05b.py` (Funktion, Rate-Limits, 6× gleichzeitig Name/E-Mail, Wettlauf 1062, Logs) bestanden, `t05a.py func` 26/26, 60 gleichzeitige Logins 60/60 – **keine TSan-Meldung**. (Im TSan-Lauf brauchte der Auth-Schlüsseltausch während des 60er-Schubs einmal 521 ms > Testgrenze 500 ms – Verlangsamung durch TSan, keine Meldung.)

### Offene Punkte
- ⚑ Einspielen: Migration (Backup vorher), `game`/`db`/`pwhash`, Client-Programm + Packs `root`/`uiscript`/`locale`, Sichttest unter Windows (Pflichtliste TODO).
- Website/Mailer `[W-01]` nach Vertrag `db.md` 4a (bis dahin `pwhash --confirm` oder `REGISTER_EMAIL_CONFIRM: 0`).
- Zähler der Rate-Limits liegen nur im Speicher der Auth (Neustart setzt zurück); bei mehreren Auth-Prozessen zählt jeder für sich.
- „E-Mail vergeben“ verrät die Existenz eines Kontos zu einer Adresse (bewusst, `db.md` 4a); Alternative mit Hinweis-Mail möglich.
- Bei einem Fehler 1062 (gleichzeitige Anlage über die Website) steht die MariaDB-Fehlermeldung mit dem doppelten Wert (ggf. E-Mail-Adresse) in `syserr`.
- Testumgebung: Laufzeitkopie (`game.txt`, Text-/`translate`-/`questlib.lua`-Dateien, Testquest-Objekte) wiederhergestellt, Laufzeit-Programme = Release-Build `ki`; Testkonten `f5b*`/`f05*` gelöscht, die vier Testkonten mit ihren ursprünglichen (Altformat-)Hashes, Login geprüft; Migration `f05b` bleibt auf der Test-DB angewendet (alte und neue Programme laufen damit); General-Log aus.

---

## `[G-01]`…`[G-06]` — Sicherheitsfixes aus dem Gesamtaudit

Stand 27.12.2026 · Claude Opus 5.5 (Unteragent) · Auftrag Projektinhaber 27.12.2026 03:40: „2. speedhack trennen wenn geloggt / 3. erst die Sicherheitfixes, anschließend Phase 2 des Designs starten“. Umgesetzt **nur** `[G-01]`, `[G-03]`, `[G-04]` (Trennen), `[G-05]` (+ Löschcode aus dem Log), `[G-06]` – nicht `[G-02]` (Entscheidung `REGISTER_ENABLE` offen, unverändert), nicht das Design. Grundlage `Documents/audit_gesamt_2026-12-27.md`. Je Befund eigene Commits.

| ID | Commits | Ursache | Lösung |
|---|---|---|---|
| `[G-01]` | `src@55cd04f`, `srv@a14200d` | `/safebox_change_password` ohne Zeit- und Versuchsgrenze (`cmd_general.cpp`), jede Eingabe eine DB-Abfrage → 200 Versuche in 3,3 s | Fehlversuchszähler **je Konto** im Kernprozess (`net_guard.cpp` `netguard::SecretLockRemaining`/`RecordSecretFailure`/`ClearSecretFailures`/`SecretAttemptWait`): Öffnen (`char.cpp` `ReqSafeboxLoad` → `IsSafeboxPasswordLocked`), Item-Mall (`cmd_general.cpp` `do_mall_password`) und Ändern zählen **gemeinsam** (gleiches Passwort); falsche Antworten der DB zählen in `input_db.cpp` (`SafeboxWrongPassword`, `SafeboxChangePasswordAnswer` → `SafeboxPasswordFailed`), richtige setzen zurück (`SafeboxLoad`, `MallLoad`, Ändern erfolgreich). Nach 5 Fehlern 10 min gesperrt (Meldung mit Minuten, `syserr` `NETGUARD: account N: safebox password locked …`, `hack_log` `SAFEBOX_PASSWORD_LOCK`); Ändern höchstens alle 10 s je Konto (`cmd_general.cpp` Z. 931 ff.) – begrenzt auch die Anfragen, die beim Sperrbeginn schon unterwegs sind. `db`: Vergleich ohne frühen Abbruch (`db/ClientManager.cpp` `SafeboxPasswordEquals`, Z. 604 ff.). |
| `[G-03]` | `src@973ad43`, `srv@469abbe` | Slash-Befehle gingen in `CInputMain::Chat` vor dem Chat-Zähler direkt an `interpret_command` → bis ~300 Befehle/s | Token-Bucket je Verbindung `DESC::ConsumeCommandBudget` (`desc.cpp` Z. 579 ff.), aufgerufen in `input_main.cpp` Z. 692 vor `interpret_command`; nur Spieler (`GetGMLevel() <= GM_PLAYER`), GMs ausgenommen; von Quests ausgelöste Befehle (`questlua_global.cpp` → `interpret_command`) laufen nicht über `CG::CHAT` und zählen nicht. Überschreitung: Befehl verworfen, einmal je Vorfall `syslog` `CMD_FLOOD: … dropping` + Hinweis an den Spieler, Zusammenfassung „N commands dropped“, Verbindung bleibt. |
| `[G-04]` | `src@50fed8e`, `srv@fba42a9` | Speedhack-Erkennung im Bewegungspaket schrieb nur `SPEEDHACK: …`, Trennung auskommentiert | Entscheidung Projektinhaber umgesetzt: beide Zweige (`SPEEDHACK: DETECTED`, `SPEEDHACK: slow timer`) zählen; nach 3 Treffern in 60 s `DelayedDisconnect(3)`, `syslog` `SPEEDHACK: disconnecting <name> (<art>, 3 detections within 60 s)`, `hack_log` `SPEEDHACK`/`SPEEDHACK_SLOW_TIMER` (`input_main.cpp` Z. 1617–1640, `desc.cpp` `CountSpeedHackDetection` Z. 622 ff.). Log und Schwellen der Erkennung unverändert. |
| `[G-05]` | `src@47b41fc`, `srv@c916978` | Löschcode ohne Fehlversuchsgrenze; eingegebener Code im `syslog` des Kerns, `social_id` (letzte 7 Ziffern = Löschcode) im `syslog` der `db` bei jedem Login | `input_login.cpp` `CharacterDelete` (Z. 472, 491 ff.): gesperrt → sofort „falscher Code“ ohne DB-Anfrage, höchstens eine Anfrage je Sekunde und Konto; `input_db.cpp` `PlayerDeleteFail` zählt jede abgelehnte Löschung (Z. 327 ff.), nach 5 in 10 min Sperre 10 min + Trennen (3 s) + `hack_log` `DELETE_CODE_LOCK`; Erfolg setzt zurück (`PlayerDeleteSuccess`). Log ohne Code (`input_login.cpp` Z. 472), `AUTH_LOGIN`-Zeile der `db` ohne `social_id` (`db/ClientManager.cpp` Z. 1900). |
| `[G-06]` | `cl@03144f7e` | `localeinfo.py` erwartet `REFINE_FAILURE_CAN_NOT_ATTACH0`/`…_NO_GOLD_SOCKET0` (wie das vorhandene `REFINE_FAILURE_NO_SOCKET0`), die Sprachdateien hießen ohne `0` – gleich wie die Funktionen: beim ersten Laden `NameError`, nach `LoadLocaleData` (Sprachwechsel) überschrieb der Text die Funktion → `TypeError` | In allen 17 `locale_game.txt` die beiden Schlüssel in `…0` umbenannt; die vorhandenen Übersetzungen bleiben (de/en u. a. „%s kann diesem Gegenstand nicht beigefügt werden.“ / „There is no Gold socket to include %s .“). `ae` hatte `…_CAN_NOT_ATTACH0` schon → 33 Zeilen. Kein Python geändert. |

### Neue Schlüssel (`srv:share/conf/game.txt`, nur angehängt; je Kern per `CONFIG` überschreibbar; fehlen sie, gelten dieselben Standardwerte)
| Schlüssel | Standard | Wirkung |
|---|---|---|
| `SAFEBOX_PASSWORD_FAIL_LIMIT` | 5 (0 = aus) | falsche Lager-/Mall-Passwörter je Konto bis zur Sperre |
| `SAFEBOX_PASSWORD_BLOCK_TIME` | 600 s | Sperre bzw. Vergessen nach dem letzten Fehler |
| `SAFEBOX_PASSWORD_CHANGE_INTERVAL` | 10 s (0 = aus) | Mindestabstand zweier `/safebox_change_password` je Konto |
| `COMMAND_RATE_LIMIT` / `COMMAND_RATE_BURST` | 10/s / 30 (0 = aus) | Slash-Befehle je Verbindung (Spieler) |
| `SPEEDHACK_DISCONNECT` | 1 | 1 = trennen, 0 = nur protokollieren (Verhalten vorher) |
| `SPEEDHACK_DISCONNECT_COUNT` / `_WINDOW` | 3 / 60 s | Treffer im Zeitfenster bis zur Trennung |
| `DELETE_CODE_FAIL_LIMIT` / `DELETE_CODE_BLOCK_TIME` | 5 (0 = aus) / 600 s | abgelehnte Löschungen je Konto bis zur Sperre / Sperrdauer |

Start-Log je Kern: `NETGUARD: command_rate 10/s burst 30 …`, `NETGUARD: speedhack disconnect 1 after 3 detections in 60s`, `NETGUARD: safebox password fail_limit 5 block 600s change_interval 10s …`, `NETGUARD: delete code fail_limit 5 block 600s …`. Neue Server-Texte (en + de, andere Sprachen fallen auf Englisch zurück): „[Storeroom] Too many wrong passwords. Try again in %d minutes.“, „[Storeroom] Please wait %d seconds before changing the password again.“, „You are sending commands too fast. Please wait a moment.“ (`check_placeholders.py --locale-string`: 0 Fehler).

### Bewusste Grenzen / Begründungen
- **Zähler je Konto im Kernprozess** (wie die Login-Sperre `[2d-10]` je Prozess): übersteht Neu-Anmelden und Kanalwechsel auf demselben Kern; auf mehreren Kernen hat jeder Kern einen eigenen Zähler (N Kerne → höchstens N × 5 Versuche je 10 min) – gegenüber vorher (unbegrenzt, ~300/s) ausreichend; Neustart eines Kerns setzt zurück.
- **Lager-Passwort Groß-/Kleinschreibung (Altverhalten, dokumentiert, nicht geändert):** Öffnen/Mall vergleicht exakt, Ändern ohne Groß-/Kleinschreibung (ASCII). Beides beibehalten, nur der Vergleich läuft jetzt ohne frühen Abbruch. Speicherung im Klartext bleibt `[G-11]`.
- **Löschcode:** jede abgelehnte Löschung zählt, auch z. B. Stufengrenze `PLAYER_DELETE_LEVEL_LIMIT` – eine solche Löschung kann durch Wiederholen nie gelingen, die Sperre blockiert nur weitere Löschversuche. Wegen der fehlenden Tabelle `player_deleted` (neuer Befund `[G-16]`, unten) schlägt derzeit **jede** Löschung fehl und zählt damit ebenfalls.
- **`[G-04]` Karenz:** Ein einzelner Treffer kann legitim sein: der Client-Zeitgeber ist bildbasiert (`CTimer::UseCustomTime`, 16/17 ms je Bild, `PythonApplication.cpp`) und holt nach einem Einfrieren erst im nächsten Bild auf – Bewegungen dieses Bildes tragen die alte Zeit (`slow timer` bei ≥ 30 s). Darum Trennung erst nach 3 Treffern in 60 s; ein manipulierter Zeitgeber trifft bei jedem Bewegungspaket. Reiten, Bewegungstempo, Skills, Polymorph, Rückstoß und Warps haben keinen Einfluss: die Prüfung vergleicht nur die Zeitangabe des Pakets mit der Serverzeit, nicht den Weg (Weg je Paket weiter über die Teleport-Prüfung 25/40 m).
- **`[G-04]` Bezugszeit (Befund, nicht geändert):** `DESC::m_dwClientTime` wird nirgends gesetzt (immer 0, `desc.cpp`). Die Toleranz `iServerDelta / 50` ist daher 2 % der **Laufzeit des Kerns** statt 2 % der Zeit seit dem letzten Zeitabgleich (Handshake/Ping alle `PING_EVENT_SECOND_CYCLE`): nach 1 h Laufzeit 72 s, nach 1 Tag ~29 min. Die Erkennung (und damit die Trennung) fasst deshalb nur kurz nach einem Kernstart bzw. bei sehr großen Zeitsprüngen. Korrektur (Bezug = Zeitstempel des letzten Pings, Mindesttoleranz ~1 s) ändert die Fehlalarm-Lage und betrifft auch die Combo-Prüfung (`CheckComboHack` nutzt dieselbe Bedingung) → als Folgepunkt `[G-04b]` im TODO, zusammen mit der Begehbarkeitsprüfung, vorher mit echten Clients messen.

### Tests (Linux, Release-Build `/home/claude/build/server` und ASan-Build, Test-MariaDB, Testclient; Skripte `/tmp/gfix/t/`, nicht im Repo)
- **`[G-01]`** (`g01.py`, 15/15): Audit-Nachstellung 200 × `/safebox_change_password` in ~4 s → `Com_select` +1…2 statt +200, 199 × „Please wait“, 1 × „falsch“; Fehler 2–4 im Abstand > 10 s ohne Sperre, Fehler 5 → „Try again in 10 minutes“, `syserr`-Zeile, `hack_log`; gesperrt: Ändern und `/mall_password` nur Sperrmeldung (keine DB-Antwort), nach Neu-Anmelden weiter gesperrt. Zweites Konto mit eigenem Lager: 2 falsche Mall-Passwörter, Ändern mit richtigem alten Passwort in anderer Schreibweise („Altregel“) → geändert, DB enthält das neue Passwort; danach 4 weitere Fehler ohne Sperre (Zähler zurückgesetzt), richtiges Mall-Passwort geht an die DB. Audit-Skript `sbpw.py`: „200 commands in 3,2 s, Com_select delta 2“ (vorher 200).
- **`[G-03]`** (`g03.py`, 7/7): Spieler 100 × `/dice` am Stück → 30 ausgeführt, 1 Hinweis, `CMD_FLOOD` im `syslog`, Verbindung bleibt; ~3 Befehle/s → 20/20; Stoß von 15 (wie `/cube r_info` beim Öffnen des Würfelfensters, höchstens ~12) → 15/15; GM 100 × `/dice` → 100/100.
- **`[G-04]`** (`g04.py`, 8/8; `g04off.py` 1/1): 25 normale Schritte → kein `SPEEDHACK`; ein Paket 40 s zu spät → `slow timer` protokolliert, **nicht** getrennt, danach normal weiter; 3 Pakete mit Uhr +600 s → 3 × `DETECTED`, `disconnecting … (SPEEDHACK, 3 detections within 60 s)`, Verbindung nach ~3 s zu, `hack_log`; GM beritten (30 m je Paket) und als Polymorph → kein `SPEEDHACK`. Mit `SPEEDHACK_DISCONNECT: 0` (nur Laufzeitkopie): 5 × `DETECTED`, nicht getrennt.
- **`[G-05]`** (`g05.py`, 17/17; Wegwerf-Charakter auf Platz 3, Test-DB mit vorübergehend angelegter `player_deleted`, siehe `[G-16]`): 4 falsche Codes (davon eine Doppelanfrage < 1 s → abgelehnt ohne DB-Abfrage) → richtiger Code löscht; neuer Charakter, 4 Fehler ohne Sperre (Zähler nach Erfolg zurückgesetzt), 5. Fehler → abgelehnt + Trennung, `syserr`, `hack_log`; nach Neuverbindung richtiger Code abgelehnt ohne DB-Abfrage, `syslog` „locked for … (wrong delete codes)“; **kein** eingegebener oder gespeicherter Löschcode und kein `social_id` in den `syslog`s von Kern 1/2, `db`, Auth.
- **`[G-06]`**: Schlüsselprüfung (`localeInfo.X` in `root/*.py` + `uiscript/uiscript/*.py` und Großnamen in `localeinfo.py`-Funktionen gegen alle 17 Sprachen, dazu Kollision Schlüssel = Funktionsname): vorher je Sprache 2 fehlend + 2 Kollisionen (`ae` 1 + 1), nachher 0 Kollisionen, `REFINE_*` nirgends mehr fehlend. Funktionstest: `localeinfo.py` ausführen, jede `locale_game.txt` wie `LoadLocaleData` in die Modul-Globalen laden, `REFINE_FAILURE_CAN_NOT_ATTACH/NO_GOLD_SOCKET/NO_SOCKET("X-Stein")` → alle 17 Sprachen liefern Text (vorher: `TypeError: 'str' object is not callable`).
- **Regression** (Release und ASan/UBSan, je komplette Reihe `/tmp/gfix/runall.sh`): `t05b.py all` Release 38 PASS bis zum Teil „race“, der mit `F05B_RACE_DELAY=0.6` an der Zeitannahme scheitert (Hash auf dem Testrechner jetzt schneller als 0,6 s – Testskript, Registrierung unverändert), einzeln mit 0,02/0,005 s 2/2, `global` 1/1, `fuzz` 2/2; ASan `t05b.py all` **47/47** (Verzögerung 0,02 s). `t05a.py func` Release 26/26, ASan 24/26 mit der Standard-Trennverzögerung 0,012 s (Log-Prüfung kommt vor dem langsameren ASan-Hash), mit `F05A_DC_DELAY=0.1` **26/26**. `flow2b.py` Kernwechsel ok (Zusatzteil `create` scheitert wie vorher an der vorhandenen Testfigur), `actions.py` 65 Befehle ohne Rahmenfehler, `t2d.py all` 51/51, `sw.py` 14+1, `dup.py` 13/13 (siehe unten), `f04atest.py` 16/16, `f04btest.py` 33/33, Fuzzing (handshake/auth/login/game) Server lebt, `reg5.sh` on (`tload` 11/11, `tadmin` 38/38, `t2d16` 51/51, `actions` 65, Fuzzing lebt) und off (`t2d` 51/51), `f07atest.py nachher` 9/21 wie im Vergleichslauf mit der alten `mob_proto` der Laufzeitkopie (21/21 nur mit aktueller `mob_proto`, DONE `[F-07]`; EXP-Code unverändert). `tadmin.py` in der Standardreihe ohne `ADMIN_PORT` wie bisher „Connection refused“ (läuft in `reg5 on`). ASan/UBSan: keine Fehlermeldung, nur die bekannten Exit-Reste (Cube/Blend 12,8 KB je Kern, `db` Login-Daten beim Beenden, `[4a-05]`/`[4a-18]`/`[4a-20]`). In allen `syslog`s der Regression **kein** `SPEEDHACK`/`CMD_FLOOD` außer den gezielten Testfällen (kein Fehlalarm bei Kernwechseln, 65 GM-Befehlen, Registrierungs-/Login-Fluten, Fuzzing, Nicht-GM-Tests `f04a`).
- **Testumgebung:** Das Konto `kitest` hatte seit der Nachstellung im Audit (27.12., erster Versuch `000000` traf das leere Lager-Passwort) das Lager-Passwort `999999` – dadurch scheiterte `dup.py` D12 (`/mall_password 000000`) im ersten Lauf; Test-DB auf den Stand vor dem Audit zurückgesetzt (leeres Passwort), danach 13/13. `g01.py`/`sbpw.py` raten seitdem keine Werte, die ein leeres Passwort treffen.
- **CI** (`gh workflow run build --ref ki`, Lauf `52050965754` = `src@47b41fc`): grün, FreeBSD clang 0 Warnungen, Windows MSVC 378 (243 × C4267, 64 × C4244, 49 × C4456, 22 × C4702 – unverändert zum Vorlauf). Client: nur `locale_game.txt` geändert → kein Client-CI; Python unverändert (pyflakes/py_compile entfallen).

### Weitere Befunde (nicht behoben, eigene IDs im TODO)
- **`[G-16]` NEU – Charakter löschen geht nie:** `[1e-01]` hat die Tabelle `player.player_deleted` entfernt, `db/ClientManagerPlayer.cpp` Z. 1087–1092 (`__RESULT_PLAYER_DELETE`) kopiert den Charakter aber vor dem Löschen per `INSERT INTO player%s_deleted SELECT * FROM player%s …` (dynamischer Tabellenname, bei der Suche in `[1e-01]` nicht erkannt) → `syserr` „Table 'player.player_deleted' doesn't exist“, Spieler bekommt „falscher Code“. Gefunden beim `[G-05]`-Test.
- **`[G-17]` NEU – Client:** `MONETARY_UNIT_JUN` fehlt in allen 17 `locale_game.txt`, benutzt in `cl:assets/root/localeinfo.py` Z. 389 (`NumberToSecondaryCoinString`, Aufruf `uitooltip.py` Z. 1754) → `NameError` beim Tooltip eines Gegenstands mit Zweitwährungspreis. Bekannt und unverändert: `LOGIN_FAILURE_TIMEOUT`, `TOOLTIP_NEXT_SKILL_LEVEL_3`, `ae`-Lücken (`[G-07]`; `REFINE_FAILURE_CAN_NOT_ATTACH` dort ist mit `[G-06]` erledigt).

### ⚑ Projektinhaber
Einspielen: neue `game` (alle Kerne + Auth) **und** `db` aus demselben Build; `share/conf/game.txt` (10 neue Zeilen, siehe Tabelle) und `share/locale/english/locale_string.txt` + `locale_string_de.txt` (3 neue Texte) aus `srv@c916978`; Client: Pack `locale` neu bauen (`cl@03144f7e`). Kein DB-Skript, kein Protokollwechsel. Prüfen unter Windows: Lager öffnen/Passwort ändern wie gewohnt; 5 × falsches Lager-Passwort → Sperrmeldung; Metinstein auf unpassenden Gegenstand ziehen → Chat-Meldung statt Fehler in `syserr.txt`. Nach den ersten Live-Tagen `syslog` auf `CMD_FLOOD` und `SPEEDHACK:` prüfen (Fehlalarme melden; Rückfall `SPEEDHACK_DISCONNECT: 0` bzw. höhere `COMMAND_RATE_*`).

---

## `[G-16]` — Charakter löschen (Archivtabelle `player_deleted`)

Stand 27.12.2026 · Claude (Unteragent) · Entscheidung Projektinhaber 27.12.2026 11:58: „G-16 Variante A“ (Tabelle wieder anlegen, gelöschte Charaktere bleiben archiviert).

**Commits:** `src@e1a7cd1` (Code), `srv` (SQL, Commit „[G-16] Archivtabelle …“).

### Ursache
`[1e-01]` hat `player.player_deleted` als „ungenutzt“ entfernt. `db` baut den Namen aber dynamisch (`player%s_deleted`) und kopierte jeden Charakter vor dem Löschen per `INSERT INTO player%s_deleted SELECT * FROM player%s WHERE id=%d` (`db/ClientManagerPlayer.cpp`, `__RESULT_PLAYER_DELETE`). Fehler 1146 → Ablehnung. Der Client zeigt dann „Du kannst den Charakter nicht löschen.“ (Paket `PLAYER_DELETE_WRONG_SOCIAL_ID`), und seit `[G-05]` zählte das als falscher Löschcode. Weitere Zugriffe auf die Tabelle (Code, Quests, Lua, SQL, Werkzeuge in beiden Server-Repos): keine.

### Tabelle
`player.player_deleted` = dieselben 49 Spalten wie `player.player` (inkl. `exp int unsigned`, `[F-07b]`), InnoDB, Indizes `account_id_idx`, `name_idx`, `id_idx`. Keine Zusatzspalten (der Code schreibt keine, auch keinen Löschzeitpunkt). `id` ist **bewusst nicht eindeutig**: ein vorhandener Archiveintrag (Abbruch nach dem Kopieren, neu eingespielte `player`-Tabelle) blockiert das Löschen nicht und wird nicht überschrieben.

### Änderungen
- `src:src/db/ClientManagerPlayer.cpp`: `c_szPlayerArchiveColumns` (Z. 1053 ff.) – Kopie mit Spaltenliste statt `SELECT *`, damit eine zusätzliche Spalte in nur einer der beiden Tabellen das Löschen nicht wieder bricht. **Regel:** neue Spalte in `player` → auch in `player_deleted` und in diese Liste, sonst wird sie nicht archiviert.
- Vor dem Kopieren wird ein vorhandener Spieler-Cache der `db` mit `CreatePlayerSaveQuery` synchron geschrieben (dieselbe Verbindung wie die Kopie), sonst könnte das Archiv einen älteren Stand enthalten (Verbindung im Spiel getrennt → Stand nur im Cache).
- Serverfehler (Kopie scheitert, `player_index` nicht aktualisiert, SQL-Fehler beim Nachsehen) → neues Paket `DG::PLAYER_DELETE_ERROR` (`common/packet_headers.h`, 0x9149); `game` (`input_db.cpp` `HandlePlayerDeleteError`) sendet dem Client dasselbe allgemeine Fehlerpaket, **ohne** Zähler/Sperre `[G-05]`. Der Client kennt kein eigenes Ergebnis dafür; keine Client-Änderung. `syserr` der `db`: „PLAYER_DELETE FAILED <pid> CANNOT INSERT TO player_deleted (errno …), character kept“. Stufengrenzen und falscher Code zählen weiter wie bisher.
- `srv:sql/player.sql` (Tabelle), neu `srv:sql/migration/g16_player_deleted.sql` (mehrfach ausführbar; gleicht auch eine noch vorhandene Alttabelle an: Primärschlüssel weg, `hp`/`mp`/`part_*`/`exp` verbreitert), `1e_unused_tables_columns.sql` entfernt die Tabelle **nicht mehr** (ein erneuter Lauf hätte den Fehler zurückgebracht), Hinweis in `f07b_player_exp_unsigned.sql` (dessen `ALTER TABLE IF EXISTS player_deleted` bleibt; Reihenfolge beliebig), `sql/Readme.txt`.

### Was beim Löschen mit den Daten passiert (unverändert)
Archiviert wird nur die Zeile aus `player`. Gelöscht werden: Gegenstände des Charakters (Inventar, Ausrüstung, Gürtel, Drachenstein-Inventar; Lager und Itemshop-Lager gehören dem Konto und bleiben), Quest-Flags, Affekte, Gildenmitgliedschaft, Privatladen-Preisliste, Freundesliste. Ein wiederhergestellter Charakter hat also keine Gegenstände und keinen Quest-Stand.

### Tests (Linux, Test-MariaDB 10.11, Testclient)
- Migration zweimal auf der Test-DB; Ergebnis identisch mit der Definition in `player.sql`; Alttabelle von vor `[1e-01]` mit Datenzeile zweimal migriert (Zeile bleibt).
- `/tmp/g16/t16.py` (Release) 10/10: Tabelle weggenommen → 6 × richtiger Code abgelehnt, 6 × `syserr`, Charakter/Item/Quest unverändert, danach 4 × falscher Code ohne Sperre; dann richtiger Code löscht, neue Archivzeile neben einem vorhandenen Eintrag mit gleicher `id`, Archiv enthält den Stand aus dem Cache, Item und Quest-Flag gelöscht.
- Regression (ASan/UBSan-Build): `t05b.py all` 47/47, `actions.py` 65 Befehle ohne Framing-Fehler, `t2d.py all` 51/51, `sw.py` 14/14, `dup.py` 13/13, `fuzz.py` handshake/login/game ohne Absturz, `g05.py` 17/17. Keine ASan-/UBSan-Fehler; LeakSanitizer meldet beim Beenden Lecks in unveränderten Stellen, darunter `[G-16a]`.
- CI (`gh workflow run build --ref ki`, Lauf `52099700740`): grün, FreeBSD clang 0 Warnungen, Windows MSVC 378 (243 × C4267, 64 × C4244, 49 × C4456, 22 × C4702 – unverändert).

### ⚑ Projektinhaber
`sql/migration/g16_player_deleted.sql` ausführen; neue `db` **und** `game` aus demselben Build. Falls `1e_unused_tables_columns.sql` auf einer Datenbank mit Archivdaten lief, stehen die alten Einträge nur noch im Backup von davor.

---

## `[F-15]` — Won als zweite Geldboerse

Stand 27.12.2026 · Claude (Unteragent) · nur `[F-15]` (Unterschritte a–e, je eigener Commit). Entscheidungen Projektinhaber 27.12.2026: „100000000 Yang sollen umgewandelt werden können in 1 Won beim Lagerverwalter“; Form „Als eigene Geldbörse“; Rücktausch „Ja, in beide Richtungen“; „Won Preise auch möglich als Angabe bei Spielerläden bspw 10 won 5000000 Yang etc, und auch im handelfenster“.

- **Branch-Prüfung:** nur `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`, lokal und `origin`).
- **Commits:** a `src@89b70e4` + `srv@fd4aeaf` · b `src@56d91d4` + `srv@db526cc` · c `src@673a143` + `srv@b70c5f8` · d `src@d500281` + `srv@4ae33a8` · e `cl-src@50ec5b0` (C++), `cl-src@71b699b` (Werkzeuge), `cl@aaf80883` (Python/Bilder/Texte); Doku.
- **Abgrenzung `[G-17]`/`shopEx`:** Die vorhandene „Zweitwährung“ der `shop_table_ex`-Läden (`SHOP_COIN_TYPE_SECONDARY_COIN`, Einheit `MONETARY_UNIT_JUN` = „Won“ seit `[G-17]`) bezahlt mit einem **Gegenstand** und wird nicht benutzt – unverändert gelassen (`shopEx.cpp` setzt nur `won_price = 0`). `[F-15]` ist eine eigene Geldbörse (`player.won`), die nichts mit diesem Gegenstand zu tun hat. Der Client zeigt beide mit derselben Einheit „Won“ an.

### Festlegungen
| Wert | Festlegung | Ort |
|---|---|---|
| Bestand je Charakter | 0 … **999.999 Won** (`WON_MAX`, Konstante, nicht konfigurierbar – Client kennt denselben Wert) | `src/common/length.h` Z. 69 ff. |
| Kurs | **1 Won = 100.000.000 Yang** (`WON_YANG_RATE`) | ebd. |
| Yang-Grenze | unverändert `GOLD_MAX` = 2.000.000.000 (Yang bleibt **< GOLD_MAX**, höchstens 1.999.999.999) | ebd. |
| Speicher | `player.won int(10) unsigned NOT NULL DEFAULT 0` (auch `player_deleted`) | `sql/player.sql`, `sql/migration/f15_won.sql` |
| Fallenlassen/Aufheben | **nicht vorgesehen** (keine Won-Drops, kein Won-„Haufen“); Won bewegt sich nur über Umtausch, Handel, Privatladen und GM-`/set` | – |

### a) Speicher und Punkte (`src@89b70e4`, `srv@fd4aeaf`)
- `TPlayerTable.won` (`common/tables.h` Z. 122, nach `gold`; game↔db, beide Programme zusammen tauschen), `CHARACTER_POINT::won`, `GetWon/SetWon` (`game/char.h` Z. 370/1174).
- Laden/Speichern in `db`: `CreatePlayerSaveQuery` `won = %d` (`db/ClientManagerPlayer.cpp` Z. 103), Laden `…,horse_skill_point,won FROM player` (Z. 371, Spalte zuletzt, Z. 526), Archiv `c_szPlayerArchiveColumns` + `won` (Z. 1061, Regel `[G-16]`). Neue Charaktere: Spaltenvorgabe 0. Beim Laden in `game` auf 0..`WON_MAX` begrenzt (`char.cpp` Z. 1827).
- **`POINT_WON = 138`** (`game/char.h` Z. 290; erster freier Index, Punkte-Feld hat 255 Plätze). Das Punkte-Paket (`TPacketGCPoints`, 255 × int32) trägt Won in `points[138]` (`char.cpp` Z. 1655, nach der `GetPoint`-Schleife); Änderungen per `PLAYER_POINT_CHANGE` (Typ 138, int32 reicht). **Paketgrößen unverändert.**
- `PointChange(POINT_WON)` (`char.cpp` Z. 3467): Ergebnis außerhalb 0..`WON_MAX` → nichts gebucht, `syserr` `[OVERFLOW_WON]`, `log.log` `OVERFLOW_WON` (what = Bestand, hint = Änderung).
- GM: `/set <name> won <n>` (Änderung wie `gold`, `cmd_gm.cpp` Z. 1347/1458), Log `WON_GM_SET` (what = neuer Bestand, hint = GM + Änderung).
- SQL: `player.sql` (beide Tabellen + Beispielzeilen um eine Spalte ergänzt), `migration/f15_won.sql` (`ADD COLUMN IF NOT EXISTS`, `player_deleted` nur wenn vorhanden; mehrfach ausführbar, auf der Testdatenbank zweimal ausgeführt; `player.sql` in leere Datenbank eingespielt: OK).
- Website: `player.won` steht für das Charakterprofil zur Verfügung (Website ist ein eigenes ZIP, nicht geändert).

### b) Umtausch beim Lagerverwalter (`src@56d91d4`, `srv@db526cc`)
- NPC **9005 „Lagerverwalter“** (`warehouse_keeper`), neue Quest `share/locale/english/quest/won_exchange.quest` (eigene Quest, `warehouse.quest` unverändert; in `locale_list` eingetragen). Menüpunkt „Yang und Won tauschen“ → Kurs und Bestand, Auswahl „Yang in Won tauschen“ / „Won in Yang tauschen“ / „Abbrechen“ → Anzahl eingeben (Höchstwert wird angezeigt) → Bestätigung Ja/Nein → Ergebnis.
- **Neue Lua-Funktionen** (`game/questlua_pc.cpp` Z. 996 ff., in `quest_functions` eingetragen; Sandbox `[3c-06]` unverändert – normale `pc.*`-Funktionen): `pc.get_won()` → Bestand; **`pc.yang_to_won(n)`** und **`pc.won_to_yang(n)`** → Ergebniscode `0` OK, `1` ungültige Anzahl (keine ganze Zahl 1..999.999), `2` zu wenig Yang bzw. Won, `3` Grenze (Won > 999.999 bzw. Yang ≥ 2.000.000.000), `4` Handel/Laden/Lager/Würfel offen, `5` db-Verbindung getrennt. Prüfung und Buchung beider Geldbörsen in **einem** C++-Aufruf (64-Bit-Rechnung, kein Lua dazwischen); die Grenzen in der Quest dienen nur der Anzeige.
- Log: `log.log` `WON_FROM_YANG` / `WON_TO_YANG` (what = Anzahl Won, hint `won a->b yang x->y`), `money_log` Typ `MISC` (vnum = Spieler-ID, ±Yang; wie bei Quest-Gold stündlich zusammengefasst von `db` geschrieben). Danach **sofort speichern** (`SaveAndFlushTrade`, wie `[F-03]`).
- Texte en (`translate.lua`) und de (`translate_de.lua`), 19 Schlüssel `gameforge.won_exchange.*`; andere Sprachen fallen auf Englisch zurück (`[F-04b]`). `check_translate.py`: 0 Fehler, Warnungen unverändert (55/1/8/35/10/17).
- qc: die Quest benutzt nur Funktionen aus `quest_functions` (`string.sub` steht nicht darin → qc bricht ab; deshalb Tausenderpunkte mit `math.mod`). **Kompletter Quest-Build** (`make.py` mit dem `qc` aus dem Build, 240 Quests) in einer Kopie: Exit 0.

### c) Handelsfenster (`src@673a143`, `srv@b70c5f8`)
- **Protokoll:** nur neue Unterbefehle, **keine Größenänderung**: `ExchangeSub::CG::WON_ADD` = 6 (arg1 = Won), `GC::WON_ADD` = 8 (arg1, `is_me` wie Yang), `GC::LESS_WON` = 9 (`common/packet_headers.h` Z. 650/661).
- `CExchange::AddWon` (`exchange.cpp` Z. 299): 1..`WON_MAX`, Bestand, setzt die Annahme beider Seiten zurück, „nur einmal je Handel“ wie Yang (`LC_IsEurope`/`LC_IsCanada`). Eingang `input_main.cpp` Z. 1266: Partner-Bestand + Angebot > `WON_MAX` → abgelehnt mit Meldung; nach der Annahme des Partners ignoriert (wie Yang).
- Abschluss: `Check()` prüft den Won-Bestand (Z. 336), `Accept()` prüft beide Seiten Bestand + Zugang ≤ `WON_MAX` **vor jeder Buchung** (Z. 653, Meldung an beide, `syserr` `[OVERFLOW_WON]`), `Done()` bucht und protokolliert **jede** Übergabe (`EXCHANGE_WON_GIVE`/`EXCHANGE_WON_TAKE`, Z. 559); danach sofort speichern wie Yang (`[F-03]`).
- 2 neue Servertexte (en/de) in `locale_string*.txt`.

### d) Privatladen (`src@d500281`, `srv@4ae33a8`)
- **Protokoll (Client muss mit):** `TShopItemTable.won_price` (uint32, am Ende; Eintrag im CG `MYSHOP` 13 → **17 Byte**), `packet_shop_item.won_price` (am Ende, 43 → **47 Byte**; `TPacketGCShopStart` 4 + 40 × 47, `UpdateItem` 48, ShopEx-Reiter 1.913 Byte), `ShopSub::GC::NOT_ENOUGH_WON` = 12. `db` (NPC-Ladentabelle) und `game` zusammen tauschen.
- Öffnen (`char.cpp` Z. 608): jeder Won-Preis 0..`WON_MAX`, Bestand + Summe aller Won-Preise ≤ `WON_MAX` (wie die Yang-Prüfung davor), sonst kein Laden + Meldung.
- Kauf (`shop.cpp` Z. 249 ff.): Won-Anteil nur im Privatladen (NPC-Läden `won_price = 0`); Käufer zu wenig Won → `NOT_ENOUGH_WON`; **Verkäufer würde `WON_MAX` überschreiten → Kauf abgelehnt** (wie Yang `[F-03a]`, Meldung an beide, nichts gebucht); Käufer zahlt Yang und Won, Verkäufer erhält beides im selben Aufruf; Steuer (`personal_shop`-Ereignisflag) mit demselben Satz auf den Won-Anteil (ganzzahlig abgerundet); Log `SHOP_WON_BUY`/`SHOP_WON_SELL` (hint: Item-ID, Partner, bezahlt/erhalten), `sys_log` `SHOP: BUY … won`; sofort speichern (`[F-03]`).
- Preisliste der `db` (`myshop_pricelist`, „Seidenbündel“ 71049) speichert weiter nur Yang (keine DB-Änderung); der Client merkt sich den letzten Won-Preis je Gegenstand nur für die Sitzung.
- 3 neue Servertexte (en/de).

### e) Client – siehe `cl-src:Documents/DONE.md` „`cl:[F-15]`“
Inventar mit Won-Zeile (eigenes Symbol), Handelsfenster Won je Seite, Preisdialog Won + Yang, Tooltip/Kauffrage „10 Won 5.000.000 Yang“.

### Protokoll-Zusammenfassung (Server und Client gemeinsam tauschen)
| Paket | vorher | jetzt |
|---|---|---|
| `TPacketGCPoints` | 1.024 Byte | unverändert, `points[138]` = Won |
| `PLAYER_POINT_CHANGE` | 17 Byte | unverändert, Typ 138 |
| `CG/GC EXCHANGE` | 13 / 50 Byte | unverändert, neue Unterbefehle 6 / 8, 9 |
| `CG MYSHOP` je Gegenstand | 13 Byte | **17 Byte** |
| `packet_shop_item` (`SHOP` START/UPDATE_ITEM/START_EX) | 43 Byte | **47 Byte** |
| `SHOP` Unterbefehl | – | `NOT_ENOUGH_WON` = 12 |
| `TPlayerTable` (game↔db) | 2.853 Byte | 2.857 Byte (`won` @106) |
Größen-Prüfprogramm mit den echten Headern (Server: clang mit den Build-Flags; Client: Headers aus dem Repo mit dem Stub aus `/tmp/cl2b10`): alle Größen, Feld-Offsets (`won_price` @13 bzw. @43), `POINT_WON` und die Unterbefehl-Nummern **identisch** (einzige Abweichung `TPacketGCShopStart` 1.884 ↔ 1.880 ist Bestand: der Client liest `owner_vid` getrennt, 4 + 1.880).

### Tests (Linux, Test-MariaDB, Testclient)
Builds: Release (`build/server`, clang, 0 Warnungen) und ASan/UBSan (`build/server-asan`). TSan nicht nötig (keine Threads berührt – alles im Hauptthread). Testskripte `/tmp/f15/t/` (nicht im Repo); KiTest (GM) und KiEmp2 für Handel/Laden auf Karte 1 nebeneinander gesetzt.

| Test | Release | ASan/UBSan | Inhalt |
|---|---|---|---|
| `ta.py` (+ Neustart) | 9/9 | 9/9 | Punkte-Paket `points[138]`, `/set won` (+/−, unter 0, über 999.999, 5·10⁹ → abgelehnt), Speichern beim Abmelden, Laden nach Neuanmeldung und nach **Serverneustart** |
| `tb.py` | 28/28 | 28/28 | Umtausch en/de: Menü, Kurs, Yang→Won und Won→Yang, **sofort in der DB** (ohne Abmelden), Logs, zu wenig Yang/Won, ungültige Eingaben (`abc`, `0`, zu viel, `1.5`, `-1`, leer), Nein, Won-Grenze 999.999, Yang-Grenze (1.950.000.000 + 1 Won abgelehnt, 1.899.999.999 + 1 Won = 1.999.999.999), **Bestand zwischen Eingabe und „Ja“ per GM geändert** → Codes 2/3 vom Server, Handel offen → Code 4, Umlaute UTF-8, **„Ja“ 3× in einem TCP-Segment** → genau ein Umtausch |
| `tb_k9.py` | 2/2 | 2/2 | Umtausch, 0,15 s danach `kill -9` des Kerns → DB hat den neuen Stand |
| `tc.py` (Handel) | 20/20 | 20/20 | Won + Waffe gegen Yang, beide bieten Won, Anzeige beim Partner (`is_me`), `LESS_WON`, `WON_ADD` 0/1.000.000/2³¹/2³²−1 abgelehnt, Partner an der Grenze (Eintragen und erst beim Abschluss), Geber hat beim Abschluss zu wenig, Abbruch, **ACCEPT 3× beide Seiten + WON_ADD im selben Segment** → genau einmal, `WON_ADD` nach Partner-Annahme ignoriert, zweites Angebot (gilt wie bei Yang nur das erste), **Geber trennt im selben Segment wie die Annahme** (Summe erhalten, DB = Spiel), **`kill -9` direkt nach dem Handel** (DB beider Seiten aktuell), Logs |
| `td.py` (Privatladen) | 16/16 | 16/16 | Preise im Ladenfenster (`won_price`), Kauf 10 Won + 5.000.000 Yang, nur Won, nur Yang, sofort in der DB, Logs, `NOT_ENOUGH_WON`, Won reicht/Yang nicht, **BUY 3× in einem Segment**, Verkäufer an der Won-Grenze (abgelehnt, nichts bewegt), Öffnen mit Bestand + Preisen > 999.999 / Preis 1.000.000 / 0xFFFFFFFF abgelehnt, Steuer 10 % (25 → 23 Won), Verkäufer bewegt/wirft das Item im selben Moment, **`kill -9` direkt nach dem Kauf** |
| Größenprüfung | identisch | – | Server/Client-Header (siehe Protokoll-Tabelle) |
| `fuzz.py` handshake/login/game | Server lebt | Server lebt | (auch in `reg5.sh`) |

**Regression** (Test-DB vorher auf den Stand vor `[F-15]` + Migration zurückgesetzt), Release / ASan+UBSan: `reg5.sh` on – `tload` 11/11, `tadmin` 38/38, `flow2b` ok, `actions.py` 65 Befehle ohne Framing-Fehler, `t2d16` 51/51, Fuzzing Server lebt – und off – `t2d.py all` 51/51; `dup.py` 13/13, `t16.py` 10/10 (Archiv mit Spalte `won`), `g05.py` 17/17 (+ cleanup), `t05b.py all` 47/47, `sw.py` 15/15, `f04atest.py` 16/16, `f04btest.py` 33/33 (Testquest nur in der Laufzeitkopie), `exptest.py` a 12/12 + b 1/1 – jeweils in beiden Builds. `syserr` nur bekannte Einträge (Mob-Gruppen, Zugangsdaten-Warnung, `NOT EXIST NPC RACE VNUM[9004]`/`wrong QUEST_WAIT` aus `dup.py`/Tests wie vorher). ASan/UBSan: keine Laufzeitfehler; LeakSanitizer beim Beenden wie bisher (Kerne 12.814/435 Byte/Allokationen, `db` Login-Daten), kein Eintrag aus geänderten Dateien. Nicht mehr passend: `/tmp/f03/myshop.py` (altes 13-Byte-Format des `MYSHOP`-Eintrags; `td.py` ersetzt es).
**CI `ki`** (Lauf `52111719540`, `src@d500281`): grün, FreeBSD clang **0** Warnungen, Windows MSVC unverändert gegenüber dem Lauf vor `[F-15]` (`52099700740`, gleiche Zählung, identische Meldungsliste). Client-CI siehe `cl:[F-15]`.
Laufzeitkopie `/tmp/rt` (Programme, `game.txt`, `locale/english`) und Test-DB danach zurückgesetzt (Test-DB: Stand vorher **plus** Migration `f15_won.sql`, weil die `ki`-Programme die Spalte brauchen), Test-MariaDB beendet.

### Nicht im Umfang (Folgepunkte, TODO)
- `[F-15-1]` NPC-Läden mit Won-Preisen; `[F-15-2]` Won im Lager (Lagerverwalter lagert kein Won); `[F-15-3]` Website: Won im Charakterprofil/Ranking anzeigen (`player.won`), Itemshop; `[F-15-4]` Preisliste `myshop_pricelist` um Won erweitern (DB-Spalte); `[F-15-5]` Won fallen lassen/aufheben – bewusst nicht vorgesehen.

### ⚑ Projektinhaber
(1) **Backup**, dann `sql/migration/f15_won.sql` **vor** dem Start der neuen Programme; (2) neue **`db` und `game`** (alle Kerne + Auth) aus demselben Build (`TPlayerTable`, `TShopItemTable`, Paketgrößen); (3) aus `srv:ki` `share/locale/english/quest/won_exchange.quest`, `locale_list`, `quest_functions`, `translate.lua`, `translate_de.lua`, `locale_string.txt`, `locale_string_de.txt`, dann Quests mit dem **neuen** `qc` übersetzen (`make.py`, `[3c-05]`); (4) Client: neue `Metin2.exe` (CI-Artefakt) **und** Packs `root`, `uiscript`, `locale`, `ETC` – Server und Client nur zusammen (Privatladen-Pakete geändert); (5) im Spiel prüfen: Umtausch beim Lagerverwalter (de/en), Handel mit Won, Privatladen mit Won-Preis, Inventaranzeige.

## `[F-16]` — Inventar mit 4 Seiten

Stand 27./28.12.2026 · Claude (Unteragent) · nur `[F-16]`. Auftrag Projektinhaber 27.12.2026 15:53 (wörtlich): „Erweiterte auf 4 Inventarseiten …“

- **Branch-Prüfung:** nur `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`).
- **Commits:** `src@273bc7c` (Server-Code), `srv@db54f37` (SQL: Migration, `player.sql`, `sql/Readme.txt` Abschnitt 6), `cl-src@003bd3c` (Client C++), `cl-src@910ad20` (Werkzeug `preview.py inv4`), `cl@ad34f9a1` (Client Python/Layouts/Texte), Doku.

### Feldaufteilung (vorher → jetzt)
| Bereich | vorher | jetzt | DB (`item`) |
|---|---|---|---|
| Inventar | 0..89 (2 × 45) | **0..179 (4 × 45)** | `window INVENTORY`, `pos` = Feld – unverändert |
| Ausrüstung | 90..121 | 180..211 | `window EQUIPMENT`, `pos` = WEAR-Index (`item_manager.cpp` Z. 493) – **unverändert** |
| Drachenstein angelegt | 122..133 | 212..223 | `window EQUIPMENT`, WEAR-Index 32..43 – unverändert |
| Reserve Drachenstein-Decks | 134..151 | **entfällt** | nie benutzt |
| Gürtel-Inventar | 152..167 | **224..239** | `window INVENTORY`, `pos` = Feld → **Migration** |
| `INVENTORY_AND_EQUIP_SLOT_MAX` | 168 | 240 | – |

**Warum die Reserve gestrichen wurde:** Ohne Änderung läge der Gürtel bei 242..257. Feldnummern laufen an mehreren Stellen als BYTE: Schnellleiste `TQuickslot.pos` (Paket und Blob `player.quickslot`), `bItemGrid` (speichert Feld + 1), Löschzeichen 255 in `SyncQuickslot`, BYTE-Parameter (`SwapItem`, `RefineInformation`, Refine-Paket). Mit `DRAGON_SOUL_DECK_RESERVED_MAX_NUM` 3 → 0 bleiben alle Felder < 255 – **keine Paket-, Tabellen- oder Blob-Formatänderung**. Folge für später: mehr Drachenstein-Decks verschieben den Gürtel (dann Migration wie diese). Abgesichert mit `static_assert` (Server `length.h` Z. 700/701, Client `GameType.h` Z. 139–143).

### Abhängigkeiten (Bestandsaufnahme)
- **Geändert:** `common/length.h` Z. 18–20 (`INVENTORY_PAGE_SIZE` 45, `INVENTORY_PAGE_COUNT` 4, `INVENTORY_MAX_NUM` = 180), Z. 151 (Reserve 0), Übersicht Z. 87 ff.; `game/char_item.cpp` Z. 531/570/600 (`IsEmptyItemGrid`: Seite = Feld / `INVENTORY_PAGE_SIZE` statt `INVENTORY_MAX_NUM / 2`, Feld als WORD statt BYTE); `game/exchange.cpp` Z. 364 ff./452 ff. (`CExchange::CheckSpace`: eine Prüf-Fläche 5×9 je Seite statt fest zwei 5×9-Flächen – sonst hätte die Prüfung mit 180 Feldern 5×18-Flächen gebaut und Gegenstände über eine Seitengrenze „passend“ gerechnet, die beim Einräumen nicht passen).
- **Neu:** `db/ClientManager.cpp` Z. 128 ff./3243 ff. `CheckSchemaMigrations()` – die `db` startet nur, wenn `player.schema_migration` den Eintrag `f16_inventory_4pages` hat (sonst `syserr` „[F-16] …“ und Ende). Grund: Ohne Migration lägen alte Gürtel-Gegenstände auf Inventarseite 4 (152..167); würde die Migration später nachgeholt, verschöbe sie echte Seite-4-Gegenstände in den Gürtel.
- **Geprüft, generisch (keine Änderung nötig):** alle übrigen `INVENTORY_MAX_NUM`-Stellen (Schleifen in `char_item.cpp` `GetEmptyInventory`/`CountEmptyInventory`/Stapeln/Suchen, `cube.cpp` Z. 594, `cmd_general.cpp` `do_inventory`/Reiten, `input_main.cpp` Z. 2153/3184, `item.cpp` EquipTo/Unequip `INVENTORY_MAX_NUM + WEAR_*`, `char_dragonsoul.cpp`, `belt_inventory_helper.h`), `TItemPos::IsValidItemPosition`/`IsEquipPosition`/`IsBeltInventoryPosition`/`IsDefaultInventoryPosition`, `char.h` Felder `pItems`/`bItemGrid[INVENTORY_AND_EQUIP_SLOT_MAX]`, `SetQuickslot` (Inventar- und Gürtelfelder), Lager/Itemshop-Lager (eigene Fenster, Ziel `TItemPos`), `item_award` (landet im Itemshop-Lager, Ziel beim Auslagern frei wählbar), Laden-Verkauf an NPC (BYTE-Feld < 180), Privatladen/Handel (`TItemPos`), Quest-Funktionen (`item.get_cell`, `item.select_cell`, `pc.*` – Felder < 180), GM-Befehle (`/refine_rod` usw. BYTE < 255), `[F-03]`-Prüfungen und `check_dupes.sql` (positionsunabhängig), `[F-15]` (keine Inventarfelder). Pakete/Tabellen mit festen Feldern nach diesen Konstanten: **keine** (Größen mit den echten Headern vor/nach verglichen: `TPlayerTable` 2.857, `TPlayerItem` 52, `TQuickslot` 2, `TItemPos` 3, ItemUse 7, ItemMove 11, ItemDrop2 12, ItemSet 54, ItemDel 7, ItemUpdate 41, QuickslotAdd 7, Safebox Checkin/Checkout 8, Exchange 13, `TShopItemTable` 17, MyShop 38, Refine 6, Points 1.024 – identisch).
- **Client** (Einzelheiten `cl-src:Documents/DONE.md` „`cl:[F-16]`“): `GameType.h` `c_Inventory_Page_Count` 4, Reserve 0, `player.INVENTORY_PAGE_COUNT`; Python/Layouts Reiter I–IV, Ausrüstungsfelder aus `player.EQUIPMENT_SLOT_START` (vorher fest 90 in `inventorywindow.py`, `ae`, `beltinventorywindow.py`).

### Migration (`srv:sql/migration/f16_inventory_4pages.sql`)
- Verschiebt `item` `window='INVENTORY'`, `pos` 152..167 → +72 (224..239) und in `player.quickslot` (72 Byte = 36 × {type, pos}) jeden Eintrag type 1 (Gegenstand) mit pos 152..167 → +72; legt `player.schema_migration` (`name` PK, `applied_at`) an und trägt `f16_inventory_4pages` ein. In einer Transaktion (InnoDB), gesteuert über den Eintrag → **mehrfach ausführbar** (zweiter Lauf: Prüfsummen `item`/`player` gleich; ein nach der Umstellung auf Feld 152 abgelegter Seite-4-Gegenstand bleibt beim zweiten Lauf liegen). Ausgabe vorher/nachher (Anzahl Gürtel-Gegenstände, Hinweis `INVENTORY` 90..151 muss 0 sein).
- Erprobt: Kopie `player_f16copy` (Dump der Test-DB, zusätzlich Schnellleiste mit 153/167/151/Fertigkeit 160 → 225/239/151/160), dann Test-DB. `player_deleted` braucht nichts (Gegenstände gelöschter Charaktere werden aus `item` entfernt, `ClientManagerPlayer.cpp` Z. 1178). `player.sql` (Neuinstallation): Beispiel-Gürtel 224..230, Tabelle samt Eintrag; in leere DB eingespielt: OK.

### Tests (Testclient, Testdatenbank, Release **und** ASan/UBSan)
| Test | Release | ASan | Inhalt |
|---|---|---|---|
| `pre.py` (alte Programme) | 5/5 | – | Ausrüstung 9 Teile angelegt (90..113), Seite 2 (50, 89), Gürtel 152/153/162, Schnellleiste 5 → 153, 6 → 50 |
| Startsperre | 2/2 | – | neue `db` ohne Tabelle bzw. ohne Eintrag → `syserr` „[F-16] …“, Ende mit Code 1 |
| `post.py` | 29/29 | 29/29 | nach Migration: alles am selben Platz (Ausrüstung 180+WEAR, Gürtel 224/225/234, Schnellleiste 225), Seiten 3/4 leer; Verschieben nach 90/135/179 und zwischen Seiten, Stapeln, Teilen; 2-Feld-Gegenstand in letzter Reihe von Seite 3/4 (130, 134, 176) abgelehnt, 125/165 erlaubt; ITEM_MOVE nach/von 180/199/212/223/240/241/254/255/256/300/1000/65535 ohne Wirkung; Schnellleiste 179/239 ja, 240/200 nein; Waffe/Rüstung von Seite 4 anlegen (Tausch), ablegen, wieder anlegen; Fallenlassen von Seite 4 + Aufheben; Handel aus Feld 177; Privatladen aus Feld 178; Lager einlagern aus 171, auslagern nach 111, nach 240 abgelehnt; `item_award` → Itemshop-Lager → Feld 172; Fuzz 400 ITEM_MOVE (Anzahl gleich); Abmelden: DB = Spielstand, Neuanmelden identisch |
| `post.py persist` | 2/2 | 2/2 | nach Serverneustart Inventar/Ausrüstung/Schnellleiste identisch |
| `full.py a` | 5/5 | 5/5 | Seiten 1+2 voll (per SQL): `/item` → Seite 3, 2-Feld-Gegenstand nicht über die Seitengrenze, Handel an den Spieler landet auf Seite 3/4 (`CheckSpace`), Aufheben → Seite 3/4 |
| `full.py b` | 3/3 | 3/3 | alle 180 Felder voll: Handel an den Spieler abgelehnt (Gegenstand bleibt beim Geber), `/item` kommt nicht ins Inventar |
| `fuzz.py` handshake/login/game | – | Server lebt | |
- **Regression** (Test-DB jeweils auf den Stand vor `[F-16]` + Migration zurückgesetzt; Laufzeitkopie `/tmp/rt` vorher mit `srv:ki` abgeglichen – `game.txt`, `mob_proto.txt`, `locale/english` samt Quest-Build mit dem neuen `qc`, alter Stand in `/tmp/f16/rt_before`), Release / ASan+UBSan jeweils: `reg5.sh` on – `tload` 11/11, `tadmin` 38/38, `flow2b` ok, `actions.py` 65 Befehle ohne Framing-Fehler, `t2d16` 51/51, Fuzzing Server lebt – und off – `t2d.py all` 51/51; `dup.py` 13/13, `t16.py` 10/10, `g05.py` 17/17 (+ cleanup), `t05b.py all` 47/47, `sw.py` 15/15, `f04atest.py` 16/16, `f04btest.py` 33/33, `exptest.py` a 12/12 + b 1/1, `[F-15]` `ta` 8/8 + 1/1 nach Neustart, `tb` 28/28, `tc` 20/20, `td` 16/16. Eigene Tests nach dem Abgleich in Release wiederholt: 29/2/5/3 grün. `syserr` nur bekannte Einträge (Mob-Gruppen, Zugangsdaten-Warnungen, `wrong QUEST_WAIT`, absichtlich fehlende `player_deleted` aus `t16.py`). ASan/UBSan: keine Laufzeitfehler; LeakSanitizer beim Beenden wie bisher (Kerne 12.814 Byte/435 Allokationen), kein Eintrag aus geänderten Dateien.
- Hinweis: ein erster Regressionslauf mit der veralteten Laufzeitkopie (ohne `LOCALE_LANGUAGES` in `game.txt`) zeigte `f04atest` 4/16 und `f04btest` 2/25 – Ursache die Kopie, nicht `[F-16]`; nach dem Abgleich 16/16 und 33/33.
- **CI `ki`** (Lauf `52131251942`, `src@273bc7c`): grün, FreeBSD clang **0** Warnungen, Windows MSVC Warnungsliste identisch mit Lauf `52111719540` (nur Node-PIDs der Runner-Meldungen verschieden). Client-CI siehe `cl:[F-16]`.
- Release-Build und ASan-Build lokal: 0 neue Warnungen (ASan: bekannte `ProtoReader.cpp:207` wie vorher).

### Offene Punkte
- ⚑ **Projektinhaber – Einspielen (Reihenfolge Pflicht):** (1) Server mit den alten Programmen beenden; (2) **Backup** `player`; (3) `f16_inventory_4pages.sql` ausführen; (4) neue **`db` und `game`** (alle Kerne + Auth) aus demselben Build ab `src@273bc7c` starten; (5) **Client gleichzeitig**: neue `Metin2.exe` (CI-Artefakt) und Packs `root`, `uiscript`, `locale`. Alter Client und neuer Server haben verschiedene Feldnummern (Ausrüstung 90 ff. ↔ 180 ff.) und passen nicht zusammen – nur gemeinsam verteilen. (6) Im Spiel prüfen: Reiter I–IV, angelegte Ausrüstung und Gürtel-Tränke alter Charaktere an ihrem Platz, Gegenstand auf Seite 4 ablegen/anlegen.
- `game.py` Strg+J (Reittier-Gegenstand suchen) durchsucht wie bisher nur Seite 1 – unverändert gelassen.
- Mehr Drachenstein-Decks/neue WEAR-Plätze erfordern künftig eine Gürtel-Migration (Hinweis in `length.h`).

---

## `[F-18]` — Größeres Handelsfenster

Stand 28.12.2026 · Claude (Unteragent) · nur `[F-18]`. Auftrag Projektinhaber 28.12.2026 14:42 (wörtlich): „Ebenfalls die Handelsfenstergröße anpassne, dass mehr Slots zur Verfügung stehen“.

- **Branch-Prüfung:** nur `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`).
- **Commits:** `src@b9fd3df` (Server-Code), `cl-src@695c6ea` (Client C++), `cl-src@643baf8` (Werkzeug `preview.py f18`), `cl@908db2c2` (Layout), Doku (`cl-src@bdb0502`, `cl@7fb04bc4`, diese).

### Gewählte Größe: 24 Felder je Seite (4 Spalten × 6 Reihen, vorher 4 × 3 = 12)
Keine Zahl vorgegeben. Gründe: Gegenstände sind im Spiel immer 1 Feld breit und 1–3 Felder hoch (`item_proto.size`, z. B. Glefe/Speer 3000/3010 = 3, Rüstungen/Schwerter = 2). Mit 6 Reihen passen zwei 3-hohe Gegenstände übereinander (vorher genau einer je Spalte); die Breite 4 bleibt, damit das Fenster nur höher wird (282 × 188 → 282 × 284) und die Aufteilung Partner links/eigene Seite rechts, Yang-/Won-Zeile und `[C-DESIGN-i]`-„Annehmen“ unverändert bleiben. Das Fenster passt bei 1024×768 und 1280×720 mittig neben das Inventar (Simulation, `cl:[F-18]`). Der Empfänger hat seit `[F-16]` 180 Inventarfelder – 24 Gegenstände sind dort immer prüfbar.

**Größe später ändern:** Server `src/game/exchange.h` `EXCHANGE_GRID_WIDTH`/`EXCHANGE_GRID_HEIGHT`, Client `src/UserInterface/PythonExchange.h` dieselben Werte, Layout `uiscript/exchangedialog.py` `GRID_X_COUNT`/`GRID_Y_COUNT`; alles andere rechnet sich. Grenzen: Felder ≤ 255 (BYTE, `static_assert`), Höhe ≥ 3 (`static_assert`); eine andere Breite als 4 braucht ein breiteres Layout.

### Änderungen (Server)
- `game/exchange.h` Z. 6–20: `EXCHANGE_GRID_WIDTH` 4, `EXCHANGE_GRID_HEIGHT` 6, `EXCHANGE_ITEM_MAX_NUM` = Breite × Höhe = 24 (vorher fest 12). Die Platz-Arrays `m_aItemPos`, `m_adwItemID` (`[F-03b]`), `m_abItemSize`, `m_abItemDisplayPos` wachsen mit; jedes Gegenstand belegt mindestens ein Feld, also reichen 24 Einträge für ein volles Raster. `static_assert` BYTE-Feldnummer und Höhe ≥ 3.
- `game/exchange.cpp` Z. 135: `CGrid(EXCHANGE_GRID_WIDTH, EXCHANGE_GRID_HEIGHT)` statt fest `(4,3)`. Z. 194–199: `AddItem` lehnt `display_pos >= EXCHANGE_ITEM_MAX_NUM` ausdrücklich ab (`syserr` „EXCHANGE AddItem: display_pos … out of range“) – vorher nur indirekt über `CGrid::IsEmpty` (Reihe außerhalb).
- **Unverändert geprüft:** alle Schleifen über `EXCHANGE_ITEM_MAX_NUM` (Konstruktor, `GetExchangeItem`, `AddItem`, `RemoveItem`, `Check`, `CheckSpace`, `Done`, `Cancel`); `CheckSpace` (`[F-16]`, 4 Seiten × 5×9) und Drachenstein-Prüfung arbeiten je Gegenstand; Logs `EXCHANGE_GIVE/TAKE` je Gegenstand; `[F-03]` sofort speichern (`SaveAndFlushTrade`) und `[F-15]` Won/Yang unverändert; `input_main.cpp` `CInputMain::Exchange` reicht `arg2` (BYTE) weiter.
- **Protokoll unverändert:** `TPacketCGExchange` 13 Byte (`arg2` = Rasterfeld, BYTE), `packet_exchange` (GC) 50 Byte (`arg2` = `TItemPos` mit Rasterfeld in `cell`). Keine Tabelle/DB-Spalte betroffen. Client-Paketprüfgerüst `/tmp/cl2b10`: 321/321.
- **Bestand, nicht geändert (Folgepunkt `[F-18-1]`):** `GC ITEM_DEL` schickt den Platz-Index (`RemoveItem(pos)`), der Client löscht aber nach Rasterfeld. Nur über ein gebautes `CG ITEM_DEL` erreichbar – der Client sendet es nie (`SendExchangeItemDelPacket` ist `assert`-gesperrt); Anzeige beim Partner könnte dann falsch sein, Handel selbst bleibt korrekt (Server prüft per ID).

### Client – siehe `cl-src:Documents/DONE.md` „`cl:[F-18]`“
`PythonExchange.h` gleiche Konstanten; `exchangedialog.py` Raster 4 × 6, Zeilen darunter um 96 px tiefer, Trennbalken aus zwei ungestreckten `middlebar.sub`; `uiexchange.py` unverändert.

### Tests (Linux, Testclient, Test-MariaDB; Release und ASan/UBSan)
Skripte `/tmp/f18/t/t18.py`, `setup18.py` (nicht im Repo; KiTest = GM, KiEmp2; Inventare per SQL vorbereitet).

| Test | Release | ASan/UBSan | Inhalt |
|---|---|---|---|
| `t18.py main` | 21/21 | 21/21 | **Raster:** 3-hoher Gegenstand an Feld 16/20 (ragt unter Reihe 6) abgelehnt, an Feld 12 angenommen; **Feld 24/25/47/100/254/255 abgelehnt** (6 × `syserr` „out of range“), Feld 23 und 15 angenommen (vorher Grenze 11), schon angebotener Gegenstand nicht doppelt; **voller Handel:** a 17 Gegenstände (2 × 3-hoch, 3 × 2-hoch, 12 × 1) = alle 24 Felder, b 24 einzelne – Partner sieht jedes Feld + vnum, 18. Gegenstand bei vollem Raster abgelehnt, dazu 3 Won + 1.000 Yang gegen 2 Won, **ACCEPT 3× je Seite** → genau ein Abschluss: 17 a→b, 24 b→a, Won 19/11, Yang 99.000/51.000, **sofort in der DB** (`[F-03]`), 41 `EXCHANGE_TAKE`-Logzeilen; **Dupe-Versuche:** angebotenen Gegenstand (Feld 23) verschieben/fallen lassen/benutzen → vom Server gesperrt, Abschluss danach genau 17, keine Kopie; **Geber trennt im selben Moment wie die Annahme** → alle 17 auf genau einer Seite, DB-Summe gleich, auch nach dem Abmelden |
| `t18.py full 10` | 3/3 | 3/3 | Empfänger hat nur 10 verstreute freie Felder (170 belegt): 11 Gegenstände → abgelehnt („no space“), nichts bewegt, Handel beendet; genau 10 → angenommen |
| `t18.py k9` | 2/2 | 2/2 | 24 + 17 Gegenstände + 4 Won, **`kill -9` des Kerns** 0,15 s nach dem Abschluss → DB beider Seiten aktuell (a +24, b +17, Won 6/14) |
| `[F-16]` `post.py`, `persist`, `full.py a/b` | 29/29, 2/2, 5/5, 3/3 | 29/29, 2/2, 5/5, 3/3 | 4 Inventarseiten, Handel an volles Inventar |
| `fuzz.py` handshake/login/game | Server lebt | Server lebt | |

**Regression** (Test-DB vorher jeweils auf den Stand vor `[F-18]` zurückgesetzt), Release / ASan+UBSan: `reg5.sh` on – `tload` 11/11, `tadmin` 38/38, `flow2b` ok, `actions.py` 65 Befehle ohne Framing-Fehler, `t2d16` 51/51, Fuzzing Server lebt – und off – `t2d.py all` 51/51; `dup.py` 13/13, `t16.py` 10/10, `g05.py` 17/17 (+ cleanup), `t05b.py all` 47/47, `sw.py` 15/15, `f04atest.py` 16/16, `f04btest.py` 33/33, `exptest.py` a 12/12 + b 1/1; `[F-15]` `ta` 8/8 (+ 1/1 nach Neustart), `tb` 28/28, `tc` 20/20 (Handel mit Won), `td` 16/16. – jeweils in beiden Builds. `syserr` nur bekannte Einträge (Zugangsdaten-/Admin-Warnungen, Sonderdrop-Duplikate, Verbindungsabbrüche der Tests) plus die 6 erwarteten „out of range“-Zeilen aus `t18.py`. ASan/UBSan: keine Laufzeitfehler; LeakSanitizer beim Beenden wie bisher (Kerne 12.814 Byte/435 Allokationen bzw. wenige Byte mehr je Anmeldung, `db` Login-Daten), kein Eintrag aus `exchange.cpp`. Hinweis: der zusätzliche `tc.py`-Lauf in `/tmp/f18/own.sh` brach beim Anmelden ab, weil das Skript die Figuren vorher nicht nebeneinander setzt (Testskript-Fehler); der reguläre `tc.py`-Lauf der Regression (mit Positionen) ist in beiden Builds 20/20.
**CI `ki`** (Lauf `52379617941`, `src@b9fd3df`): grün, FreeBSD clang **0** Warnungen, Windows MSVC Meldungsliste identisch mit Lauf `52131251942` (einzige Abweichung: die vorhandene C4456 in `exchange.cpp` steht 7 Zeilen tiefer, 419 → 426). Client-CI `52379769222` grün (`cl:[F-18]`).
Laufzeitkopie `/tmp/rt` (Programme) und Test-DB danach zurückgesetzt, Test-MariaDB beendet.

### ⚑ Projektinhaber
(1) Neue **`game`** (alle Kerne + Auth) aus `ki` ab `src@b9fd3df` (die `db` ist nicht betroffen, kann aber wie immer aus demselben Build kommen); (2) **Client gleichzeitig**: neue `Metin2.exe` (CI-Artefakt `m2dev-client-src`) und Pack `uiscript` – **Server und Client nur zusammen**: eine alte exe zeigt Gegenstände an Feld 12–23 nicht an, der Handel ginge trotzdem durch; (3) im Spiel prüfen (`cl-src:Documents/client_design.md` Kap. 3.2, Zeile `[F-18]`): 24 Felder je Seite, 3-hohe Waffe in der unteren Hälfte, Partner sieht alles am selben Platz.

## `[F-09]` Maximalstufe 115 (28.12.2026)

- **Auftrag (Projektinhaber, wörtlich):** „bitte danach noch bearbeiten, max level 115, nicht 120“.
- **Änderung:** `srv:share/conf/game.txt` `PLAYER_MAX_LEVEL: 120` → `PLAYER_MAX_LEVEL: 115` (nur diese Zeile). Kein Code geändert: `gPlayerMaxLevel` wird aus `game.txt` gelesen und auf `PLAYER_MAX_LEVEL_CONST` (120) begrenzt (`src/game/config.cpp` Z. 942–946).
- **Verhalten (aus dem Code geprüft):** Stufenaufstieg über 115 nicht möglich (`char.cpp` Z. 3105), auf Stufe 115 keine EXP mehr (`char.cpp` Z. 3174), Fertigkeits-EXP ebenso (`char_skill.cpp` Z. 422/450). Charaktere, die schon über 115 sind, behalten ihre Stufe, bekommen aber keine EXP mehr.
- **Unverändert:** EXP-Tabelle bis 120 und die 64-Bit-Fixes aus `[F-07b]`; Anheben bis 120 ist ohne Umbau nur über `game.txt` möglich. Quests und Client haben keine feste 120-Grenze (geprüft: keine Stufenvergleiche ≥ 115 in den Quests, Client ohne eigene Maximalstufe). Die Website-ZIP (`[W-01]`, nicht im Repo) zeigt im EXP-Balken noch bis 120.

---

## `[R2-07]`/`[G-12]` — Pflicht-Migrationen beim Start prüfen (Run2 B2)

Stand 29.12.2026 · Claude (Unteragent) · Auftrag Projektinhaber: „Ja starte parallel“ (B1–B3). Befund: Run2check `[R2-07]`, Audit Run 1 `[G-12]`.

- **Vorher:** `db` prüfte nur `f16_inventory_4pages`; kein anderes Skript trug sich ein.
- **Pflicht (gegen den Code geprüft):** `account`: `f05a` (Argon2id-Spalte), `f05b` (`account_mail_queue`, E-Mail eindeutig/NULL); `player`: `2b16` (`highscore`), `f12a` (`db` spiegelt Namen bis 64 Zeichen), `f07b` (`exp` als uint32), `g16` (`player_deleted`), `f15` (`won`), `f16` (Feldnummern). **Nicht Pflicht:** `5c` (`log.cpp` schreibt ohne `DELAYED`, läuft auch auf MyISAM), `3d` (Engine), `1e` (Aufräumen) – kein Eintrag, keine Prüfung.
- **Mechanismus:** `schema_migration` je Datenbank (`player`, `account`). Jedes Pflicht-Skript trägt sich am Ende per `INSERT IGNORE` ein; `player.sql`/`account.sql` enthalten die Einträge. Namensliste `src/common/schema_migrations.h`. `db` (`CClientManager::CheckSchemaMigrations`) prüft `player`, die Auth (`DBManager::CheckSchemaMigrations`, Aufruf in `game/config.cpp` nach dem SQL-Verbinden) prüft `account`; fehlt etwas: `syserr` `[R2-07]` mit allen fehlenden Dateien, Exit-Code 1. Spielkerne prüfen nicht.
- **Bestand:** `srv:sql/migration/register_existing.sql` erkennt eingespielte Migrationen über `information_schema` und trägt sie ein; `f16` (nur Datenverschiebung, nicht erkennbar) trägt es nie ein. Ein Skript, das ungeprüft alles als eingespielt markiert, gibt es bewusst nicht (Neuinstallation: Einträge stehen im Schema).
- **Übersicht:** `srv:sql/migration/README.md` (Reihenfolge, DB, Zweck, Voraussetzung, Wiederholbarkeit, Server stoppen, nötig ab Commit), Verweis in `sql/Readme.txt` Abschnitt 7, `db.md` Abschnitt 5a.
- **Geändert:** `src`: `common/schema_migrations.h` (neu), `db/ClientManager.cpp`/`.h`, `game/db.cpp`/`.h`, `game/config.cpp` (`fc1271f`). `srv`: `sql/player.sql`, `account.sql`, 7 Skripte, `register_existing.sql` (`243ab44`); `README.md`, `Readme.txt` (`9bf0b3d`). Keine Protokoll- oder Client-Änderung.
- **Tests** (MariaDB 10.11, Build RelWithDebInfo aus `597187f` + `[R2-07]`; eigene Netz-/Mount-Umgebung mit eigener MariaDB-Kopie, damit parallele Agenten nicht gestört werden):
  - Stand `main` (`baece27`): `register_existing.sql` meldet alle acht `FEHLT`; alle Migrationen zweimal → Einträge, Schema und geprüfte Daten beim 2. Lauf identisch; danach erkennt `register_existing.sql` alle (Einträge außer `f16` vorher gelöscht); gezielt zurückgebaute Spalten/Tabellen/Index → `FEHLT`.
  - Neuinstallation aus `sql/*.sql`: alle Einträge vorhanden, `db`, Auth, Kern starten.
  - Bestehende Test-DB ohne Einträge: `db` und Auth verweigern mit Liste; nach `register_existing.sql` Start.
  - `won` entfernt + Eintrag gelöscht: `db` Exit 1 („`f15_won.sql`“), nach `f15_won.sql` Start; nur `f16`-Eintrag gelöscht: bleibt `FEHLT`, Exit 1; `f05b`-Eintrag gelöscht: Auth Exit 1.
  - Regression: `flow2b`, `actions.py`, `t2d16` 51/51, `tadmin` 38/38, `tload` 11/11, `t2d.py all` 51/51, `[F-15]` `ta` 8/8 + 1/1, `[F-16]` 29/2/5/3, `t05b.py all` 47/47, Fuzzing Server lebt. (`t2d.py` 47/48 im ersten Lauf, weil der Testumgebung die Adresse `192.0.2.x` fehlte; mit Adresse 51/51.)
  - CI `ki` (Lauf `52567744047`, `src@fc1271f`): grün.
- **Grenzen:** geprüft wird der Eintrag, nicht das Schema selbst (aus alter Sicherung zurückgespielte Einzeltabellen fallen nicht auf). Nicht mit ASan gebaut. Windows nur im CI gebaut.
- ⚑ **Projektinhaber:** `register_existing.sql` einmal auf bestehenden Datenbanken, **vor** den neuen Programmen (TODO, Pflichtliste).

## `[R2-15]`/`[G-13]` — Tests im Repo und in der CI (Run2 B3)

Stand 29.12.2026 · Claude (Unteragent B3) · nur `[R2-15]` (+ `[G-13]`, LSan-Unterdrückung aus `[R2-06]`). Auftrag Projektinhaber 29.12.2026 17:17 (wörtlich): „Ja starte parallel“ (B1, B2, B3 parallel).

- **Branch-Prüfung:** nur `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`). Keine Quelldatei von B1/B2 geändert.
- **Commits:** `src@f7be3fd` (tests/), `src@a7ea598` (CI), Korrekturen aus den CI-Läufen `src@51b059d`, `src@610f4d7`, `src@39ae081`, `src@6314c6e`, `src@61fc878` (Suite `shop` von B1, Testclient); `cl-src@7c586f6` (`tools/python/keycheck_all.py` + Baseline), `cl-src@c0c5184` (Client-CI); Doku (diese, `cl-src` DONE/TODO).

### `tests/` (Aufbau, Einzelheiten `tests/README.md`)
- `run.sh`/`run.py`: Gruppen und Suiten (`run.sh --list`), je Gruppe Ausgangszustand → Server → Suiten → Stopp mit SIGTERM → Sanitizer-Prüfung; Ergebnis `$M2T_WORK/logs/summary.txt`, Exit ≠ 0 bei FAIL oder Sanitizer-Fund.
- `harness/`: `env.sh` (alle Pfade/Ports per `M2T_*`, nichts fest auf `/tmp`), `db.sh` (Wegwerf-`mariadbd` mit eigenem Datenordner oder vorhandener Server/CI-Container), `setup_db.py` (Schema aus `srv:sql/*.sql`, dazu `register_existing.sql`; SQL-Benutzer, Testkonten `kitest`/`kitest2`/`kitest3`, Admin-Passwort und Löschcodes **zufällig erzeugt**, Argon2id über das gebaute `pwhash`; nur in `$M2T_WORK/secrets/secrets.json`, 0600), `runtime.py` (Laufzeit wie `install.py`: Kopie von `share/conf` mit ersetzten SQL-/Admin-/DB-Port-Zeilen, `data` als Verweis, Quests mit dem gebauten `qc`), `gen_layout.py` (Paket-Layout für den Testclient aus `packet_headers.h`/`packet_info.cpp` statt veralteter `layout.json`/`hdr.json`), `setup_chars.py` (Charaktere über das Protokoll, einmal ins Spiel), `fixture.sh`, `srv.sh` (PID-Dateien, Port-Versatz `M2T_PORT_OFFSET`, 12 s Einschwingzeit), `check_san.py`, `lsan.supp`.
- `client/`: **ein** Testclient statt der Kopien in `/tmp` (`m2client.py`, `qlib.py`, `f03lib.py`, `wlib.py`, `flib.py`, `gcommon.py`) + `m2t.py` (Ports, Konten, SQL, PID/kill -9).
- `suites/`: `basic` (smoke, flow2b, actions), `fuzz`, `netguard` (`t2d`), `admin` (`tadmin`), `dupe` (`f03`), `trade` (`f18` main/full/k9), `won` (`f15` ta/tb/tc/td), `inventory` (`f16` full a/b), `shop` (`t_b1.py` von B1, `[R2-01]`), `delete` (`g16`, `g05`), `switch` (`n6`).
- `packets/`: `compare_sizes.py` – `sizeof` aller gleichnamigen `TPacketCG*`/`TPacketGC*` Server ↔ Client aus den **aktuellen** Headern (Client-Shim zur Laufzeit aus `StdAfx.h`/`ItemData.h` erzeugt): 142 gemeinsam, 138 gleich, 4 bekannte, begründete Unterschiede in `size_baseline.txt` (`TPacketGCShopStart` owner_vid getrennt gelesen, `TPacketGCSkillLevel`/`TPacketGCTargetCreate` Namensgleichheit mit `…New`, `TPacketCGMessengerRemove` beidseitig unbenutzt); `run_dispatch.sh` – `[2b-10]`-Gerüst (gcc + clang, ASan/UBSan) 321/321.
- **Zugangsdaten:** kein Passwort/Schlüssel im Repo; `/tmp/tc/acc` und die Konfigurationswerte wurden weder gelesen noch übernommen; die Suiten holen Konten/Admin-Passwort aus `m2t`. Geprüft per Suche über `tests/`.

### Fuzz-Phase `game` (0 Sitzungen seit `[F-18]`)
- **Ursache (belegt):** NETGUARD zählt Login-Fehlversuche je Quell-IP (10 → 60 s Sperre, `net_guard.cpp` `RecordLoginFailure`). Alle Phasen liefen von 127.0.0.1; die Fuzz-Phase `login` (zufällige `LOGIN2`) löste die Sperre aus – Run 2 `reg_r2_asan_on`: `syserr` 16:05:26 „127.0.0.1 blocked for logins for 60 s after 10 failed attempts“, die Phase `game` startete 16:05:38 und dauerte 45 s, lag also ganz in der Sperre.
- **Behebung (nur Tests):** jede Suite bekommt eine eigene Quelladresse aus `127.0.1.0/24` (`M2T_CLIENT_IP`, `fuzz.py` allein: `127.0.2.<phase>`); die Schutzfunktion bleibt aktiv. Ergebnis: `game seed 12 sessions 17 packets 1991 alive True` (lokal), CI ebenso > 0 Sitzungen.

### Sanitizer
ASan+UBSan-Build (Debug, clang, `-fno-sanitize=vptr,function,alignment` wie bisher). `lsan.supp` enthält nur die in Run 2 klassifizierten Exit-Reste (`[R2-06]`: `Cube_init/Cube_load`, `Blend_Item_*`, `DESC_MANAGER::CreateLoginKey`, `CClientManager::QUERY_AUTH_LOGIN`/`InsertLogoutPlayer`/`CreateItemCacheSet`/`PutItemCache`) und die offenen echten Leaks `[R2-05]` (`ItemAwardManager::Load`) und `[G-16a]` (`__QUERY_PLAYER_DELETE`, in Gruppe `delete` bestätigt: 8 Objekte/704 Byte) – **wer sie behebt, löscht die Zeile**. Exit-Reste je Kern wie Run 2: `Cube_load` 428 Objekte/12.478 Byte + `Blend_Item_load` 7/336 = 435/12.814. Kein ASan-/UBSan-Fund, kein nicht unterdrückter Leak in allen Gruppen.

### Läufe
- **Lokal** (Build `src@597187f`, Port-Versatz 500, 2 CPU-Kerne): Lauf `all` nach den Korrekturen 35/37 PASS – `switch` und `admin` scheiterten an der fehlenden Einschwingzeit; mit `src@39ae081` beide PASS (Wiederholungslauf `switch admin` 4/4, danach `admin` noch einmal 2/2). Alle Gruppen Sanitizer sauber. **Build `src@6314c6e`** (mit `[R2-01]` von B1 und `[R2-07]` von B2, frische Einrichtung): `ci` + `shop` 20/20 PASS in 728 s.
- **Unterwegs gefunden und in den Tests behoben:** Startgegenstände der Erst-Login-Quest verfälschten Handelszählungen (→ Charaktere einmal ins Spiel vor dem Sichern), 0 Yang machte D5/D7 wertlos (→ 10 Mio. Yang im Ausgangszustand), `IsHack()` sperrt `/phase_select` in den ersten 10 s eines Kerns (→ Einschwingzeit), Speicher: ASan-Kern ~0,8–1 GB (→ die meisten Gruppen mit 1 Kern, Quarantäne 64 MB).
- **CI** siehe unten.

### CI (`[G-13]`)
- `src:.github/workflows/main.yml`: neuer Job **`linux-asan`** (ubuntu-24.04, clang 18, MariaDB 11.8 als Service-Container nur auf 127.0.0.1; `setup_db.py` ersetzt das leere Root-Passwort sofort durch ein erzeugtes), Checkout `m2dev-server` und `m2dev-client-src` (sparse) vom gleichen Branch, Build `game db qc pwhash`, `tests/packets`, `tests/run.sh --setup ci`, Logs als Artefakt (ohne `secrets/`), läuft nicht auf `main`. Alle Actions per Commit-SHA mit Versionskommentar: `actions/checkout` v4.4.0, `actions/upload-artifact` v4.6.2, `vmactions/freebsd-vm` v1.6.2 (Client zusätzlich `microsoft/setup-msbuild` v2.0.0) – jeweils der Stand, auf den das bisherige Major-Tag zeigte.
- `cl-src`: Job **`python-tools`** (`test_moneyinput.py` + `keycheck_all.py` gegen `m2dev-client` sparse); `keycheck_all.py` liegt jetzt in `cl-src:tools/python/` mit `keycheck_baseline.txt` (41 bekannte Befunde, Exit 1 bei neuem).
- Push startet weiterhin keinen Lauf (`[3a-07]`), Läufe per `gh workflow run main.yml --ref ki`.
- **Ergebnis:** Lauf **`52600967748`** (`src@61fc878`): alle drei Jobs grün – `linux-asan` 16:22 min (Build ~2,5 min, Paketgrößen 142/138/4 bekannt/0 neu, Rahmengerüst 321/321 gcc + clang, `ci` + `shop` 20/20 PASS in 723 s, alle Gruppen Sanitizer sauber, `fuzz_game` mit Sitzungen), FreeBSD 7:28 min, Windows 5:39 min. Vorläufer: `52576139728` (db.sh-Fehler im Modus external), `52577409370` (Root-Passwort), `52578834603` (`f03_dup` einmal FAIL, danach nicht wieder aufgetreten; seither gibt `run.py` bei FAIL die letzten 20 Zeilen ins Log aus – die CI-Artefakte sind aus dieser Umgebung nicht abrufbar), `52582651270` grün (`src@6314c6e`, 15:17 min). Client: Lauf **`52572161454`** (`cl-src@c0c5184`) grün – `python-tools` 15 s (moneyinput OK, keycheck 41 bekannt/0 neu), Windows 8:50 min. Im CI-Log kein Passwort (geprüft).

### Tests vor jedem Schritt
Siehe `WORKFLOW.md` Ergänzung `[R2-15]` und `tests/README.md`: `tests/run.sh --setup ci` (≈ 12 min lokal mit ASan), für Änderungen an Handel/Inventar/Login/Admin zusätzlich die passenden Gruppen bzw. `all`.

### Offen (TODO)
`[R2-15a]` noch nicht übernommene Tests (Liste in `tests/README.md`), `[R2-15b]` Push startet keinen CI-Lauf (`[3a-07]`), `[R2-06]` Exit-Reste im Code freigeben (dann `lsan.supp` kürzen).

## `[R2-01]`/`[R2-04]` — Privatladen-Preisliste begrenzt (Run2 B1)

Stand 29.12.2026 · Claude (Unteragent B1) · nur Bündel B1 aus `Documents/Run2check.md` (`[R2-01]` + `[R2-04]`). Auftrag Projektinhaber 29.12.2026 17:17 (wörtlich): „Ja starte parallel“ (Start von B1, B2, B3 parallel).

- **Branch-Prüfung:** nur `ki`; `main` unverändert (srv-src `ff37302`, srv `baece27`, cl-src `1fa22c8`, cl `565a4a0`).
- **Commits:** `src@d62fde9` (Code), Doku (diese, `Run2check.md`-Status in allen vier Repos).

### Ursache `[R2-01]` (KRITISCH, in Run 2 mit ASan ausgelöst)
`CInputMain::MyShop` prüfte `bCount` (BYTE, bis 255) nur gegen die Paketlänge. `CHARACTER::OpenMyShop` sammelte je angebotener Sorte einen Preis in `itemkind` und schrieb – nur wenn der Spieler ein Seidenbündel (71049) hat – **jede** Sorte in `TItemPriceListTable header` (lokale Stack-Variable, `aPriceInfo[SHOP_PRICELIST_MAX_NUM]` = 40). Mit ≥ 41 verschiedenen Gegenständen (seit `[F-16]` 180 Inventarfelder) schrieb ein selbst gebautes `CG::MYSHOP` hinter den Puffer → Kern-Absturz (ASan `stack-buffer-overflow` in `char.cpp:751`). Beim Nachprüfen zusätzlich gefunden (gleiche Fehlerart „festes Feld ohne Grenze gefüllt“):
- **`CShop::SetShopItems`:** das Laden-Raster ist 5 × 9 = **45** Felder, `m_itemVector` aber nur 40 Einträge. Ein `display_pos` 40–44 (vom Client, Privatladen) bestand `CGrid::IsEmpty` und wurde **hinter den Vektor** geschrieben (Heap). Gleiches galt für NPC-Läden, wenn `FindBlank` ein Feld ≥ 40 liefert. Außerdem erhöhte die Schleife `pTable` nur am Ende – nach jedem `continue` lasen alle folgenden Durchläufe denselben (abgelehnten) Eintrag.
- **`ConvertToShopItemTable`** (`shop_table_ex`, Server-Daten): `shopTable.items[iPos]` mit `iPos` aus `FindBlank` ohne Prüfung auf `-1`/≥ 40 (im Repo gibt es derzeit keine `shop_table_ex`-Datei – nur vorsorglich).
- **`db` `CItemPriceListTableCache::UpdateList`:** las `aPriceInfo + byCount` (bis 255) **vor** der Grenzprüfung; `&tmpvec[0]` auf leerem Vektor (undefiniert).
- **`db` `MyshopPricelistUpdate`:** prüfte `byCount >= 40` → ein Laden mit genau 40 Sorten wurde **nie** gespeichert („count overflow!“). Mit der neuen Kappung auf 40 wäre das der Normalfall geworden.

### Änderungen (`src@d62fde9`)
- `game/input_main.cpp` `CInputMain::MyShop` Z. 3145–3197: ganze Anfrage verwerfen (Paket verbraucht, Verbindung bleibt, `syserr` + `hack_log` `MYSHOP_ITEM_COUNT`/`MYSHOP_INVALID_ITEM`), wenn `bCount > SHOP_HOST_ITEM_MAX_NUM` (40), `display_pos ≥ 40`, `display_pos` doppelt, Gegenstandsposition doppelt, Position nicht im normalen Inventar (`INVENTORY` Feld < 180, `[F-16]`) bzw. im Drachenstein-Inventar (wie der Client erlaubt), Yang-Preis ≥ `GOLD_MAX` oder Won-Preis > `WON_MAX` (`[F-15]`).
- `game/char.cpp` `OpenMyShop` Z. 592–598: zweite Absicherung `bItemCount > 40` → Abbruch; Z. 755–767: Preisliste nur bis `SHOP_PRICELIST_MAX_NUM`, `byCount` = tatsächliche Anzahl, Kürzung im `syserr` (kann nach der Eingangsprüfung nicht mehr vorkommen).
- `game/shop.cpp` `SetShopItems` Z. 91–97 (Eintrag per Index), Z. 144–150 (Feld ≥ `m_itemVector.size()` → `syserr`, übersprungen).
- `game/shop_manager.cpp` Z. 496–501: `FindBlank` `-1`/≥ 40 → Gruppe abgelehnt (`syserr`).
- `db/Cache.cpp` `UpdateList` Z. 196–201 (Grenze zuerst), Z. 236–237 (`tmpvec.data()` nur bei > 0 Einträgen).
- `db/ClientManager.cpp` `MyshopPricelistUpdate` Z. 2158–2163: 40 Einträge erlaubt (`>` statt `>=`), Meldung mit Anzahl/Besitzer.
- **`[R2-04]`** `game/shop.cpp` `CShop::Buy` Z. 251–264 und `game/shopEx.cpp` `CShopEx::Buy` Z. 146–158: Preis (× 3 bei fremdem Reich) in 64 Bit, < `GOLD_MAX` sonst Kauf abgelehnt (vorher konnte ein Preis ≥ 2³¹ durch `(int) dwPrice` negativ werden und dem Käufer gutschreiben); Steuer `dwPrice * iVal / 100` in 64 Bit (Z. 373/379/392; vorher 32-Bit-Überlauf ab ~43 Mio. Yang bei 100 %).
- **Protokoll unverändert**, kein Client-Update, keine Tabelle/Migration. Der normale Client schickt höchstens 40 Einträge, `display_pos` 0–39 und eigene Inventarfelder – für ihn ändert sich nichts.

### Weitere Stellen geprüft (kein gleicher Fehler)
Handel (`exchange.cpp`, seit `[F-18]` `display_pos`-Prüfung), Lager/Itemshop (`CSafebox::Add` prüft jede Position, `LoadSafebox`/`LoadMall`), `CShopEx` (Schleifen fest bis 40, `Buy` prüft Reiter), `CShop::Buy`/`BroadcastUpdateItem` (Index < Vektorgröße), Preisliste `db` → `game` (`RESULT_PRICELIST_LOAD*` begrenzt schon auf 40, `UseSilkBotaryReal` vertraut der `db`).

### Tests (Linux, isolierte Testumgebung mit eigener MariaDB-Kopie, Release und ASan/UBSan; eigener Netz-/Mount-Namensraum, damit die parallelen Bündel B2/B3 nicht gestört werden)
Regressionstest **`/tmp/b1/t_b1.py`** (`main`/`restore`, Ablauf `/tmp/b1/run.sh`; nicht im Repo – B3 übernimmt Tests ins Repo).

| Test | Release | ASan/UBSan | Inhalt |
|---|---|---|---|
| PoC `/tmp/run2/poc_pricelist.py` 45 / 60 Sorten | Kern lebt | **Kern lebt, kein ASan-Bericht** | vorher Absturz `stack-buffer-overflow`; jetzt `syserr` „MYSHOP: too many items 45/60“, Laden nicht offen, Verbindung bleibt |
| `t_b1.py main` | 22/22 | 22/22 | abgelehnt: 41/45/255 Einträge, `display_pos` 40/255, doppeltes Feld, doppelte Inventarposition, Zelle 180 (Ausrüstung), Fenster 0/Lager, Yang `GOLD_MAX`/2³²−1, Won `WON_MAX`+1 – je ohne Laden, mit genauer `syserr`-Zeile, Kern läuft; **legitim:** 40 Sorten + Seidenbündel → Laden mit 40 Feldern, Preise korrekt, kein Fehler, Seide bleibt; neu einloggen + Seidenbündel benutzen → **40 `MyShopPriceList`-Befehle** mit den Preisen; Laden mit 3 Sorten |
| `db` beenden → `myshop_pricelist` | 40 Zeilen | 40 Zeilen | Preisliste in der Tabelle |
| `t_b1.py restore` (nach Neustart) | 1/1 | 1/1 | Preisliste aus der Tabelle wiedergegeben (40) |
**Regression** (gleiche Umgebung), Release / ASan+UBSan: `[F-15]` `td.py` 16/16 / 16/16, `[F-03]` `dup.py` 13/13 / 13/13, `[F-18]` `t18.py main` 21/21 / 21/21, `[F-16]` `post.py` 29/29, `persist` 2/2, `full.py a` 5/5, `full.py b` 3/3 (beide Builds), `actions.py` ohne Framing-Fehler (beide), `t2d.py all` 51/51 (beide), Fuzz `fuzz.py` handshake/login/game: Server lebt (beide; im ASan-Lauf kam die `game`-Phase auf 0 Sitzungen, Release 1 Sitzung/141 Pakete). Hinweis: im ersten Release-Lauf scheiterten `td`/`dup` an einem vollen Inventar (Testgegenstände aus `t_b1.py` nicht entfernt – Testskript-Fehler, `run.sh` räumt jetzt per SQL auf) und `t2d` p2p (Testumgebung ohne lokale 192.0.2.0/24) – nach Korrektur der Umgebung 16/16, 13/13, 51/51. `syserr`: nur die erwarteten `MYSHOP: …`-Zeilen der Ablehnungstests plus bekannte Einträge. ASan/UBSan: **keine** Laufzeitfehler, LeakSanitizer beim Beenden nur die bekannten Reste (`cube.cpp:408`, `blend_item.cpp:94`, `db` Login-/Item-Cache-Daten, `[R2-06]`), nichts aus Laden/Preisliste.
**CI `ki`** (Lauf `52572395961`, `src@d62fde9`): grün, FreeBSD clang **0** Warnungen, Windows MSVC Meldungsliste wie Lauf `52379617941` (nur Zeilen verschoben) bis auf **eine C4267 weniger** in `char.cpp` (entfallenes `header.byCount = itemkind.size()`).
Gemeinsame Laufzeitkopie `/tmp/rt` und gemeinsame Test-MariaDB nicht verändert (nur gelesen/kopiert); eigene Kopie beendet.

### ⚑ Projektinhaber
Neue **`game`** (alle Kerne + Auth) **und `db`** aus `ki` ab `src@d62fde9` einspielen (zusammen mit dem Stand von `[R2-07]`: vorher `register_existing.sql`, siehe Pflichtliste). Kein Client-Update, keine Migration. Optional im Spiel: Privatladen mit Seidenbündel und 40 verschiedenen Gegenständen öffnen, schließen, neu einloggen, Seidenbündel benutzen → alle 40 Preise vorgeschlagen.

## `[R2-05]`/`[G-16a]` — Speicherlecks in db behoben (Run2 B4)

- **Zeit:** 29.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber):** „ja weiter mit b4 und b5“ (hier nur B4).
- **Branch:** `ki`; `main` unverändert.

### Ursachen
- **`[R2-05]`** `ItemAwardManager::Load` legt je Award ein `TItemAward` mit `new` an; `DeleteAwardId` (`GD::DELETE_AWARDID`) trug den Zeiger aus beiden Containern aus, ohne `delete`. Der Manager gab beim Beenden auch die übrigen Einträge nicht frei.
- **`[G-16a]`** `__RESULT_PLAYER_DELETE` gab `ClientHandleInfo` auf keinem Weg frei.

### Behoben (`src/db/`)
- `ItemAwardManager.h`/`.cpp`: `m_map_award` besitzt die Einträge (`std::unique_ptr<TItemAward>`); `m_map_kSetAwardByLogin` verweist nur. `ClientManager.cpp` `DeleteAwardId`: erst aus dem Set austragen, dann `erase(it)` (gibt frei).
- `ClientManagerPlayer.cpp` `__RESULT_PLAYER_DELETE`: `std::unique_ptr<ClientHandleInfo>` – Freigabe auf allen Wegen.

### Gleiches Muster in den übrigen Ergebnis-Handlern (geprüft, echte Fälle behoben)
1. `ClientManager.cpp` `AnalyzeQueryResult`, „Peer nicht mehr da“ (Kern beendet/getrennt, Antwort noch in der Warteschlange): nur `delete qi`, die Nutzdaten (`ClientHandleInfo` aller Lade-/Lager-/Login-/Lösch-Anfragen, `TItemPricelistReqInfo`) blieben liegen. Jetzt je Anfragetyp freigegeben.
2. `ClientManagerLogin.cpp` `RESULT_LOGIN_BY_KEY`, SQL-Fehler: `delete info` ohne `pAccountTable`. Jetzt gibt der Destruktor von `ClientHandleInfo` (`ClientManager.h`) `pSafebox` **und** `pAccountTable` frei (die zwei Zeilen in `RESULT_LOGIN` dafür entfallen).
3. `RESULT_LOGIN_BY_KEY`, `player_index` in der ersten Abfrage leer, in der direkten Nachfrage vorhanden: `return` ohne Freigabe → `delete info` (nur durch Lesen belegt, nicht nachgestellt).
- Ohne Befund: `RESULT_LOGIN`, `RESULT_SAFEBOX_*`, `RESULT_COMPOSITE_PLAYER`, `RESULT_HIGHSCORE_REGISTER`, `RESULT_PRICELIST_LOAD*`, `RESULT_GUILD_ADD_MEMBER*`, `RESULT_PLAYER_INDEX_CREATE` (reicht weiter).
- Protokoll, Antworten und SQL unverändert; kein Client-Update, keine Migration.

### Tests
- Neu `tests/suites/dbleak/leaks.py` (Gruppe `dbleak`): Item-Award abholen + `DELETE_AWARDID` (abgeholt/nicht abgeholt/erneut, ein Eintrag bleibt bis zum Beenden), `LOGIN_BY_KEY` mit SQL-Fehler, `kill -9` des Kerns mit wartenden Anfragen. (`tadmin` sendet nur eine unbekannte ID.) `delete` und `dbleak` sind jetzt in der CI-Auswahl; beide Zeilen aus `lsan.supp` Abschnitt B entfernt (`[R2-15c]`).
- **Vorher** (ASan, Code `c58d553`, ohne die zwei Unterdrückungen): `delete` 704 Byte/8 Objekte (`__QUERY_PLAYER_DELETE`); `dbleak` 1.498 Byte/7 Belegungen (`ItemAwardManager::Load` 3 Objekte, `QUERY_LOGIN_BY_KEY`, `QUERY_SAFEBOX_LOAD`).
- **Nachher:** `delete`, `dbleak`, `admin` und `--setup ci` (25/25 PASS): ASan 0, UBSan 0, LSan 0.

### CI (`ki`)
- Lauf `52632854245` grün: `linux-asan` (25/25 PASS, ASan/UBSan/LSan sauber), FreeBSD clang 0 Warnungen, Windows MSVC Meldungsliste wie Lauf `52600967748`.
- Vorher `52615548289` und `52624878645` (beide nur `linux-asan` rot, `f03_dup`; `delete`/`dbleak` PASS, kein Leak; Wiederholung des ersten Laufs blieb bei GitHub in der Warteschlange) und `52629014555` (mit Diagnoseausgabe). Ursache: Testfehler in `tests/client/f03lib.py` `open_safebox` – der Menüpunkt „I want to use the Storeroom.“ wurde nicht erkannt und stattdessen der erste Eintrag gewählt; steht „Exchange Yang and Won“ vorn (Reihenfolge wechselt zwischen Quest-Übersetzungen/Läufen), ging das Lager nicht auf. Behoben, unabhängig vom `db`-Fix.

### ⚑ Projektinhaber
Neue **`db`** aus `ki` einspielen.

### Beobachtungen (nicht geändert, eigene Schritte)
- Abgeholte Item-Awards bleiben bis `DELETE_AWARDID` bzw. Neustart der `db` im Cache (erreichbar, kein Leak).
- `RESULT_PRICELIST_LOAD*` rufen `mysql_fetch_row` ohne Prüfung auf ein leeres Ergebnis auf (bei SQL-Fehler vermutlich Absturz der `db`; nur durch Lesen, nicht nachgestellt).

## `[R2-02]`/`[G-11]` — Sperren über alle Kerne, Lager-Passwort gehasht (Run2 B5)

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 29.12.2026 21:43):** „ja weiter mit b4 und b5“ (hier B5; B4 = `c65282d`).
- **Branch:** `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, `cl-src` `1fa22c8`, `cl` `565a4a0`).
- **Commits:** Code `src@489fbe9`; Migration/Schema/`db.txt` `srv@0782dc8`; Tests `src@6dfb888`; Doku dieser Eintrag.

### `[R2-02]` – Fehlversuchssperre in `db` statt je Kern
- **Vorher:** `net_guard.cpp` zählte je Kernprozess (`s_mapSecretFail`); 13 Kerne = 13-mal so viele Versuche, Neustart eines Kerns setzte zurück.
- **Jetzt:** `db` – der eine Prozess, der jede Lager-Passwort- und Löschprüfung ohnehin selbst macht – zählt je Konto und Geheimnis (`src/db/SecretGuard.cpp`). Ablauf je Anfrage (`GD::SAFEBOX_LOAD`, `GD::MALL_LOAD`, `GD::SAFEBOX_CHANGE_PASSWORD`, `GD::PLAYER_DELETE`): gesperrt → sofort `DG::SECRET_LOCK` (neu, `0x914A`, `TPacketDGSecretLock`) ohne SQL und ohne Prüfung; sonst prüfen, falsch → normale Antwort („falsch“) + zählen, beim Erreichen der Grenze zusätzlich `DG::SECRET_LOCK` mit `bStarted = 1`; richtig → Zähler weg. Beim Lager/Mall/Ändern wird nach der SQL-Antwort **noch einmal** auf eine inzwischen begonnene Sperre geprüft (Anfragen, die parallel über mehrere Kerne unterwegs waren).
- **Grenzen/Schlüssel unverändert:** `SAFEBOX_PASSWORD_FAIL_LIMIT`/`_BLOCK_TIME`, `DELETE_CODE_FAIL_LIMIT`/`_BLOCK_TIME` aus `game.txt`/`CONFIG` des Kerns reisen mit jeder Anfrage (`TSecretGuardLimits` in `TSafeboxLoadPacket`, `TSafeboxChangePasswordPacket`, `TPlayerDeletePacket`). `SAFEBOX_PASSWORD_CHANGE_INTERVAL` und „1 Löschanfrage je Sekunde“ bleiben Ratengrenzen **je Kern** (die Sperrentscheidung liegt in `db`, Anfragen nach Sperrbeginn werden dort abgelehnt). Zählt weiter: jede abgelehnte Löschung (falscher Code, Stufengrenzen, Charakter nicht gefunden); Serverfehler (`[G-16]`, SQL-Fehler, nicht prüfbarer Hash) zählen nicht.
- **Kern:** merkt sich nur gemeldete Sperren (`netguard::OnSecretLock`/`SecretLockRemaining`/`ClearSecretLock`), antwortet dann ohne Anfrage an `db`. Meldungen wie bisher: Chat „[Storeroom] Too many wrong passwords. Try again in %d minutes.“, `syserr` `NETGUARD: account N: … locked for S s after K wrong entries` (Kern, der den Sperrbeginn meldet), `hack_log` `SAFEBOX_PASSWORD_LOCK`/`DELETE_CODE_LOCK`, beim Löschcode Trennen nach 3 s. Neu in `db`: `syserr` `SECRETGUARD: account N: … (all cores)`, `syslog` `PLAYER_DELETE REFUSED: account N locked`.
- **Uhr:** `std::chrono::steady_clock` in `db` (Zeitumstellung/NTP ohne Wirkung). **`db`-Neustart:** laufende Sperren stehen in `player.secret_lock` (`locked_until` = Uhr der Datenbank), werden beim Start gelesen (`syslog` „N running lock(s) restored“), abgelaufene Zeilen löscht `db` (Start, alle 10 min). Zähler unterhalb der Grenze gehen beim Neustart verloren (bewusst: Spieler können `db` nicht neu starten; höchstens `FAIL_LIMIT − 1` zusätzliche Versuche je Neustart).

### `[G-11]` Teil 2 – Lager-/Mall-Passwort gehasht
- **Verfahren:** HMAC-SHA-256 (libsodium) mit Pepper `SAFEBOX_PASSWORD_PEPPER` (`db.txt`) über `"m2sb1"` | `account_id` | Salz (16 Byte, je Speichern neu) | Passwort; gespeichert `sb1$<Schlüssel-ID>$<Salz>$<MAC>` (110 Zeichen, `src/db/SafeboxPassword.cpp`). Schlüssel-ID = erste 4 Byte von HMAC(Pepper, „m2sb key id“), `00000000` = ohne Pepper.
- **Warum nicht Argon2id:** 6 Zeichen sind mit Datenbank + Pepper offline in jedem Fall ratbar (10⁶ Ziffernfolgen × 65 ms ≈ 18 h); der Schutz liegt im Pepper (DB-Leck allein nutzlos) und in der Sperre. Argon2id würde den einzigen Hauptthread von `db` je Eingabe ~65 ms anhalten. Bedrohungsmodell und Betrieb: `db.md` Abschnitt 4.
- **Regeln:** leer/NULL/keine Zeile = `000000` (bleibt leer, kein Hash); Klartext-Altbestand (≤ 6 Zeichen) exakt verglichen und beim ersten richtigen Eingeben (Lager, Mall, Ändern) durch den Hash ersetzt (`OrderedQuery` = gleiche Warteschlange wie Lesen/Ändern, ein späteres Ändern wird nie überschrieben); Ändern speichert immer den Hash. **Groß-/Kleinschreibung jetzt überall exakt** (Ändern verglich bisher ohne, `[G-01]`); sicher, weil das Öffnen schon immer exakt war. Lager und Item-Mall teilen Passwort und Sperre wie bisher.
- **Pepper fehlt:** `SECURITY WARNING: SAFEBOX_PASSWORD_PEPPER is not set in db.txt …` (`syserr` + `syslog`), Hash ohne Server-Geheimnis; < 32 Zeichen → Warnung. Geänderter Pepper → `syserr` „hashed with another SAFEBOX_PASSWORD_PEPPER (key id …, configured …)“, Eingabe abgelehnt, kein Fehlversuch. Eingaben werden nach der Prüfung mit `sodium_memzero` gelöscht; nichts davon im Log.
- **Migration:** `srv:sql/migration/b5_safebox_password_hash.sql` (Pflicht, `schema_migration` `b5_safebox_password_hash`): `safebox.password` → `varchar(128)`, Tabelle `secret_lock`. In `schema_migrations.h`, `register_existing.sql` (Erkennung: Spalte ≥ 110 Zeichen + Tabelle), `player.sql` (Neuinstallation) und `sql/migration/README.md` (Nr. 9). `share/conf/db.txt`: Schlüssel `SAFEBOX_PASSWORD_PEPPER = ""` mit Hinweis angehängt.
- **Nicht Teil von B5:** Löschcode (`account.social_id`) bleibt Klartext → TODO `[G-11]` Teil 3 (Registrierung, `pwhash`, Website betroffen).

### Tests
- **Neu** `tests/suites/secret/b5.py` (Gruppe `secret`, 2 Kerne, CONFIG `SAFEBOX_PASSWORD_BLOCK_TIME 300`, `_CHANGE_INTERVAL 2`, `DELETE_CODE_BLOCK_TIME 30`; jetzt in der CI-Auswahl, ~4 min): **42/42 OK** (ASan-Build, ASan/UBSan/LSan sauber). Belege u. a.:
  - Klartext `Ab12cd` → Mall offen, danach `sb1$…` (110 Zeichen), `syslog` „safebox password converted to a hash“; Ändern mit anderer Schreibweise → abgelehnt; Ändern richtig → neuer Hash (neues Salz); Mall mit altem Passwort falsch, mit neuem offen; Lager über den NPC mit neuem Passwort offen.
  - **Kernübergreifend:** 4 falsche Passwörter auf Kern 1 ohne Sperre, Warp nach Kern 2, 5. Fehler dort → Sperre (Chat, `syserr` Kern 2 „account 3: safebox password locked for 300 s after 5 wrong entries“, `syserr` `db` „… (all cores)“, `hack_log`); Kern 2 lehnt das richtige Passwort ab; zurück auf Kern 1 (kannte die Sperre nicht) → von `db` abgelehnt; Zeile in `secret_lock`.
  - **Löschcode kernübergreifend:** 4 falsche Codes auf Kern 1, der 5. auf Kern 2 → abgelehnt + getrennt, `syserr` Kern 2, `hack_log` `DELETE_CODE_LOCK`; Kern 1 danach: `db` lehnt ungeprüft ab („PLAYER_DELETE REFUSED“, keine neue „PLAYER_DELETE FAILED“-Zeile); nach 30 s wird wieder geprüft.
  - Leeres Passwort: Mall mit `000000` offen, Spalte bleibt leer; Ändern `000000` → Hash.
  - Kein Klartext: keine Spalte mit 1–6 Zeichen, Hashes enthalten keinen Klartext, keine Lager-Passwörter und kein Pepper in `syslog`/`syserr` von `db`, Auth, Kern 1/2 (vor und nach dem Neustart).
  - **`db`-Neustart** (ganzer Server): „1 running lock(s) restored“, Konto weiter gesperrt; gespeicherter Hash eines anderen Kontos prüft weiter (Mall offen).
- `tests/run.sh --setup ci` (inkl. `delete` mit `g05_deletecode` – unverändert grün, Sperrmeldung jetzt aus `DG::SECRET_LOCK` – und `dupe`): **27/27 PASS** (10 Gruppen, 1.108 s), ASan/UBSan/LSan in allen Gruppen sauber.
- Harness: `setup_db.py` erzeugt je Einrichtung einen eigenen Pepper (`secrets.json`), `runtime.py` schreibt ihn in die Test-`db.txt`.

### CI (`ki`)
- Lauf `52641312269` (Stand `src@6dfb888`, `srv@0782dc8`) grün: `linux-asan` **27/27 PASS** (inkl. `secret`, 222 s), ASan/UBSan/LSan sauber; FreeBSD clang 0 Warnungen; Windows MSVC: gleiche Meldungsliste (Datei + Code) wie Lauf `52632854245`, eine C4267 weniger in `db/ClientManager.cpp` (entfallenes `strlen` beim Escapen des neuen Passworts).

### ⚑ Projektinhaber
1. Migration `b5_safebox_password_hash.sql` **vor** der neuen `db` (Reihenfolge `srv:sql/migration/README.md`, nach `f16`).
2. `SAFEBOX_PASSWORD_PEPPER` in `db.txt` setzen (`openssl rand -hex 32`), nie ändern, getrennt sichern, nicht ins Repo.
3. **`db` und `game` (alle Kerne + Auth) zusammen** einspielen (Paketformat `game` ↔ `db` geändert). Kein Client-Update.
4. Spieler informieren: beim Ändern des Lager-Passworts zählt jetzt die Groß-/Kleinschreibung.

### Beobachtungen (nicht geändert)
- Kerne mit unterschiedlichen Grenzen in ihrer `CONFIG` zählen mit ihren eigenen Werten (jede Anfrage bringt sie mit) – Werte am besten nur in `game.txt` pflegen.
- Eine von Hand gelöschte Sperre (`secret_lock`) wirkt erst nach `db`-Neustart; Kerne, die sie gemeldet bekamen, lehnen bis zum Ablauf selbst ab (`db.md` Abschnitt 4).

## `[R2-13]`/`[R2-20]`/`[R2-21]` — Warnungen und toter Code im Server (Run2 B7)

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 30.12.2026 05:33):** „Ja mach weiter mit B7“.
- **Modell:** Claude Sonnet 5.6. **Branch:** `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, `cl-src` `1fa22c8`, `cl` `565a4a0`). Nur Server; kein Protokoll, keine Header-ID, kein SQL-Schema geändert.
- **Commits:** `src@6ef3ca1` (R2-13), `src@ddc4110` (R2-20), `src@58fe29a`, `ad1acc9`, `4713bfb`, `519e0d3`, `2400a26`, `49fffb5` (R2-21, je Bereich einzeln zurücknehmbar). Zusammen 110 Dateien, +161/−2091 Zeilen.

### `[R2-13]` Einordnung (Quelle: MSVC-Log Lauf `52641312269`)
Ergebnis: **49 × C4456 und 22 × C4702 geprüft, in keinem Fall wird nach dem Verdecken die falsche Variable benutzt und keine erreichbare Fehlerbehandlung ist betroffen.** Alle behoben; bewusst behalten: keine.

**C4456 (49), alle harmlos:**

| Datei: Zeile (alt) | Variable | Maßnahme |
|---|---|---|
| `db/ClientManager.cpp` 882, 958 | `it` | innere in `itProto`, `itItem` |
| `db/ClientManager.cpp` 2009 | `pkLD` | vorhandene Variable neu belegt (alte ist vorher gelöscht) |
| `db/ClientManagerBoot.cpp` 763 | `item_table` | `pItem` |
| `db/ClientManagerLogin.cpp` 149 | `szQuery` | zweite, gleich große Deklaration entfernt |
| `db/ClientManagerPlayer.cpp` 291 | `c` | `pkItemCache` |
| `game/DragonSoul.cpp` 678, 848 | `it` | äußeren Iterator wiederverwendet (danach unbenutzt) |
| `game/buff_on_attributes.cpp` 41, 77 | `it` | `itAttr` |
| `game/building.cpp` 773 | `r` | `rLand` |
| `game/char.cpp` 969 | `ch` | lag in `if (false) { … goto }` → toter Zweig entfernt, Verhalten gleich |
| `game/char.cpp` 1004, 1019 | `pack`, `ch` | `movePack`; gleiche Zeigerkopie entfernt |
| `game/char_battle.cpp` 1155, 1179 | `pkItem`, `i` | Deklaration entfernt; `n` |
| `game/char_battle.cpp` 2780, 2808, 2843, 2878 | `it` | `itParty`, `itDam` |
| `game/char_item.cpp` 5667 | `item2` | `pkSplitItem` |
| `game/char_manager.cpp` 130, 138 | `it` | `itName`, `itPID` |
| `game/char_skill.cpp` 1936, 1953, 2400 | `iDur` | `iDur2`, `iDur3` (äußerer Wert wird danach nicht gelesen) |
| `game/char_state.cpp` 1219 | `fDist` | `fMoveDist` |
| `game/config.cpp` 1201 | `pMsg` | `pMsgType` |
| `game/cube.cpp` 703, 715, 730 | `iter` | `matIter` |
| `game/exchange.cpp` 426 | `i` | `iSlot` |
| `game/fishing.cpp` 674 | `p` | `packHighscore` |
| `game/guild.cpp` 1404 | `victim` | `pkMember` |
| `game/guild_war.cpp` 620 | `it` | `itMember` |
| `game/input_main.cpp` 474, 3270 | `buf`, `item` | `szError`; gleiche zweite Abfrage entfernt |
| `game/input_p2p.cpp` 144 | `p` | `pChat` |
| `game/item.cpp` 620 | `i` | `k` |
| `game/item_manager.cpp` 95 | `i` | äußere Variable wiederverwendet |
| `game/item_manager.cpp` 960, 993, 1018, 1044, 1066 | `it` | `itDropGroup`, `itMobGroup`, `itLevel`, `itGlove`, `itEtc` |
| `game/mob_manager.cpp` 259, 430 | `i`, `vnum` | `k`, `dwMemberVnum` |
| `game/party.cpp` 1425 | `it` | äußeren Iterator wiederverwendet |
| `game/questnpc.cpp` 216 | `s` | `stArg` |

**C4702 (22 Stellen), unerreichbaren Code entfernt:**

| Datei: Zeile (alt) | Einordnung |
|---|---|
| `common/length.h` 740; `game/blend_item.cpp` 194, 218; `char_item.cpp` 260; `cube.cpp` 557; `utils.cpp` 247; `input_main.cpp` 292 | überflüssiges `return` hinter vollständigem `switch`/`if`/Endlosschleife – harmlos |
| `game/char_item.cpp` 6868 | `return false` hinter Block, dessen Bedingung upstream auskommentiert ist (`CanReceiveItem` liefert dort immer `true`) – unverändert |
| `game/char_horse.cpp` 387–397 | alter Pferdetyp-Zweig hinter dem MR-8-Fix in `CanUseHorseSkill` – MR-8 bleibt |
| `game/input_main.cpp` 2715–2750 | Gildenkasse ein-/auszahlen, upstream abgeschaltet („by mhh“): Handler verbrauchen weiterhin nur das Paket; dadurch auch `__deposit_limit` entfernt |

### `[R2-20]`
`USE_DEBUG_PTR`: 11 `#ifdef`-Zweige in `game/typedef.h` entfernt. Beleg: in keinem Quelltext/CMake definiert, die Klasse `DebugPtr` existiert nicht mehr (`debug_ptr.h` seit `[1c-08]` entfernt).

### `[R2-21]` Entfernt – Nachweis
**Verfahren:** Linux-Build mit `-ffunction-sections` + `-Wl,--gc-sections,--print-gc-sections`; Kandidat nur, wenn das Symbol in **keinem** der Programme `game`, `db`, `qc`, `pwhash` bleibt **und** `grep` über alle vier Repos (C++, Python, Lua/Quests, SQL, Tools, Tests) außer Deklaration/Definition/Kommentar/totem Code keine Verwendung zeigt. Zusätzlich Archive nach Objektdateien ohne ein einziges gebundenes Symbol durchsucht, Header nach Strukturen ohne Verwendung. Gegenprobe: Release-, ASan-, FreeBSD- und MSVC-Build fehlerfrei; zweiter gc-Lauf zeigt nur noch die unten behaltenen Symbole.

| Bereich (Commit) | Entfernt |
|---|---|
| Befehle (`58fe29a`) | `do_b1`–`do_b7` samt `chHori`…`chBall` (in `cmd_info` nicht eingetragen, Deklarationen auskommentiert), `do_fishing` (nicht eingetragen); auch nicht in `share/conf/CMD` |
| `game` (`ad1acc9`) | Angriffstempo-Ausgabe (`ani_print_attack_speed`, `ANI::print_attack_speed`, `FN_race_string`, `FN_weapon_string`); `skill_gwihwan_event` + Info (nie erzeugt); `lotto`, `load_lotto`, `g_set_lotto` (Quest-`give_lotto` und `lotto_drop` nutzen sie nicht); `dice`, `is_regen_exception` (nur im Kommentar), `battle_distance_valid_by_xy`, `GetCaseCRC32`; `CArena::SendPacketToObserver` (nur im Kommentar); `CHARACTER::OnIdle`/`Motion`/`MotionPacketEncode`; `CItem::CreateSocket`/`AddFlag`/`RemoveFlag`/`GetGold`/`IsNewMountItem`; `CPetActor::Mount`/`Unmount`, `CPetSystem::GetByVID`/`DeletePet(DWORD)`; `CPrivManager::Remove{Guild,Empire,Character}Priv`; `CGuild::RequestWithdrawMoney` (einziger Aufrufer war der tote Handler-Teil)/`SendListOneToAll(LPCHARACTER)`; `SGuildMember(LPCHARACTER, …)`; `CLoginData::SetRemainSecs`; `authpw::IsUpgradeAllowed`; `accreg::Config`; `quest::lang::GetTableCount`; `marriage::CManager::Destroy`, `MessengerManager::Destroy`; `CMotion::IsEmpty`; `CBanwordManager::Find`; `TEMP_BUFFER::reset`; `CGroupNode::GetChildNodeCount`; `AccountDB::AsyncQuery`; Client-Seiten in `SecureCipher` (`ComputeClientKeys`, `ComputeChallengeResponse`, `DecryptToken`); Client-Funktionen der Gildenzeichen (`Create`, `SaveBlockFromCompressedData`, `GetBlockCRCList`, `SGuildMark::Clear`, `SGuildMarkBlock::GetCRC`/`CopyFrom`) |
| `db` (`4713bfb`) | `CPacketInfo` + `g_query_info`/`g_item_info` und die auskommentierten Ausgabeblöcke; `CGuildManager::WaitStart` (nur im Kommentar); `CClientManager::Quit`; `CPeer::GetUserCount`; `CPeerBase::Connect`; `CDBManager::PopResult(eSQL_SLOT)`; `CGrid::Print` |
| Bibliotheken (`519e0d3`, `2400a26`) | Dateien `libsql/Statement.{cpp,h}` (`CStmt`), `libsql/Tellwait.cpp`, `libpoly/Base.{cpp,h}`, `libpoly/Symbol.{cpp,h}` (kein Objekt je gebunden; CMake sammelt per `GLOB`); Zähler `m_iCopiedQuery` (nur noch geschrieben); `CAsyncSQL::Setup(CAsyncSQL*)`; `CGrid::Print` (libgame); `CAttribute(width, height)` |
| Strukturen (`49fffb5`) | 33 Typen ohne jede Verwendung (nur Definition): in `packet_structs.h` `TPacketCG{LoginSecure,MessengerAddByName,MessengerRemove,RequestRefineInfo,SafeboxMoney,ShopBuy,ShopSell,StateCheck}`, `TPacketGC{ChangeSpeed,LoginKey,MessengerGuildList,MessengerGuildLogin,MessengerGuildLogout,PartyUnlink,SafeboxMoneyChange,ShopUpdatePrice,StateCheck,SyncPositionElement}`, `TPacketGG{ForkedMapInfo,Party}`, `packet_item_move`/`item_use`/`mount`/`motion`; in `tables.h` `TConnectTable`, `TPacketDGDirectEnter`, `TPacketDGMapLocations`, `TPacketGDDirectEnter`, `TPacketGDHammerOfTor`, `TPacketRemoveEmpirePriv`, `TPacketRemoveGuildPriv`; `TMobStat`, `TRIGGER`. Header-IDs bleiben reserviert; Client unverändert (eigene Definitionen). `tests/packets/size_baseline.txt`: Zeile `TPacketCGMessengerRemove` entfällt (`[R2-15d]`) |

### Bewusst behalten
- `printdata` (nur im Windows-Debug-Build aufgerufen); `thecore`-Plattformdateien (`xgetopt`, `xdirent`, `memcpy`, `kstbl`).
- Überladungen allgemeiner Hilfs-APIs: `CConfig::GetValue` (`db`), `cCsv*`-Zugriffe, `operator<` (`SFishInfo`, `TWedding`), `CTextFileLoader::GetToken*`, `CAsyncSQL::PopResult(unique_ptr&)`; Fremdcode (`stb_*`, `minilzo`, Lua).
- Gildenkasse: `db`-Handler und `GD`/`DG`-Kopfnummern (Funktion upstream abgeschaltet, nicht entfernt).
- `DESC::Log`/`m_pLogFile` (Datei wird nie geöffnet, die Funktion hat aber Aufrufer) und das Laden der Regen-Ausnahmen (nach Entfernen von `is_regen_exception` ohne Leser) – Daten-/Aufruferbereinigung, eigener Schritt.
- Nicht verwendete Inline-Funktionen in Headern (z. B. `CMobVnumHelper::IsRamadanBlackHorse`) erfasst das Linker-Verfahren nicht; nicht systematisch geprüft.
- Datenbank: keine Tabelle/Spalte ist in Run2check als nachweislich ungenutzt markiert → Schema unverändert.

### Verifikation
- Lokal (clang 18): Release- und ASan+UBSan-Build ohne Fehler (eine bestehende Warnung `db/ProtoReader.cpp` 207 `-Wsign-compare`, Zeile aus `main`, nicht Teil des Schritts).
- `tests/run.sh --setup all` (ASan-Build, Stand `src@49fffb5`): **43/43 PASS**, ASan/UBSan/LSan in allen Gruppen sauber; Release-Build Gruppe `basic`: 4/4 PASS.
- CI-Lauf `52685980118` (Stand `src@49fffb5`) grün: `linux-asan` **27/27 PASS** (Paketgrößen: 133 gemeinsame Typen, 0 neue Unterschiede), FreeBSD clang 23 **0 Warnungen**, Windows MSVC eindeutige Stellen **372 → 291** (C4456 49 → 0, C4702 22 → 0, C4267 240 → 232, C4244 61 → 59; je Datei/Code keine neue Meldung). C4267/C4244 bleiben für `[3a-09]`.
- ⚑ Projektinhaber: `game` und `db` beim nächsten Einspielen neu bauen; keine Migration, kein Client-Update, keine Konfigurationsänderung.

### Beobachtung (nicht geändert, neu → TODO `[B7-01]`)
`game/cube.cpp` `Cube_MakeCubeInformationText`: beim Entfernen doppelter Materialien steht `targetIter = material.erase(targetIter)` in einer Schleife mit `++targetIter`. Dadurch wird das folgende Element übersprungen; war das gelöschte Element das letzte, läuft der Iterator hinter das Ende (undefiniertes Verhalten beim Serverstart). Kein C4456/C4702, daher nicht Teil dieses Schritts.

## `[B7-01]` — Cube-Informationstext: Iterator nach erase (Fix)
Stand 30.12.2026. Commits `src@bb99392` (Fix), `src@50b6204` (Unit-Test).

**Fehler:** `game/cube.cpp` `Cube_MakeCubeInformationText` entfernt aus `material` die Einträge, die schon in `complicateMaterial` stehen (im Client als „A oder B oder C“ angezeigt). Die Schleife rief `targetIter = material.erase(targetIter)` auf und erhöhte danach noch einmal (`++targetIter`): das folgende Element wurde übersprungen; war das gelöschte Element das letzte, las die Schleife hinter das Ende (undefiniertes Verhalten beim Serverstart).

**Fix:** `Cube_RemoveListedMaterials` (`game/cube_material.h`, `std::erase_if`), Aufruf in `cube.cpp`. Eigene Datei, damit der Test genau den Server-Code prüft. In `cube.cpp` war das die einzige `erase`-Schleife; die übrigen `erase`-Aufrufe kürzen nur Zeichenketten.

**Nachweis:**
- `tests/unit/run.sh` (neu, ASan+UBSan; läuft über `tests/run.sh` bei `ci`/`all` mit): 8 Fälle PASS; die alte Schleife lässt im ersten Gegenfall ein doppeltes Element stehen, im zweiten meldet ASan `heap-buffer-overflow`.
- Cube-Informationstext im laufenden Server (ASan, zusätzliche Log-Zeile nur in einer Wegwerfkopie) mit der echten `cube.txt` + `item_proto.txt`: alter und neuer Code liefern **identisch** 63 Einträge (davon 11 mit „oder“-Gruppe). Dort lag das gelöschte Element nie am Ende (Waffen-Vnums kleiner als die der Zusatzmaterialien) und es gab keine benachbarten Doppelten – der Fehler wirkte mit den heutigen Daten nicht.
- `tests/run.sh --setup ci` lokal: **27/27 PASS**, ASan/UBSan/LSan sauber.
- CI-Lauf `52714588714` (Stand `src@50b6204`) grün: Linux **27/27 PASS** inkl. Unit-Test, FreeBSD clang **0 Warnungen**, Windows MSVC **291** Stellen (Datei+Zeile, unverändert zu `52685980118`).
- ⚑ Projektinhaber: `game` beim nächsten Einspielen neu bauen; sonst nichts.

Beim Lesen gesehen, nicht geändert → TODO `[B7-03]`.

## `[B4-01]` — db: Preisliste laden ohne Absturz bei SQL-Fehler

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 30.12.2026 09:29):** „Ja, aber sauber nacheinander“ (Schritt 2; Schritt 1 = `[B7-01]`).
- **Branch:** `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, `cl-src` `1fa22c8`, `cl` `565a4a0`).
- **Commits:** Code `src@5a73db4`, Tests `src@69780f0`, Doku dieser Eintrag. Kein Protokoll, kein SQL, kein Client-Update.

### Nachstellung: kein Absturz, sondern Datenverlust
Die Vermutung aus `[R2-05]`/`[G-16a]` („Absturz der `db`“) trifft **nicht** zu: Der mitgelieferte MariaDB-Connector 3.4.12 prüft in `mysql_fetch_row` selbst auf `NULL` (`vendor/…/libmariadb/mariadb_lib.c`). Mit unveränderter `db` (ASan, Stand `src@a99c95f`, `myshop_pricelist` während der Abfrage umbenannt) lief die `db` weiter, ohne ASan-/UBSan-Bericht. Der tatsächliche Fehler:
- Beide Handler behandelten die fehlgeschlagene Abfrage wie „keine Preise“ und legten eine **leere Liste in den Cache**; im `syserr` stand nur die allgemeine `AsyncSQL`-Zeile.
- `OnFlush` löscht alle Zeilen des Besitzers und schreibt den Cache zurück. Nach dem nächsten Ladenöffnen waren so die gespeicherten Preise **dauerhaft weg**: aus `30000=1234, 30001=5678` wurde in der Tabelle nur noch `30000=999` (bei beiden Handlern, nach Beenden der `db` geprüft).
- Bis dahin lieferte der Cache auch nach behobenem SQL-Fehler die falsche Liste.

### Behoben (`src/db/ClientManager.cpp`)
- `ReadPriceListResult` (Z. 1163): prüft `uiSQLErrno`, Ergebnis/`pSQLResult` auf `NULL`, Spaltenzahl ≥ 2 und `NULL`-Felder (solche Zeilen werden übersprungen); 0 Zeilen bleiben gültig. Grenze 40 wie bisher (`[R2-01]`).
- `RESULT_PRICELIST_LOAD` (Z. 1188): bei Fehler `syserr` `PRICELIST_LOAD: …`, **leere Liste an den Kern, nichts in den Cache**. Der Kern verträgt das (`UseSilkBotaryReal`: Platzhalter `MyShopPriceList 1 0`, Laden-Fenster öffnet); ohne Antwort bliebe das Fenster beim ersten Versuch zu.
- `RESULT_PRICELIST_LOAD_FOR_UPDATE` (Z. 1229): bei Fehler `syserr` `PRICELIST_LOAD_FOR_UPDATE: …`, Aktualisierung verworfen und freigegeben, gespeicherte Preise unverändert. Die Preise dieses einen Ladenöffnens werden nicht gespeichert.
- Freigaben wie `[G-16a]`: `pReqInfo` bzw. `pUpdateTable` auf allen Wegen.

### Tests
- Neu `tests/suites/pricelist/pl.py` (Gruppe `pricelist`, in `ci`, ~45 s): beide Fehlerwege, `db` läuft, `syserr`-Zeile, leere Liste + Laden-Fenster, Tabelle unverändert, nach neuem Login wieder die alte Liste; Tabelle wird immer zurückbenannt.
- **Vorher** (`db` ohne Fix): 4 von 8 Fällen FAIL (keine Meldung; Cache liefert nur `30000=999`). **Nachher:** 8/8 PASS.
- `tests/run.sh --setup ci` (ASan-Build): **29/29 PASS**, ASan/UBSan/LSan sauber.
- CI-Lauf `52724528713` (Stand `src@69780f0`) grün: Linux **29/29 PASS** (inkl. `pricelist`), ASan/UBSan/LSan sauber; FreeBSD clang **0 Warnungen**; Windows MSVC: Meldungsliste je Datei/Code identisch zum Lauf `52714588714` (dort als 291 Stellen geführt; keine neue Meldung).

### Andere Ergebnis-Handler (`src/db/`, nur gelesen)
- Preisliste/Laden: keine weiteren Stellen.
- Geschützt durch Prüfung von `pSQLResult`, `uiNumRows` oder `uiSQLErrno`: Lager-, Login-, Spieler-, Gilden-Mitglied-, Highscore-Ergebnisse, `ItemAwardManager::Load`, Boot-Lader und die übrigen `DirectQuery`-Stellen.
- **Ungeschützt:** `GuildManager.cpp` `GetAverageGuildMemberLevel` (Z. 947/949) und `GetGuildMemberCount` (Z. 962/964): `row` wird ohne Prüfung gelesen (`row[0]`) → bei SQL-Fehler Absturz der `db` beim Anmelden eines Gildenkriegs (nicht nachgestellt) → TODO `[B4-02]`.

### ⚑ Projektinhaber
Neue **`db`** aus `ki` einspielen; keine Migration.

## `[B4-02]` — db: Gilden-Abfragen bei SQL-Fehler abgesichert

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 30.12.2026 11:29):** „ja mache damit weiter“.
- **Branch:** `ki`; `main` unverändert (`src` `ff37302`, `srv` `baece27`, `cl-src` `1fa22c8`, `cl` `565a4a0`).
- **Commits:** Code `src@7dc5644`, Tests `src@9c81188`, Doku dieser Eintrag. Kein Protokoll, kein SQL, kein Client-Update.

### Nachstellung (vor dem Fix)
Auslöser: Gildenkrieg mit Kriegskarte (Typ 1 oder 2) – Meister A `/war <Gilde B> 1`, Meister B nimmt mit `/war <Gilde A> 1` an → Kern schickt `GUILD_WAR_WAIT_START` → `db` `CGuildManager::ReserveWar`. Typ 0 (Feldkrieg) ruft die Funktionen nicht auf.
Mit unveränderter `db` (ASan/UBSan, `guild_member` während der Annahme umbenannt) beendete sich die `db`: `GuildManager.cpp:949:54: runtime error: load of null pointer of type 'char *'` (`GetAverageGuildMemberLevel` ← `ReserveWar` ← `CClientManager::GuildWar`). Die erste Abfrage stürzt ab; `GetGuildMemberCount` hat denselben Aufbau und wurde vor dem Fix nicht einzeln erreicht.

### Behoben (`src/db/GuildManager.cpp`)
- `ReadGuildAggregate` (Z. 936): prüft `uiSQLErrno`, Ergebnis, Zeilenzahl 1, Spaltenzahl und `row`; bei Fehler `syserr` `<Funktion>: query failed (guild …, errno …)`. Ein `NULL`-Feld (AVG über eine Gilde ohne Mitglieder) bleibt gültig und ergibt 0.
- `GetAverageGuildMemberLevel`/`GetGuildMemberCount` (jetzt `static`, Rückgabe `bool`, Wert als Parameter). Einziger Aufrufer beider ist `ReserveWar`.
- `ReserveWar`: liest alle vier Werte **vor** `TakeBetPrice`; bei Fehler `syserr` `GuildWar: cannot read member data …` und `false`. Kein Ersatzwert: es wird kein Geld eingezogen und keine Reservierung mit falschen Stärke-/Handicapwerten gespeichert. Division durch 0 entsteht nicht (es wird nichts berechnet; `CPoly` fängt 0 zudem ab).
- Aufrufer `CClientManager::GuildWar` (`ClientManagerGuild.cpp` Z. 198, unverändert): sendet bei `false` `GUILD_WAR_CANCEL`. Der Kern ignoriert das für noch nicht laufende Kriege (bestehendes Verhalten, `[B4-03]`): Die Meister erhalten keine Meldung; Meister B kann nach Behebung des SQL-Fehlers erneut annehmen (getestet).
- Im Erfolgsfall gleiche Abfragen, Werte und Berechnung; nur die Reihenfolge (Lesen vor dem Geldeinzug) ist neu.

### Tests
- Neu `tests/suites/guildwar/` (`setup.py`, `gw.py`; Gruppe `guildwar`, in `ci`, ~40 s): Fehlerweg (`db` läuft, `syserr` beider Funktionen, keine Reservierung), danach erneute Annahme mit Reservierung; Werte im `db`-Log A = Stufe 30 / 1 Mitglied, B ohne Mitgliederzeile = 0/0. Tabelle wird immer zurückbenannt.
- **Vorher:** F1–F3 FAIL (`db` beendet, UBSan-Bericht). **Nachher:** 9/9 PASS.
- `lsan.supp` Abschnitt C: Exit-Rest offener Kriegsreservierungen (erstmals durch diese Gruppe erzeugt) → `[B4-04]`.
- `tests/run.sh --setup ci` (ASan-Build): **31/31 PASS**, ASan/UBSan/LSan sauber.
- CI-Lauf `52736482760` (Stand `src@9c81188`) grün: Linux **31/31 PASS** (inkl. `guildwar`), ASan/UBSan/LSan sauber; FreeBSD clang **0 Warnungen**; Windows MSVC: Meldungen je Datei/Code identisch zum Lauf `52724528713` (keine neue).

### Weitere `mysql_fetch_row`-Stellen in `src/db/` (gelesen, bewertet auf Absturz bei SQL-Fehler)
| Stelle | Schutz | Bewertung |
|---|---|---|
| `GuildManager.cpp` `ParseResult`, `ResultRanking`, `BootReserveWar`, Wetten-Laden | Schleife `while (row = …)`, davor `uiNumRows`/`pRes` | kein Absturz; SQL-Fehler bleibt teils still → `[B4-06]` |
| `ClientManager.cpp` Lager-Passwort (Z. 728, 1105), Preisliste (1172), EMPIRE (1289), Affekt per Name (2175), Migrationen (3352) | `uiSQLErrno`/`uiNumRows`/`row`-Prüfung | in Ordnung |
| `ClientManager.cpp` Locale (3406), Admin/Host (3800, 3850) | `uiNumRows` bzw. `while` | kein Absturz bei SQL-Fehler; `gmlist.mAuthority = NULL` → `[B4-05]` |
| `ClientManagerLogin.cpp` (170, 216, 251, 487) | `uiSQLErrno`/`uiNumRows`/`pSQLResult` beim Aufrufer | in Ordnung |
| `ClientManagerPlayer.cpp` Item/Player/Affekt/Quest/Anlegen/Löschen/Highscore | `pSQLResult`-Prüfung in `RESULT_COMPOSITE_PLAYER` bzw. `uiNumRows` | in Ordnung |
| `ClientManagerGuild.cpp` 82, `ClientManagerEventFlag.cpp`, `ClientManagerHorseName.cpp`, `HB.cpp`, `ItemAwardManager.cpp`, `ItemIDRangeManager.cpp`, `Marriage.cpp`, `SecretGuard.cpp` | Prüfung bzw. Schleife über `uiNumRows` | kein Absturz bei SQL-Fehler |
| `ClientManagerBoot.cpp` | `while`-Schleifen | kein Absturz bei leerem Ergebnis; `NULL`-Werte einzelner Boot-Spalten nicht geprüft |

Außerhalb von `GuildManager.cpp` nichts geändert. Hinweis (nicht weiter geprüft): `POLY_POWER`/`POLY_HANDICAP` stehen nicht in `share/conf/db.txt` des Repos `m2dev-server`; die `db` lädt in der Testlaufzeit leere Formeln.

### ⚑ Projektinhaber
Neue **`db`** aus `ki` einspielen; keine Migration.

## `[B4-03]` — Gildenkrieg-Absage vor dem Start wirkt jetzt im Spielkern

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 30.12.2026 13:22):** „mache weiter mit den folgepunkten“ (Folgepunkt 1 von 5).
- **Branch:** `ki`; `main` unverändert. **Commits:** Code `src@950dcd4`, Test `src@8097323`, Doku dieser Eintrag. Kein Protokoll, kein SQL, kein Client-Update, keine neuen Texte.

### Nachstellung (vor dem Fix)
Gruppe `guildwar` (ASan-Build, Stand `src@1d1faba`), um drei Fälle erweitert: Reservierung schlägt fehl (`guild_member` umbenannt) → `db` sendet `GUILD_WAR_CANCEL`. K1/K2 (Meldung an beide Meister) und K3 (Erklärung im Kern weg) **FAIL**: keine Meldung; `/war` von Meister B galt weiter als Annahme der alten Erklärung (Reservierung entstand ohne neue Erklärung).

### Behoben (`src/game/guild_manager.cpp`, `CGuildManager::CancelWar`)
Läuft der Krieg noch nicht (`EndWar` liefert `false`) und steht zwischen beiden Gilden eine **Erklärung** (`GUILD_WAR_SEND_DECLARE`/`RECV_DECLARE`), wird sie auf beiden Seiten mit `CGuild::RefuseWar` entfernt (Client erhält wie beim Ablehnen `GUILD_WAR_END`), danach folgen die **vorhandenen** Absage-Meldungen.

### Entscheidung (ohne neue Regeln, bitte bei Bedarf ändern)
- Gleiche Meldungen wie beim Absagen eines laufenden Kriegs: beide Meister „Der Gildenkrieg wurde abgebrochen“ **und** die serverweite Zeile „Der Gildenkrieg zwischen … und … wurde abgebrochen“ (die Erklärung war ebenfalls serverweit angekündigt). Vorhandene `locale_string*.txt`-Einträge.
- Die Erklärung wird entfernt, weil die `db` sie zu diesem Zeitpunkt schon gelöscht hat (vorher liefen `db` und Kern auseinander). Die Gilde muss neu erklären.
- Zustände `RESERVE` und `WAIT_START` bleiben unberührt: diese Kriege führt die `db` trotz `CANCEL` weiter (`CGuildManager::CancelWar` der `db` entfernt nur Erklärung und laufenden Krieg).
- Wirkt damit auch für den GM-Befehl `/cancel_war` bei einer bloßen Erklärung.

### Tests
- `tests/suites/guildwar/gw.py`: K1–K3 und D2 (neue Erklärung nach der Absage). Nachher alle Fälle PASS.
- `tests/run.sh --setup ci` (ASan-Build): **31/31 PASS**, ASan/UBSan/LSan sauber.

### ⚑ Projektinhaber
Neues **`game`** aus `ki` einspielen; keine Migration.

## `[B4-04]` — Offene Gildenkriegs-Reservierungen werden beim Beenden freigegeben

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag:** Folgepunkt 2 (13:22). **Branch:** `ki`; `main` unverändert.
- **Commits:** Code `src@06ce334`, Test `src@2c7f9cb`, Doku dieser Eintrag.

### Nachstellung (vor dem Fix)
Gruppe `guildwar` mit einer Kopie der `lsan.supp` ohne Abschnitt C: LeakSanitizer meldet in der `db` 104 Byte (`CGuildManager::ReserveWar`, `GuildManager.cpp:1087`) und im Spielkern 96 Byte (`CGuildManager::ReserveWarAdd`, `guild_manager.cpp:889`).

### Behoben
- `src/db/GuildManager.cpp` `~CGuildManager`: gibt alle Einträge von `m_map_kWarReserve` frei (einziger Besitzer; `m_WarMap`/`m_pqWaitStart` zeigen nur darauf).
- `src/game/guild_manager.cpp` `~CGuildManager`: gibt `m_map_kReserveWar` frei und leert `m_vec_kReserveWar` (dieselben Zeiger).
- `tests/harness/lsan.supp`: Abschnitt C entfernt – ein neuer Leak an dieser Stelle lässt die CI wieder fehlschlagen.
- Im laufenden Betrieb unverändert (nur Beenden).

### Tests
`guildwar` mit ASan/LSan sauber ohne Unterdrückung; `tests/run.sh --setup ci`: **31/31 PASS**, ASan/UBSan/LSan sauber.

### ⚑ Projektinhaber
Kein eigener Einspielschritt nötig (mit dem nächsten `game`/`db`).

## `[B4-05]` — db: `gmlist.mAuthority = NULL` beendet die db nicht mehr

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag:** Folgepunkt 3 (13:22). **Branch:** `ki`; `main` unverändert.
- **Commits:** Code `src@dd20c56`, Test `src@c19f347`, Doku dieser Eintrag.

### Nachstellung (vor dem Fix)
Zeile in `common.gmlist` mit `mAuthority = NULL` (vom Schema erlaubt). Die `db` liest die Liste beim Boot-Paket eines Kerns (`QUERY_BOOT` → `__GetAdminInfo`), also beim ersten Kernstart, und endete dort: `terminate called after throwing an instance of 'std::logic_error' … construction from null`.

### Behoben (`src/db/ClientManager.cpp`, `__GetAdminInfo`)
`NULL` wird vor `std::string` geprüft: `syserr` `__GetAdminInfo() ==> gmlist mID … (…) has mAuthority NULL, entry ignored`, Zeile übergangen. Kein GM-Rang – wie bisher bei jedem anderen unbekannten Wert (z. B. `PLAYER`). Gilt auch für `/reload a`.

### Tests
Neue Gruppe `dbboot` (in `ci`): `tests/suites/dbboot/setup.py` + `gmnull.py` (`db` läuft, Meldung, übrige GMs geladen, NULL-Zeile kein GM). Vorher 3 von 4 FAIL (`db` beendet), nachher 4/4 PASS. `tests/run.sh --setup ci`: **33/33 PASS**, ASan/UBSan/LSan sauber.

### ⚑ Projektinhaber
Neue **`db`** aus `ki` einspielen; keine Migration.

## `[B4-06]` — Wett- und Kriegsgeld bei SQL-Fehlern; SQL-Fehler gemeldet

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag:** Folgepunkt 4 (13:22). **Branch:** `ki`; `main` unverändert.
- **Commits:** Code `src@7a16117`, Test `src@827c99f`, Doku dieser Eintrag.

### Nachstellung (vor dem Fix)
Neue Gruppe `warbet` mit unveränderter `db` – 4 von 8 Fällen FAIL:
- **Wetten nicht lesbar** (`guild_war_bet` wegbenannt) beim Start mit einer "laufenden" Reservierung (`started=1, winner=-1`): die `db` setzte `winner=0` ohne Erstattung; der Einsatz (777) kam auch nach dem nächsten Neustart nicht zurück.
- **INSERT der Reservierung schlägt fehl** bei Kriegspreis > 0: Kasse beider Gilden blieb bei 4000 statt 5000. Der Spielkern sendet heute Preis 0; deshalb schickt der Test als nachgebildeter Kern `GD::GUILD_WAR` mit Preis 1000.

### Behoben (`src/db/GuildManager.cpp`/`.h`)
- `ReserveWar`: nach fehlgeschlagenem INSERT `DepositMoney` an beide Gilden (nur wenn vorher eingezogen).
- `CGuildWarReserve::Initialize` merkt, ob die Wetten gelesen wurden (`syserr` `cannot read bets of war …`). Neu `RequireBets`: `Draw`/`End` lesen sonst noch einmal; scheitert das, wird **nicht** abgerechnet (`syserr` `war … not settled`).
- `BootReserveWar`, `Initialize`, `Load`: SQL-Fehler mit eigener `syserr`-Zeile (Verhalten sonst unverändert).

### Entscheidung (ohne neue Regeln, bitte bei Bedarf ändern)
- Erstattung = genaue Umkehr des Einzugs.
- Eine nicht abrechenbare Reservierung bleibt in der Tabelle (`winner=-1` bzw. `started=0`). Der **vorhandene** Weg beim nächsten `db`-Start (`BootReserveWar`) wertet sie als Unentschieden und erstattet die Einsätze. Das gilt auch, wenn der Krieg einen Sieger hatte: statt Gewinnausschüttung gibt es dann die Einsätze zurück; das Ergebnis steht im `db`-Log (`WAR_REWARD`/`GuildWar`), eine Gewinnauszahlung müsste von Hand erfolgen.

### Tests
`tests/suites/warbet/` (`setup.py`, `wb.py`, in `ci`): vorher 4/8 FAIL, nachher 8/8 PASS. `tests/run.sh --setup ci`: **35/35 PASS**, ASan/UBSan/LSan sauber.

### Beobachtung (nicht geändert → TODO `[B4-07]`)
Die `db`-Funktion `CGuildManager::CancelWar` entfernt nur Erklärung und laufenden Krieg; eine Reservierung oder ein wartender Krieg läuft trotz `GUILD_WAR_CANCEL` (GM `/cancel_war`) weiter.

### ⚑ Projektinhaber
Neue **`db`** aus `ki` einspielen; keine Migration.

## `[B7-03]` — Cube-Informationstext: letzte Ziffer und unbekannte Material-Vnum

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag:** Folgepunkt 5 (13:22). **Branch:** `ki`; `main` unverändert.
- **Commits:** Code `src@8cd9f92`, Test `src@033c50d`, Doku dieser Eintrag.

### Nachstellung (vor dem Fix)
- (a) Unit-Test mit der alten Textbildung: bleibt nach dem Entfernen der doppelten Materialien keins übrig, wird aus `145,1|146,10` der Text `145,1|146,1`.
- (b) Laufender Kern (ASan) mit zwei zusätzlichen Rezepten in einer Kopie der `cube.txt` der Testlaufzeit (gleiche Belohnung; zweites mit Material-Vnum `99999999`): UBSan `cube.cpp … member access within null pointer of type 'TItemTable'`, danach SEGV in `Cube_InformationInitialize` beim Boot.

### Behoben
- `src/game/cube_material.h`: `Cube_MaterialText` setzt Trenner nur zwischen Einträge (nichts mehr abschneiden; auch leere Listen ohne Absturz); `Cube_FindUnknownMaterial`.
- `src/game/cube.cpp`: `Cube_InformationInitialize` prüft jedes Rezept; bei unbekannter Material-Vnum `syserr` `[CubeInfo] unknown material vnum … in cube.txt, recipe skipped (reward …, npc …)`.

### Entscheidung
Das fehlerhafte Rezept fehlt nur in der **Anzeigeliste** des Clients; die übrigen Rezepte bleiben. (Vorher je nach Reihenfolge Absturz oder Abbruch der ganzen Liste.) Die Herstellung selbst (`s_cube_proto`) ist unverändert.

### Tests
- `tests/unit/test_cube_material.cpp`: 7 neue Fälle + Gegenprobe `--old-cut`.
- Mit der echten `cube.txt` liefern alter und neuer Code **identisch** 63 Einträge (davon 11 mit „oder“-Gruppe; zusätzliche Log-Zeile nur vorübergehend). Mit den Zusatzrezepten läuft der Kern mit dem Fix und meldet die Vnum.
- `tests/run.sh --setup ci`: **35/35 PASS**, ASan/UBSan/LSan sauber.

### ⚑ Projektinhaber
Neues **`game`** aus `ki` einspielen.

## `[B4-07]` — Notfall-Absage reservierter Gildenkriege durch GM

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 30.12.2026 17:04):** „ja, allerdings wirklich nur für den notfall“ (auf die Frage, ob ein GM reservierte oder wartende Gildenkriege absagen können soll).
- **Branch:** `ki`; `main` unverändert. **Commits:** Code `src@5a7a357`, Test `src@307a522`, Daten `srv@41cd31e` (`share/conf/CMD`), Doku dieser Eintrag.

### Ausgangslage
`/gwcancel` (Rang `LOW_WIZARD`) entfernt in der `db` nur Erklärung und laufenden Krieg; reservierte und wartende Kriege liefen weiter. Einen Befehl `/cancel_war` gibt es nicht (frühere Einträge `[B4-03]`/`[B4-07]` nannten ihn fälschlich so).

### Umgesetzt
- Neuer Befehl `/gwforcecancel` (nur `IMPLEMENTOR`, wie `reload` bzw. `shutdown` in `CMD`); `/gwcancel` und `/gwstop` **unverändert**.
  1. `/gwforcecancel <id1> <id2> <Grund>` – Vorschau (Kriegsnummer, Zustand reserviert/wartend, Gilden, Wetten je Gilde, Kriegspreis). Ändert nichts.
  2. `/gwforcecancel <id1> <id2> confirm` – innerhalb 60 s, derselbe GM, derselbe Krieg.
- `db` (`ForceCancelWar`): aus Warteschlange und Reservierungen entfernen; Einsätze über den vorhandenen Unentschieden-Weg (`Draw`: `item_award`, `winner=0`); Kriegspreis je Gilde zurück (wie `[B4-06]`). Nicht lesbare Wetten: nichts ändern. Laufender Krieg: nichts ändern.
- Spielkerne: Reservierung und Kriegszustand auf allen Kernen entfernen (`CGuild::EndWar`, beendet auch die Kriegskarte eines wartenden Kriegs); beide Meister und alle Spieler erhalten die **vorhandenen** Absage-Texte (dafür aus `CancelWar` nach `SendWarCancelledNotice` ausgelagert). Keine neuen `locale_string`-Einträge; die Rückmeldungen an den GM sind englische Festtexte wie bei anderen GM-Befehlen.
- Protokoll: `db`-`syserr` `GuildWar: FORCE CANCEL by GM …` (GM, Krieg, Gilden, Zustand, erstattete Beträge, Grund), Kern-`syserr`, ein Eintrag in `log.command_log` (`LogManager::GMCommandLog`, unabhängig von der Locale).
- Neue Pakete `GD::GUILD_WAR_FORCE_CANCEL` (0x905F) und `DG::GUILD_WAR_FORCE_CANCEL` (0x914B): **`game` und `db` gemeinsam einspielen.** Kein Client-Update, keine SQL-Migration.

### Wichtig: kurzes Zeitfenster
Die Testumgebung und `sql/common.sql` setzen `LOCALE` = `english`. Damit ist ein über `/war` angenommener Krieg nur **10 s reserviert und 5 s wartend**, danach läuft er (dann `/gwcancel`/`/gwstop`). Länger (bis Anlagezeit + 180 s) wartet nur eine beim `db`-Start wieder geladene Reservierung. Praktisch bleiben für Vorschau und `confirm` rund 15 s. Die Dauern wurden nicht geändert → TODO `[B4-09]`.

### Tests
- Neue Gruppe `gwforce` (in `ci`; `tests/suites/guildwar/force.py`, `setup_force.py`), ASan-Build, 2 Kerne: 33/33 Fälle PASS (GM `GOD` abgewiesen; `/gwcancel` unverändert; ohne Grund/ohne Vorschau/nach mehr als 60 s nichts geändert; Ausführung mit Wetten 300/500 und Kriegspreis 1000: je genau einmal erstattet; beide Meister auf zwei Kernen; Reservierung in `db` und Kernen weg; GM-Log; wartender Krieg samt Kriegskarte; laufender Krieg unberührt). Die Reservierung mit Wetten ist per SQL angelegt und beim `db`-Start geladen, nicht über die Wett-NPCs.
- `tests/run.sh --setup ci`: **37/37 PASS**, ASan/UBSan/LSan sauber.
- Nicht getestet: Fall „Wetten nicht lesbar“ bei der Absage; Anzeige im echten Windows-Client.
- Server-CI `52797211968` (`src@307a522`): Windows (MSVC), FreeBSD (clang 23) und Linux (ASan+UBSan, 37/37) grün; clang 0 Warnungen, MSVC 471 `warning C`-Zeilen wie im Lauf `52772347727` (je Datei und Nummer gleich). Der Linux-Job brauchte 34 von 45 Minuten Zeitlimit.

### Beobachtung (nicht geändert)
`db` `GuildManager.cpp` `Update` nutzt nach `m_pqWaitStart.pop()` eine Referenz auf das entfernte Element (nur gelesen) → TODO `[B4-08]`.

### ⚑ Projektinhaber
Neue **`game`** und **`db`** aus `ki` zusammen einspielen; `share/conf/CMD` (Zeile `gwforcecancel IMPLEMENTOR`) auf den Server übernehmen. Ohne die Zeile gilt derselbe Rang aus `cmd_info`.

## `[B4-08]` — Gildenkrieg: gleichzeitig wartende Kriege starten beide

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 30.12.2026 18:39):** „behebe b4-08, b4-09 auf 30sek erhöhen“.
- **Branch:** `ki`; `main` unverändert. **Commits:** Code `src@65d3f13`, Test `src@96c401f`, Doku dieser Eintrag.

### Ursache
`src/db/GuildManager.cpp` `CGuildManager::Update`: `const TGuildWaitStartInfo & ws = m_pqWaitStart.top().second;` und danach `pop()`. Die Referenz zeigt dann auf das nachgerückte (bei einem Eintrag: auf das entfernte) Element.

### Nachstellung (vor dem Fix, ASan-Build)
Zwei Reservierungen mit gleicher Startzeit (101 gegen 102, 103 gegen 104): **101 gegen 102 startete nie, 103 gegen 104 zweimal.** Die Reservierung 101/102 stand in der Tabelle dabei schon auf `started=1`. Im Serverlauf meldet ASan nichts (das Element liegt im belegten Speicher); im Unit-Test mit `-D_GLIBCXX_SANITIZE_VECTOR` meldet ASan beim letzten Eintrag `container-overflow`.

### Behoben
`src/db/GuildManager.cpp` (`Update`, Schleife über `m_pqWaitStart`): Element wird vor `pop()` **kopiert**.

### Übrige Vorkommen (geprüft, nicht geändert, keine weiteren Fälle)
`m_pqSkill` (Referenz, aber vor `pop()` benutzt), `m_pqOnWar` (Zeiger kopiert), Schleifen in `ForceCancelWar` (Benutzung vor `pop()`), `PrivManager.cpp` (Zeiger), `Marriage.cpp` (Kopie), `game` `event_queue.cpp`/`char_battle.cpp`/`char_item.cpp` (Zeiger bzw. Wert kopiert).

### Tests
- `tests/unit/test_pq_pop.cpp`: Kopie = beide Einträge je einmal; Gegenproben `--old-wrong` (falscher Krieg) und `--old-dangling` (ASan). Der Test bildet das Muster nach, er bindet `GuildManager.cpp` nicht ein; den echten Code prüft die Suite.
- Neue Gruppe `gwwait` (in `ci`; `tests/suites/guildwar/wait.py`, `setup_wait.py`): vor dem Fix 3 von 7 Fällen FAIL, danach 7/7 PASS.
- `tests/run.sh --setup ci`: **39/39 PASS**, ASan/UBSan/LSan sauber.

### ⚑ Projektinhaber
Neue **`db`** aus `ki` einspielen; keine Migration.

## `[B4-09]` — Gildenkrieg: Reservierung 30 Sekunden

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 30.12.2026 18:39):** „behebe b4-08, b4-09 auf 30sek erhöhen“.
- **Branch:** `ki`; `main` unverändert. **Commits:** Code `src@b6fa81e`, Test/CI `src@272be48`, Daten `srv@09e3626` (`share/conf/db.txt`), Doku dieser Eintrag.

### Gewählte Lesart (leicht änderbar)
30 s gelten für die **Reservierungsphase (Wettfenster)**. Die Wartephase danach bleibt **5 s**; von der Annahme bis zum Start sind es damit rund 35 s (vorher 15 s).

### Woher die Dauern kommen
Fest in `src/db/GuildManager.cpp` (`GetGuildWarReserveSeconds`, `GetGuildWarWaitStartDuration`), umgeschaltet nach Locale (`isEurope()`). `LOCALE` = `english` zählt dort nicht als Europa (die `db` macht daraus `latin1`), daher 10 s/5 s. Weder Quest noch SQL-Tabelle legen die Dauern fest. Zusätzlich stand in `ReserveWar` fest `DATE_ADD(NOW(), INTERVAL 180 SECOND)` für die Spalte `time` der Reservierung.

### Geändert
- Neuer Schlüssel `GUILD_WAR_RESERVE_SECONDS` in `conf/db.txt` der `db` (5..3600; außerhalb → `syserr` und Standard). Er liegt in `db.txt`, weil die `db` `game.txt` nicht liest. In `share/conf/db.txt` mit `30` angehängt.
- Ohne Schlüssel: **30 s**; Locales aus `isEurope()` (`germany france italy spain uk turkey poland portugal greek`) **180 s wie vorher**. Mit Schlüssel gilt der Wert für **alle** Locales.
- Wartephase unverändert: 5 s bzw. 60 s (`isEurope()`).
- Spalte `guild_war_reservation.time` = Anlagezeit + Reservierungsdauer (vorher immer + 180 s). Nach einem `db`-Neustart läuft damit dasselbe Fenster weiter.

### Folge des Neustart-Fensters
Startet die `db` erst nach Ablauf der 30 s wieder, werden die Wetten erstattet und der Krieg entfällt (vorher bei `english` bis 180 s noch geladen). `BootReserveWar` erstattet dabei keinen Kriegspreis; der ist heute für alle Kriegsarten 0 (`KOR_aGuildWarInfo`).

### Zusammenspiel
- `/gwforcecancel`: Vorschau 60 s gültig (unverändert); für Vorschau und `confirm` stehen jetzt rund 35 s zur Verfügung. Getestet: `confirm` 20 s nach der Vorschau.
- Wett-NPC (Quest `guild_war_bet`, unverändert): Wetten während der 30 s möglich; danach bietet er den Krieg nicht mehr an. Wird der Dialog erst nach Ablauf bestätigt, lehnt die `db` die Wette ab und erstattet das Yang per `item_award` (vorhandenes Verhalten, nur Code gelesen).

### Tests
- Neue Gruppe `gwtime` (in `ci`; `tests/suites/guildwar/timing.py`): echter Ablauf `/war` + Annahme; Reservierung 30,2 s, Warten 5,0 s, DB-Spalte 30 s; Wetten über den NPC 11001 sofort und nach 26 s; danach kein Angebot; 9/9 PASS. Zusätzlich einmal lokal ohne den Schlüssel in der Testlaufzeit: ebenfalls 30,3 s/5,1 s, 9/9.
- `gwforce`: Wartezeiten an 30 s angepasst, neuer Fall `confirm` 20 s nach der Vorschau.
- `tests/run.sh --setup ci`: **41/41 PASS**, ASan/UBSan/LSan sauber.
- CI: Zeitlimit des Linux-Jobs 45 → **55 min** (`.github/workflows/main.yml`); die Kriegsgruppen kosten lokal rund 3,5 min zusätzlich.
- Server-CI `52818586276` (`src@695bbfc`): Windows und FreeBSD grün, Linux 40/41 – `gwtime` wählte im NPC-Menü den ersten Eintrag; die Reihenfolge der Quest-Einträge hängt von der Übersetzung ab. Test wählt jetzt „Guild war bet“ nach Namen (`src@25be8bf`).
- Server-CI `52829698084` (`src@25be8bf`, deckt `[B4-08]` und `[B4-09]`): Windows (MSVC), FreeBSD (clang 23) und Linux (ASan+UBSan, 41/41) grün; clang 0 Warnungen, MSVC 471 `warning C`-Zeilen wie im Lauf `52797211968` (je Datei und Nummer gleich). Der Linux-Job brauchte 35 von 55 Minuten.
- Nicht getestet: Europa-Locale, ungültige Schlüsselwerte, Neustart der `db` innerhalb der 30 s, Anzeige im echten Windows-Client.

### ⚑ Projektinhaber
Neue **`db`** aus `ki` einspielen und in der `share/conf/db.txt` des Servers die Zeile `GUILD_WAR_RESERVE_SECONDS = 30` ergänzen (ohne sie gilt bei `english` ebenfalls 30). Keine Migration, kein Client-Update.

## `[B4-10]` — Wettdialog: Betragsknöpfe

- **Zeit:** 30.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 30.12.2026 22:10):** „fix b4-10“.
- **Branch:** `ki`; `main` unverändert. **Commits:** Daten `srv@e64a785`, Test `src@dae9ea2`, Doku dieser Eintrag. Kein Server- oder Client-Code geändert.

### Ursache
`share/locale/english/quest/guild_war_bet.quest` setzte Texte mit `..` zusammen:
- Z. 52 `p..gameforge.locale.gold`: der Text ist `"Yang: %d "` → Knopf „10000Yang: %d “ (de: „10000Yang “).
- Z. 17 `Name..gameforge.guild_war_bet._35_table..Name` (Kriegsliste desselben Dialogs): der Text ist `"%s against %s "` → „B402B%s against %s B402A“ (de: „B402Bgegen  B402A“).

### Geändert (`share/locale/english/`)
- Quest Z. 17: `string.format(gameforge.guild_war_bet._35_table, Name1, Name2)`.
- Quest Z. 52: `string.format(gameforge.guild_war_bet._95_price, p)`.
- Neuer Schlüssel `gameforge.guild_war_bet._95_price = "%d Yang"` in `translate.lua` und `translate_de.lua` (andere Sprachen: Rückfall auf Englisch, `[F-04b]`).
- `_35_table`: `translate_de.lua` `"%s gegen %s "`, `translate_fr.lua` `"%s contre %s "` (vorher ohne Platzhalter, französisch zudem das deutsche Wort).
- `gameforge.locale.gold` **nicht** geändert (wird auch in anderen Quests benutzt → TODO `[B4-12]`).

| Stelle | vorher en | nachher en | vorher de | nachher de |
|---|---|---|---|---|
| Betragsknopf | `10000Yang: %d ` | `10000 Yang` | `10000Yang ` | `10000 Yang` |
| Kriegsliste | `A%s against %s B` | `A against B ` | `Agegen  B` | `A gegen B ` |

(Beträge ebenso 30000, 50000, 100000; ohne Tausendertrennzeichen.)

### Prüfung
- `check_translate.py`: en + de **0 Fehler**.
- Quests in der Testlaufzeit mit `qc` aus dem Build über `make.py` übersetzt; `quest/object/guild_war_observer1..3/chat/guild_war_bet.start.0.script` enthalten beide `string.format`-Aufrufe.
- `gwtime` erweitert (Spieler A Englisch, B Deutsch): vor dem Fix 6 neue Fälle FAIL, danach 15/15 PASS. `tests/run.sh --setup ci`: **41/41 PASS**, ASan/UBSan/LSan sauber.
- Server-CI `52849937054` (`src@dae9ea2`): Windows (MSVC), FreeBSD (clang 23) und Linux (ASan+UBSan, 41/41) grün; clang 0 Warnungen, MSVC 471 `warning C`-Zeilen (wie Lauf `52829698084`).
- Nicht getestet: Anzeige im echten Windows-Client; andere Sprachen als en/de.

### Im selben Dialog gesehen, nicht geändert
- Beide Knöpfe der Gildenwahl zeigen die erste Gilde → TODO `[B4-11]`.
- `translate_fr.lua` `_80_say` hat 3 Platzhalter, die Quest übergibt 1 Argument (Lua-Fehler, falls `fr` in `LOCALE_LANGUAGES` aufgenommen wird; heute `en de`; `check_translate.py --lang fr` meldet es).
- Der Satz vor der Gildenwahl ist mit `..` gebaut: nach „guild“ stehen beide Namen, „with“ ohne Leerzeichen davor und die Handicap-Zahl. Kein Platzhalter.

### ⚑ Projektinhaber
Aus `ki` (`m2dev-server`) einspielen: `share/locale/english/quest/guild_war_bet.quest`, `share/locale/english/translate.lua`, `translate_de.lua`, `translate_fr.lua`; danach Quests neu übersetzen (`make.py` im Ordner `quest`) und die Spielkerne neu starten. Keine neue `db`/`game`, keine Migration, kein Client-Update.

## `[B4-11]` — Wettdialog: Gildenwahl zeigt beide Gilden

- **Zeit:** 31.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 31.12.2026 01:05):** „ja behebe nacheinander“.
- **Branch:** `ki`; `main` unverändert. **Commits:** Daten `srv@9a7c3ca`, Test `src@086f381`, Doku dieser Eintrag. Kein Server- oder Client-Code geändert.

### Ursache
`share/locale/english/quest/guild_war_bet.quest`:
- Z. 40 `select(name1, name1)`: beide Knöpfe zeigten die stärkere Gilde, Knopf 2 wettete aber auf die andere (`bet_guild = g[s][guild_s+1]`).
- Die Abfrage `guild_s != 3` erwartet einen dritten Eintrag, der fehlte. Der Server wertet ESC als **letzten** Eintrag; ESC wählte damit die zweite Gilde (weiter zum Betragsmenü).
- Z. 39: `_80_say` bekam **ein** Argument (`Name1.." "..Name2.."with  "..Handicap`); die Texte en/de hatten dafür nur ein `%s` (`[F-04b]`-Notbehelf).

### Geändert (`share/locale/english/`)
- Z. 40: `select(name1, name2, gameforge.locale.cancel)`. Zuordnung: Knopf 1 → `g[s][2]`, Knopf 2 → `g[s][3]`, Knopf 3/ESC → nichts.
- Z. 39: `string.format(gameforge.guild_war_bet._80_say, name1, name2, g[s][4])`. `g[s][2]` ist die Gilde mit der höheren Stärke; sie gewinnt die Wette nur mit mindestens `g[s][4]` (Handicap) Punkten Vorsprung (`db` `CGuildWarReserve::End`).
- `_80_say` in `translate.lua`, `translate_de.lua`, `translate_fr.lua` neu. Die übrigen 11 Sprachen hatten schon drei Platzhalter in der Reihenfolge `%s … %s … %d`. `_45_say` wird nicht mehr benutzt (Schlüssel bleiben).

| Stelle | vorher | nachher |
|---|---|---|
| Knöpfe (A stärker) | `A` / `A` | `A` / `B` / `Cancel` bzw. `Abbrechen` |
| Satz en | `It seems that guild[ENTER]A Bwith  0 has a good chance of winning.[ENTER]Which guild do you want to bet on? ` | `Guild A has a decent chance to defeat guild B[ENTER]by at least 0 point(s).[ENTER]Which guild do you want to bet on? ` |
| Satz de | `Wie es scheint, besitzt die Gilde[ENTER]A Bmit  0 gute Chancen auf den Sieg.[ENTER]Auf welche Gilde möchtest du setzen? ` | `Wie es scheint, besiegt die Gilde A[ENTER]die Gilde B mit mindestens[ENTER]0 Punkt(en) Vorsprung.[ENTER]Auf welche Gilde möchtest du setzen? ` |
| Satz fr | 3 Platzhalter für 1 Argument (Lua-Fehler; `fr` inaktiv) | `La guilde A a de bonnes chances de battre[ENTER]la guilde B avec au moins[ENTER]0 point(s) d'avance.[ENTER]Sur quelle guilde voulez-vous parier ? ` |

(Vorher-Stand aus Quest und Texten abgeleitet.)

### Prüfung
- `check_translate.py`: en + de **0 Fehler**; `--lang fr` meldet zu `guild_war_bet` nichts mehr (7 andere `fr`-Fehler bestehen).
- Quests mit `qc` über `make.py` in der Testlaufzeit übersetzt.
- `gwtime` erweitert (A Englisch, B Deutsch): vor dem Fix u. a. Knöpfe `B402B`/`B402B` (FAIL), danach 22/22 PASS: zwei verschiedene Namen, Satz mit Gilden und Handicap, „Cancel“ ohne Wette und Goldabzug, A Knopf 2 → Zeile in `guild_war_bet` mit der zweiten Gilde, B Knopf 1 → erste Gilde.
- Nicht getestet: echter Windows-Client; Handicap > 0 (Testgilden haben gleiche Stärke).

### Im selben Dialog gesehen, nicht geändert
- `pc.getqf("info")` wird nirgends erhöht; die Erklärseite erscheint immer.

### ⚑ Projektinhaber
Aus `ki` (`m2dev-server`) einspielen: `share/locale/english/quest/guild_war_bet.quest`, `share/locale/english/translate.lua`, `translate_de.lua`, `translate_fr.lua`; Quests neu übersetzen (`make.py` im Ordner `quest`), Spielkerne neu starten. Keine neue `db`/`game`, keine Migration, kein Client-Update.

## `[B4-12]` — Quests: Yang-Platzhalter formatiert

- **Zeit:** 31.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 31.12.2026 01:05):** „ja behebe nacheinander“.
- **Branch:** `ki`; `main` unverändert. **Commits:** Daten `srv@a405d57`, Test `src@78e92a9`, Doku dieser Eintrag. Kein Server- oder Client-Code geändert.

### Ursache
Quests hängten Texte mit Platzhaltern an (`..` bzw. weiteres Argument von `say`), statt sie mit `string.format` zu füllen. `gameforge.locale.gold` (`"Yang: %d "`) wurde **nirgends** formatiert benutzt, alle Verwendungen hängten ihn an. Der Schlüssel bleibt unverändert, ist jetzt aber unbenutzt.

### Geändert (`share/locale/english/`)
| Fundstelle | vorher en / de | nachher en / de |
|---|---|---|
| `guild_building.quest:25` Grundstückspreis | `65000000Yang: %d ` / `65000000Yang ` | `65000000 Yang` / `65000000 Yang` |
| `levelup.quest:64` Spanne | `… Yang: %d ` / `… Yang ` | `20000-100000 Yang` (beide) |
| `levelup.quest:258`, `:314` Belohnungsliste | `, Yang: %d ` / `, Yang ` | `, Yang` bzw. `,Yang` (neuer Schlüssel `levelup._29_yang`) |
| `levelup.quest:233/234` Zielknöpfe | `<Monster> 10Kill %s. ` / `<Monster> 10töten ` | `Kill 10x <Monster>. ` / `10x <Monster> töten ` |
| `questscroll1`–`4.quest` (je 3 Stellen) | `1500Yang: %d ` / `1500Yang ` | `1500 Yang` |
| `locale.lua` + `christmas_santa.quest` Preise | `10000This skill book will cost you %d Yang…` / `10000Yang kostet dich…` | `This skill book will cost you 10000 Yang…` / `10000 Yang kostet dich…` (ebenso Haarfarbe/Beutel) |
| `guild_manage.quest:28/32` (GM) | en `Abgezogene Zeit Tag ` (ohne Datum), de `…: <Datum>[ENTER]Wartezeit:  3: Tag)  ` | en `Time of leaving: <Datum> [ENTER]Waiting time: 3 day(s) `, de `Austrittszeitpunkt: <Datum> [ENTER]Wartezeit: 3 Tag(e) ` (Auflösung ebenso) |

(„vorher“ aus Code und Texten abgeleitet.)

- Neue Schlüssel en/de: `gameforge.locale.gold_amount = "%s Yang"` (Alias `locale.gold_amount`), `gameforge.levelup._29_yang = "Yang"`; andere Sprachen fallen auf Englisch zurück (`[F-04b]`).
- Geänderte Texte: `levelup._155_say` de `"%s töten "`, fr `"Tuer %s "`; `christmas_santa.skill_book_msg`/`hairdye_msg` de mit `%d`; `guild_manage._50/_55/_60/_65_say` en/de; `_55/_65` in cz, dk, es, fr, hu, it, nl, pt, tr um `%s` ergänzt (sonst fiele die Wartezeit weg).
- `check_translate.py`: neue Regel **`E-CONCAT`** – ein Text, der in irgendeiner `translate*.lua` einen Platzhalter enthält, darf in Quests nicht mit `..` oder als weiteres Argument von `say`/`say_title`/`say_reward`/`raw_script` angehängt werden. Auf den Stand vor diesem Eintrag angewendet: 22 Befunde, jetzt 0.
- `_80_say` französisch (Platzhalterzahl) ist mit `[B4-11]` erledigt.

### Prüfung
- `check_translate.py`: en + de **0 Fehler** (`--lang fr`: 7 ältere `fr`-Fehler, `fr` inaktiv).
- Neue Gruppe `yang` (in `ci`; `tests/suites/yang/b412.py`, A Englisch, B Deutsch): `guild_building`, `guild_manage`, `levelup` (Knöpfe, Yang-Zeile, Spanne, nach Neuanmeldung) ohne wörtliche Platzhalter, 21 Fälle PASS.
- `christmas_santa` einmalig lokal mit derselben Suite geprüft (en/de, Buch und Beutel: 8/8 PASS), **nicht** in der CI: ein Santa in der Welt löst den UBSan-Fund `[B4-14]` aus.
- `questscroll1`–`4`: **nicht** zur Laufzeit geprüft – ihre Namen stehen nicht in `questnpc.txt`, die `use`-Skripte laufen nie; nur statisch (`E-CONCAT`) und Übersetzen mit `qc`.
- `tests/run.sh --setup ci` (lokal): **43/43 PASS**, ASan/UBSan/LSan sauber.
- Server-CI `52875755735` (`src@78e92a9`, deckt `[B4-11]` und `[B4-12]`): Windows (MSVC), FreeBSD (clang 23) und Linux (ASan+UBSan, 43/43) grün; Linux-Job 40 von 55 Minuten. Kein C++ geändert, Warnungen nicht neu verglichen.
- Nicht getestet: echter Windows-Client; andere Sprachen als en/de.

### ⚑ Projektinhaber
Aus `ki` (`m2dev-server`) einspielen: `share/locale/english/quest/` `christmas_santa.quest`, `guild_building.quest`, `guild_manage.quest`, `levelup.quest`, `questscroll1.quest`–`questscroll4.quest`, `locale.lua`; `share/locale/english/translate.lua`, `translate_cz.lua`, `translate_de.lua`, `translate_dk.lua`, `translate_es.lua`, `translate_fr.lua`, `translate_hu.lua`, `translate_it.lua`, `translate_nl.lua`, `translate_pt.lua`, `translate_tr.lua`. Quests neu übersetzen (`make.py`), Spielkerne neu starten. Keine neue `db`/`game`, keine Migration, kein Client-Update.

## `[B4-13]` — `guild_manage`: Wartezeit anderer Spieler wird richtig gelesen

- **Zeit:** 31.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 31.12.2026 02:50):** „ja“ (`[B4-13]` bis `[B4-15]` nacheinander).
- **Branch:** `ki`; `main` unverändert. **Commits:** Daten `srv@b862f9f`, Test `src@7ab9c85`, Doku dieser Eintrag. Kein Server- oder Client-Code geändert.

### Ursache
`pc.select(vid)` (`pc_select_vid`) wechselt nur auf das `PC`-Objekt des anderen Spielers. `pc.getqf`/`pc.setqf` bilden den Flagnamen aus dem **laufenden Quest dieses Objekts** (`GetCurrentQuestName()`), beim anderen Spieler also leer – gelesen wurde `.new_withdraw_time` statt `guild_manage.new_withdraw_time`. Ergebnis: immer „Immediate registration possible“. Über sich selbst funktionierte die Abfrage.

### Geändert
`share/locale/english/quest/guild_manage.quest`:
- Z. 17/18: `pc.getqf("new_…_time")` → `pc.getf("guild_manage","new_…_time")` (vorhandene Funktion `pc_get_another_quest_flag`, voller Flagname).
- Z. 54/55 (nur Testserver, Knopf „Immediate adjustment“, derselbe Fehler beim Schreiben): `pc.setqf` → `pc.setf("guild_manage",…)`.
- Keine Texte geändert.

### Prüfung
- Neue Suite `tests/suites/yang/b413.py` (Gruppe `yang`, in `ci`), GM `KiTest` fragt nach `KiEmp2`: **vor** dem Fix 4 von 8 FAIL („Immediate registration possible“ trotz Austritt vor 1 Tag), **danach** 8/8 PASS: Austrittszeitpunkt, „Waiting time: 3 day(s)“, Restzeit 47,999… Stunden; Auflösung mit 7 Tagen; Spieler ohne Flags „sofort möglich“ (auch wenn der Fragende selbst Flags hat); Abfrage über sich selbst.
- Testserver-Zweig einmalig lokal mit `TEST_SERVER: 1` (`conf/game.txt`): nach „Immediate adjustment“ zeigt die erneute Abfrage „Immediate registration possible“, Flags stehen als `guild_manage.new_*_time` in der Tabelle `quest` (2/2 PASS).
- `check_translate.py`: en + de **0 Fehler**. Quests mit `qc` über `make.py` übersetzt (Testlaufzeit).
- `tests/run.sh --setup ci` (lokal, ASan): **44/44 PASS**, ASan/UBSan/LSan sauber.
- Server-CI: gemeinsam nach `[B4-15]` (siehe dort).
- Nicht getestet: echter Windows-Client. Der abgefragte Spieler muss wie bisher auf demselben Kern sein (`find_pc_by_name`).

### ⚑ Projektinhaber
Aus `ki` (`m2dev-server`) einspielen: `share/locale/english/quest/guild_manage.quest`; Quests neu übersetzen (`make.py` im Ordner `quest`), Spielkerne neu starten. Keine neue `db`/`game`, keine Migration, kein Client-Update.

## `[B4-14]` — `game`: `CharacterVectorInteractor::m_bMyBegin` wird immer gesetzt

- **Zeit:** 31.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 31.12.2026 02:50):** „ja“ (`[B4-13]` bis `[B4-15]` nacheinander).
- **Branch:** `ki`; `main` unverändert. **Commits:** Code + Test `src@5076b11`, `tests/README.md`, Doku dieser Eintrag.

### Ursache
`CharacterVectorInteractor(const CHARACTER_SET &)` (`src/game/char_manager.cpp`) setzte `m_bMyBegin` nur, wenn `BeginPendingDestroy()` gelang. Lief schon ein Aufschub (in `CHARACTER_MANAGER::Update`, Santa-Schleife), blieb der Wert zufällig; der Destruktor las ihn und rief gegebenenfalls vorzeitig `FlushPendingDestroy()`.

### Geändert
- `src/game/char_manager.cpp`: Initialisierung `m_bMyBegin(false)` in diesem Konstruktor.
- Geprüft: der Standardkonstruktor (`char_manager.h`) setzte den Wert schon; `m_bMyBegin` ist das einzige eigene Feld der Klasse. Im Konstruktor von `CHARACTER_MANAGER` sind alle benutzten Zahlen-/Zeigerfelder gesetzt (`dummy1` ist ein ungenutzter Puffer).
- `tests/suites/yang/b412.py`: `christmas_santa` (en/de, Buch und Beutel, 8 Fälle) läuft jetzt mit.

### Prüfung
- **Vor** dem Fix (Suite mit Santa, ASan-Build): `UBSan 1` – `char_manager.cpp:1184: runtime error: load of value 32, which is not a valid value for type 'bool'`.
- **Danach:** Gruppe `yang` sauber; `tests/run.sh --setup ci` (lokal) **44/44 PASS**, ASan/UBSan/LSan sauber.
- Server-CI: gemeinsam nach `[B4-15]`.

### Beim Lesen gesehen, nicht geändert
- TODO `[B4-17]` (Zuweisung `i = it->second`).

### ⚑ Projektinhaber
Neue `game` bauen (`ki`, `m2dev-server-src`), in `m2dev-server` einspielen (`install.py`), Spielkerne neu starten. Keine neue `db`, keine Migration, keine Quests, kein Client-Update.

## `[B4-15]` — Quest-Texte: keine wörtlichen Platzhalter in Zählern und Dialogen

- **Zeit:** 31.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 31.12.2026 02:50):** „ja“ (`[B4-13]` bis `[B4-15]` nacheinander).
- **Branch:** `ki`; `main` unverändert. **Commits:** Daten `srv@7bb634e` (Texte, Quest, `check_translate.py`), `srv@bb58c56` („50 Specimens“), Test `src@8b7a138`, Doku dieser Eintrag. Kein Server- oder Client-Code geändert.

### Ursache
- Zehn Schlüssel mit „(Remaining: %s %s, %s %s)“ (`main_quest_lv90`–`98`, `main_quest_flame_*`) sind nur **Beschriftungen**: Name des Questzählers (`q.set_counter_name`) bzw. Überschrift über den Zeilen mit den Zahlen. Die Werte kommen aus `q.set_counter_value` und eigenen Textzeilen. Der Zählername wird zudem mit 16+1 Byte gesendet, ankam also „(Remaining: %s %s…“.
- `dragon_soul._1070_say` (en u. a. „the remaining %d“) wurde direkt mit `say` ausgegeben.

### Geändert (`share/locale/english/`)
Die zehn Beschriftungen wurden **nicht** mit `string.format` gefüllt, weil es an diesen Stellen keine passenden Argumente gibt; der Text ist jetzt nur das Wort (wie de/fr schon vorher).

| Stelle | vorher | nachher |
|---|---|---|
| 10 Zähler-Schlüssel en | `(Remaining: %s %s, %s %s) ` | `Remaining ` |
| dieselben de | `Verbleibend ` | unverändert |
| dieselben cz, dk, es, hu, it, nl, pt, tr | Wort mit vier `%s` | `Zbývá `, `Resterende `, `Restantes `, `Fennmarad `, `Rimasti `, `Resterend `, `Em falta `, `Kalan ` |
| `dragon_soul.quest:63` | `say(gameforge.dragon_soul._1070_say)` | `say(string.format(gameforge.dragon_soul._1070_say, 9))` (die Quest setzt danach `eye_left` = 9) |
| `collect_quest_lv92/94._020_send_letter`, `new_quest_lv42._071_set_clock` in gr, pl, ro, ru | `…: %s` | ohne `: %s` |
| `levelup._195_say` en (auch de, cz, fr, ro) | „50Specimens of this kind: “ | „50 Specimens of this kind: “ (de „50 Exemplare …“) |

- `check_translate.py`: neue Regel **`E-NOFORMAT`** – ein Text mit Platzhalter darf nur als erstes Argument von `string.format` benutzt werden (Ausnahme: Zuweisung in `locale.lua`). Gezählt werden Platzhalter ohne Flags (ungarisch „100%-os“ zählt nicht). Auf den Stand vor diesem Eintrag angewendet: 75 Befunde in 15 Schlüsseln, jetzt 0.

### Prüfung
- Neue Suite `tests/suites/yang/b415.py` (Gruppe `yang`, in `ci`): **vor** dem Fix 4 von 8 FAIL (Zählername „(Remaining: %s %s“, `%s` im Dialog von `main_quest_lv90`/`98`, `%d` bei `dragon_soul`), **danach** 8/8 PASS (en/de; `event_flame_dungeon_open` nur Zählername). `b412.py`: „50Specimens“ vor dem Fix FAIL, danach PASS.
- Nur statisch geprüft (`E-NOFORMAT`, `qc`): übrige Fundstellen in `main_quest_lv91`–`97` und `main_quest_flame_lv99`–`105`, die Sprachen außer en/de.
- `check_translate.py`: en + de **0 Fehler**. Die übrigen Sprachen haben ältere `E-FORMAT`/`E-TYPE`-Befunde (Befundliste vor und nach diesem Eintrag gleich), TODO `[B4-19]`.
- `tests/run.sh --setup ci` (lokal, ASan): **45/45 PASS**, ASan/UBSan/LSan sauber.
- Server-CI `52897205101` (`src@8b7a138`, deckt `[B4-13]` bis `[B4-15]`): Windows (MSVC), FreeBSD (clang 23) und Linux (ASan+UBSan, 45/45) grün; clang 0 Warnungen, MSVC 471 wie im Lauf `52875755735` (je Datei und Warnnummer gleich); Linux-Job 42 von 55 Minuten.
- Nicht getestet: echter Windows-Client.

### ⚑ Projektinhaber
Aus `ki` (`m2dev-server`) einspielen: `share/locale/english/quest/dragon_soul.quest`; `share/locale/english/translate.lua`, `translate_cz.lua`, `translate_de.lua`, `translate_dk.lua`, `translate_es.lua`, `translate_fr.lua`, `translate_gr.lua`, `translate_hu.lua`, `translate_it.lua`, `translate_nl.lua`, `translate_pl.lua`, `translate_pt.lua`, `translate_ro.lua`, `translate_ru.lua`, `translate_tr.lua`. Quests neu übersetzen (`make.py`), Spielkerne neu starten. Für `[B4-15]` keine neue `db`/`game`, keine Migration, kein Client-Update.

## `[B4-18]` — `game`: Questtitel und Zählernamen werden begrenzt und mit Nullbyte gesendet

- **Zeit:** 31.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 31.12.2026 17:51):** „Mache weiter wie du es für sinnvoll erachtest“ (`[B4-18]`, `[B4-17]`, `[B4-16]` nacheinander).
- **Branch:** `ki`; `main` unverändert. Keine Client-, Quest- oder Datenbank-Änderung.

### Ursache
`PC::SendQuestInfoPakcet` (`src/game/questpc.cpp`) schrieb Titel (31 Byte), Uhrname (17), Zählername (17) und Symboldatei (25) mit fester Länge aus `std::string::c_str()`, davor nur `reserve()`:

- Zu lange Texte gingen **ohne Nullbyte** auf die Leitung.
- Bei kurzen Texten ging **alter bzw. uninitialisierter Speicher** hinter dem Nullbyte an den Client.
- ASan meldet das nicht selbst, weil `reserve()` den gelesenen Bereich innerhalb der Belegung hält. Sichtbar ist es im Paket: das Füllmuster `0xbe` frisch belegten ASan-Speichers.

Client (`m2dev-client-src`, `RecvQuestInfoPacket`): liest je Feld genau `sizeof` Byte und setzt das letzte Byte auf 0. **Kein Überlesen im Client**, deshalb keine Änderung. Er hätte aber ein UTF-8-Zeichen auf der Grenze zerteilen können.

### Geändert
- Neu `src/game/quest_packet_text.h`: `CopyQuestPacketText` – liest nie hinter der Quelle, füllt den Rest mit 0, lässt immer ein Nullbyte, kürzt nur an UTF-8-Zeichengrenzen.
- `src/game/questpc.cpp`: alle vier Textfelder darüber; `reserve()` entfällt. Paketgrößen unverändert.
- Sichtbarer Unterschied: passende Texte wie vorher; lange sind jetzt schon vom Server auf 30/16/24 Byte gekürzt (der Client zeigte auch bisher höchstens so viel).

### Prüfung
- Neue Suite `tests/suites/yang/b418.py` (Gruppe `yang`, in `ci`), echte Pakete eines ASan-Kerns, en/de: **vor** dem Fix 8 von 13 FAIL (z. B. „Attacking while riding has fail“ ohne Nullbyte; „The sick brother “ + Nullbyte + `0xbe…`), **danach** 13/13 PASS.
- Neuer Unit-Test `tests/unit/test_quest_text.cpp` (ASan+UBSan, Quelle ohne Nullbyte exakt auf dem Heap): leer, kurz, genau passend, zu lang, 2/3/4-Byte-Zeichen auf der Grenze, ungültiges UTF-8.
- Kein Quest setzt derzeit einen Uhrnamen (`set_clock_name`); dieses Feld ist nur über den Unit-Test abgedeckt.
- Nicht getestet: echter Windows-Client.

### ⚑ Projektinhaber
Neue `game` bauen (`ki`, `m2dev-server-src`), in `m2dev-server` einspielen (`install.py`), Spielkerne neu starten. Keine neue `db`, keine Migration, kein Client-Update.

## `[B4-17]` — `game`: Lösch-Aufschub gilt auch für Schleifen außerhalb von `Update`

- **Zeit:** 31.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 31.12.2026 17:51):** „Mache weiter wie du es für sinnvoll erachtest“ (`[B4-18]`, `[B4-17]`, `[B4-16]` nacheinander).
- **Branch:** `ki`; `main` unverändert. Keine Client-, Quest- oder Datenbank-Änderung.

### Ursache
- Gedacht: `CharacterVectorInteractor` hält eine Kopie der Figurenzeiger; solange es lebt, merkt sich `DestroyCharacter` die Figuren nur vor, der Destruktor löscht sie.
- `GetCharactersByRaceNum` (`src/game/char_manager.cpp`) machte `i = it->second`: Der nicht-`explicit` Konstruktor baute ein temporäres Objekt, das den Aufschub begann; die implizite Zuweisung kopierte Zeiger **und** `m_bMyBegin`; der Destruktor des temporären Objekts beendete den Aufschub sofort wieder. Die Schleife des Aufrufers lief ohne Aufschub, `i` beendete ihn später ein zweites Mal.
- Folgen heute: keine nachgewiesene. Die betroffenen Schleifen (Santa, Weihnachtsbaum, Feuerwerkshändler, Event-NPC, Gebäude-NPC 20040) laufen über die eigene Kopie, und das Löschen einer dieser Figuren löscht keine andere aus derselben Menge. Deshalb kein ASan-Szenario.

### Geändert
`src/game/char_manager.h`/`.cpp`: Konstruktor aus `CHARACTER_SET` durch `Assign()` ersetzt (kein temporäres Objekt), Kopieren und Zuweisen verboten (`= delete`). Unterschied im Verhalten: Löschungen in diesen Schleifen passieren jetzt am Ende des Blocks statt sofort, wie es `Update` schon immer tat.

### Prüfung
- Neue Suite `tests/suites/yang/b417.py` (Gruppe `yang`, in `ci`): zwei Santas, `/xmas_santa 0`. **Vor** dem Fix kein gesammelter Flush (sofort gelöscht, 2 von 5 FAIL), **danach** `FlushPendingDestroy size 2` und 5/5 PASS.
- `tests/run.sh --setup ci` (lokal, ASan): 46 von 47 PASS, ASan/UBSan/LSan sauber. Einziger FAIL: `b4_gmquery`, dort lagen schon die neuen, noch nicht übernommenen Erwartungen für `[B4-16]`. Gruppe `yang` ohne diese Änderung erneut: 6/6 PASS.
- Neu TODO `[B4-20]` (Santa-Event, nur Code gelesen).

### ⚑ Projektinhaber
Neue `game` bauen (`ki`, `m2dev-server-src`), in `m2dev-server` einspielen (`install.py`), Spielkerne neu starten.

## `[B4-16]` — `guild_manage`: GM-Abfrage zeigt ganze Stunden auf eigener Zeile

- **Zeit:** 31.12.2026 (Europe/Berlin) · **Auftrag (Projektinhaber 31.12.2026 17:51):** „Mache weiter wie du es für sinnvoll erachtest“ (`[B4-18]`, `[B4-17]`, `[B4-16]` nacheinander).
- **Branch:** `ki`; `main` unverändert. **Commits:** Daten `srv@be22863`, Test `src@244eb96`, Doku dieser Eintrag. Keine Code-, Datenbank- oder Client-Änderung.

### Geändert (`share/locale/english/`)
- `quest/guild_manage.quest`: Restzeit mit `math.ceil` auf ganze Stunden **aufgerundet** (vorher „47.999722222222“). Aufgerundet, damit bei laufender Sperre nie „0 Stunden“ steht.
- `translate.lua`: `guild_manage._75_say` beginnt mit `[ENTER]` (wie `translate_de.lua`; dort war keine Textänderung nötig). Die übrigen Sprachen sind unverändert.

### Prüfung
- `tests/suites/yang/b413.py` erweitert. **Vor** dem Fix 3 von 10 FAIL („47.999444444444“, kein Umbruch im Englischen, de ebenfalls ungerundet), **danach** 10/10 PASS (en: „Remaining time 48 hour(s)“, de: „Verbleibende Zeit: 47 Stunden“).
- `make.py` mit dem `qc` aus dem Build: ohne Fehler. `check_translate.py` (en, de): 0 Fehler.
- `tests/run.sh --setup ci` (lokal, ASan): **47/47 PASS**, ASan/UBSan/LSan sauber (deckt den Code-Stand von `[B4-18]` und `[B4-17]`).
- Nicht getestet: echter Windows-Client.

### ⚑ Projektinhaber
Aus `ki` (`m2dev-server`) einspielen: `share/locale/english/quest/guild_manage.quest`, `share/locale/english/translate.lua`. Quests neu übersetzen (`make.py`), Spielkerne neu starten.
