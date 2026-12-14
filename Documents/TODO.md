# TODO – Fundstellen je Unterschritt (Server)

> Einträge aus der Analyse in Schritt 0b; noch nichts davon ist umgesetzt.
> Format: `[ID]` Befund – Fundstelle – Hinweis. „zu prüfen“ = statisch nicht abschließend belegbar.
> `src:` = `m2dev-server-src`, `srv:` = `m2dev-server`, `cl:` = Client-Repos.
> Erledigte Punkte werden abgehakt (`- [x]`) und in `Documents/DONE.md` referenziert.
> Gliederung nach der vollständigen Arbeitsanweisung vom 12.12.2026 (`WORKFLOW.md`). Prioritäten und Begründungen: `AUDIT.md`.

---

## Schritt 0 — Initiales Audit, `Documents/`-Basis & `STRUKTUR.md`

### Schritt 0a
*Technisches Audit & Agenten-/Modell-Empfehlung → `Documents/AUDIT.md`*
- [x] `Documents/AUDIT.md` erstellt (12.12.2026), inkl. Paket-Strukturvergleich mit dem Client.

### Schritt 0b
*`WORKFLOW.md`, `DONE.md`, `TODO.md`*
- [x] Angelegt am 11.12.2026; `WORKFLOW.md` am 12.12.2026 durch die vollständige Anweisung ersetzt, `TODO.md` neu gegliedert.

### Schritt 0c
*`Documents/STRUKTUR.md`*
- [x] Erstellt am 11.12.2026, am 12.12.2026 geprüft und aktualisiert (Client-Stand, Protokoll-Abgleich).

---

## Schritt 1 — Dead Code & tote Dateien/Quests entfernen

### Schritt 1a
*Tote `#ifdef`-Blöcke & ungenutzte Feature-Flags – Verifikation: Build fehlerfrei*
- [x] `[1a-01]` `M2_USE_POOL` (22 Stellen in 10 Dateien) entfernt – `src@d6ad8f1`.
- [x] `[1a-02]` `DEBUG_ALLOC` (26 Stellen) entfernt, inkl. FreeBSD-Block in `main.cpp`; `debug_allocator.h` liefert weiter `M2_NEW`/`M2_DELETE` – `src@d6ad8f1`.
- [x] `[1a-03]` `USE_STACKTRACE` (2 Blöcke) entfernt – `src@d6ad8f1`.
- [x] `[1a-04]` `TW1X1_TEST` entfernt – `src@d6ad8f1`.
- [x] `[1a-05]` `LIBPOLY_STANDALONE`-`main()` entfernt; `libpoly/main.cpp` ist danach leer → `[1c-08]` – `src@d6ad8f1`.
- [x] `[1a-06]` Auskommentierter gtest-Block in `main()` und `#include <gtest/gtest.h>` entfernt – `src@d6ad8f1`. Die auskommentierte interne P2P-Bindung bleibt bewusst für `[2d-02]`.
- [-] `[1a-07]` `ENABLE_AUTODETECT_INTERNAL_IP` (1 Abfrage), `ENABLE_PROXY_IP` (8), `__PET_SYSTEM__` (8) – **bleiben**: in `common/service.h` aktiv definiert, keine toten `#else`/`#ifndef`-Zweige; echte, abschaltbare Feature-Gates.

### Schritt 1b
*Ungenutzte Funktionen, Klassen, Variablen, Pakete & Includes (mit Prüfung auf Client-Paket-Gegenstücke) – Verifikation: Build ohne neue Fehler*
- [-] `[1b-01]` `iRegisteredSize` aus `CPacketInfo::Get` – **bleibt**: wird seit 2a für die Mindestgrößen-Prüfung (`[2a-01]`) genutzt.
- [-] `[1b-03]` **Geprüft, keine Löschung:** `CG::TEXT` ist die Admin-Textschnittstelle (`IS_SERVER_UP`, Admin-Passwort) für externe Werkzeuge → Sicherheitsthema `[2d-07]`. `CG::WARP` (→ `CHARACTER::WarpEnd`: Anzeigen am Ziel + P2P-Login) und `CG::CHARACTER_POSITION` (Sitzen/Stehen) sendet der Client nicht; ob das gewollt ist (Warp per Neu-Login) oder ein Protokollfehler, wird in `[2b-05]` beim Warp-Ablauf entschieden. Client-seitig 22 `GC::*`-Handler ohne Server-Sendestelle – nur dokumentiert (Client-Repos nicht geändert). *(2b: `CG::WARP`/`WarpEnd` entfernt, siehe `[2b-05]`.)*
- [x] `[1b-02]` Systematisch untersucht (Linker `--gc-sections` über `game`/`db`/`qc` + Volltext-Gegenprobe über alle Plattformzweige): **111 unreferenzierte Funktionen entfernt** – `src@a164116` (1.569 Zeilen, 99 Dateien, nur Löschungen). Ausgenommen: Fremdcode (stb, Lua, Vendor), `SecureCipher` (mit dem Client geteilt), Operatoren/Konstruktoren/Templates, mehrdeutige Namen. Neun nie eingebundene Header → `[1c-08]`.

### Schritt 1c
*Verwaiste Quell-, Config- & Laufzeitdateien – Verifikation: Build und Server-Start ohne fehlende Dateien/Pfade*
- [x] `[1c-01]` **42 Kartenordner** entfernt (215 Dateien, ~7 MB) – `srv@b3c0734` (Nachtrag, s. DONE). Bleiben: `easter` (aktive Quest `event_easter_2013` lädt Regen-Dateien), `metin2_map_battlearena01–03` (GM-Befehl Kampfarena lädt `regen00.txt`), `mob_invasion` (nur von der nicht kompilierten Quest `event_mob_invasion` genutzt → mit `[1d-01]` entscheiden).
- [x] `[1c-02]` → aufgegangen in `[1a-02]` und `[1c-08]`.
- [x] `[1c-03]` 7 Backup-/Altdateien entfernt (nirgends referenziert) – `srv@b3c0734`.
- [x] `[1c-04]` `quest/test.py` (Python 2) entfernt – `srv@b3c0734`.
- [x] `[1c-05]` Entfernt: `quest/questing.lua` (Fremd-Questlib, nie geladen), `monkey_dungeon.lua` (ruft nicht existierende Funktion `add_goto_npc_for_monkey_dungeon` auf, nie geladen), `mob_drop_item_hector.txt` – `srv@b3c0734`. **Korrektur:** `ori_to_new_table.txt` wird geladen (`input_db.cpp`) → bleibt. **Bewusst behalten [-]:** `translate_<xx>.lua` (13) und `oxquiz_germany.lua` – Sprachvarianten zum Austausch gegen `translate.lua`/`oxquiz.lua`.
- [x] `[1c-06]` **Korrektur:** `install.py` legt `share/package` selbst an (keine defekte Verknüpfung); der Ordner wird aber von keinem Programm benutzt → Anlage und Verknüpfung entfernt – `srv@b3c0734`.
- [x] `[1c-08]` 11 verwaiste Quelldateien entfernt (`game/pool.h`, `debug_ptr.h`, `object_allocator.h`, `packet_writer.h`, `packet_reader.h`, `fifo_allocator.h`, `debug_allocator_adapter.h`, `malloc_allocator.h`, `libsql/Tellwait.h`, `common/noncopyable.h`, `libpoly/main.cpp`) – `src@173d2e2`.
- [x] `[1c-07]` `sql/my.cnf.bak_for_mysql5.6` entfernt – `srv@b3c0734`.

### Schritt 1d
*Ungenutzte & verwaiste Lua-Quests / Lua-Skripte (gegen `quest_list`/Referenzen inventarisieren) – Verifikation: Quest-Kompilierung/Laden fehlerfrei*
- [-] `[1d-05]` Kartenordner `mob_invasion` bleibt – gehört zum behaltenen Saison-Event `event_mob_invasion`.
- [x] `[1d-01]` **41 Dateien entfernt** – `srv@39386d5`: 13 Test-/Prototyp-Quests, 7 Altversionen aktiver Quests (`deviltower_2`, `give_basic_weapon`, `training_mount_v2`, `event_easter`, `event_easter_2012`, `xxx_collect_quest_lv85/90`), Marketing/Tracking (`pricing_lv3/12/40`, `ingame_message`, `user_tracking`), `shop_ride`, `collect_quest_reset`, alle übrigen `xxx_*`. **Bewusst behalten [-]:** 7 Saison-Events `new_christmas`, `new_christmas_gift_box`, `new_christmas_nog`, `new_christmas_sock`, `new_easter_gift_box_gf`, `olympic_badge`, `event_mob_invasion` – bei Bedarf in `locale_list` aktivieren.
- [-] `[1d-02]` `test_att_resist`, `notify_test_server` bleiben: beide nur mit `is_test_server()` aktiv, im Livebetrieb wirkungslos.
- [x] `[1d-03]` `spider_dungeon_3floor_boss.quest.lua` (ältere Kopie ohne Übersetzungsschlüssel, nie geladen) entfernt – `srv@39386d5`.
- [x] `[1d-04]` Auskommentiertes `dofile(GFquestlib.lua)` entfernt; zusätzlich **22 Lua-Funktionen ohne Aufrufer** entfernt (20 in `questlib.lua`, 2 in `GFquestlib.lua`) – `srv@39386d5`.

### Schritt 1e (Zusatzschritt, vom Projektinhaber am 12.12.2026 beauftragt)
*Datenbank: ungenutzte Tabellen und Spalten – Schema-Dateien `srv:sql/*.sql` bereinigen, Migrationsskript für bestehende Datenbanken beilegen (nicht ausführen) – Verifikation: Schema in lokale MariaDB einspielen, möglichst `db`/`game` dagegen starten*
- [x] `[1e-01]` **12 von 15 Tabellen entfernt** (`srv@022f1b5`, Schema-Dateien + Migrationsskript `srv:sql/migration/1e_unused_tables_columns.sql`): `log`: `hack_crc_log`, `hackshield_log`, `pcbang_loginlog`, `playercount`; `player`: `guild_war` (Gildenkriege nutzen `guild_war_reservation`/`guild_war_bet`), `monarch`, `monarch_candidacy`, `monarch_election`, `object_proto_original`, `pcbang_ip`, `player_deleted`, `sms_pool`. Geprüft auch gegen dynamische Tabellennamen (`%s`/`TABLE_POSTFIX`) und Teilstrings in Code, Quests, Lua und Konfiguration.
- [ ] `[1e-01a]` *(Projektinhaber 12.12.2026: es gibt noch keine Homepage, sie wird später gemeinsam gebaut → Tabellen können in einer kleinen 1e-Nachbereinigung fest entfernt werden; nicht in 2a gemischt)* `account.gametime`, `gametimeip`, `gametimelog` **bleiben vorerst** im Schema (Server nutzt sie nicht; Nutzung durch Homepage/Adminpanel beim Projektinhaber offen). Im Migrationsskript als auskommentierter, optionaler Block enthalten.
- [x] `[1e-02]` **9 Spalten entfernt** (nur wo kein `SELECT *`, kein `INSERT … VALUES` ohne Spaltenliste und kein Zugriff im Code existiert): `item.socket3–5` und `item_proto.socket3–5` (`ITEM_SOCKET_MAX_NUM` = 3, Spaltenlisten in `Cache.cpp`/`ClientManager.cpp` enden bei `socket2`), `item_proto.refine_set2`, `mob_proto.mount_capacity` (`ProtoReader.cpp` auskommentiert), `skill_proto.szAttackGradePoly` (`tables.h` auskommentiert). Vorhandene Datensätze (71 / 5.743 / 1.334 / 77) spaltengenau angepasst.
- [-] `[1e-03]` **Bewusst behalten (Spalten):** `account.email`, `is_testor`, `newsletter`, `name_checked`, `total_cash`, `total_mileage`, `channel_company` – vom Server ungenutzt, aber typische Homepage-/Shop-Felder; `player.bank_value` – Tabelle wird per `SELECT *` gelesen (Positionsverschiebung); `dragon_slay_log.start_time/end_time`, `fish_log.fish_id/fishing_level/waiting_time`, `quest_reward_log.player_level/reward_value1/2`, `change_empire.timestamp` – diese Tabellen werden per `INSERT … VALUES` **ohne Spaltenliste** beschrieben, Entfernen würde die Inserts brechen. Erst nach Umstellung auf explizite Spaltenlisten (→ 2b) erneut bewerten.
- [ ] `[1e-04]` Reste der entfernten Systeme außerhalb der DB (nicht in 1e geändert, Regel 4): `srv:share/conf/CMD` Z. 44–45, 51–52 (`pcbang_check`, `pcbang_update`, `setmonarch`, `rmmonarch`) und `srv:share/locale/english/quest/quest_functions` Z. 311 (`oh.takemonarchmoney`) – Befehle/Funktionen existieren im Code nicht mehr. Kandidat für eine kleine Nachbereinigung (1c/1d).
- [x] `[1e-05]` **Lokaler Starttest ist jetzt möglich:** MariaDB 10.11 in der Arbeitsumgebung, `db` + `game_auth` + `channel1_core1` laufen gegen das Schema (Linux-Build, Laufzeitkopie per `install.py`). Voraussetzung unter Linux: Korrektur `[2a-05]`.

---

## Schritt 2 — Core-Fixes, Bugs, Lua-Quests & DDoS-/Paket-Schutz

### Schritt 2a
*Core-Crashs, Null-/Dangling-Pointer, Out-of-Bounds, Race Conditions, Init-/Shutdown-Pfade (Auth, Game, DB) – Verifikation: Start, Betrieb, sauberes Herunterfahren ohne Crash*
- [x] `[2a-01]` **Paketgröße wird nicht gegen die registrierte Struct-Größe geprüft:** `CInputProcessor::Process` validiert nur `4 ≤ length ≤ MAX_INPUT_LEN`, nicht `length ≥ iRegisteredSize`. Ein Client kann z. B. ein 4-Byte-Paket mit dem Header eines großen Structs senden; der Handler liest dann über das Paketende hinaus (Daten des nächsten Pakets bzw. alter Pufferinhalt) – `src:src/game/input.cpp` (`Process`), `packet_info.cpp`. Querverweis `[2d-01]`. **Erledigt** – `src@51a374c`: Frames kürzer als die registrierte Struktur werden mit `SHORT PACKET` protokolliert und getrennt.
- [x] `[2a-02]` Kommandozeile: `-I`/`-p` ohne Argument → **Segfault** (mit altem Stand reproduziert). Behoben – `src@51a374c`: Argument geprüft, Port 1025–65535 und reine Ziffern, `getopt`-Rückgabe als `int` (mit `char` wäre die Schleife auf Plattformen mit `unsigned char` endlos).
- [-] `[2a-03]` `freopen("stdout", "a", stdout)`: **gewollt** – ohne `-v` landet die Konsolenausgabe in der Datei `stdout` im Kanalverzeichnis (so auch in der Laufzeitumgebung vorhanden). Keine Änderung.
- [-] `[2a-04]` Auth-Shutdown-Schleife geprüft: endet immer (bei 0 Queries sofort, sonst spätestens wenn sich die Anzahl über `CountQuery()/50` Durchläufe nicht ändert). Starttest: Shutdown mit angemeldetem Spieler speichert und beendet sauber. Keine Änderung.
- [x] `[2a-05]` **Linux: `select`-Backend prüft keinen einzigen Deskriptor** – `select(0, …)` in `src:src/libthecore/fdwatch.cpp` Z. 366 und 371. Unter Linux heißt `nfds = 0` „nichts prüfen“, die Mengen bleiben unverändert und alle Sockets gelten als bereit → `accept: Resource temporarily unavailable` in Dauerschleife (~60/s), Lesen auf nicht bereiten Sockets. Gefunden beim Starttest in 1e. FreeBSD (kqueue) nicht betroffen; Windows ignoriert `nfds`. Fix: `select(FD_SETSIZE, …)` bzw. höchsten Deskriptor + 1 mitführen – lokal erprobt, Server startet damit sauber. **Erledigt** – `src@51a374c`: `nfds` = höchster überwachter Deskriptor + 1.
- [x] `[2a-06]` **Use-after-free bei jedem erfolgreichen Auth-Login:** `DBManager::AnalyzeReturnQuery` (`QID_AUTH_LOGIN`) gab `pinfo` frei und las danach `pinfo->login` für das Log – `src:src/game/db.cpp`. Mit ASan beim ersten Testlogin gefunden (Absturz des Auth-Servers). Behoben – `src@51a374c`.
- [x] `[2a-07]` `select`-Backend: Deskriptorwerte ≥ `FD_SETSIZE` (1024) hätten `FD_SET`/`FD_CLR` außerhalb der `fd_set`-Bitmaske schreiben lassen (POSIX; Windows nutzt ein Array). Jetzt abgewiesen mit Log – `src:src/libthecore/fdwatch.cpp`, `src@51a374c`.
- [x] `[2a-08]` **Signal-Handler riefen `sys_err`/`sys_log` (spdlog: Mutex + Speicher) auf** → mögliche Verklemmung, wenn SIGTERM/SIGINT/SIGHUP oder der Checkpoint-Alarm während einer Logausgabe eintrifft. Jetzt `write(2)` – `src:src/libthecore/signal.cpp`, `src:src/db/Main.cpp` (`emergency_sig`), `src@51a374c`.
- [x] `[2a-09]` Undefiniertes Verhalten (UBSan, Starttest): `singleton<T>` berechnete den Zeiger über `(T*) 1` (fehlausgerichteter Upcast) → `static_cast<T*>(this)` – `src:src/common/singleton.h`; `-(DWORD)(float)` mit negativem Wert beim Laden der Mob-Skill-Motions – `src:src/game/motion.cpp`; `int`-Überlauf in `number(0, INT_MAX)` (`DESC_MANAGER::MakeRandomKey`) – `src:src/libthecore/utils.cpp`. Alle `src@51a374c`, Ergebnis auf x86 unverändert.
- [-] `[2a-10]` `usrsig` (SIGUSR1 → `core_dump()` mit `sys_err` + `fork`) bleibt: manuelles Diagnose-Signal, nicht im Normalbetrieb.
- [ ] `[2a-11]` Toter Shutdown-Pfad: `ShutdownOnFatalError()` wird nirgends aufgerufen (nur `extern` in `event.cpp`), und der dritte Zweig in `heartbeat()` (`thecore_shutdown()` nach `force_pulse + 5 s`) ist unerreichbar, weil der zweite Zweig vorher immer greift; `g_shutdown_core_pulse` wird nie gelesen – `src:src/game/main.cpp`. Kein Absturz; Kandidat für Dead-Code-Bereinigung (1b-Nachtrag) oder Reparatur, falls ein „Shutdown mit Vorwarnung“ gewünscht ist.
- [ ] `[2a-12]` **Formatstrings in `sys_err`/`sys_log` (in 2b gefunden, nicht in 2b geändert):** Probeweise mit `printf`-Prüfung übersetzt: 386 Warnungen. Absturzrelevant: **10× zu wenige Argumente** (`db/ClientManager.cpp:296`, `battle.cpp:669`, `char.cpp:2970/3022`, `dragon_soul_table.cpp:369/376/509`, `input_login.cpp` `player_prototype error`, `item_manager_read_tables.cpp:616`, `login_data.cpp:51`) und **7× `%s` mit Zahl** (`dragon_soul_table.cpp` 203/257/262/369/376/510/887) – liest dabei beliebige Zeiger. Rest (~370) sind Breitenfehler (`%d` mit `long`/`size_t`), auf x86-64 harmlos. Vorschlag: kleiner 2a-Nachtrag – `sys_err`/`sys_log` dauerhaft mit `format(printf)` annotieren und die 17 gefährlichen Stellen korrigieren.

### Schritt 2b
*Paket-/Protokollabläufe, Synchronisations-/State-Bugs, DB-/Transaktionslogik (Client-Schnittstellen prüfen) – Verifikation: Login, Charakterwahl, Map-Wechsel, Aktionen, DB-Speicherung konsistent*
- [ ] `[2b-01]` Kartendaten Client ↔ Server weichen bei mehreren Karten ab (u. a. `metin2_map_t1`: Client lädt falsche Fassung) – Details und Fix-Optionen in `cl:Documents/TODO.md` `[2b-03]`/`[2b-04]`. Server-Seite ist die Referenz.
- [x] `[2b-03]` **`GC::VIEW_EQUIP` – Größe Server 1.224 Byte vs. Client 426 Byte:** Server `TPacketViewEquip` nutzt `WEAR_MAX_NUM = 32` (`src:src/common/length.h`), Client `TPacketGCViewEquip` `WEAR_MAX_NUM = 11` (`cl-src:src/UserInterface/Packet.h`). Client liest 426 Byte, Rest wird als nächster Header gelesen → „Unknown packet header“, Empfangspuffer geleert. Auslöser: Ausrüstung eines anderen Spielers ansehen – `src:src/game/char.cpp` (Z. ~6412). **Client-Abgleich nötig:** Entweder sendet der Server nur die Plätze, die der Client kennt (eigene Struktur mit 11 Einträgen, kein Client-Eingriff), oder der Client wird auf 32 erweitert (Gegenstück in `cl-src`). Empfehlung: Server-seitig 11 senden. **Erledigt** – `src@5a1fc9d`: Server sendet `VIEW_EQUIP_SLOT_NUM` = 11 Plätze (426 Byte, `static_assert`), Paket wird vorher genullt (leere Plätze trugen Stack-Reste). Kein Client-Eingriff.
- [x] `[2b-04]` **`GC::PLAYER_CREATE_FAILURE` – falsche Struktur:** `CInputLogin::CharacterCreate` sendet in 4 Fehlerpfaden `TPacketGCLoginFailure` (13 Byte) statt `TPacketGCCreateFailure` (5 Byte): Erstellung gesperrt, ungültiger Slot, **ungültiger Name/Shape** (Normalfall außer Kanada), `NewPlayerTable2`-Fehler – `src:src/game/input_login.cpp` Z. 384–441. Client liest 5 Byte → 8 Byte Rest, Empfangsstrom bricht. Rein serverseitig behebbar. **Erledigt** – `src@5a1fc9d`: alle Fehlerpfade senden `TPacketGCCreateFailure` (5 Byte, `bType` 0 = allgemeiner Fehler).
- [x] `[2b-05]` **Warp-Ablauf geklärt:** Der Client verbindet bei `GC::WARP` immer neu mit Adresse/Port aus dem Paket und meldet sich per Login-Key an (auch auf demselben Kern); `GG::LOGIN` sendet dann `CInputDB::PlayerLoad`. `CG::WARP` + `CHARACTER::WarpEnd` waren toter, aber von einem manipulierten Client auslösbarer Pfad (zweites `GG::LOGIN`) → entfernt – `src@5a1fc9d`. `CG::CHARACTER_POSITION` (Sitzen/Stehen) **bleibt**: harmlos, für ein späteres Client-Feature nutzbar. Map-Wechsel Kern 1 → Kern 2 → Kern 1 mit dem Testclient geprüft.
- [x] `[2b-02]` **SQL-Escaping geprüft:** 176 Queries mit `%s` in `game`/`db` ausgewertet. Spielernamen, Gilden-, Pferde- und Rangnamen laufen durch `check_name` (nur Buchstaben/Ziffern), Freitexte (Gildenkommentar, Rangname, Log-Hinweise, Messenger, Safebox-Passwort) durch `EscapeString`. Einzige Lücke: `CClientManager::BlockChat` (Name aus `/block_chat`, auch über die Admin-Textschnittstelle) ging ungeprüft in die Abfrage → jetzt escaped – `src:src/db/ClientManager.cpp`, `src@5a1fc9d`.
- [x] `[2b-06]` **Charaktererstellung ohne gewähltes Reich:** `CHARACTER_CREATE` vor der Bestätigung von `CG::EMPIRE` legt einen Charakter mit Reich 0 an; `CREATE_START_X/Y(0)` = 0 → Position (≈0,0), Charakter ist danach nie mehr ladbar („cannot find valid location“) – `src:src/game/input_login.cpp` (`CharacterCreate`/`NewPlayerTable2`). Server sollte Reich 1–3 verlangen. Mit dem Testclient in 2a reproduziert; der echte Client wartet auf `GC::EMPIRE`, ein manipulierter nicht. **Erledigt** – `src@5a1fc9d`: `CharacterCreate` verlangt Reich 1–3, sonst `PLAYER_CREATE_FAILURE`.
- [x] `[2b-07]` **`GC::QUEST_INFO` mit falschem Längenfeld:** `PC::SendQuestInfoPakcet` schrieb den Kopf (Länge 7) in den Puffer, bevor die optionalen Felder die Länge erhöhten – auf der Leitung stand immer 7, obwohl Titel/Zähler usw. folgten. Der Original-Client liest nach Flags und blieb meist synchron, konnte aber bei geteilten TCP-Segmenten aus dem Tritt kommen; jede längenbasierte Auswertung brach. Mit dem Testclient gefunden. Behoben – `src:src/game/questpc.cpp`, `src@5a1fc9d`.
- [x] `[2b-08]` **Handler mit variabler Länge prüften gegen den Restpuffer:** `Chat`, `Whisper`, `Shop`, `Messenger`, `SyncPosition`, `Guild`, `MyShop`, `GuildSymbolUpload` und P2P `Relay`/`Notice`/`Guild` erhielten `m_iBufferLeft` (dieser Frame **plus alle folgenden**) statt der Frame-Länge → Unterpakete konnten Bytes des nächsten Pakets lesen. Außerdem blieb ein Frame, dessen Handler `-1` meldete, unverbraucht im Puffer und wurde bei jedem Eingang erneut verarbeitet. Jetzt: `m_iPacketLen` je Frame, bei `-1` Trennung – `src:src/game/input.cpp`/`.h`, `input_main.cpp`, `input_login.cpp`, `input_p2p.cpp`, `src@5a1fc9d`.
- [ ] `[2b-09]` `do_vote_block_chat` beginnt mit `return;` (Rest toter Code) – `src:src/game/cmd_gm.cpp`. Kandidat für Dead-Code-Bereinigung.

### Schritt 2c
*Lua-Quest-Bugs, Quest-States, Timer, NPC-/Item-/Kill-Events, Quest-Variablen – Verifikation: Quests starten, schreiten fort, schließen ab ohne Lua-Fehler*
- [ ] `[2c-01]` Server-Karten 100 (`metin2_map_fielddungeon`) und 101 (`metin2_map_resources_zon`, Kanal 99) haben auf dem Client keinen Atlas-Eintrag bzw. keine Daten – siehe `cl:[2c-05]`.
- [x] `[2c-02]` **when-Bedingungen von Chat-/Ziel-Events prüften Flags der falschen Quest:** `IsScriptTrue` lief außerhalb von `ExecuteQuestScript`; `pc.getqf()` bildet den Flagnamen aus `PC::GetCurrentQuestName()` = zuletzt gelaufene Quest (oft `QUEST_CHAT_TEMP_QUEST`). Betraf 29 Bedingungen der Form `with pc.getqf(...)` (Laufzeitnachweis: `pre_event_heavens_cave`, Menüpunkt fehlte trotz gesetztem Flag). Behoben – `src:src/game/questnpc.cpp` (`IsWhenConditionTrue`, Questname wird für die Auswertung gesetzt und wiederhergestellt), `questpc.h`; `src@af6c99c`.
- [x] `[2c-03]` **`qc` rundete Zahlenliterale auf 6 Stellen** (`ostream`-Standardgenauigkeit): z. B. `10421740` → `1.04217e+07` (= 10.421.700), `1999999999` → `2e+09`, `1066206` → `1066210`; betraf v. a. EXP-Belohnungen und Grenzwerte in 198 Objektdateien. Jetzt `%.14g` wie `LUA_NUMBER_FMT` – `src:src/qc/qc.cpp`, `src@af6c99c`. **Hinweis:** Die vorkompilierten `srv:share/locale/english/quest/qc` (FreeBSD) und `qc.exe` (Windows) enthalten den Fehler weiter und müssen aus dem neuen Quellstand gebaut/ersetzt werden (hier nicht baubar).
- [x] `[2c-04]` **Use-after-free im Event-Kern (Absturz):** `event_process` gab das Queue-Element frei, das laufende Ereignis behielt den Zeiger; bricht sich ein Ereignis selbst ab (z. B. `target_event` → `CTargetManager::DeleteTarget`, wenn das Ziel-NPC eines Quest-Pfeils verschwindet), schrieb `event_cancel` in freigegebenen Speicher (ASan, beim NPC-Test mit `/purge`). Ursache gehört thematisch zu 2a, behoben in 2c, weil Quest-Ziel-Events ihn auslösen – `src:src/game/event.cpp`, `src@af6c99c`.
- [x] `[2c-05]` **`guild_manage.quest` hieß `quest guild_building`** (Namenskollision mit `guild_building.quest`, 238 statt 239 Zustandsdateien). Folgen: Flags lagen unter `guild_building.*`, der Code (`guild.cpp`, `input_main.cpp`) liest `guild_manage.new_withdraw_time`/`new_disband_time` → Auflösesperre wurde nie wirksam; GM-Dialog „register again“ brach mit `attempt to compare number with nil` ab (`u_disbandTime` nie gesetzt). Umbenannt, `new_disband_time` gelesen/gesetzt, Neugründungsprüfung nutzt `new_disband_time` – `srv@17733b3`. Alte Flags `guild_building.new_*` bestehender Charaktere verfallen (nur Sperrfristen).
- [x] `[2c-06]` Lua-Fehler/Abbrüche durch fehlende Übersetzungsschlüssel behoben – `srv@17733b3`: `subquest_05` (`gameforge.gameforge…`, Lua-Fehler), `main_quest_lv90` (`_640_2_notice` → `notice_multiline(nil)`, Quest blieb in `state4_2` hängen; Text steht vollständig in `_640_1_notice`), `pre_event_heavens_cave` (`_340_say_title`/`_350_say_reward` fehlten → Lua-Fehler; englische Texte in `translate.lua` ergänzt), `christmas_tree` (`sel_put_sock_not` → `sel_no_need`, Menüpunkt 2 fehlte), `dragon_soul_daily_gift_mgr` (GM-Menü ohne Einträge, `locale.event_*` existierten nicht → englische Literale), `collect_quest_lv85`, `hair`, `snow_dungeon`, `new_quest_lv42` (falsche Schlüsselnamen, leere Zeilen).
- [x] `[2c-07]` Weitere Quest-Fehler – `srv@17733b3`: `pre_event_heavens_cave` Bestenliste überschrieb den verdrängten Eintrag (Tabellen-Alias); `new_quest_lv75` `pc.setqf(timer, …)` (globale Funktion statt Flagname, „QUEST wrong set flag“ bei Level 75); `new_quest_premium_lv4` `pc.give_item2(rewardVnum)` (undefiniert → „wrong argument“, Belohnungs-Item unbekannt → Aufruf entfernt, s. `[2c-09]`); `collect_quest_lv94` `set_quest_state("collect_quest_lv96")` (Quest existiert nicht); `reset_scroll`/`skill_reset2` `horse.set_level(horse_level)` (undefiniert, wirkungslos); `new_quest_lv29` `if 0!=v` → `position`; `questlib.lua` `QUEST_SCROLL_TYPE_KILL_MOB2` definiert (war nil, funktionierte nur zufällig); `__TARGET__.click`/`__TARGET__target.click` → `__TARGET__.target.click` in `subquest_08/10/18/27/33` (Ereignis konnte nie auslösen).
- [ ] `[2c-08]` **Übersetzungslücken ohne Lua-Fehler** (`say(nil)` → leere Zeile), Texte nicht erfindbar: `new_quest_lv28._030_say`, `new_quest_lv29._066_1_say`, `pre_event_heavens_cave._180_say`, `locale.forked_man_say_you_cant2` (`forked_road`, 3 Stellen). `guild_manage._50_say` ist deutsch („Abgezogene Zeit Tag“). Texte vom Projektinhaber liefern lassen. Die Sprachdateien `translate_<xx>.lua` haben die neuen Schlüssel `pre_event_heavens_cave._340/_350` nicht (werden nicht geladen).
- [ ] `[2c-09]` Offene Entscheidungen (nicht beweisbar falsch bzw. Inhalt unbekannt): Belohnungs-Item von `new_quest_premium_lv4` (Text „You deserve a reward:“ zeigt nur Yang); `subquest_26` Aufgeben-Dialog verlangt `frog_done==1`, das nie gesetzt wird (unerreichbar); `guild_war_bet` Zähler `info` wird nie erhöht (Einleitung immer); `subquest_21` `kill_count` nie gesetzt (Bedingung immer wahr, unschädlich); `pet_system` vergleicht mit undefiniertem `null` (= nil, funktioniert); `event_flame_dungeon_open` nutzt Items 71173/71174, die in `item_proto` fehlen (Client hat Symbol 71174; Event nur mit Flag `w21open_event`); `questscroll5` `use`-Ereignisse für nicht existierende Items 50323–50325 (tot).
- [ ] `[2c-10]` `new_quest_lv75` `usingbook`: `else`-Zweig nach `select` (nur mit manipulierter Antwort erreichbar) ruft `addimage(20,12, test.tga)` – Lua-Fehler bei gefälschtem Paket. Mit `[2d]` (Antwortbereich von `CG::SCRIPT_ANSWER` prüfen) erledigen.
- [ ] `[2c-11]` Diagnosen beim Testen von Dungeon-NPCs außerhalb des Dungeons (nur per GM-`/mob`): `flame_dungeon` ruft `npc.lock()` in einer when-Bedingung (Seiteneffekt bei bloßer Menüanzeige → beim Schließen „NPC lock isn't unlocked“ mit irreführendem `LUA_ERROR`-Präfix), `snow_dungeon` liest `d.getf` außerhalb eines Dungeons („no dungeon !!!“). Kein Lua-Abbruch; bei Gelegenheit Bedingung entkoppeln.

### Schritt 2d
*Verbindungs-Flooding, Login-/Auth-Spam, Paket-Spam/Malformed, überlange Pakete, Missbrauch kritischer Aktionen – ohne reguläre Client-Pakete zu blockieren*
- [ ] `[2d-01]` **Keine Mindestgrößen-Prüfung je Paket** (siehe `[2a-01]`) und **kein Paket-Rate-Limit** pro Verbindung – `src:src/game/input.cpp`. Nur `SpamManager` (Chat) und Speed-/Combo-Hack-Prüfungen existieren. *(Mindestgrößen-Teil in 2a erledigt; Rate-Limit offen.)*
- [ ] `[2d-02]` **P2P-Port öffentlich und ohne Absender-Prüfung:** `p2p_socket` wird auf `g_szPublicIP` gebunden (interne IP auskommentiert); `DESC_MANAGER::AcceptP2PDesc` akzeptiert jede Verbindung und registriert sie als P2P-Peer – `src:src/game/main.cpp` (`start`), `desc_manager.cpp`. Risiko: Fremde können Server-zu-Server-Pakete einspeisen. Fix-Idee: interne Bindung oder IP-Allowlist.
- [ ] `[2d-03]` **Kein Verbindungs-Limit pro IP** und keine Accept-Rate: `DESC_MANAGER::AcceptDesc` – `src:src/game/desc_manager.cpp`; globale Grenze nur über `fdwatch_new(4096)` (Windows/`select`: `FD_SETSIZE`).
- [ ] `[2d-04]` Null-Header werden als 2-Byte-Padding unbegrenzt übersprungen – `src:src/game/input.cpp`.
- [x] `[2d-06]` `CG::STATE_CHECKER`: jetzt mit `PACKET_HEADER_SIZE` (4 Byte) registriert, wie der Client sendet – erledigt in 2a (`src@51a374c`); Kanalstatus-Abfrage mit echtem 4-Byte-Paket getestet. `TPacketCGStateCheck` ist damit ungenutzt (→ 1b-Nachtrag).
- [ ] `[2d-07]` **Admin-Textschnittstelle `CG::TEXT`** (`CInputHandshake::HandleText`): Klartext-Befehle über den Spielport in der Handshake-Phase, Admin-Modus per Klartext-Passwort (`ADMINPAGE_PASSWORD`), nur durch eine IP-Liste (`IsAdminPage`) begrenzt; liest bis `\n` ohne Längenbezug zum Paket – `src:src/game/input.cpp` Z. ~223. Absichern (nur interne IP/Port, Längenprüfung) oder abschaltbar machen.
- [ ] `[2d-09]` Antwortbereich von `CG::SCRIPT_ANSWER`/`SCRIPT_BUTTON` wird nicht gegen die angebotenen Optionen geprüft (Quests mit `else`-Zweigen, siehe `[2c-10]`).
- [ ] `[2d-05]` Konfiguration: Standard-Zugangsdaten für SQL im Klartext in `srv:share/conf/game.txt`/`db.txt`; `ADMINPAGE_PASSWORD` gesetzt; `sql/Readme.txt` empfiehlt `bind-address = *` und einen MySQL-User „mit allen Server-Privilegien“. Für Produktivbetrieb ändern.
- [ ] `[2d-08]` Ein Frame mit großer Längenangabe (z. B. 65535 ≤ `MAX_INPUT_LEN`) hält die Verbindung offen, bis die Daten kommen (Slowloris-artig); kein Zeitlimit für unvollständige Frames in der Handshake-Phase – `src:src/game/input.cpp`, `desc.cpp`. In 2a per Probe beobachtet.

---

## Schritt 3 — Dependencies & C++ an Client-Stand angleichen

### Schritt 3a
*Compiler-Toolset & C++-Standard an den Client angleichen – Verifikation: sauberer Build aller Targets*
- [ ] `[3a-01]` CI baut nur `main` (FreeBSD-VM) – `src:.github/workflows/main.yml`. Option: Trigger um `ki` erweitern.
- [ ] `[3a-02]` Ausgangsbasis (Stand 11.12.2026): C++20 / C17 (Server) vs. C++20 / C-Standard nicht gesetzt (Client) – **überholt, siehe `[3a-04]`**. Compiler: clang (FreeBSD), MSVC (Windows); Linux-Testbuild siehe DONE 0b.
- [ ] `[3a-03]` `-finput-charset=UTF-8` nur für GCC; koreanische Kommentare (CP949) in vielen Dateien.
- [ ] `[3a-04]` **Client steht auf `ki` bei C++23 / C23** (`cl-src@a3b54c2`, `@07006e6`; MSVC 19.52, VS 2026 v145, C über `/std:clatest`). Server auf C++23/C23 anheben; Toolchain-Linie: clang (FreeBSD/Linux) bzw. MSVC v145 (Windows).
- [ ] `[3a-05]` `-Wall` (bzw. `/W4`) ist nicht aktiv – eigene Warnungen werden nicht sichtbar.

### Schritt 3b
*Gemeinsame Hilfs-/Systembibliotheken auf Client-Stand – Verifikation: Build + Auth/DB/Game-Verbindungen, Verschlüsselung/Kompression, I/O*
- [ ] `[3b-01]` Versionsstand: libsodium 1.0.20 (= Client), spdlog 1.15.3, MariaDB Connector/C 3.4.5, LZO 2.10 als eingebettetes **minilzo** in `src/game` (Client: volle LZO 2.10 in `vendor/`). Update-Kandidaten prüfen.
- [ ] `[3b-03]` Passwortprüfung über MySQL-`PASSWORD()` (SHA1-basiert, in MySQL 8 entfernt, in MariaDB vorhanden) – `src:src/game/input_auth.cpp`. Umstieg auf z. B. Argon2 (`crypto_pwhash` aus libsodium) erfordert Migration der `account`-Tabelle.
- [ ] `[3b-04]` **libsodium 1.0.20 → 1.0.22** (Client seit `cl-src@fb8880c` auf 1.0.22; `SecureCipher` beider Seiten nutzt dieselben Funktionen, Wire-Format unverändert). Weitere Kandidaten (Stand 12.12.2026): spdlog 1.15.3 → 1.17.0, MariaDB Connector/C 3.4.5 → 3.4.12.
- [ ] `[3b-02]` `DEFAULT_SSL_VERIFY_SERVER_CERT OFF` für den MariaDB-Connector – `src:vendor/CMakeLists.txt`.

### Schritt 3c
*Lua-/Skript-Runtime & Bindings – Verifikation: Build + Server-Start + Lua-Quests fehlerfrei*
- [ ] `[3c-01]` **Lua 5.0.3** (2006) als Quest-Engine; neueste stabile Version 5.5.1 – `src:src/liblua`. Ein Wechsel (5.4/LuaJIT) betrifft `questlua*.cpp`, `qc` und alle Quests (`lua_dofile`, `lua_setgcthreshold` u. a. sind 5.0-API).
- [ ] `[3c-02]` Werkzeuge: `make.py`/`pre_qc.py` benötigen Python 3; `test.py` ist noch Python 2 (→ `[1c-04]`).

### Schritt 3d
*Server-spezifische Dependencies, DB-/Netzwerk-Module – Verifikation: vollständiger Start ohne ABI-/Symbol-/Runtime-Fehler*
- [ ] `[3d-01]` Noch nicht analysiert (MariaDB-Server-Version/Treiber, restliche Abhängigkeiten).

---

## Schritt 4 — Memory Leaks & Ressourcen

### Schritt 4a
*Heap, Lebensdauern, Event-/Timer-Leaks, Lua-Referenzen*
- [ ] `[4a-01]` Viele Roh-Allokationen über `M2_NEW`/`M2_DELETE` (98 bzw. 140 Vorkommen in `.cpp`), nur 28 Smart-Pointer-Stellen. Systematische Prüfung (ASan-Build `-DENABLE_ASAN=ON` ist vorbereitet) steht aus.
- [ ] `[4a-02]` `SECTREE_MANAGER::LoadAttribute`: Fehlerpfad `tree == NULL` ruft `abort()` (Server bricht beim Laden einer inkonsistenten Karte hart ab, `fp` bleibt offen) – eher Robustheit als Leak; Rückgabe `false` statt `abort()` prüfen – `src:src/game/sectree_manager.cpp`.
- [ ] `[4a-05]` LeakSanitizer-Erstbefund aus 2a (Linux-ASan-Build, Start → Testlogin → Fuzzing → Shutdown): `channel1_core1` ~41,7 MB in ~48.900 Allokationen beim Beenden, `game_auth` ~13–27 KB, `db` ~55 KB. Großteil sind beim Shutdown nicht freigegebene Manager-/Proto-Daten – einzeln zu bewerten (echte Leaks im Betrieb vs. Exit-Reste).

### Schritt 4b
*Sockets, Descriptoren, Handles, DB-Verbindungen/Result-Sets*
- [ ] `[4b-01]` Noch nicht analysiert.

### Schritt 4c
*Threads, Locks, Shutdown-Cleanup*
- [ ] `[4c-01]` Noch nicht analysiert (Sockets/Threads beim Shutdown, `CAsyncSQL`-Threads in `src:src/libsql/AsyncSQL.cpp`).

---

## Schritt 5 — Ladezeiten & Tick-/I/O-Performance

### Schritt 5a
*Messpunkte & Engpass-Analyse (Start, Quest-/Daten-Laden, DB, Map-Wechsel, Tick)*
- [ ] `[5a-01]` Profiler-Felder vorhanden (`s_dwProfiler`, `thecore_profiler`), werden jede Sekunde zurückgesetzt, aber nirgends ausgegeben – `src:src/game/main.cpp` (`idle`). Basis für Messpunkte.
- [ ] `[5a-04]` `select`-Backend (Linux/Windows) ignoriert `oneshot` bei `FDW_WRITE`: Schreib-Interesse bleibt dauerhaft gesetzt, jeder Durchlauf meldet beschreibbare Sockets → unnötige `ProcessOutput`-Aufrufe. FreeBSD (kqueue) nicht betroffen – `src:src/libthecore/fdwatch.cpp`.

### Schritt 5b
*Start-, Quest-/Daten-Ladeketten & I/O*
- [ ] `[5b-01]` DB-Start liest `mob_proto.txt`/`item_proto.txt` (+ `*_names.txt`) bei jedem Start als Text – `src:src/db/ClientManagerBoot.cpp`. Startzeit messen.
- [ ] `[5b-02]` Server-Hauptschleife ist single-threaded (`idle` → `heartbeat` → `CHARACTER_MANAGER::Update` → `io_loop`); `fdwatch` auf FreeBSD per `kqueue`, unter Windows `select` (max. 64 Sockets) – `src:src/libthecore/fdwatch.cpp`.

### Schritt 5c
*Caching, Query-/Tick-Effizienz, Lastverhalten*
- [ ] `[5c-01]` Noch nicht analysiert.

---

## Neue Features (nach Abschluss der Schritte 1–5)

- [ ] `[F-01]` **HWID-Bann** gegen Cheater/Bots (Entscheidung Projektinhaber 12.12.2026: erst nach Abschluss der Bereinigung). Ist-Stand: keine Hardware-Kennung in Client, Login-Paket oder Datenbank; Sperren nur per `account.status`/`availDt`. Umfang: Client ermittelt Kennung (z. B. Machine-GUID + Datenträger-Seriennummer), sendet sie **gehasht** im Login-Paket (Protokolländerung Client + Server), Server prüft gegen Bann-Tabelle, GM-Befehle, Migrationsskript. Grenzen: vom Client gemeldet → fälschbar; nur Hash speichern (Datenschutz).
- [ ] `[F-02]` **GM-Gruppen statt fester Stufen** (vom Projektinhaber am 12.12.2026 gewünscht, nach Abschluss der Schritte 1–5): Gruppen SA, GA, SGM, GM, TGM, CoMa mit eigenen Rechten. Plan: Tabellen `common.gm_group` (Kürzel, Name, Rang, internes Basis-Level) und `common.gm_group_permission` (Gruppe → Befehl/Kategorie), `gmlist` mit Gruppen-Spalte statt `mAuthority` (Migration: IMPLEMENTOR → SA usw.); Rechteprüfung je Befehl in `interpret_command`, `share/conf/CMD` entfällt; ~30 feste `GetGMLevel()`-Prüfungen und `pc.get_gm_level()` laufen über das Basis-Level; `/reload gm` ohne Neustart, Gruppe im `command_log`, `pc.get_gm_group()` für Quests. Client unverändert. **Rechte-Vorlage:** `srv:preset/gm.md` (131 GM-Befehle nach Kategorien, Vorschlag je Gruppe – vom Projektinhaber anzupassen).
