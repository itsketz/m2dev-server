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
- [-] `[1b-01]` `iRegisteredSize` aus `CPacketInfo::Get` wird nicht genutzt – **bleibt**: wird für die Mindestgrößen-Prüfung in `[2a-01]`/`[2d-01]` gebraucht.
- [-] `[1b-03]` **Geprüft, keine Löschung:** `CG::TEXT` ist die Admin-Textschnittstelle (`IS_SERVER_UP`, Admin-Passwort) für externe Werkzeuge → Sicherheitsthema `[2d-07]`. `CG::WARP` (→ `CHARACTER::WarpEnd`: Anzeigen am Ziel + P2P-Login) und `CG::CHARACTER_POSITION` (Sitzen/Stehen) sendet der Client nicht; ob das gewollt ist (Warp per Neu-Login) oder ein Protokollfehler, wird in `[2b-05]` beim Warp-Ablauf entschieden. Client-seitig 22 `GC::*`-Handler ohne Server-Sendestelle – nur dokumentiert (Client-Repos nicht geändert).
- [x] `[1b-02]` Systematisch untersucht (Linker `--gc-sections` über `game`/`db`/`qc` + Volltext-Gegenprobe über alle Plattformzweige): **111 unreferenzierte Funktionen entfernt** – `src@a164116` (1.569 Zeilen, 99 Dateien, nur Löschungen). Ausgenommen: Fremdcode (stb, Lua, Vendor), `SecureCipher` (mit dem Client geteilt), Operatoren/Konstruktoren/Templates, mehrdeutige Namen. Neun nie eingebundene Header → `[1c-08]`.

### Schritt 1c
*Verwaiste Quell-, Config- & Laufzeitdateien – Verifikation: Build und Server-Start ohne fehlende Dateien/Pfade*
- [ ] `[1c-01]` **47 Kartenordner** in `srv:share/locale/english/map/` stehen nicht in `map/index` und werden nicht geladen (u. a. `metin2_map_siege_01–03`, `metin2_map_battlearena01–03`, `metin2_map_bf*`, `*_a`-Varianten, `metin2_map_spiderdungeon_03_old`, `metin_test`, `easter`, `mob_invasion`). Vor dem Löschen prüfen, ob Dungeon-Instanzen oder Quests sie per Name ansprechen (`metin2_map_skipia_dungeon_011…023`). Deckt sich mit den Client-Befunden `cl:[1c-09]`.
- [x] `[1c-02]` → aufgegangen in `[1a-02]` (Code) und `[1c-08]` (Dateien). Ursprünglich: `src:src/game/debug_allocator.h`, `debug_allocator_adapter.h`, `debug_ptr.h` – nur unter `DEBUG_ALLOC` genutzt (→ `[1a-02]`).
- [ ] `[1c-03]` Backup-/Altdateien im Repo trotz `.gitignore`: `srv:share/data/monster/ch_magician/torpedo.mse.bak`, `.../boar/run_old.msa`, `.../dog_god/run_old.msa`, `.../lion/run_old.msa`, `srv:share/locale/english/map/gm_guild_build/server_attr_old`, `.../metin2_map_n_flame_01/server_attr_old`, `.../metin2_map_skipia_dungeon_boss/regen.txt.bak`.
- [ ] `[1c-04]` `srv:share/locale/english/quest/test.py` – Python-2-Skript (`print`-Anweisung, `file()`), durch `make.py` ersetzt.
- [ ] `[1c-05]` Nicht geladene Lua-/Datendateien (zu prüfen): `srv:share/locale/english/translate_<xx>.lua` (13 Stück; der Core lädt nur `translate.lua`), `monkey_dungeon.lua`, `oxquiz_germany.lua`, `quest/questing.lua`, `mob_drop_item_hector.txt`, `ori_to_new_table.txt` – keine Referenz in Core oder Quests gefunden.
- [ ] `[1c-06]` `install.py` verlinkt `share/package`, der Ordner existiert nicht im Repo (Symlink ins Leere auf Nicht-Windows) – `srv:install.py`.
- [ ] `[1c-08]` Nach `[1a-01/02/05]` leer bzw. unbenutzt: `src:src/game/pool.h`, `debug_ptr.h` (nur noch Include-Guard), `src/libpoly/main.cpp` (nur noch `#include <windows.h>`) – löschen; ersetzt `[1c-02]`. Zusätzlich in 1b gefunden – **nirgends eingebundene Header:** `src/game/object_allocator.h`, `packet_writer.h`, `packet_reader.h`, `fifo_allocator.h`, `debug_allocator_adapter.h`, `malloc_allocator.h`, `debug_ptr.h`, `src/libsql/Tellwait.h`, `src/common/noncopyable.h`.
- [ ] `[1c-07]` `srv:sql/my.cnf.bak_for_mysql5.6` – alte Beispielkonfiguration.

### Schritt 1d
*Ungenutzte & verwaiste Lua-Quests / Lua-Skripte (gegen `quest_list`/Referenzen inventarisieren) – Verifikation: Quest-Kompilierung/Laden fehlerfrei*
- [ ] `[1d-01]` **47 `.quest`-Dateien** in `srv:share/locale/english/quest/` stehen nicht in `locale_list` und werden nie kompiliert, darunter Testquests (`arne_test1/2`, `test`, `purge_test`, `setstate_test`, `polymarble_test`) und 16 `xxx_*`-Altquests. Vollständige Liste: STRUKTUR Kap. 4.6.
- [ ] `[1d-02]` Test-Quests, die **doch** kompiliert werden: `test_att_resist.quest`, `notify_test_server.quest` (in `locale_list`) – prüfen, ob im Livebetrieb gewollt.
- [ ] `[1d-03]` `quest/spider_dungeon_3floor_boss.quest.lua` neben `spider_dungeon_3floor_boss.quest` – Rest eines Vorverarbeitungsschritts? Zu prüfen.
- [ ] `[1d-04]` Auskommentiertes `dofile(... GFquestlib.lua)` in `quest/questlib.lua:1819`; `GFquestlib.lua` wird bereits aus `settings.lua` geladen.

---

## Schritt 2 — Core-Fixes, Bugs, Lua-Quests & DDoS-/Paket-Schutz

### Schritt 2a
*Core-Crashs, Null-/Dangling-Pointer, Out-of-Bounds, Race Conditions, Init-/Shutdown-Pfade (Auth, Game, DB) – Verifikation: Start, Betrieb, sauberes Herunterfahren ohne Crash*
- [ ] `[2a-01]` **Paketgröße wird nicht gegen die registrierte Struct-Größe geprüft:** `CInputProcessor::Process` validiert nur `4 ≤ length ≤ MAX_INPUT_LEN`, nicht `length ≥ iRegisteredSize`. Ein Client kann z. B. ein 4-Byte-Paket mit dem Header eines großen Structs senden; der Handler liest dann über das Paketende hinaus (Daten des nächsten Pakets bzw. alter Pufferinhalt) – `src:src/game/input.cpp` (`Process`), `packet_info.cpp`. Querverweis `[2d-01]`.
- [ ] `[2a-02]` Kommandozeile: `-I` und `-p` lesen `argv[optind]` ohne Prüfung (Optionsstring `"npverltI"` ohne `:`) → Absturz bei fehlendem Argument – `src:src/game/main.cpp` (`start`).
- [ ] `[2a-03]` `freopen("stdout", "a", stdout)` schreibt in eine Datei namens `stdout` im Arbeitsverzeichnis – gewollt? – `src:src/game/main.cpp`.
- [ ] `[2a-04]` Shutdown: Auth-Server wartet in einer Schleife mit `usleep(500000)` auf leere DB-Queue, Abbruchgrenze `CountQuery()/50` – bei 0 Queries ist `iLimit` 0 → Schleife endet über `dwCount == 0`; Verhalten bei hängender DB prüfen – `src:src/game/main.cpp`.

### Schritt 2b
*Paket-/Protokollabläufe, Synchronisations-/State-Bugs, DB-/Transaktionslogik (Client-Schnittstellen prüfen) – Verifikation: Login, Charakterwahl, Map-Wechsel, Aktionen, DB-Speicherung konsistent*
- [ ] `[2b-01]` Kartendaten Client ↔ Server weichen bei mehreren Karten ab (u. a. `metin2_map_t1`: Client lädt falsche Fassung) – Details und Fix-Optionen in `cl:Documents/TODO.md` `[2b-03]`/`[2b-04]`. Server-Seite ist die Referenz.
- [ ] `[2b-03]` **`GC::VIEW_EQUIP` – Größe Server 1.224 Byte vs. Client 426 Byte:** Server `TPacketViewEquip` nutzt `WEAR_MAX_NUM = 32` (`src:src/common/length.h`), Client `TPacketGCViewEquip` `WEAR_MAX_NUM = 11` (`cl-src:src/UserInterface/Packet.h`). Client liest 426 Byte, Rest wird als nächster Header gelesen → „Unknown packet header“, Empfangspuffer geleert. Auslöser: Ausrüstung eines anderen Spielers ansehen – `src:src/game/char.cpp` (Z. ~6412). **Client-Abgleich nötig:** Entweder sendet der Server nur die Plätze, die der Client kennt (eigene Struktur mit 11 Einträgen, kein Client-Eingriff), oder der Client wird auf 32 erweitert (Gegenstück in `cl-src`). Empfehlung: Server-seitig 11 senden.
- [ ] `[2b-04]` **`GC::PLAYER_CREATE_FAILURE` – falsche Struktur:** `CInputLogin::CharacterCreate` sendet in 4 Fehlerpfaden `TPacketGCLoginFailure` (13 Byte) statt `TPacketGCCreateFailure` (5 Byte): Erstellung gesperrt, ungültiger Slot, **ungültiger Name/Shape** (Normalfall außer Kanada), `NewPlayerTable2`-Fehler – `src:src/game/input_login.cpp` Z. 384–441. Client liest 5 Byte → 8 Byte Rest, Empfangsstrom bricht. Rein serverseitig behebbar.
- [ ] `[2b-05]` **Warp-Ablauf prüfen:** Der Client sendet `CG::WARP` nie, damit läuft `CHARACTER::WarpEnd` (Anzeigen am Ziel, `Stop()`, P2P-Login `GG::LOGIN`) nie. Klären, ob Warps ausschließlich per Neu-Login auf dem Zielkern abgeschlossen werden (dann Handler + `WarpEnd` entfernen) oder ob ein Warp auf demselben Kern hängen bleibt (dann Client-Gegenstück nötig) – `src:src/game/input_main.cpp` (`Warp`), `char.cpp` (`WarpEnd`); ebenso `CG::CHARACTER_POSITION` (Sitzen/Stehen, Client sendet nicht).
- [ ] `[2b-02]` Noch nicht untersucht: SQL-Queries mit spielergesteuerten Strings (Namen, Gildennamen, Chat) auf durchgängiges Escaping prüfen – `src:src/game`, `src:src/db`.

### Schritt 2c
*Lua-Quest-Bugs, Quest-States, Timer, NPC-/Item-/Kill-Events, Quest-Variablen – Verifikation: Quests starten, schreiten fort, schließen ab ohne Lua-Fehler*
- [ ] `[2c-01]` Server-Karten 100 (`metin2_map_fielddungeon`) und 101 (`metin2_map_resources_zon`, Kanal 99) haben auf dem Client keinen Atlas-Eintrag bzw. keine Daten – siehe `cl:[2c-05]`.

### Schritt 2d
*Verbindungs-Flooding, Login-/Auth-Spam, Paket-Spam/Malformed, überlange Pakete, Missbrauch kritischer Aktionen – ohne reguläre Client-Pakete zu blockieren*
- [ ] `[2d-01]` **Keine Mindestgrößen-Prüfung je Paket** (siehe `[2a-01]`) und **kein Paket-Rate-Limit** pro Verbindung – `src:src/game/input.cpp`. Nur `SpamManager` (Chat) und Speed-/Combo-Hack-Prüfungen existieren.
- [ ] `[2d-02]` **P2P-Port öffentlich und ohne Absender-Prüfung:** `p2p_socket` wird auf `g_szPublicIP` gebunden (interne IP auskommentiert); `DESC_MANAGER::AcceptP2PDesc` akzeptiert jede Verbindung und registriert sie als P2P-Peer – `src:src/game/main.cpp` (`start`), `desc_manager.cpp`. Risiko: Fremde können Server-zu-Server-Pakete einspeisen. Fix-Idee: interne Bindung oder IP-Allowlist.
- [ ] `[2d-03]` **Kein Verbindungs-Limit pro IP** und keine Accept-Rate: `DESC_MANAGER::AcceptDesc` – `src:src/game/desc_manager.cpp`; globale Grenze nur über `fdwatch_new(4096)` (Windows/`select`: `FD_SETSIZE`).
- [ ] `[2d-04]` Null-Header werden als 2-Byte-Padding unbegrenzt übersprungen – `src:src/game/input.cpp`.
- [ ] `[2d-06]` **Vor Einführung einer Mindestgrößen-Prüfung (`[2a-01]`/`[2d-01]`):** `CG::STATE_CHECKER` ist mit `sizeof(TPacketCGStateCheck)` = 12 Byte registriert, der Client sendet aber `TPacketGCBlank` = 4 Byte, der Handler liest keine Nutzdaten – Registrierung auf 4 Byte korrigieren, sonst wird die Kanalstatus-Abfrage abgewiesen – `src:src/game/packet_info.cpp` Z. 181. Allgemein: vor Aktivierung die Größen aller 68 CG-Registrierungen gegen die Client-Sendestrukturen prüfen (AUDIT 2.1: 65 zugeordnet, alle übrigen gleich).
- [ ] `[2d-07]` **Admin-Textschnittstelle `CG::TEXT`** (`CInputHandshake::HandleText`): Klartext-Befehle über den Spielport in der Handshake-Phase, Admin-Modus per Klartext-Passwort (`ADMINPAGE_PASSWORD`), nur durch eine IP-Liste (`IsAdminPage`) begrenzt; liest bis `\n` ohne Längenbezug zum Paket – `src:src/game/input.cpp` Z. ~223. Absichern (nur interne IP/Port, Längenprüfung) oder abschaltbar machen.
- [ ] `[2d-05]` Konfiguration: Standard-Zugangsdaten für SQL im Klartext in `srv:share/conf/game.txt`/`db.txt`; `ADMINPAGE_PASSWORD` gesetzt; `sql/Readme.txt` empfiehlt `bind-address = *` und einen MySQL-User „mit allen Server-Privilegien“. Für Produktivbetrieb ändern.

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

### Schritt 5b
*Start-, Quest-/Daten-Ladeketten & I/O*
- [ ] `[5b-01]` DB-Start liest `mob_proto.txt`/`item_proto.txt` (+ `*_names.txt`) bei jedem Start als Text – `src:src/db/ClientManagerBoot.cpp`. Startzeit messen.
- [ ] `[5b-02]` Server-Hauptschleife ist single-threaded (`idle` → `heartbeat` → `CHARACTER_MANAGER::Update` → `io_loop`); `fdwatch` auf FreeBSD per `kqueue`, unter Windows `select` (max. 64 Sockets) – `src:src/libthecore/fdwatch.cpp`.

### Schritt 5c
*Caching, Query-/Tick-Effizienz, Lastverhalten*
- [ ] `[5c-01]` Noch nicht analysiert.
