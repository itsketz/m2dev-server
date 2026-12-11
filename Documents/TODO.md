# TODO – Fundstellen je Unterschritt (Server)

> Einträge aus der Analyse in Schritt 0b; noch nichts davon ist umgesetzt.
> Format: `[ID]` Befund – Fundstelle – Hinweis. „zu prüfen“ = statisch nicht abschließend belegbar.
> `src:` = `m2dev-server-src`, `srv:` = `m2dev-server`, `cl:` = Client-Repos.
> Erledigte Punkte werden abgehakt (`- [x]`) und in `Documents/DONE.md` referenziert.
> Hinweis: Für 2b (Rest), 2c, 2d, 3a–5c fehlt die Beschreibung in der übergebenen Arbeitsanweisung (siehe `WORKFLOW.md`). Die Einträge sind nach Überschrift und Modell-Liste zugeordnet.

---

## Schritt 0 — Bestandsaufnahme

### Schritt 0a
- [x] `Documents/WORKFLOW.md`, `DONE.md`, `TODO.md` angelegt.

### Schritt 0b
- [x] `Documents/STRUKTUR.md` erstellt.

---

## Schritt 1 — Dead Code & tote Dateien/Quests entfernen

### Schritt 1a
*Tote `#ifdef`-Blöcke & ungenutzte Feature-Flags*
- [ ] `[1a-01]` `M2_USE_POOL` wird nirgends definiert (21 Abfragen) – `src:src/game/char_manager.*`, `event.*`, `event_queue.cpp` u. a.
- [ ] `[1a-02]` `DEBUG_ALLOC` wird nirgends definiert (21 Abfragen) – `src:src/game/main.cpp`, `char_manager.*`, `item_manager*`, `debug_allocator.h`, `debug_ptr.h`. Zusammen mit `[1c-02]` betrachten.
- [ ] `[1a-03]` `USE_STACKTRACE` nie definiert – `src:src/game/main.cpp` (2 Blöcke).
- [ ] `[1a-04]` `TW1X1_TEST` nie definiert – `src:src/game/char.cpp`.
- [ ] `[1a-05]` `LIBPOLY_STANDALONE` nie definiert, `main()` in `src:src/libpoly/main.cpp` dadurch toter Code.
- [ ] `[1a-06]` Auskommentierter Unit-Test-Block (gtest) in `src:src/game/main.cpp` (`main()`), auskommentierte interne P2P-Bindung (`g_szInternalIP`) in `start()` – siehe auch `[2d-02]`.
- [ ] `[1a-07]` Prüfen, ob `ENABLE_AUTODETECT_INTERNAL_IP`, `ENABLE_PROXY_IP`, `__PET_SYSTEM__` (`src:src/common/service.h`, alle definiert) als Schalter noch nötig sind oder fest eingebaut werden können.

### Schritt 1b
*Ungenutzte Funktionen, Klassen, Variablen, Pakete & Includes*
- [ ] `[1b-01]` `CPacketInfo::Get` liefert `iRegisteredSize`, der Wert wird in `CInputProcessor::Process` nicht verwendet (eigentlich ein Sicherheitsproblem → `[2d-01]`, nicht löschen, sondern nutzen).
- [ ] `[1b-02]` Noch nicht systematisch untersucht: unreferenzierte Funktionen/Klassen in `src/game` (133k LOC). Vorschlag: Linker-Map/`-Wl,--gc-sections` + Referenzsuche.

### Schritt 1c
*Verwaiste Quell-, Config- & Laufzeitdateien*
- [ ] `[1c-01]` **47 Kartenordner** in `srv:share/locale/english/map/` stehen nicht in `map/index` und werden nicht geladen (u. a. `metin2_map_siege_01–03`, `metin2_map_battlearena01–03`, `metin2_map_bf*`, `*_a`-Varianten, `metin2_map_spiderdungeon_03_old`, `metin_test`, `easter`, `mob_invasion`). Vor dem Löschen prüfen, ob Dungeon-Instanzen oder Quests sie per Name ansprechen (`metin2_map_skipia_dungeon_011…023`). Deckt sich mit den Client-Befunden `cl:[1c-09]`.
- [ ] `[1c-02]` `src:src/game/debug_allocator.h`, `debug_allocator_adapter.h`, `debug_ptr.h` – nur unter `DEBUG_ALLOC` genutzt (→ `[1a-02]`).
- [ ] `[1c-03]` Backup-/Altdateien im Repo trotz `.gitignore`: `srv:share/data/monster/ch_magician/torpedo.mse.bak`, `.../boar/run_old.msa`, `.../dog_god/run_old.msa`, `.../lion/run_old.msa`, `srv:share/locale/english/map/gm_guild_build/server_attr_old`, `.../metin2_map_n_flame_01/server_attr_old`, `.../metin2_map_skipia_dungeon_boss/regen.txt.bak`.
- [ ] `[1c-04]` `srv:share/locale/english/quest/test.py` – Python-2-Skript (`print`-Anweisung, `file()`), durch `make.py` ersetzt.
- [ ] `[1c-05]` Nicht geladene Lua-/Datendateien (zu prüfen): `srv:share/locale/english/translate_<xx>.lua` (13 Stück; der Core lädt nur `translate.lua`), `monkey_dungeon.lua`, `oxquiz_germany.lua`, `quest/questing.lua`, `mob_drop_item_hector.txt`, `ori_to_new_table.txt` – keine Referenz in Core oder Quests gefunden.
- [ ] `[1c-06]` `install.py` verlinkt `share/package`, der Ordner existiert nicht im Repo (Symlink ins Leere auf Nicht-Windows) – `srv:install.py`.
- [ ] `[1c-07]` `srv:sql/my.cnf.bak_for_mysql5.6` – alte Beispielkonfiguration.

### Schritt 1d
*Ungenutzte & verwaiste Lua-Quests / Lua-Skripte*
- [ ] `[1d-01]` **47 `.quest`-Dateien** in `srv:share/locale/english/quest/` stehen nicht in `locale_list` und werden nie kompiliert, darunter Testquests (`arne_test1/2`, `test`, `purge_test`, `setstate_test`, `polymarble_test`) und 16 `xxx_*`-Altquests. Vollständige Liste: STRUKTUR Kap. 4.6.
- [ ] `[1d-02]` Test-Quests, die **doch** kompiliert werden: `test_att_resist.quest`, `notify_test_server.quest` (in `locale_list`) – prüfen, ob im Livebetrieb gewollt.
- [ ] `[1d-03]` `quest/spider_dungeon_3floor_boss.quest.lua` neben `spider_dungeon_3floor_boss.quest` – Rest eines Vorverarbeitungsschritts? Zu prüfen.
- [ ] `[1d-04]` Auskommentiertes `dofile(... GFquestlib.lua)` in `quest/questlib.lua:1819`; `GFquestlib.lua` wird bereits aus `settings.lua` geladen.

---

## Schritt 2 — Core-Fixes, Bugs, Lua-Quests & DDoS-/Paket-Schutz

### Schritt 2a
*Core-Crashs, Speicherzugriffe & Lebenszyklus*
- [ ] `[2a-01]` **Paketgröße wird nicht gegen die registrierte Struct-Größe geprüft:** `CInputProcessor::Process` validiert nur `4 ≤ length ≤ MAX_INPUT_LEN`, nicht `length ≥ iRegisteredSize`. Ein Client kann z. B. ein 4-Byte-Paket mit dem Header eines großen Structs senden; der Handler liest dann über das Paketende hinaus (Daten des nächsten Pakets bzw. alter Pufferinhalt) – `src:src/game/input.cpp` (`Process`), `packet_info.cpp`. Querverweis `[2d-01]`.
- [ ] `[2a-02]` Kommandozeile: `-I` und `-p` lesen `argv[optind]` ohne Prüfung (Optionsstring `"npverltI"` ohne `:`) → Absturz bei fehlendem Argument – `src:src/game/main.cpp` (`start`).
- [ ] `[2a-03]` `freopen("stdout", "a", stdout)` schreibt in eine Datei namens `stdout` im Arbeitsverzeichnis – gewollt? – `src:src/game/main.cpp`.
- [ ] `[2a-04]` Shutdown: Auth-Server wartet in einer Schleife mit `usleep(500000)` auf leere DB-Queue, Abbruchgrenze `CountQuery()/50` – bei 0 Queries ist `iLimit` 0 → Schleife endet über `dwCount == 0`; Verhalten bei hängender DB prüfen – `src:src/game/main.cpp`.

### Schritt 2b
*Gameplay-, Paket-, Netzwerk- & DB-Logik (Beschreibung unvollständig)*
- [ ] `[2b-01]` Kartendaten Client ↔ Server weichen bei mehreren Karten ab (u. a. `metin2_map_t1`: Client lädt falsche Fassung) – Details und Fix-Optionen in `cl:Documents/TODO.md` `[2b-03]`/`[2b-04]`. Server-Seite ist die Referenz.
- [ ] `[2b-02]` Noch nicht untersucht: SQL-Queries mit spielergesteuerten Strings (Namen, Gildennamen, Chat) auf durchgängiges Escaping prüfen – `src:src/game`, `src:src/db`.

### Schritt 2c
*(Beschreibung fehlt in der Arbeitsanweisung)*
- [ ] `[2c-01]` Server-Karten 100 (`metin2_map_fielddungeon`) und 101 (`metin2_map_resources_zon`, Kanal 99) haben auf dem Client keinen Atlas-Eintrag bzw. keine Daten – siehe `cl:[2c-05]`.

### Schritt 2d
*(Beschreibung fehlt – laut Überschrift „DDoS-/Paket-Schutz“)*
- [ ] `[2d-01]` **Keine Mindestgrößen-Prüfung je Paket** (siehe `[2a-01]`) und **kein Paket-Rate-Limit** pro Verbindung – `src:src/game/input.cpp`. Nur `SpamManager` (Chat) und Speed-/Combo-Hack-Prüfungen existieren.
- [ ] `[2d-02]` **P2P-Port öffentlich und ohne Absender-Prüfung:** `p2p_socket` wird auf `g_szPublicIP` gebunden (interne IP auskommentiert); `DESC_MANAGER::AcceptP2PDesc` akzeptiert jede Verbindung und registriert sie als P2P-Peer – `src:src/game/main.cpp` (`start`), `desc_manager.cpp`. Risiko: Fremde können Server-zu-Server-Pakete einspeisen. Fix-Idee: interne Bindung oder IP-Allowlist.
- [ ] `[2d-03]` **Kein Verbindungs-Limit pro IP** und keine Accept-Rate: `DESC_MANAGER::AcceptDesc` – `src:src/game/desc_manager.cpp`; globale Grenze nur über `fdwatch_new(4096)` (Windows/`select`: `FD_SETSIZE`).
- [ ] `[2d-04]` Null-Header werden als 2-Byte-Padding unbegrenzt übersprungen – `src:src/game/input.cpp`.
- [ ] `[2d-05]` Konfiguration: Standard-Zugangsdaten für SQL im Klartext in `srv:share/conf/game.txt`/`db.txt`; `ADMINPAGE_PASSWORD` gesetzt; `sql/Readme.txt` empfiehlt `bind-address = *` und einen MySQL-User „mit allen Server-Privilegien“. Für Produktivbetrieb ändern.

---

## Schritt 3 — Dependencies & C++ an Client-Stand angleichen

### Schritt 3a
- [ ] `[3a-01]` CI baut nur `main` (FreeBSD-VM) – `src:.github/workflows/main.yml`. Option: Trigger um `ki` erweitern.
- [ ] `[3a-02]` Ausgangsbasis: C++20 / C17 (Server) vs. C++20 / C-Standard nicht gesetzt (Client). Compiler: clang (FreeBSD), MSVC (Windows); Linux-Testbuild siehe DONE 0b.
- [ ] `[3a-03]` `-finput-charset=UTF-8` nur für GCC; koreanische Kommentare (CP949) in vielen Dateien.

### Schritt 3b
- [ ] `[3b-01]` Versionsstand: libsodium 1.0.20 (= Client), spdlog 1.15.3, MariaDB Connector/C 3.4.5, LZO 2.10 als eingebettetes **minilzo** in `src/game` (Client: volle LZO 2.10 in `vendor/`). Update-Kandidaten prüfen.
- [ ] `[3b-03]` Passwortprüfung über MySQL-`PASSWORD()` (SHA1-basiert, in MySQL 8 entfernt, in MariaDB vorhanden) – `src:src/game/input_auth.cpp`. Umstieg auf z. B. Argon2 (`crypto_pwhash` aus libsodium) erfordert Migration der `account`-Tabelle.
- [ ] `[3b-02]` `DEFAULT_SSL_VERIFY_SERVER_CERT OFF` für den MariaDB-Connector – `src:vendor/CMakeLists.txt`.

### Schritt 3c
- [ ] `[3c-01]` **Lua 5.0.3** (2006) als Quest-Engine – `src:src/liblua`. Ein Wechsel (5.4/LuaJIT) betrifft `questlua*.cpp`, `qc` und alle Quests (`lua_dofile`, `lua_setgcthreshold` u. a. sind 5.0-API).
- [ ] `[3c-02]` Werkzeuge: `make.py`/`pre_qc.py` benötigen Python 3; `test.py` ist noch Python 2 (→ `[1c-04]`).

### Schritt 3d
- [ ] `[3d-01]` Noch nicht analysiert.

---

## Schritt 4 — Memory Leaks & Ressourcen

### Schritt 4a
- [ ] `[4a-01]` Viele Roh-Allokationen über `M2_NEW`/`M2_DELETE` (98 bzw. 140 Vorkommen in `.cpp`), nur 28 Smart-Pointer-Stellen. Systematische Prüfung (ASan-Build `-DENABLE_ASAN=ON` ist vorbereitet) steht aus.
- [ ] `[4a-02]` `SECTREE_MANAGER::LoadAttribute`: Fehlerpfad `tree == NULL` ruft `abort()` (Server bricht beim Laden einer inkonsistenten Karte hart ab, `fp` bleibt offen) – eher Robustheit als Leak; Rückgabe `false` statt `abort()` prüfen – `src:src/game/sectree_manager.cpp`.

### Schritt 4b
- [ ] `[4b-01]` Noch nicht analysiert.

### Schritt 4c
- [ ] `[4c-01]` Noch nicht analysiert (Sockets/Threads beim Shutdown, `CAsyncSQL`-Threads in `src:src/libsql/AsyncSQL.cpp`).

---

## Schritt 5 — Ladezeiten & Tick-/I/O-Performance

### Schritt 5a
- [ ] `[5a-01]` Profiler-Felder vorhanden (`s_dwProfiler`, `thecore_profiler`), werden jede Sekunde zurückgesetzt, aber nirgends ausgegeben – `src:src/game/main.cpp` (`idle`). Basis für Messpunkte.

### Schritt 5b
- [ ] `[5b-01]` DB-Start liest `mob_proto.txt`/`item_proto.txt` (+ `*_names.txt`) bei jedem Start als Text – `src:src/db/ClientManagerBoot.cpp`. Startzeit messen.
- [ ] `[5b-02]` Server-Hauptschleife ist single-threaded (`idle` → `heartbeat` → `CHARACTER_MANAGER::Update` → `io_loop`); `fdwatch` auf FreeBSD per `kqueue`, unter Windows `select` (max. 64 Sockets) – `src:src/libthecore/fdwatch.cpp`.

### Schritt 5c
- [ ] `[5c-01]` Noch nicht analysiert.
