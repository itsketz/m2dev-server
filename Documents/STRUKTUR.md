# STRUKTUR – Bestandsaufnahme `m2dev-server-src` + `m2dev-server`

> Liegt inhaltsgleich in **beiden** Server-Repositories unter `Documents/STRUKTUR.md` (Branch `ki`).
> Zugehörig: `Documents/WORKFLOW.md`, `Documents/AUDIT.md`, `Documents/TODO.md` (IDs wie `[2d-02]`), `Documents/DONE.md`.
> Stand: 12.12.2026 (Schritt 0c), Basis `m2dev-server-src@ff37302`, `m2dev-server@baece27`; erstellt 11.12.2026, geprüft und aktualisiert 12.12.2026. Code unverändert.
> Ergänzt 14.12.2026 (Schritt 2d): Netzwerk-Schutz und neue Konfigurationsschlüssel → Kap. 4.7.
> Gegenstück für den Client: `m2dev-client-src`/`m2dev-client` → `Documents/STRUKTUR.md` (Branch `ki`).

---

## Inhalt

1. [Gesamtüberblick & Zusammenspiel](#1-gesamtüberblick--zusammenspiel)
2. [Build-System, Toolset & Dependencies](#2-build-system-toolset--dependencies)
3. [Verzeichnis- & Modulstruktur](#3-verzeichnis---modulstruktur)
4. [Kern-Systeme & Datenflüsse](#4-kern-systeme--datenflüsse)
5. [Hotspots](#5-hotspots)
6. [Abgleich mit dem Client](#6-abgleich-mit-dem-client)

---

## 1. Gesamtüberblick & Zusammenspiel

| Repo | Inhalt | Größe |
|---|---|---|
| `m2dev-server-src` | C++-Quellcode: `game` (Auth + Spielkanäle), `db` (DB-Cache-Server), `qc` (Quest-Compiler), Bibliotheken, eingebettete Lua 5.0.3, Vendor-Libs | ~180k LOC eigener Code (davon `game` 133k), 458 Build-Schritte |
| `m2dev-server` | Laufzeitverzeichnis: Python-Verwaltungsskripte, `share/` (Konfiguration, Spieldaten, Karten, Quests, Locale), SQL-Dumps | ~7.300 Dateien, ~77 MB |

### Prozesse zur Laufzeit

```
                 Client (m2dev-client)
                    │ TCP 11000            │ TCP 110xy (Kanal x, Core y)
                    ▼                      ▼
             ┌──────────────┐       ┌───────────────────────┐
             │ game (Auth)  │       │ game (channelX_coreY) │ × 13  (Kanal 1–4 × 3 Cores + Kanal 99)
             │ AUTH_SERVER  │◄─P2P─►│  MAP_ALLOW: Karten     │◄─P2P 120xy─► andere Cores
             └──────┬───────┘       └──────────┬────────────┘
                    │ TCP 9000 (GD/DG-Protokoll)│
                    └───────────►┌─────────────▼┐
                                 │      db       │  Cache + Tabellen-Boot (mob/item_proto)
                                 └──────┬────────┘
                                        │ MariaDB Connector/C
                                 MariaDB: account, player, common, log (+ hotbackup)
```

- **Ein Binary, zwei Rollen:** Auth ist ein `game`-Prozess mit `AUTH_SERVER: master` in seiner `CONFIG`; es gibt kein eigenes Auth-Projekt.
- **Ports** (aus `srv:install.py`): Auth 11000 / P2P 12000; Kanal `c`, Core `n`: Spiel `11000 + c·10 + n`, P2P `12000 + c·10 + n`; DB `9000` (`share/conf/db.txt`, `BIND_PORT`). Passt zu `cl:assets/root/serverinfo.py` (11011, 11021, …).
- **Kanal-Layout:** `srv:channels.py` – `MAP_ALLOW_NORMAL` (3 Cores mit je einer Karten-Liste) für Kanal 1–4, `MAP_ALLOW_SPECIAL` (1 Core) für Kanal 99 → **66 aktive Karten**.
- **Verzeichnisaufbau zur Laufzeit:** `srv:install.py` erzeugt `channels/{db,auth,channelX/coreY}`, legt je Prozess eine `CONFIG` an und verlinkt `share/conf`, `share/data`, `share/locale`, `share/mark` und das Binary aus `share/bin` (Windows: Junctions bzw. Kopie der `.exe`). `start.py`/`stop.py`/`clear.py`/`perms.py` steuern die Prozesse (PIDs in `pids.json`).
- **Build → Laufzeit:** `game`, `db`, `qc` aus `build/bin` nach `srv:share/bin` kopieren (README); Quests mit `qc` über `share/locale/english/quest/make.py` nach `quest/object/` kompilieren.

---

## 2. Build-System, Toolset & Dependencies

| Bereich | Stand | Nachweis |
|---|---|---|
| Plattformen | **FreeBSD** (Hauptziel, kqueue) und **Windows** (MSVC, `select`); Linux laut README „nicht voll unterstützt“ – **Testbuild unter Linux erfolgreich** (siehe DONE 0b) | README, `src/libthecore/fdwatch.cpp` |
| Build-System | CMake ≥ 3.21 (seit 3a; C23); Standard-Build-Typ `Release`, wenn keiner angegeben ist (seit 3b, `[3b-07]`); Ausgabe `build/bin` (`game`, `db`, `qc`), `build/lib` | `CMakeLists.txt` |
| Compiler / Toolchain-Linie (seit 3a) | FreeBSD: **clang 23** aus dem Paket `llvm23` (CI: 23.1.7 auf FreeBSD 15.2; Basissystem-clang dort 21.1.8); Windows: **MSVC 19.52 / VS 2026, Toolset v145** (wie Client; `/utf-8` für C und C++, `/Zc:preprocessor`, `/MP`, statische CRT); Linux-Testbuild: clang 18.1.3 bzw. 20.1.2. Quelltexte UTF-8: `-finput-charset=UTF-8` für GCC/clang | `CMakeLists.txt`, `.github/workflows/main.yml` |
| C++ / C | **C++23**, **C23** (seit 3a, wie Client; clang `-std=gnu++23`/`gnu23`, MSVC `stdcpp23`/`stdclatest`). Seit 3b ohne Ausnahme, auch MariaDB Connector/C 3.4.12 als C23 (`[3b-05]`); spdlog `-std=c++23` | `CMakeLists.txt`, `vendor/CMakeLists.txt` |
| Warnstufe (seit 3a) | eigene Targets (`libgame`, `libpoly`, `libsql`, `libthecore`, `game`, `db`, `qc`): `-Wall -Wextra -Wno-unused-parameter -Winvalid-utf8` (clang) bzw. `/W4 /wd4100 /wd4996` (MSVC); Fremdcode (`liblua`, `minilzo.c`, `vendor/`) ohne Zusatzwarnungen. Bestand: `TODO.md` `[3a-08]` | `src/CMakeLists.txt` |
| Lua | **Lua 5.0.3** im Quelltext (`src/liblua`, inkl. `lua`/`luac`-Quellen) | `src/liblua/include/lua.h` |
| SQL-Treiber | **MariaDB Connector/C 3.4.12** (seit 3b; Upstream-Tag `v3.4.12`, 10.12.2026; statisch, Plugins eingebaut, eingebettete zlib 1.3.1, Server-Zertifikatsprüfung aus `[3b-02]`) | `vendor/mariadb-connector-c-3.4.12`, `vendor/CMakeLists.txt` |
| Krypto | **libsodium 1.0.22** (seit 3b, = Client; Tag `1.0.22-RELEASE`; Schlüsseltausch + XChaCha20/XChaCha20-Poly1305 für Client-Verbindungen, `game/SecureCipher.*`); eigener CMake-Wrapper mit `configure`-Prüfungen (`[3b-06]`) | `vendor/libsodium` |
| Kompression | **minilzo 2.10** in `src/game` (`lzo_manager`), byteweise = Upstream-LZO 2.10; für `server_attr` und Gildenzeichen-Blöcke; Ausgabe byteweise gleich mit Client-LZO 2.10 (`[3b-08]`) | `src/game/minilzo.h` |
| Logging | **spdlog 1.17.0** (seit 3b, Tag `v1.17.0`, gebündeltes fmt 12.1.0; + eigene Syslog-Rotation `libthecore/syslog_rotate_sink.h`) | `vendor/spdlog-1.17.0` |
| Sonstiges | stb_image 2.30 / stb_image_write 1.16 (`include/`, für Gildenlogos; = Client, Upstream 2.34/1.19 → `[3b-09]`), XoshiroCpp (Zufall; = Upstream, keine Releases) | `include/`, `libthecore/XoshiroCpp.hpp` |
| Optionen | `ENABLE_ASAN` (AddressSanitizer) | `CMakeLists.txt` |
| Versionskennung | `GIT_DESCRIBE` aus `git describe` in `game`/`db` | `CMakeLists.txt` |
| CI | GitHub Actions: Job „FreeBSD (clang 23)“ (`vmactions/freebsd-vm@v1`, FreeBSD 15.2, `pkg install llvm23`) und Job „Windows (MSVC)“ (`windows-latest`, VS 2026 / v145, CMake 4.5); Trigger Push auf `main`/`ki` und manuell (`workflow_dispatch`), nur Leserechte. Log zeigt Versionen, `-std`-Schalter bzw. `LanguageStandard` und Warnungen je Kategorie. Push startet derzeit keinen Lauf → `[3a-07]` | `.github/workflows/main.yml` |
| Neueste Upstream-Versionen (geprüft 14.12.2026) | libsodium 1.0.22, spdlog 1.17.0, MariaDB Connector/C 3.4.12, LZO 2.10 – alle seit 3b eingebaut; offen: Lua 5.5.1 (→ 3c), stb_image 2.34 (→ `[3b-09]`) | `TODO.md` `[3b-01]` |
| Datenbank | MariaDB 11.8 empfohlen (alternativ MySQL 8.0); `sql_mode=NO_ENGINE_SUBSTITUTION` | README, `srv:sql/Readme.txt` |
| Linux-Testbetrieb | seit 2a lauffähig (`select`-Backend korrigiert): `db` + `game_auth` + `channel1_core1` gegen MariaDB 10.11 getestet, auch mit ASan/UBSan | `DONE.md` Schritt 2a |
| Skripte | Python 3 (`install.py`, `start.py`, Quest-`make.py`) | `srv:` |

---

## 3. Verzeichnis- & Modulstruktur

### 3.1 `m2dev-server-src`

```
m2dev-server-src/
├── CMakeLists.txt, buildtool/Utils.cmake
├── include/            stb_image(.h|_write.h)
├── vendor/             libsodium (1.0.22), mariadb-connector-c-3.4.12, spdlog-1.17.0
└── src/
    ├── common/         Gemeinsame Header für game + db: packet_headers.h (CG/GC/GD/DG/…), tables.h (DB-Strukturen),
    │                   length.h, item_length.h, service.h (Feature-Schalter), singleton/pool/noncopyable
    ├── libthecore/     Laufzeitkern: Heartbeat (Pulse/Sek.), fdwatch (kqueue/select), Sockets, Ring-Puffer,
    │                   Logging, Signale, getopt/dirent-Ersatz für Windows, Hangul-Hilfen
    ├── libsql/         CAsyncSQL (eigener Thread je Verbindung, Query-Queue), Statement, Semaphore
    ├── libgame/        Attribut-Raster (Begehbarkeit), Grid (Inventar), Targa-Lader
    ├── libpoly/        Formel-Parser (Skill-Formeln)
    ├── liblua/         Lua 5.0.3
    ├── game/           Spielserver (266 Dateien) – Details 3.2
    ├── db/             DB-Server (50 Dateien) – Details 3.3
    └── qc/             Quest-Compiler: .quest → Lua-Zustandsdateien (nutzt liblua)
```

| Modul | Typ | LOC | Abhängigkeiten |
|---|---|---:|---|
| common | lib | 3,7k | – |
| libthecore | lib | 5,4k | common, spdlog |
| libsql | lib | 1,3k | MariaDB Connector/C |
| libgame | lib | 0,6k | – |
| libpoly | lib | 1,2k | – |
| liblua | lib | 15,4k | – |
| **game** | exe | 133k | common, libgame, libpoly, libsql, libthecore, liblua, mariadbclient, sodium (+ pthread/md bzw. ws2_32) |
| **db** | exe | 15k | common, libgame, libpoly, libsql, libthecore, mariadbclient |
| **qc** | exe | 1,1k | liblua |

### 3.2 `src/game` nach Bereichen

| Bereich | Dateien (Auswahl) |
|---|---|
| Start/Loop | `main.cpp` (`main`, `start`, `idle`, `io_loop`, `heartbeat`), `config.cpp` (CONFIG + `conf/game.txt`) |
| Verbindungen | `desc*.cpp` (Client/P2P/DB-Deskriptoren), `desc_manager.cpp` (Accept, Login-Keys), `SecureCipher.cpp`, `p2p.cpp`, `net_guard.cpp` (seit 2d: Verbindungs-/Paket-/Login-Limits, P2P-Allowlist, Kap. 4.7) |
| Paketverarbeitung | `input.cpp` (Framing, Dispatch), `input_login.cpp`, `input_auth.cpp`, `input_main.cpp` (3.500 Zeilen, Spielpakete), `input_db.cpp`, `input_p2p.cpp`, `packet_info.cpp` (Header → Größe/Name), `packet_structs.h`, `packet_reader/writer.h` |
| Entities | `char*.cpp` (`char.cpp` 7.500 Zeilen; Kampf, Items, Skills, Affekte, Pferd, Drachenstein), `char_manager.cpp`, `entity*.cpp`, `mob_manager.cpp`, `motion.cpp`, `vid.h` |
| Welt | `sectree*.cpp` (Sektoren 6400×6400, Zellen 50), `regen.cpp`, `dungeon.cpp`, `map_location.cpp`, `war_map.cpp`, `threeway_war.cpp`, `start_position.cpp` |
| Items/Handel | `item*.cpp`, `exchange.cpp`, `shop*.cpp`, `safebox.cpp`, `refine.cpp`, `cube.cpp`, `DragonSoul.cpp` |
| Soziales | `guild*.cpp`, `party.cpp`, `messenger_manager.cpp`, `marriage.cpp`, `MarkManager.cpp` (Gildenlogos) |
| Quests/Lua | `questmanager.cpp`, `questlua.cpp` (Lua-Init), 22 × `questlua_*.cpp` (Lua-Funktionstabellen `pc`, `npc`, `item`, `dungeon`, …), `questnpc.cpp`, `questpc.cpp`, `questevent.cpp` |
| Events | `event.cpp`, `event_queue.cpp` (zeitgesteuerte Callbacks) |
| Schutz | `spam.cpp` (Chat-Spam-DB), Speed-/Combo-Hack-Prüfung in `input_main.cpp`, `banword.cpp` |
| DB-Anbindung | `db.cpp` (`DBManager`, Queries an MariaDB für Auth/Log), `log.cpp` |

### 3.3 `src/db`

| Datei | Aufgabe |
|---|---|
| `Main.cpp` | Start: `conf/db.txt`, SQL-Verbindungen (`SQL_PLAYER`, `SQL_ACCOUNT`, `SQL_COMMON`, `SQL_HOTBACKUP`), Heartbeat |
| `ClientManager*.cpp` | Verarbeitet GD-Pakete der Game-Server: Login, Spieler laden/speichern, Gilden, Party, Event-Flags, Pferdenamen; `ClientManagerBoot.cpp` lädt Tabellen (mob/item_proto aus `conf/*.txt`, Shops, Refine, Skills …) und schickt sie an jeden Game-Server (`BOOT`) |
| `Cache.cpp` | Schreib-Cache für Spieler/Items mit Flush-Intervallen (`PLAYER_CACHE_FLUSH_SECONDS` …) |
| `ProtoReader.cpp`, `CsvReader.cpp` | Parser für die Proto-Textdateien |
| `ItemIDRangeManager.cpp`, `ItemAwardManager.cpp`, `PrivManager.cpp`, `Marriage.cpp`, `GuildManager.cpp`, `HB.cpp` (Hot-Backup) | Fachlogik |
| `Peer*.cpp`, `NetBase.cpp` | Netzwerk zu den Game-Servern (Eingangspuffer bis 2 MB) |

### 3.4 `m2dev-server`

```
m2dev-server/
├── channels.py           Kanal-/Core-Layout und Karten je Core
├── install.py            erzeugt channels/ mit CONFIGs und Links
├── start.py / stop.py / clear.py / perms.py
├── sql/                  account.sql (5 Tabellen), common.sql (4), log.sql (17), player.sql (31) – Stand 1e; hotbackup, database_create, my.cnf, Readme.txt,
│                         migration/1e_unused_tables_columns.sql (für bestehende DBs)
└── share/
    ├── bin/              (leer im Repo) Ziel für game, db, qc
    ├── conf/             game.txt, db.txt, CMD (GM-Befehle → Rang), item_proto.txt, mob_proto.txt, *_names[_xx].txt (14 Sprachen)
    ├── data/             Server-seitige Bewegungs-/Animationsdaten (pc, pc2, monster, dungeon, mob_spawn, DTA, easterevent) – 27 MB
    ├── mark/             default_mark.jpg (Gildenlogo)
    └── locale/english/
        ├── map/          71 Kartenordner (66 im index + easter, mob_invasion, 3× battlearena; Stand 1c) mit Setting.txt, Town.txt, regen.txt, npc.txt, server_attr; index; find_map.py/.sh
        ├── quest/        286 .quest, locale_list (239), make.py/pre_qc.py, questlib.lua, GFquestlib.lua, locale.lua, questnpc.txt
        ├── settings.lua, translate.lua (+ 13 × translate_<xx>.lua), BlueDragon.lua, oxquiz.lua
        ├── locale_string[_xx].txt, insult.txt, blend.txt, cube.txt, fishing.txt, group*.txt, *_drop_item*.txt, skill_power.txt …
        └── forkedmapindex.txt (Dreiwegekrieg), dragon_soul_table.txt
```

---

## 4. Kern-Systeme & Datenflüsse

### 4.1 Start `game`
1. `main()` → `log_init`, `WriteVersion`, ~40 Manager-Singletons als lokale Objekte auf dem Stack von `main`.
2. `start()` → Kommandozeile (`-p`, `-I`, `-n`, `-v`, `-r`), `config_init` (liest `CONFIG` + `conf/game.txt`), `thecore_init` (Heartbeat, Pulse/s), `forkedmapindex.txt`, `fdwatch_new(4096)`, Bind von Spiel- und P2P-Socket, Verbindung zum DB-Server (`PHASE_DBCLIENT`), bei Auth ggf. Master/Slave, sonst `LoadSpamDB()`.
3. `quest::CQuestManager::Initialize` → `lua_open` + Base/Table/String/Math/IO/Debug-Libs → `settings.lua` (lädt `BlueDragon.lua`, `GFquestlib.lua`) → `questlib.lua` → `translate.lua` → `quest/locale[_xx].lua` → alle Zustandsdateien aus `quest/object/state/` (`RegisterQuest` + `lua_dofile`).
4. Messenger, Gilden, Angeln, OX-Event, Cube, Blend-Items, Animationen (`ani_init`).
5. `while (idle());` – Hauptschleife.
6. Shutdown: Auth wartet auf leere DB-Queue; danach geordnetes `Destroy` der Manager, Sockets schließen, `thecore_destroy`.

### 4.2 Hauptschleife (ein Thread)
```
idle():  thecore_idle() → Anzahl fälliger Pulse
         je Puls: heartbeat()  (Spielerzähler an DB, Speicher-Rotation, Events)
         CHARACTER_MANAGER::Update(pulse)
         db_clientdesc->Update()
         io_loop():  DestroyClosed, TryConnect, fdwatch(…, 0)
                     neue Verbindungen → AcceptDesc / AcceptP2PDesc
                     READ  → DESC::ProcessInput → CInputProcessor::Process
                     WRITE → DESC::ProcessOutput
```
Asynchron sind nur die SQL-Verbindungen (`CAsyncSQL`, je ein Thread mit Query-Queue).

### 4.3 Paketverarbeitung
- **Framing:** `[header:uint16][length:uint16][payload]`, `PACKET_HEADER_SIZE = 4`, `MAX_INPUT_LEN = 65536` (`game/desc.h`). Null-Header werden als 2-Byte-Padding übersprungen (seit 2d höchstens 16 in Folge). Seit 2a: Frame ≥ registrierte Strukturgröße, sonst Trennung; seit 2b: Handler mit variabler Länge prüfen gegen `m_iPacketLen`; seit 2d: Paket-/Byte-Rate je Verbindung und max. 1.024 Byte je Frame vor dem Login (Kap. 4.7).
- **Dispatch:** Jede Phase hat einen eigenen `CInputProcessor` (`Handshake`, `Login`, `Auth`, `Main`, `Dead`, `DB`, `P2P`) mit `CPacketInfo`-Tabelle (Header → Größe, Name). `Process()` prüft Länge und ob der Header registriert ist, ruft `Analyze()`; Phasenwechsel beendet die Schleife.
- **Verschlüsselung:** Schlüsseltausch `KEY_CHALLENGE`/`KEY_RESPONSE`/`KEY_COMPLETE` (libsodium `crypto_kx`), danach verschlüsselter Strom (`SecureCipher`).
- **Header-Definitionen** in `common/packet_headers.h`: Namespaces `CG`, `GC` (Client), `GD`, `DG` (Game↔DB), P2P u. a. – 374 Konstanten. **Die 183 `CG`/`GC`-Header sind identisch mit dem Client** (`cl:src/UserInterface/Packet.h` + `EterLib/ControlPackets.h`).

### 4.4 Auth ↔ DB ↔ Game
1. Client → Auth: `LOGIN3` → `CInputAuth::Login` escaped Login/Passwort und fragt `account` direkt per `DBManager` (MariaDB) ab; Passwortvergleich über MySQL-`PASSWORD()`.
2. Auth erzeugt einen Login-Key (`DESC_MANAGER::CreateLoginKey`, `input_auth.cpp`) und gibt die Login-Daten an den DB-Server weiter (`db.cpp`). Der Client verbindet sich dann mit dem Kanal und sendet `CG::LOGIN2` mit dem Key; `CInputLogin::LoginByKey` fragt den DB-Server per `GD::LOGIN_BY_KEY` (`input_login.cpp`).
3. Game ↔ DB über GD/DG-Pakete: Spieler laden (`PLAYER_LOAD`), speichern (`PLAYER_SAVE` im Heartbeat), Items, Gilden, Event-Flags. Der DB-Server cached und schreibt verzögert in MariaDB.
4. Beim Verbinden schickt der DB-Server per `BOOT` alle Tabellen (Mob-/Item-Proto, Shops, Skills, Refine …) an den Game-Server.

### 4.5 Welt, Entities, Inventar
- Karten werden aus `locale/<land>/map/index` + `MAP_ALLOW` geladen (`SECTREE_MANAGER`); Begehbarkeit aus `server_attr` (LZO, je Sektor 128×128 Zellen à 4 Byte, Bits: Block 1, Wasser 2, Kein-PvP 4, Objekt 128).
- Monster/NPCs: `regen.txt`/`npc.txt` je Karte, Gruppen aus `group*.txt`, Werte aus `mob_proto` (über DB-Boot).
- Inventar über `libgame/grid` und `char_item.cpp`, Gürtel-/Drachenstein-Inventar mit eigenen Helfern.

### 4.6 Quest-System
- Quellen: `share/locale/english/quest/*.quest` – **246 Dateien** (Stand 1d): 239 aktiv in `locale_list` (`make.py` → `pre_qc.py` → `qc` → `quest/object/`, 9.592 Ausgabedateien, 239 Zustandsdateien; Stand 2c – vorher 238, weil `guild_manage.quest` als `quest guild_building` kompiliert wurde) + 7 Saison-Events zum Aktivieren (`new_christmas`, `new_christmas_gift_box`, `new_christmas_nog`, `new_christmas_sock`, `new_easter_gift_box_gf`, `olympic_badge`, `event_mob_invasion`). 41 Test-/Alt-/`xxx_*`-Quests in 1d entfernt.
- Lua-Ladekette: `settings.lua` → `quest/questlib.lua` (53 Funktionen) → `quest/GFquestlib.lua` (5); dazu `translate.lua`, `quest/locale.lua`, `oxquiz.lua`; danach die kompilierten Zustände aus `quest/object/state`. Sprachvarianten `translate_<xx>.lua`, `oxquiz_germany.lua` liegen bei, werden nicht geladen.
- Lua-Hooks: 22 `questlua_*.cpp` registrieren Funktionstabellen; Events (Klick, Kill, Login, Timer, Level-up …) laufen über `questmanager.cpp`/`questevent.cpp`/`questnpc.cpp`.
- Ausführung: Ereignisse ohne Argument (login, kill, levelup …) – `with`-Bedingung steht im kompilierten Skript selbst. Ereignisse mit Argument (chat, target) – Bedingung liegt als `.when`-Datei vor und wird vor `ExecuteQuestScript` mit `IsScriptTrue` ausgewertet; seit 2c im Kontext der eigenen Quest (`IsWhenConditionTrue` in `questnpc.cpp`), damit `pc.getqf()` die richtigen Flags liest. `pc.getqf()` nimmt das **letzte** Argument als Flagnamen.
- `qc` gibt Zahlen seit 2c mit `%.14g` aus (vorher 6 Stellen). Ziel-Pfeile: `target.vid("name", …)` + `when name.target.click` (kompiliert nach `notarget/target`); `when name.click` wäre ein NPC-Klick auf ein NPC namens `name` (`questnpc.txt`).

### 4.7 Netzwerk-Schutz (seit Schritt 2d)
Code: `src/game/net_guard.cpp/.h` (Konfiguration, Tabellen je IP), Prüfungen in `desc_manager.cpp` (Accept, P2P-Accept, `DestroyClosed`), `desc.cpp` (Token-Buckets, unvollständige Frames, Login-Key), `input.cpp` (`Process`, `HandleText`), `input_auth.cpp`/`input_login.cpp`/`input_db.cpp`/`db.cpp` (Login), `questmanager.cpp` (`Select`). Gilt für Verbindungen auf dem Spiel-/Auth-Port; P2P-Peers, DB-Verbindung, ausgehende Verbindungen und Admin-Sitzungen sind von den Raten ausgenommen. Werte je Prozess; Logs einmal je Vorfall (`NETGUARD: …` in `syserr`, Zusammenfassungen in `syslog`).

**Konfiguration:** Schlüssel in `share/conf/game.txt` (für alle Kerne, dort seit `srv@a3ab362` mit den Standardwerten eingetragen); dieselben Schlüssel in der `CONFIG` eines Prozesses überschreiben (wird danach gelesen). `0` schaltet das jeweilige Limit ab.

| Schlüssel | Standard | Wirkung |
|---|---|---|
| `MAX_CONNECTIONS_PER_IP` | 32 | gleichzeitig offene Client-Verbindungen je IPv4-Adresse |
| `CONNECT_RATE_LIMIT` / `CONNECT_RATE_WINDOW` | 30 / 10 s | neue Verbindungen je Adresse und Zeitfenster (abgewiesene zählen mit) |
| `CONNECT_LIMIT_EXEMPT_IP` | – | Adressliste ohne Verbindungs-/Login-Limits (mehrfach erlaubt); `PROXY_IP` automatisch |
| `HANDSHAKE_TIMEOUT` | 5 s | Schlüsselaustausch muss abgeschlossen sein (vorher fest 5 s) |
| `INCOMPLETE_PACKET_TIMEOUT` | 20 s | angefangener Frame ohne Fortschritt → Trennung |
| `PACKET_RATE_LIMIT` / `PACKET_RATE_BURST` | 300/s / 1.000 | Pakete je Verbindung (Token-Bucket) |
| `INPUT_BYTE_RATE_LIMIT` / `INPUT_BYTE_RATE_BURST` | 65.536 B/s / 262.144 B | Eingangsbytes je Verbindung |
| `LOGIN_FAIL_LIMIT` / `LOGIN_BLOCK_TIME` | 10 / 60 s | Fehlversuche je Adresse (Auth `LOGIN3`, Kern `LOGIN2`), Sperre bis 60 s nach dem letzten Fehler |
| `P2P_ALLOW_IP` | – | zusätzliche Kern-Adressen für den P2P-Port (mehrfach erlaubt) |

Feste Grenzen: 16 Null-Header in Folge, 1.024 Byte je Frame in Handshake-/Auth-Phase, eine laufende Login-Abfrage je Verbindung.
**P2P-Port:** angenommen nur von `127.0.0.0/8`, allen IPv4-Adressen des Rechners, `PUBLIC_IP`/`INTERNAL_IP`/`BIND_IP`, `DB_ADDR`, `AUTH_MASTER_IP` und `P2P_ALLOW_IP`. Kerne auf anderen Rechnern müssen in `P2P_ALLOW_IP` stehen.
**Admin-Textschnittstelle (`CG::TEXT`):** aktiv nur mit `ADMINPAGE_PASSWORD` **und** `ADMINPAGE_IP` (kein eingebautes Standardpasswort mehr); `IS_SERVER_UP` für alle, alles andere nur von `ADMINPAGE_IP`, Admin-Befehle (`NOTICE`, `SHUTDOWN`, `DC`, `RELOAD…`, `EVENT`, `BLOCK_CHAT`, `PRIV_EMPIRE` …) zusätzlich mit Passwort; ein Versuch je Verbindung, Passwort nie im Log.
**Quest-Auswahl:** `SCRIPT_ANSWER` außerhalb der angebotenen `select`-Optionen wird auf die letzte Option abgebildet.
**DB-Port:** `BIND_IP` (Standard `127.0.0.1`) gilt dank `socket_bind` jetzt auch unter Linux/Windows (vorher dort `INADDR_ANY`).

---

## 5. Hotspots

Kurzfassung – alle Punkte mit Fundstelle in `Documents/TODO.md`.

| Bereich | Wichtigste Punkte |
|---|---|
| Dead Code | ~~nie definierte Schalter `M2_USE_POOL`, `DEBUG_ALLOC`, `USE_STACKTRACE`, `TW1X1_TEST`, `LIBPOLY_STANDALONE`~~ entfernt in 1a; 111 unreferenzierte Funktionen entfernt in 1b; verwaiste Header, 42 ungeladene Kartenordner, Backup-/Altdateien entfernt in 1c; 41 Test-/Alt-Quests und 22 tote Lua-Funktionen entfernt in 1d; 12 ungenutzte Tabellen und 9 Spalten entfernt in 1e |
| Crashs/Bugs | keine Mindestgröße je Paket → Lesen über Paketende `[2a-01]`; `argv[optind]` ohne Prüfung `[2a-02]` |
| Protokoll | `GC::VIEW_EQUIP` (Server 1.224 / Client 426 Byte) `[2b-03]` und `GC::PLAYER_CREATE_FAILURE` (13 statt 5 Byte, u. a. bei ungültigem Namen) `[2b-04]` brechen den Empfangsstrom des Clients; `CG::STATE_CHECKER` falsch registriert `[2d-06]` |
| DDoS/Sicherheit | ~~P2P-Port ohne Absender-Prüfung `[2d-02]`, kein Limit je IP/Paket-Rate `[2d-01]`/`[2d-03]`, offene Frames `[2d-08]`, Admin-Schnittstelle offen/Standardpasswort `[2d-07]`~~ behoben in 2d (Kap. 4.7); offen: Admin-Zeilen unverschlüsselt, `DELETE_AWARDID` nur per IP `[2d-12]`, P2P nur adressbasiert `[2d-13]`, Klartext-Zugangsdaten setzen `[2d-05]` (Projektinhaber); Passwort-Hash MySQL-`PASSWORD()` `[3b-03]` |
| Leaks | viele Roh-Allokationen, ASan-Lauf ausstehend `[4a-01]` |
| Start/Performance | Text-Protos bei jedem DB-Start `[5b-01]`; Single-Thread-Loop, Windows `select` mit 64 Sockets `[5b-02]`; vorhandene, aber ungenutzte Profiler-Zähler `[5a-01]` |

---

## 6. Abgleich mit dem Client

Stand Client: `m2dev-client-src@ki` / `m2dev-client@ki` (12.12.2026). Vollständige Prüfung und Methode: `AUDIT.md` Kap. 2.

| Thema | Server | Client (`ki`) | Bewertung |
|---|---|---|---|
| C++-Standard | **C++23, C23** (seit 3a; seit 3b ohne C17-Ausnahme) | **C++23, C23** (`/std:clatest`) | **gleich** `[3a-04]` |
| Compiler | clang 23 (FreeBSD-CI), clang 18/20 (Linux-Test), MSVC 19.52 / v145 (Windows-CI) | MSVC 19.52 (VS 2026, v145), x64 | Windows-Linie gleich |
| libsodium | 1.0.22 (seit 3b) | 1.0.22 | **gleich** `[3b-04]`; `SecureCipher`-Wire-Format unverändert |
| LZO | minilzo 2.10 (eingebettet) | LZO 2.10 (vendor) | gleiche Version, `lzo1x_1`-Ausgabe byteweise gleich `[3b-08]` |
| Paket-IDs CG/GC | 70 / 113 | 70 / 113 | **identisch** (Name + Wert) |
| Paket-Strukturgrößen | – | – | 144 von 148 zugeordneten Paketen gleich; Abweichungen `VIEW_EQUIP` `[2b-03]`, `PLAYER_CREATE_FAILURE` `[2b-04]`, `STATE_CHECKER` `[2d-06]`, `GUILD` (Unterpakete, ok) |
| Längen-Konstanten | `WEAR_MAX_NUM = 32` | `WEAR_MAX_NUM = 11` | Ursache von `[2b-03]`; übrige 18 gemeinsame Konstanten gleich |
| Rahmung | `[header:2][length:2]`, `pack(1)` | gleich | gleich |
| Verbindungs-Krypto | `game/SecureCipher.*` | `EterBase/SecureCipher.*` | gleiche Logik und Nonce-Richtungen |
| Skriptsprache | Lua 5.0.3 (Quests) | Python 3.14.11 (UI) | unabhängig |
| Kompression Assets | – | zstd 1.6.0 | nur Client |
| Logging | spdlog 1.17.0 | eigenes Logging | – |
| Bilder | stb_image 2.30 / stb_image_write 1.16 | gleich (`extern/include`) | **gleich**; Update nur gemeinsam `[3b-09]` |
| Kartendaten | `server_attr` | `attr.atr` | 66 aktive Karten; t1, Skipia 1/2, Feld-Dungeon auf Client-Seite angeglichen (`cl:[2b-03]`, `cl:[2b-04]`, `cl:[2c-05]`); Karte 101 ohne Client-Daten `[2c-01]` |
| Monster-Modelle | `mob_proto.txt` (1.338 Vnums) | `npclist.txt` + Modellordner | Client-seitig bereinigt (`cl:[1c-10]`) |
| Proto-Dateien | `share/conf/*_proto.txt` | binär via `DumpProto` in `assets/locale/locale/<xx>/` | müssen nach Server-Änderungen neu erzeugt werden |

**Client-Schnittstellen (Fundstellen):** Paket-IDs `cl-src:src/UserInterface/Packet.h` (+ `EterLib/ControlPackets.h`), Empfangstabellen `cl-src:src/UserInterface/PythonNetworkStream.cpp` (`h[GC::…]`), Rahmung/Dispatch `PythonNetworkStream.cpp` (`DispatchPacket`), Verschlüsselung `cl-src:src/EterBase/SecureCipher.*`, LZO `cl-src:src/EterBase/lzo.cpp`, Server-Adressen `cl:assets/root/serverinfo.py`, Karten `cl:assets/root/atlasinfo.txt`.
