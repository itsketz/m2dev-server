# Gesamtaudit Client + Server (inkl. Quelltext) – Stand 27.12.2026

> Reiner Prüfbericht – **keine** Code-, Daten- oder Konfigurationsänderung. Liegt inhaltsgleich in allen vier Repos unter `Documents/audit_gesamt_2026-12-27.md` (Branch `ki`).
> Geprüfter Stand (`ki`): `m2dev-server-src@2f62df3`, `m2dev-server@c8d662e`, `m2dev-client-src@3df8c4c`, `m2dev-client@8381c54f`. `main` unverändert: `ff37302` / `baece27` / `1fa22c8` / `565a4a0`.
> Grundlage: vorhandene Doku (`AUDIT.md`, `STRUKTUR.md`, `DONE.md`, `TODO.md`, `db.md`, `audit_subbranches.md`, `cl:audit_client_2026-12.md`) – bereits erledigte Punkte werden nicht erneut gemeldet.
> Kürzel: `src:` = `m2dev-server-src`, `srv:` = `m2dev-server`, `cl-src:` = `m2dev-client-src`, `cl:` = `m2dev-client`. IDs `[G-nn]` = neu in diesem Audit, `[xx-nn]`/`[F-nn]` = vorhandene TODO-Einträge.
> Modell: Claude Opus 5.5. Prüfwerkzeuge nur in der Arbeitsumgebung (`/tmp/audit27/`), nicht im Repo.
> **Status 27.12.2026 (nach dem Audit):** `[G-01]`, `[G-03]`, `[G-04]` (Trennen), `[G-05]`, `[G-06]` und der Log-Teil von `[G-11]` sind **erledigt** (Einzelheiten `src:Documents/DONE.md` „`[G-01]`…`[G-06]` — Sicherheitsfixes aus dem Gesamtaudit“). Dabei neu gefunden: `[G-16]` (Charakter löschen scheitert immer, Tabelle `player_deleted` fehlt), `[G-17]` (Client: `MONETARY_UNIT_JUN` fehlt), Folgepunkt `[G-04b]` (Bezugszeit der Speedhack-Prüfung, Begehbarkeitsprüfung) – siehe TODO. Der Befundtext unten ist der Stand des Audits.
> **`[G-17]` erledigt 27.12.2026:** Zweitwährung „Won“ in allen 17 `locale_game.txt` (`cl@cdf9b6e4`, `cl@4433309e`; `cl-src:Documents/DONE.md`). ⚑ Packs `locale` und `root` neu bauen.
> **`[G-16]` erledigt 27.12.2026:** Charakter löschen funktioniert wieder (Archivtabelle `player.player_deleted`, `src@e1a7cd1`; `src:Documents/DONE.md`). ⚑ Migration `g16_player_deleted.sql` + neue `db` und `game`.

---

## 0. Priorisierte Fix-Liste

### Sofort vor Live-Betrieb
| # | ID | Was | Neu/bekannt | Aufwand |
|---|---|---|---|---|
| 1 | `[A-01]` (cl) | **Der `ki`-Client wurde noch nie gestartet.** `cl:Metin2.exe`, `config.exe`, `assets/PackMaker.exe` stammen unverändert aus `main` (letzte Änderung `cl@208baa32`); die Python-Stände seit `[F-04a]`/`[F-05b]` brauchen die neue `Metin2.exe` (z. B. `app.RestartClient`, `net.ConnectToAccountServerForRegister`). CI-Artefakt `output_win` (Lauf `51997413349`, = `cl-src@2bb7df9`, grün) einspielen, alle Packs neu bauen, Windows-Starttest. | bekannt | ½–1 Tag (Projektinhaber) |
| 2 | `[3c-05]` | **Quest-Compiler ersetzen:** `srv:share/locale/english/quest/qc` ist weiter das alte FreeBSD-Binary (letzte Änderung nur Dateimodus, `srv@4bfb829`), `qc.exe` ebenso. Mit dem alten `qc` laden 32 Quests nicht. Danach `make.py`. | bekannt | 15 min |
| 3 | `[G-01]` ✅ erledigt (`src@55cd04f`) | **Lager-Passwort per `/safebox_change_password` beliebig schnell durchprobierbar** (nachgestellt: 200 Versuche in 3,3 s, jede mit eigener DB-Abfrage). | **NEU** | S (~1 h) |
| 4 | `[G-02]` ⚑ | **Registrierung im Client ist ab Werk an, aber es gibt noch keinen Mailer und keinen Aufräumjob** → unbestätigte Konten bleiben für immer, Namen und **fremde E-Mail-Adressen** lassen sich dauerhaft blockieren. Bis Mailer + Aufräumen laufen: `REGISTER_ENABLE: 0` oder bewusst von Hand bestätigen. | **NEU** | Entscheidung / S |
| 5 | `[2d-05]` | Eigene SQL-Zugangsdaten, eingeschränkter DB-Benutzer, `ADMINPAGE_PASSWORD` ≥ 16 Zeichen; `srv:sql/Readme.txt` Abschnitt 2 (Z. 25–45) empfiehlt weiterhin `GRANT ALL PRIVILEGES ON *.* … WITH GRANT OPTION` mit dem Passwort „password“ – **nicht befolgen**, stattdessen `db.md` Abschnitt 2. | bekannt | 30 min |
| 6 | `[F-05a]` (6) | Konto `admin` aus `srv:sql/account.sql` (Altformat) mit `./pwhash --update admin` auf ein eigenes Passwort setzen oder löschen. | bekannt | 5 min |
| 7 | `[2d-12]` | Admin-Port je Prozess (`ADMIN_PORT`, `127.0.0.1`), Firewall: nur Auth-/Spielports öffentlich; 3306, 9000, 12xxx, 13xxx nur lokal; Server nicht als `root`. | bekannt | 30 min |
| 8 | Pflichtliste TODO | Bei **bestehender** Datenbank die Migrationen einspielen (`[F-05a]`, `[F-05b]`, `[F-07b]`, `[5c-03]`, `[2b-12]`/`[F-12a]`, `[2b-16]`) – Reihenfolge siehe `[G-12]`. Bei **neuer** Installation nicht nötig (Schemata enthalten alles). MariaDB 12.3 LTS, `sql_mode=NO_ENGINE_SUBSTITUTION` (`[3d-05]`, `[3d-08]`). Backup-Konzept (`db.md` Abschnitt 6). | bekannt | ½ Tag |

### Bald (vor öffentlichem Betrieb empfohlen)
| ID | Was | Neu/bekannt | Aufwand |
|---|---|---|---|
| `[G-03]` ✅ erledigt (`src@973ad43`) | Slash-Befehle umgehen den Chat-Zähler – bis 300 Befehle/s je Verbindung (Grenze nur `PACKET_RATE_LIMIT`). | **NEU** | S |
| `[G-04]` ⚑ – Trennen erledigt (`src@50fed8e`), Rest `[G-04b]` offen | Bewegungsprüfung: Speedhack wird nur protokolliert, keine Begehbarkeitsprüfung (Wand-/Blockflächen), Teleport-Prüfung nur je Paket. | **NEU** | M–L |
| `[2d-c1]` | Schlüsseltausch ohne Server-Authentisierung (aktiver Mittelsmann) – betrifft seit `[F-05b]` auch Registrierungsdaten (Passwort, E-Mail). | bekannt | ~1 Tag |
| `[G-05]` ✅ erledigt (`src@47b41fc`) | Löschcode für Charaktere ohne Fehlversuchsgrenze. | **NEU** | S |
| `[G-06]` ✅ erledigt (`cl@03144f7e`) | Client: zwei Texte beim Einsetzen von Steinen fehlen in allen Sprachen → `NameError` (`uiinventory.py` Z. 910/916). | **NEU** | S (15 min) |
| `[G-11]` – Log-Teil erledigt (`src@47b41fc`), Lager-Passwort-Hash erledigt (`src@489fbe9`, Run2 B5) | Lager-Passwort im Klartext und ohne Groß-/Kleinschreibung verglichen; Löschcode im `syslog`. | bekannt (`db.md` Abschn. 4), **ohne TODO-ID** | M |
| `[2c-07]` (cl) | Item-Mall: Server sendet `http://<WEB_MALL_URL>/ishop…` (HTTP) – mit der Website auf HTTPS umstellen. | bekannt | S |
| `[4c-11]` | Nur bei Windows-Hosting: geordnetes Beenden testen. | bekannt | 1 h (Projektinhaber) |

### Später / optional
`[G-07]` Locale `ae` unvollständig · `[G-10]` Lua ohne Laufzeitgrenze (wichtig vor `[F-06]`) · `[G-12]` Migrationsübersicht · `[G-13]` CI-Härtung · `[G-14]` Arena-Zuschauer ohne Meldungen · `[G-15]` Argon2-Worker als Engpass · `[2d-c7]` PNG-Dekompression · `[2c-08]` `asInvoker` · `[3a-09]` `/W4`, `/guard:cf` · `[1b-14]`, `[1b-15]` toter Client-Code · `[2a-12]` ASan/Crash-Dumps · `[U-05]` Python 3.15 · `[F-13]` Partikel-Batching · `[4a-20]` · `[5c-14]`/`[5c-15]` Betriebshinweise · `[3c-10]` Lua-Tarball prüfen.

### Entscheidung Projektinhaber
| ID | Frage |
|---|---|
| `[G-02]` | Registrierung im Client bis zum Mailer **abschalten** (`REGISTER_ENABLE: 0`) oder an lassen und von Hand bestätigen? Aufräumen unbestätigter Konten (Vorschlag `db.md` 4a: nach 7 Tagen) durch Website-Cronjob oder durch den Server? |
| `[G-04]` | Anti-Cheat-Strategie Bewegung: nur protokollieren (heute), Spieler zurücksetzen oder trennen? Zusammen mit `[F-01]` (HWID) planen. **→ Entschieden 27.12.2026: „speedhack trennen wenn geloggt“, umgesetzt (`src@50fed8e`).** |
| `[G-08]` | Registrierung meldet „E-Mail vergeben“ – bequem, verrät aber, ob eine Adresse registriert ist. So lassen oder neutrale Antwort („Prüfe dein Postfach“)? |
| `[G-09]` | Passwörter höchstens 16 Zeichen (Protokollgrenze). Auf 64 erweitern (Client + Server + Website, Protokolländerung)? |
| `[2d-13]` | P2P absichern – zurückgestellt (23.12.2026); bei einem Rechner unkritisch. |
| `[2d-19]`, `[3d-08]`, `[2c-09]`, `[1e-01a]`, `[4c-08]`, `[F-14]` | unverändert offen (Einzelheiten im TODO). |

---

## 1. Kurzfazit

**Gesamt: 🟡 GELB.** Beide Seiten bauen im CI grün auf dem aktuellen Code-Stand (Server Lauf `52007106713` = `src@f146f82`, Code seit `src@d745f93` unverändert; Client Lauf `51997413349` = `cl-src@2bb7df9`, 2 bekannte fremde Warnungen). Die Grundhärtung aus den Schritten 1–5 und den Features bis `[F-05b]` hält der Nachprüfung stand (Rahmung/Längenprüfung, Raten, Admin-Port, Lua-Sandbox, Argon2id, Dupe-Fixes). **Neu** gefunden wurden vor allem Lücken bei **Zweitgeheimnissen** (Lager-Passwort, Löschcode) und **Befehlsraten**, eine **Betriebsfrage der Registrierung** ohne Mailer sowie fehlende **Bewegungsprüfungen** (klassischer Metin2-Stand). Größter offener Block bleibt der **nie gestartete `ki`-Client** (`[A-01]`).

| Schwere | Neu | davon Sofort |
|---|---|---|
| kritisch | 0 | – |
| hoch | 0 | – |
| mittel | 4 (`G-01`–`G-04`) | 2 (`G-01`, `G-02`) |
| niedrig | 5 (`G-05`, `G-06`, `G-07`, `G-11`, `G-12`) | – |
| Hinweis | 6 (`G-08`, `G-09`, `G-10`, `G-13`, `G-14`, `G-15`) | – |
| **Summe** | **15** | 2 |

Zusätzlich in Kap. 4 die weiter gültigen bekannten Punkte (mit TODO-ID, nachgeprüft am 27.12.2026).

---

## 2. Neue Befunde (Einzelheiten)

### `[G-01]` MITTEL – Lager-Passwort ohne Fehlversuchsgrenze beim Ändern · **NEU** · Sofort · ✅ erledigt 27.12.2026 (`src@55cd04f`, `srv@a14200d`)
- **Bereich:** Sicherheit, Server (`game` + `db`).
- **Beleg:** `src:src/game/cmd_general.cpp` Z. 896–937 (`do_safebox_change_password`): keine Zeit- oder Versuchsgrenze, jeder Aufruf schickt `GD::SAFEBOX_CHANGE_PASSWORD`. `src:src/db/ClientManager.cpp` Z. 957–967 (je Aufruf ein `SELECT password FROM safebox …`), Z. 980 Vergleich mit `strcasecmp` (Groß-/Kleinschreibung egal). Zum Vergleich: Öffnen per `/safebox_password` nur alle 10 s (`src:src/game/char.cpp` Z. 5690), Item-Mall ebenso (`cmd_general.cpp` Z. 958).
- **Nachweis:** Test-MariaDB + Release-Build (`/home/claude/build/server`, Kern 1), Testclient (`/tmp/audit27/scripts/sbpw.py`): 200 × `/safebox_change_password <Versuch> 999999` → **200 Befehle in 3,25 s, `Com_select` +200, Verbindung bleibt bestehen.** Das Testkonto hat kein Lager – es wurde nichts geändert. Hochgerechnet bei `PACKET_RATE_LIMIT: 300`: alle 10⁶ Ziffern-Passwörter in < 1 h je Verbindung.
- **Auswirkung:** Wer Zugang zu einem Konto hat (geteiltes oder gestohlenes Passwort), übernimmt das Lager trotz Lager-Passwort; ein richtiger Treffer setzt sofort das neue Passwort. Nebenbei unbegrenzte DB-Last.
- **Vorschlag:** gleiche 10-s-Sperre wie `ReqSafeboxLoad`, dazu Fehlversuchszähler je Konto (z. B. 5 Fehler → 10 min Sperre, Log in `hack_log`); Vergleich case-sensitiv (bestehende Passwörter bleiben gültig, wenn sie exakt eingegeben werden).
- **Aufwand:** S · **Entscheidung:** nein (nur Sperrdauer).

### `[G-02]` MITTEL – Registrierung ab Werk aktiv, aber Mailer und Aufräumen fehlen · **NEU** · Sofort ⚑
- **Bereich:** Betrieb/Sicherheit, Auth.
- **Beleg:** `srv:share/conf/game.txt` Z. 52–53 `REGISTER_ENABLE: 1`, `REGISTER_EMAIL_CONFIRM: 1`; neue Konten `UNCONF` + Zeile in `account_mail_queue` (`src:src/game/account_register.cpp` Z. 492–501). Der Mailer gehört zur Website `[W-01]` (offen, nicht in den Repos); das Löschen unbestätigter Konten ist nur als Empfehlung beschrieben (`db.md` Abschnitt 4a, „Erneut senden / Aufräumen“). Prüfung auf vergebene Adresse: `account_register.cpp` Z. 332–340 (laufende Registrierungen) und Z. 375–393 (Datenbank) → `EMAIL_TAKEN`.
- **Auswirkung:** Ohne Mailer kann kein Spieler sein Konto selbst bestätigen; jede Registrierung braucht `pwhash --confirm`. Ohne Aufräumjob bleibt jedes `UNCONF`-Konto für immer: Wer die E-Mail-Adresse einer anderen Person registriert, sperrt sie dauerhaft für die Registrierung (Grenzen: 3 Konten/IP/24 h, 30/min global ≈ 43.200/Tag aus verteilten Adressen).
- **Vorschlag:** bis Mailer + Aufräumen produktiv laufen `REGISTER_ENABLE: 0` (Knopf meldet dann „deaktiviert“) **oder** bewusst von Hand bestätigen. Aufräumen als Cronjob (SQL aus `db.md` 4a) – sinnvoll unabhängig von der Website, z. B. als Teil von `srv:` Betriebsskripten.
- **Aufwand:** Konfiguration 1 min; Cronjob S · **Entscheidung:** ja (siehe Kap. 0).

### `[G-03]` MITTEL – Slash-Befehle ohne eigene Ratenbegrenzung · **NEU** · Bald · ✅ erledigt 27.12.2026 (`src@973ad43`, `srv@469abbe`)
- **Bereich:** Sicherheit/DoS, Server.
- **Beleg:** `src:src/game/input_main.cpp` Z. 688–692: Befehle (`/…`) gehen direkt an `interpret_command`, **bevor** der Chat-Zähler `IncreaseChatCounter()` (Z. 695, Trennung ab 10) greift. Einzige Grenze ist `PACKET_RATE_LIMIT: 300` (`srv:share/conf/game.txt` Z. 24).
- **Auswirkung:** Jeder Spieler kann bis zu ~300 Befehle/s auslösen. Gezeigt mit `[G-01]`; jeder Befehl mit DB- oder P2P-Arbeit (z. B. `/safebox_change_password`) wird so zum Verstärker gegen `db`/MariaDB.
- **Vorschlag:** Befehlszähler je Charakter (Token-Bucket, z. B. 10/s, Burst 20) für Spieler ohne GM-Rang; Überschreitung verwerfen + einmal loggen.
- **Aufwand:** S · **Entscheidung:** nein.

### `[G-04]` MITTEL – Bewegung wird kaum geprüft (Speed-/Wandhack) · **NEU** · Bald ⚑ · Trennen bei Speedhack ✅ erledigt 27.12.2026 (`src@50fed8e`, `srv@fba42a9`); Begehbarkeit/Bezugszeit offen → `[G-04b]`
- **Bereich:** Client-Vertrauen / Anti-Cheat, Server.
- **Beleg:** `src:src/game/input_main.cpp` Z. 1578–1595: einzige Grenze ist der Abstand **je Paket** (25 m zu Fuß, 40 m beritten); Z. 1600–1621: Speedhack-Erkennung schreibt nur `SPEEDHACK: DETECTED`, die Trennung ist auskommentiert. `CHARACTER::Move`/`Sync` (`src:src/game/char.cpp` Z. 2884–2895, 2616–2683) setzen die vom Client gemeldete Position ohne Prüfung auf Blockflächen (`ATTR_BLOCK`/`IsMovablePosition`); `CHARACTER::Goto` Z. 2698 „TODO: Distance check required“. `SyncPosition` (Z. 1839 ff.) ist dagegen gut begrenzt.
- **Auswirkung:** Mehrere 25-m-Schritte kurz hintereinander (Speedhack) und Laufen durch Wände/Blockflächen werden angenommen; nur das Log zeigt es.
- **Vorschlag:** (1) Weg je Zeitfenster gegen `POINT_MOV_SPEED` prüfen (Summe der Abstände / Zeit, Toleranz für Lag), bei Überschreitung zurücksetzen (`Show` + `Stop` wie bei der Teleport-Prüfung); (2) Zielzelle per `SECTREE_MANAGER::IsMovablePosition` prüfen; (3) Trennung erst nach mehreren Treffern. Vorher mit echten Clients messen (Fehlalarme bei Lag).
- **Aufwand:** M–L · **Entscheidung:** ja (Strategie: loggen / zurücksetzen / trennen).

### `[G-05]` NIEDRIG – Löschcode ohne Fehlversuchsgrenze · **NEU** · Bald · ✅ erledigt 27.12.2026 (`src@47b41fc`, `srv@c916978`)
- **Beleg:** `src:src/game/input_login.cpp` Z. 455–497 (`PlayerDelete`, keine Zeit-/Versuchsgrenze, Z. 472 schreibt den eingegebenen Code ins `syslog`); `src:src/db/ClientManagerPlayer.cpp` Z. 1003–1010 (Vergleich der letzten 7 Ziffern).
- **Auswirkung:** Mit Kontozugang lassen sich die 10⁷ Codes bei ≤ 300 Paketen/s in im Mittel ~4,6 h durchprobieren → Charakter löschen; jeder Versuch steht im `syslog`.
- **Vorschlag:** Fehlversuchszähler je Konto (z. B. 5 → Trennen + 10 min Sperre); Code nicht mehr loggen (siehe `[G-11]`).
- **Aufwand:** S.

### `[G-06]` NIEDRIG – Client: Texte beim Einsetzen von Steinen fehlen → `NameError` · **NEU** · Bald · ✅ erledigt 27.12.2026 (`cl@03144f7e`, Schlüssel in allen 17 Sprachen in `…0` umbenannt)
- **Beleg:** `cl:assets/root/localeinfo.py` Z. 361–362 und 368–369 verwenden `REFINE_FAILURE_CAN_NOT_ATTACH0` und `REFINE_FAILURE_NO_GOLD_SOCKET0`; in `locale_game.txt` heißen die Schlüssel ohne `0` (z. B. `cl:assets/locale/locale/en/locale_game.txt` Z. 475, 482). `…_CAN_NOT_ATTACH0` gibt es nur in `ae`, `…_NO_GOLD_SOCKET0` in **keiner** der 17 Sprachen. Aufrufer: `cl:assets/root/uiinventory.py` Z. 910 und 916.
- **Auswirkung:** Stein auf ein unpassendes Item bzw. ohne Goldfassung ziehen → Python-Ausnahme (`NameError`; nach einem Sprach-Neuladen per `LoadLocaleData` überschreibt der gleichnamige Text die Funktion → `TypeError`), die Meldung erscheint nicht, Eintrag in `syserr.txt`.
- **Vorschlag:** in `localeinfo.py` die vorhandenen Schlüssel benutzen (oder `…0`-Zeilen in allen Sprachen ergänzen). Gefunden per Skript (alle in `def`-Rümpfen benutzten Großbuchstaben-Namen gegen jede `locale_game.txt`); pyflakes erkennt das nicht.
- **Aufwand:** S · Hinweis: gleichzeitig läuft ein Design-Schritt im Client – mit ihm abstimmen.

### `[G-07]` NIEDRIG – Locale `ae` unvollständig · **NEU** · Später
- **Beleg:** `cl:assets/locale/locale/ae/locale_game.txt` fehlen u. a. `SYSTEM_OPTION_CPU_TILING_1–3`, `SYSTEM_OPTION_GPU_TILING_1–3`, `SYSTEM_OPTION_TILING_EXIT` (benutzt in `cl:assets/root/uisystemoption.py` Z. 125–137) und `REFINE_FAILURE_CAN_NOT_ATTACH`.
- **Auswirkung:** nur arabischer Client: `AttributeError` beim Umschalten des Tiling-Modus. Sonst (alle anderen Sprachen) sind außer den bekannten `LOGIN_FAILURE_TIMEOUT`/`TOOLTIP_NEXT_SKILL_LEVEL_3` (cl-Audit 23.12.) und `[G-06]` alle benutzten Schlüssel vorhanden.
- **Aufwand:** S (Text aus `en` übernehmen, Status „ungeprüft“).

### `[G-08]` HINWEIS – Registrierung verrät, ob Login/E-Mail vergeben sind · **NEU** · ⚑
- **Beleg:** `src:src/game/account_register.cpp` Z. 332–340, 375–393 (`LOGIN_TAKEN`/`EMAIL_TAKEN`).
- **Auswirkung:** Mit den Grenzen (10 Versuche/10 min je IP) langsam, aber möglich: Prüfen, ob eine bestimmte Adresse ein Konto hat (Datenschutz). Beim Login-Namen üblich und kaum vermeidbar.
- **Vorschlag:** E-Mail-Fall neutral beantworten (Konto „angelegt“, Mail an die vorhandene Adresse „Sie haben bereits ein Konto“) – braucht Mailer; Website gleich behandeln.

### `[G-09]` HINWEIS – Passwortlänge höchstens 16 Zeichen · **NEU (bisher nur in `db.md`)** · ⚑
- **Beleg:** `src:src/common/length.h` Z. 10 `PASSWD_MAX_LEN = 16`, `src:src/common/account_rules.h` Z. 21–22 (8–16), `db.md` Abschnitt 4a.
- **Auswirkung:** Passwort-Manager-/Passphrasen-Nutzer werden begrenzt; Website muss genau dieselbe Grenze durchsetzen, sonst können sich Nutzer im Client nicht anmelden.
- **Vorschlag:** bei nächster Protokolländerung auf 64 erweitern (Login-/Registrierungspaket Client + Server, Website). **Aufwand:** M.

### `[G-10]` HINWEIS – Lua-Quests ohne Laufzeitgrenze · **NEU** · Später (vor `[F-06]`)
- **Beleg:** kein `lua_sethook`/`LUA_MASKCOUNT` im Code (`grep` über `src:src/game`); Ausführung per `lua_resume` (`src:src/game/questlua.cpp` Z. 876). Sandbox selbst ist korrekt (`src:src/game/questlua_compat.cpp` Z. 176–223: kein `io`/`debug`/`package`, `os` nur Zeitfunktionen, `load`/`loadfile`/`dofile` entfernt).
- **Auswirkung:** Ein Fehler wie `while true do end` in einer eigenen Quest hält den ganzen Kern an (alle Spieler des Kerns). Quests stammen vom Betreiber – kein Angriff, aber ein Betriebsrisiko beim geplanten Quest-Bau.
- **Vorschlag:** Befehlszähler-Hook (z. B. 10⁷ Anweisungen je Aufruf → Abbruch mit `syserr` und Quest-Name). **Aufwand:** S–M.

### `[G-11]` NIEDRIG – Lager-Passwort im Klartext, Löschcode im Log · bekannt (`db.md` Abschnitt 4), **bisher ohne TODO-ID** · Bald · Teil (1) Log ✅ erledigt 27.12.2026 (`src@47b41fc`, auch `social_id` in der `AUTH_LOGIN`-Zeile der `db`); Teil (2) ✅ Lager-Passwort erledigt 30.12.2026 (Run2 B5 mit `[R2-02]`: HMAC-SHA-256 mit Pepper, Sperren über alle Kerne; `src@489fbe9`, `srv@0782dc8`, DONE „`[R2-02]`/`[G-11]`“); Löschcode-Hash offen → TODO `[G-11]` Teil 3
- **Beleg:** `player.safebox.password` `varchar(6)` Klartext, Vergleich in `src:src/db/ClientManager.cpp` Z. 639–640 (Laden, `strcmp`) und Z. 980 (Ändern, `strcasecmp` – uneinheitlich); Löschcode = letzte 7 Ziffern von `account.social_id` (Klartext), eingegebener Code in `syslog` (`src:src/game/input_login.cpp` Z. 472).
- **Auswirkung:** Wer die DB oder die Logs liest, kennt Lager-Passwörter und Löschcodes; Logs mit Löschcodes sind personenbezogene Geheimnisse.
- **Vorschlag:** (1) Log-Zeile ohne Code (sofort, S); (2) Lager-Passwort und Löschcode als Argon2id/HMAC speichern (Migration ähnlich `[F-05a]`, Upgrade beim nächsten richtigen Eingeben), dabei `[G-01]`/`[G-05]` mit lösen. **Aufwand:** M.

### `[G-12]` NIEDRIG – Keine Gesamtübersicht der DB-Migrationen · **NEU** · Später
- **Beleg:** `srv:sql/migration/` enthält 8 Skripte (`1e_unused_tables_columns.sql`, `2b16_highscore.sql`, `3d_engine_innodb_VORSCHLAG.sql`, `5c_log_innodb.sql`, `f05a_…`, `f05b_…`, `f07b_…`, `f12a_…`); die Reihenfolge steht nur im Kopf einzelner Skripte (z. B. `f05b` Z. 30–36 „nach `f05a`“) und verstreut in `srv:sql/Readme.txt` (Z. 11, 13, 93, 116). `3d_engine_innodb_VORSCHLAG.sql` heißt noch „Vorschlag“, obwohl InnoDB am 15.12.2026 entschieden wurde. `srv:sql/Readme.txt` Abschnitt 2 (Z. 25–45) beschreibt weiter `GRANT ALL … WITH GRANT OPTION` (Z. 37, 43), davor Pastebin-Links (Z. 21–22) für MariaDB 10.6 (seit 07/2026 ohne Updates) – Widerspruch zu `db.md` Abschnitt 2 (`[2d-05]`).
- **Vorschlag:** eine Tabelle „bestehende DB aktualisieren“ in `srv:sql/Readme.txt` bzw. `db.md` (Skript, Voraussetzung, Server stoppen ja/nein, Backup, Kontrollabfrage) und Abschnitt 2 auf die getestete Rechteliste umschreiben. **Aufwand:** S (nur Doku).
- **Status:** ✅ erledigt (29.12.2026, `[R2-07]`/`[G-12]`: `src@fc1271f`, `srv@243ab44`, `srv@9bf0b3d`; DONE „`[R2-07]`/`[G-12]`“, Übersicht `srv:sql/migration/README.md`). Nicht Teil davon: Umschreiben von `sql/Readme.txt` Abschnitt 2 (Rechte/Pastebin, `[2d-05]`).

### `[G-13]` HINWEIS – CI-Härtung · **NEU** · Später
- **Beleg:** `src:.github/workflows/main.yml`, `cl-src:.github/workflows/main.yml`: Actions nur per Major-Tag (`actions/checkout@v4`, `actions/upload-artifact@v4`, `microsoft/setup-msbuild@v2`, Fremd-Action `vmactions/freebsd-vm@v1`), keine Tests/Sanitizer im CI (Läufe hier nur lokal, `[2a-12]`); Client-Job `python-static` pusht selbst auf den gestarteten Branch (`cl-src:.github/workflows/main.yml` Z. 203).
- **Vorschlag:** Fremd-Actions auf Commit-SHA festlegen; optional ein Linux-Job mit dem Server-Build + kurzem Start-/Login-Test.
- **Status:** ✅ erledigt (29.12.2026, mit `[R2-15]`: `src@a7ea598`, `cl-src@c0c5184`; DONE „`[R2-15]`/`[G-13]`“). Alle Actions per SHA, Linux-Job `linux-asan` (ASan/UBSan + Laufzeittests, Lauf `52600967748` grün), Client-Job `python-tools`. Der Push-Punkt des Jobs `python-static` bleibt unverändert.

### `[G-14]` HINWEIS – Arena-Zuschauer bekommen keine Meldungen · **NEU** · Später
- **Beleg:** `src:src/game/arena.cpp` Z. 983–1029: Rümpfe von `SendPacketToObserver` und `SendChatPacketToObserver` vollständig auskommentiert; 17 Aufrufe von `SendChatPacketToObserver` (z. B. Z. 253, 283, 853).
- **Auswirkung:** Zuschauer eines Duells sehen Start/Ende/Abbruch nicht. Vermutlich Upstream-Stand; entweder Rümpfe wiederherstellen (mit `LC_TEXT` je Empfänger, `[F-04a]`) oder Aufrufe entfernen.

### `[G-15]` HINWEIS – Argon2id-Worker sind der Engpass der Auth · **NEU** · Später
- **Beleg:** `srv:share/conf/game.txt` Z. 47–51 (2 Threads, 64 MiB, Warteschlange 256, 4 je IP); `src:src/game/auth_password.cpp` `Submit` (Grenzen je IP/Warteschlange).
- **Auswirkung:** Viele Anmeldeversuche von vielen Adressen (falsches Passwort reicht) belegen die Worker; echte Spieler bekommen dann „beschäftigt“. Die bestehenden Grenzen (`[2d-10]`, je IP) begrenzen das pro Adresse, nicht verteilt. Kein Fehler, Kapazitätsfrage.
- **Vorschlag:** im Betrieb `auth.password.*`-Messwerte beobachten; ggf. Threads = Kerne, vorgeschaltete Grenze je Konto (Fehlversuche je Login pro Minute).

---

## 3. Geprüft ohne neuen Befund

| Bereich | Prüfung (27.12.2026) | Ergebnis |
|---|---|---|
| Paketrahmung Server | `src:src/game/input.cpp` Z. 63–200: Länge 4…`MAX_INPUT_LEN`, Vor-Login ≤ `NETGUARD_MAX_PREAUTH_PACKET_LEN`, unbekannter Header → Trennen, **Länge < registrierte Strukturgröße → Trennen**, Raten-Budget, variable Handler bekommen nur die eigene Rahmenlänge | in Ordnung |
| Variable Pakete | `SyncPosition` (Z. 1839–1990: Länge, Vielfaches, max. 16 Elemente, Abstände, Intervall), `Chat` (Z. 669 ff.: `strlcpy` mit Puffergrenze), `Exchange` (Gold > 0, ≤ eigener Bestand, `GOLD_MAX`, Abstand `EXCHANGE_MAX_DISTANCE`), `MoveItem` (Anzahl ≤ Stapel, Positionen geprüft) | in Ordnung |
| Registrierung `[F-05b]` | `account_register.cpp` komplett gelesen: Felder NUL-begrenzt, Normalisierung, Escape aller SQL-Werte, Passwort nach Gebrauch `sodium_memzero`, Lebensdauer über `FindByHandle` (kein roher `LPDESC`), Doppelt-Prüfung bei `ER_DUP_ENTRY`, Löschcode mit führenden Nullen im Client (`cl:assets/root/uiregister.py` Z. 282 `%07d`) | in Ordnung (Betriebsfragen → `[G-02]`, `[G-08]`, `[G-09]`) |
| Passwort-Worker `[F-05a]` | `auth_password.cpp`: Warteschlangen unter Mutex, Zähler nur im Hauptthread, Weck-Funktion atomar, `Stop()` join + Löschen | in Ordnung |
| Lager/Mall öffnen | 10-s-Sperre (`char.cpp` Z. 5690, `cmd_general.cpp` Z. 958), Abstand zum Lager geprüft | in Ordnung (nur Ändern → `[G-01]`) |
| Lua-Sandbox `[3c-06]` | `questlua_compat.cpp` Z. 176–223 | in Ordnung (Laufzeit → `[G-10]`) |
| Wochenend-Events `[F-08]` | Sommerzeit-Regel EU (`weekend_schedule.cpp` Z. 88–119), keine gespeicherten Charakterzeiger in `weekend_event.cpp` | in Ordnung |
| Level 120 `[F-07b]` | `PLAYER_EXP_TABLE_MAX = 120` (`src:src/common/length.h` Z. 39), Client ohne feste Stufengrenze im C++/Python gefunden | in Ordnung |
| Format-Strings | `ChatPacket`/`sys_log`/`sys_err` mit nicht-literalem Format gesucht: nur auskommentierter Code (`arena.cpp`) und das Makro in `char_item.cpp` Z. 7452 (`LC_TEXT(msg)` mit festen Texten) | in Ordnung |
| Geheimnisse im Repo | `git grep` auf private Schlüssel, Cloud-/GitHub-/Slack-/Stripe-Token, SMTP-Passwörter in allen vier Repos (ohne `vendor/`/`extern/`): **keine Treffer**. Bekannt und unverändert: Beispiel-Zugangsdaten in `srv:share/conf/game.txt`/`db.txt` (`[2d-05]`), Platzhalter-Pack-Schlüssel in `cl-src:src/PackLib/config.h` (`[3b-02]`) – Werte hier nicht wiedergegeben | bekannt |
| Client Python | pyflakes 4.1.0 über `cl:assets/root` + `uiscript`: 738 Meldungen (23.12.: 750), keine neue echte Fehlerklasse außer `[G-06]`; neue Dateien `uiregister.py`/`intrologin.py` nur ungenutzte Importe/`global` | `[G-06]`, Rest `[1b-15]` |
| Client C++ | `[2a-13]`/`[2b-10]` umgesetzt (`cl-src:src/UserInterface/PythonNetworkStream.cpp` Z. 373–382 `PacketGuard::RunHandler` mit `minSize`); neuer Handler `__AuthState_RecvRegisterResult` (`AccountConnector.cpp` Z. 92–105) liest feste Größe, Passwortpuffer nach dem Senden gelöscht (Z. 81); Item-Slots mit `IsValidCell` und Socket-/Attribut-Index geprüft (`PythonPlayer.cpp` Z. 613–732) | in Ordnung |
| Build/Warnungen | lokaler Server-Build (`/home/claude/build/server`) auf aktuellem Stand („no work to do“); Client-CI 2 bekannte fremde Warnungen (`C4005` FreeType, `LNK4075`) | in Ordnung |
| TODO/FIXME im Code | Server (ohne Vendor/`lzodefs.h`): 29 `TODO`/`FIXME`-Kommentare, fast alle Upstream (u. a. `char.cpp` Z. 2698 → `[G-04]`, `input_main.cpp` Z. 1611 → `[G-04]`, `db/ClientManager.cpp` Z. 3885 → `[F-03d-B]`), sonst Ideen ohne Fehlerbezug (`PetSystem.h`, `cube.cpp` Z. 439/826, `guild.cpp` Z. 82/108) | keine neuen Fehler |

### Abhängigkeiten (Upstream geprüft 27.12.2026 per `git ls-remote` bzw. Release-Seiten)
| Bibliothek | im Repo | aktuell | Bewertung |
|---|---|---|---|
| libsodium (Server + Client) | 1.0.23 | 1.0.23 (Tag `1.0.23-RELEASE`) | aktuell |
| Lua (Server) | 5.5.1 | 5.5.1 (Juli 2026) | aktuell |
| spdlog (Server) | 1.17.0 | 1.17.0 | aktuell |
| MariaDB Connector/C (Server) | 3.4.12 | 3.4.12 (10.12.2026) | aktuell |
| stb_image / stb_image_write (Server + Client) | 2.34 / 1.19 | 2.34 / 1.19 (cl-Audit 23.12.) | aktuell |
| FreeType (Client) | 2.15.0 | 2.15.0 laut cl-Audit 23.12. – heute nicht erneut prüfbar (Upstream-Host aus der Arbeitsumgebung gesperrt) | vermutlich aktuell |
| zstd (Client) | 1.6.0 | v1.6.0 | aktuell |
| miniaudio (Client) | 0.11.26 | 0.11.26 | aktuell |
| Python (Client, eingebettet) | 3.14.11 | 3.14.11; 3.15.3 stabil, 3.16.0a3 | aktuell in 3.14; 3.15 = `[U-05]` |
| DirectX 9/D3DX, Granny, SpeedTree | unverändert | proprietär | `[3d-01]`–`[3d-04]` (cl) blockiert |

Keine bekannte Sicherheitsmeldung (CVE) zu den eingesetzten Ständen gefunden.

---

## 4. Weiter gültige bekannte Punkte (nachgeprüft, unverändert offen)

| ID | Schwere (aus früheren Audits) | Kurz | Stand 27.12.2026 |
|---|---|---|---|
| `[A-01]` (cl) | hoch (Betrieb) | `ki`-Client nie gestartet, Binärdateien aus `main` | offen → Sofort |
| `[3c-05]` | hoch (Betrieb) | alter `qc` im Daten-Repo | offen → Sofort |
| `[2d-05]` | mittel | Beispiel-Zugangsdaten, `sql/Readme.txt` Abschnitt 2 | offen → Sofort (Startwarnung vorhanden) |
| `[2d-c1]` (cl) | mittel | Schlüsseltausch ohne Server-Authentisierung | offen → Bald |
| `[2d-13]` | mittel (nur mehrere Rechner) | P2P ohne Authentisierung | zurückgestellt |
| `[2c-07]` (cl) | niedrig | Item-Mall über HTTP | offen; mit Website lösen |
| `[2d-c7]` (cl) | niedrig | PNG-Gildensymbol Dekompressionsgröße | offen |
| `[2c-08]` (cl) | niedrig | `requireAdministrator` | offen |
| `[3a-09]` (cl) | niedrig | `/W4`, `/guard:cf` | offen |
| `[2a-12]` (cl) | niedrig | keine Crash-Dumps/ASan im CI | Server-ASan-Job seit `[R2-15]`; Client (Windows) weiter ohne ASan |
| `[1b-14]`, `[1b-15]` (cl) | Hinweis | tote GC-Handler, Python-Aufräumen | offen |
| `[4a-15]` | niedrig (Daten) | doppelte Gruppen 2409/2506 (`group.txt`), 2706 (`group_group.txt`), Spezialgruppe 10003 – im Test-`syserr` beim Start bestätigt | offen (Entscheidung 2506) |
| `[2b-01]` / `[2c-01]` | mittel (Daten) | Kartendaten Client↔Server, Karte 101 ohne Client-Daten | offen/blockiert |
| `[2c-08]`, `[2c-09]`, `[2c-11]` (srv) | niedrig | Quest-Texte/-Inhalte | offen (Projektinhaber) |
| `[2d-19]` | Hinweis | Rang `WIZARD` nicht vergebbar | Entscheidung |
| `[4a-20]` | Hinweis | 16 Byte LeakSanitizer beim Beenden der Auth (Exit-Rest) | Beobachtung |
| `[5c-14]`, `[5c-15]` | Hinweis | Log-Last, `/reload q` blockiert ~1,4 s | Betriebshinweis |
| `[3a-07]` | Hinweis | Push löst keinen CI-Lauf aus (nur `workflow_dispatch`) | offen (GitHub-Einstellung) |
| `[F-03d-B]` | Idee | echte Transaktionen Handel | vorgemerkt |

**LeakSanitizer-Reste (Einordnung unverändert):** nur Exit-Reste (`[4a-05]`, `[4a-18]` Cube/Blend 12,8 KB, `[4a-20]` Auth-Schlüssel 16 Byte); in diesem Audit kein neuer ASan-/TSan-Lauf.

---

## 5. Grenzen dieses Audits
- **Kein Windows-Lauf** (weder Client noch Windows-Server); Client nur statisch und über CI-Ergebnisse.
- Laufzeitnachweis nur für `[G-01]` (Linux, Release-Build, Test-MariaDB). Die Laufzeitkopie `/tmp/rt` hat ältere Daten (z. B. `locale_string.txt` vom 25.12.2026) – deren `LOCALE_PLACEHOLDER`-Zeilen im Test-`syserr` sind **kein** Befund des aktuellen Repo-Stands. MariaDB und Server wurden nach dem Test wieder beendet.
- Inhaltlicher Abgleich Client-Proto ↔ Server-Proto (Itemnamen/Werte) nicht durchgeführt (`item_list.txt` nutzt Basis-Vnums, ein einfacher Vergleich ist nicht aussagekräftig) → bleibt bei `[F-04]`.
- Die Website „StarWorld 2“ liegt nicht in den Repos (nur als ZIP im Chat) und wurde hier nicht geprüft; der Vertrag `db.md` Abschnitt 4a ist die Schnittstelle.
- Nicht jeder der ~70 `CG`-Handler wurde einzeln neu gelesen; Schwerpunkt waren die seit dem letzten Audit (23.12.) geänderten Teile und klassische Metin2-Angriffsflächen.
