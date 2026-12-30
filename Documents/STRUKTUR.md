# STRUKTUR – Bestandsaufnahme `m2dev-server-src` + `m2dev-server`

> Liegt inhaltsgleich in **beiden** Server-Repositories unter `Documents/STRUKTUR.md` (Branch `ki`).
> Zugehörig: `Documents/WORKFLOW.md`, `Documents/AUDIT.md`, `Documents/TODO.md` (IDs wie `[2d-02]`), `Documents/DONE.md`.
> Stand: 12.12.2026 (Schritt 0c), Basis `m2dev-server-src@ff37302`, `m2dev-server@baece27`; erstellt 11.12.2026, geprüft und aktualisiert 12.12.2026. Code unverändert.
> Ergänzt 14.12.2026 (Schritt 2d): Netzwerk-Schutz und neue Konfigurationsschlüssel → Kap. 4.7.
> Ergänzt 14.12.2026 (Schritt 3c): Lua 5.5.1, Kompatibilitätsschicht, Quest-Compiler mit eigenem Lexer, Hinweise für Quest-Autoren → Kap. 2, 4.6, 4.8.
> Ergänzt 24.12.2026 (Block B): Lua-Sandbox für Quests (`[3c-06]`) → Kap. 4.8; close-on-exec für Sockets/MySQL/Logs (`[4b-12]`) → Kap. 2 (Logging), 4.7; Startwarnung bei Standard-Zugangsdaten (`[2d-05]`) → Kap. 4.7.
> Ergänzt 15.12.2026 (Schritt 3d): System-/Laufzeitabhängigkeiten, unterstützte MariaDB-/Python-/FreeBSD-/Windows-Versionen → Kap. 2 und 2.1.
> Ergänzt 22.12.2026 (Schritt 5b): Log-Stufen und Ladeverhalten beim Start → Kap. 4.9.
> Ergänzt 22.12.2026 (Schritt 5a): Messpunkte (`PERF_LOG`) und Zeitverhalten der Hauptschleife → Kap. 4.2, 4.9, 5.
> Ergänzt 22.12.2026 (Schritt 5c): ereignisgesteuerte Hauptschleife (`MAINLOOP_EVENT_WAIT`), `fdwatch`-Regeln, Quest-Speichern, `log`-Datenbank auf InnoDB → Kap. 4.2, 4.4, 4.9, 5; Datenbank-Details in `db.md`.
> Ergänzt 22.12.2026 (`[F-12a]`): tote Dateien entfernt (`buildtool/`, `db/Lock.*`, `libsql/Semaphore.*`, `game/profiler.h`), Admin-Befehl `PROFILE` entfernt, Proto-Neuladen (`/reload p`) → Kap. 3.1, 4.2, 4.5, 4.7, 5.
> Ergänzt 22./23.12.2026 (`[F-12c]`): geordnetes Beenden unter Windows (Konsolen-Handler, `start.py`/`stop.py`) → Kap. 4.1; SQL-Ergebnisse zwischen den Pulsen (`libthecore/wakeup.*`, `MAINLOOP_SQL_WAKE`) → Kap. 4.2; Phasen-Zeitlimits (`AUTH_PHASE_TIMEOUT`, `LOGIN_PHASE_TIMEOUT`, `SELECT_PHASE_TIMEOUT`) → Kap. 4.7.
> Ergänzt 23.12.2026 (`[F-12d]`): Lastverhalten (Belastungsläufe bis 500 Clients, Speicher/Ereignisse/Warteschlangen stabil) und Kosten von `/reload q`/`/reload p` im Betrieb → Kap. 4.5, 5.
> Ergänzt 24.12.2026 (`[2a-21]`): Grundbonus `BONUS_EXP_PCT`/`BONUS_GOLD_PCT`/`BONUS_DROP_PCT`, additive Raten-Summe mit priv/Event-Flags, Server-Befehl `BonusInfo` → Kap. 4.10, 6.
> Ergänzt 25.12.2026 (`[F-08]`): Wochenend-Events (Zeitplan deutscher Zeit, doppelter Drop je Phase), Schlüssel `WEEKEND_*`, GM-Befehl `/weekend`, `BonusInfo`-Eintrag `wkdrop` → Kap. 3.2, 4.11, 6.
> Ergänzt 25.12.2026 (`[F-04a]`): Mehrsprachigkeit je Spieler (Sprache im Login-Paket, `LOCALE_LANGUAGES`/`LOCALE_DEFAULT_LANGUAGE`, `LC_TEXT` je Empfänger, Mehrsprachen-Notices über P2P) → Kap. 3.2, 4.3, 4.13, 6.
> Ergänzt 25.12.2026 (`[F-04b]`): Quest-Texte je Spielersprache (`translate_<xx>.lua` je Sprache, `gameforge`/`locale` als Stellvertreter je Quest-Charakter, Quest-Ansagen als Mehrsprachen-Text, `quest_language.cpp`) → Kap. 3.2, 4.1, 4.6, 4.8, 4.13.
> Ergänzt 26.12.2026 (`[F-05b]`): Registrierung im Client (Pakete `CG::ACCOUNT_REGISTER`/`GC::ACCOUNT_REGISTER_RESULT`, `account_register.cpp`, Regeln `common/account_rules.h`, Status `UNCONF`, Mail-Warteschlange, `REGISTER_*`) → Kap. 3.1, 3.2, 4.4, 4.15, 6; Vertrag mit der Website `db.md` Abschnitt 4a.
> Ergänzt 27.12.2026 (`[F-15]`): Won als zweite Geldbörse (`player.won`, `POINT_WON` 138, Umtausch beim Lagerverwalter per `pc.yang_to_won`/`pc.won_to_yang`, Handel und Privatladen mit Won) → Kap. 4.16.
> Ergänzt 30.12.2026 (Run2 B5, `[R2-02]`/`[G-11]`): Fehlversuchssperren der Zweitgeheimnisse in `db` über alle Kerne, Lager-Passwort gehasht → Kap. 3.3, 4.7.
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
| `m2dev-server-src` | C++-Quellcode: `game` (Auth + Spielkanäle), `db` (DB-Cache-Server), `qc` (Quest-Compiler), `pwhash` (Passwort-Hashes für Konten, seit `[F-05a]`), Bibliotheken, eingebettete Lua 5.5.1 (seit 3c; vorher Lua 5.0.3), Vendor-Libs | ~180k LOC eigener Code (davon `game` 133k), 458 Build-Schritte |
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
- **Ports** (aus `srv:install.py`): Auth 11000 / P2P 12000 / Admin 13000; Kanal `c`, Core `n`: Spiel `11000 + c·10 + n`, P2P `12000 + c·10 + n`, **Admin `13000 + c·10 + n`** (seit `[2d-12]`, nur `127.0.0.1`); DB `9000` (`share/conf/db.txt`, `BIND_PORT`). Passt zu `cl:assets/root/serverinfo.py` (11011, 11021, …).

| Prozess (Standard-Aufbau `channels.py`) | Spiel/Auth (öffentlich) | P2P (nur Kerne untereinander) | Admin (`ADMIN_PORT`, nur `127.0.0.1`) |
|---|---|---|---|
| Auth | 11000 | 12000 | 13000 |
| Kanal 1–4, Kern 1–3 | 11011–11013, 11021–11023, 11031–11033, 11041–11043 | 12011 … 12043 | 13011–13013, 13021–13023, 13031–13033, 13041–13043 |
| Kanal 99, Kern 1 | 11991 | 12991 | 13991 |
| `db` | – | 9000 (`BIND_IP` 127.0.0.1) | – |

  **Firewall:** von außen nur die Spiel-/Auth-Ports (11xxx) öffnen. P2P (12xxx), DB-Port 9000, MariaDB 3306 und die **Admin-Ports 13xxx nie öffentlich** freigeben (Admin-Ports sind ohnehin nur an `127.0.0.1` gebunden; Fernzugriff per SSH-Tunnel, Kap. 4.7).
- **Kanal-Layout:** `srv:channels.py` – `MAP_ALLOW_NORMAL` (3 Cores mit je einer Karten-Liste) für Kanal 1–4, `MAP_ALLOW_SPECIAL` (1 Core) für Kanal 99 → **66 aktive Karten**.
- **Verzeichnisaufbau zur Laufzeit:** `srv:install.py` erzeugt `channels/{db,auth,channelX/coreY}`, legt je Prozess eine `CONFIG` an und verlinkt `share/conf`, `share/data`, `share/locale`, `share/mark` und das Binary aus `share/bin` (Windows: Junctions bzw. Kopie der `.exe`). `start.py`/`stop.py`/`clear.py`/`perms.py` steuern die Prozesse (PIDs in `pids.json`).
- **Build → Laufzeit:** `game`, `db`, `qc` aus `build/bin` nach `srv:share/bin` kopieren (README); `pwhash` (seit `[F-05a]`) nur für den Betreiber zum Anlegen von Konten (`srv:sql/Readme.txt` Abschnitt 4, Kap. 4.14); Quests mit `qc` über `share/locale/english/quest/make.py` nach `quest/object/` kompilieren.

---

## 2. Build-System, Toolset & Dependencies

| Bereich | Stand | Nachweis |
|---|---|---|
| Plattformen | **FreeBSD** (Hauptziel, kqueue) und **Windows** (MSVC, `select`); Linux laut README „nicht voll unterstützt“ – **Testbuild unter Linux erfolgreich** (siehe DONE 0b) | README, `src/libthecore/fdwatch.cpp` |
| Build-System | CMake ≥ 3.21 (seit 3a; C23); Standard-Build-Typ `Release`, wenn keiner angegeben ist (seit 3b, `[3b-07]`); Ausgabe `build/bin` (`game`, `db`, `qc`, `pwhash`), `build/lib` | `CMakeLists.txt` |
| Compiler / Toolchain-Linie (seit 3a) | FreeBSD: **clang 23** aus dem Paket `llvm23` (CI: 23.1.7 auf FreeBSD 15.2; Basissystem-clang dort 21.1.8); Windows: **MSVC 19.52 / VS 2026, Toolset v145** (wie Client; `/utf-8` für C und C++, `/Zc:preprocessor`, `/MP`, statische CRT); Linux-Testbuild: clang 18.1.3 bzw. 20.1.2. Quelltexte UTF-8: `-finput-charset=UTF-8` für GCC/clang | `CMakeLists.txt`, `.github/workflows/main.yml` |
| C++ / C | **C++23**, **C23** (seit 3a, wie Client; clang `-std=gnu++23`/`gnu23`, MSVC `stdcpp23`/`stdclatest`). Seit 3b ohne Ausnahme, auch MariaDB Connector/C 3.4.12 als C23 (`[3b-05]`); spdlog `-std=c++23` | `CMakeLists.txt`, `vendor/CMakeLists.txt` |
| Warnstufe (seit 3a) | eigene Targets (`libgame`, `libpoly`, `libsql`, `libthecore`, `game`, `db`, `qc`, `pwhash`): `-Wall -Wextra -Wno-unused-parameter -Winvalid-utf8` (clang) bzw. `/W4 /wd4100 /wd4996` (MSVC); Fremdcode (`liblua`, `minilzo.c`, `vendor/`) ohne Zusatzwarnungen. Stand Run2 B7 (30.12.2026): clang (FreeBSD-CI) **0** Warnungen im eigenen Code, MSVC **291** eindeutige Stellen (nur C4267 232 und C4244 59, `[3a-09]`); C4456/C4702 sind 0 und sollen es bleiben. Neue Warnungen gleich beheben | `src/CMakeLists.txt` |
| Plattformmakros (seit `[F-12b]`) | `M2_OS_WINDOWS`, `M2_OS_FREEBSD`, `M2_OS_LINUX`, `M2_OS_MACOS` (global per `add_compile_definitions` nach `PLATFORM_ID`); früher `OS_*` – `OS_WINDOWS` kollidierte mit `shlwapi.h` (`[3a-11]`) | `CMakeLists.txt` |
| Formatprüfung (`[2a-12]`, `[2a-16]`) | `M2_PRINTF_FORMAT(fmt, args)` an allen eigenen printf-artigen Funktionen (`sys_err`/`sys_log`, `ChatPacket`, `Query`-Familie, `QuestError`, `SendNotice`, `perf::Emit` …; bei Methoden zählt `this` als 1), `M2_FORMAT_ARG(1)` an `locale_find` (`LC_TEXT`) – Platzhalter werden gegen den Übersetzungsschlüssel geprüft; daher Formatfehler an `LC_TEXT` über das Argument beheben, nicht über den Schlüssel. Nur clang/GCC (MSVC leer) | `src/libthecore/log.h`, `src/game/locale.hpp` |
| Lua | **Lua 5.5.1** (seit 3c; unveränderte Upstream-Dateien aus dem offiziellen Git-Mirror `lua/lua`, Tag `v5.5.1`, Commit `7579fc9`; ohne `lua.c`/`ltests.*`/`onelua.c`; Unix mit `LUA_USE_POSIX`). Bis 3b: von Ymir veränderte Lua 5.0.3 (2006). 5.0-Verhalten für Quests: `game/lua_incl.h` + `game/questlua_compat.cpp`; `qc` liest die Quest-Sprache mit eigenem Lexer (`qc/qc_lexer.*`) – Kap. 4.8 | `src/liblua/CMakeLists.txt`, `src/liblua/src/lua.h` |
| SQL-Treiber | **MariaDB Connector/C 3.4.12** (seit 3b; Upstream-Tag `v3.4.12`, 10.12.2026; statisch, eingebettete zlib 1.3.1, Server-Zertifikatsprüfung aus `[3b-02]`). Fest eingebaute Anmelde-Plugins: `mysql_native_password`, `dialog`, `client_ed25519`, `caching_sha2_password`, `sha256_password`, **`parsec`** (seit 3d, `[3d-04]`). TLS: OpenSSL (Unix, **Pflicht**, beim Konfigurieren geprüft `[3d-03]`) bzw. Schannel (Windows) | `vendor/mariadb-connector-c-3.4.12`, `vendor/CMakeLists.txt` |
| Krypto | **libsodium 1.0.23** (seit 24.12.2026, = Client; Tag `1.0.23-RELEASE`, `b31e160`; Schlüsseltausch + XChaCha20/XChaCha20-Poly1305 für Client-Verbindungen, `game/SecureCipher.*`); eigener CMake-Wrapper mit `configure`-Prüfungen (`[3b-06]`) | `vendor/libsodium` |
| Kompression | **minilzo 2.10** in `src/game` (`lzo_manager`), byteweise = Upstream-LZO 2.10; für `server_attr` und Gildenzeichen-Blöcke; Ausgabe byteweise gleich mit Client-LZO 2.10 (`[3b-08]`) | `src/game/minilzo.h` |
| Logging | **spdlog 1.17.0** (seit 3b, Tag `v1.17.0`, gebündeltes fmt 12.1.0; + eigene Syslog-Rotation `libthecore/syslog_rotate_sink.h`; seit `[4b-12]` mit `SPDLOG_PREVENT_CHILD_FD` = Log-Dateien mit `O_CLOEXEC`, Windows nicht vererbbar) | `vendor/spdlog-1.17.0`, `vendor/CMakeLists.txt` |
| Sonstiges | stb_image **2.34** / stb_image_write **1.19** (`include/`, für Gildenlogos; = Client, seit 23.12.2026 `[3b-09]`, `nothings/stb` `21866938dc82`), XoshiroCpp (Zufall; = Upstream, keine Releases) | `include/`, `libthecore/XoshiroCpp.hpp` |
| Optionen | `ENABLE_ASAN` (AddressSanitizer) | `CMakeLists.txt` |
| Versionskennung | `GIT_DESCRIBE` aus `git describe` in `game`/`db` | `CMakeLists.txt` |
| CI | GitHub Actions (alle Actions per Commit-SHA, `[G-13]`): Job „Linux (clang, ASan+UBSan) + Laufzeittests“ (`linux-asan`, seit `[R2-15]`, Kap. 4.19), Job „FreeBSD (clang 23)“ (`vmactions/freebsd-vm` v1.6.2, FreeBSD 15.2, `pkg install llvm23`) und Job „Windows (MSVC)“ (`windows-latest`, VS 2026 / v145, CMake 4.5); Trigger Push auf `main`/`ki` und manuell (`workflow_dispatch`), nur Leserechte. Log zeigt Versionen, `-std`-Schalter bzw. `LanguageStandard`, Warnungen je Kategorie und (seit 3d) die Laufzeit-Bibliotheken (`NEEDED`) der FreeBSD-Binaries. Push startet derzeit keinen Lauf → `[3a-07]` | `.github/workflows/main.yml` |
| Neueste Upstream-Versionen (geprüft 14./15.12.2026) | libsodium 1.0.22, spdlog 1.17.0, MariaDB Connector/C 3.4.12, LZO 2.10 – alle seit 3b eingebaut; Lua 5.5.1 seit 3c (neueste Version laut lua.org; 5.4.9 ist die letzte 5.4); stb_image 2.34 / stb_image_write 1.19 seit 23.12.2026 (`[3b-09]`). Laufzeit (3d): MariaDB-LTS 12.3.4 / 11.8.10 / 11.4.14 / 10.11.20, Python 3.15.1; libsodium seit 24.12.2026 1.0.23 | `TODO.md` `[3b-01]`, `[3d-05]`, `[3d-10]` |
| Datenbank | **MariaDB 12.3 LTS – festgelegt vom Projektinhaber am 15.12.2026** (11.8 LTS ginge ebenfalls; seit 3d; getestet 12.3.4 und 10.11, `[3d-05]`); `sql_mode=NO_ENGINE_SUBSTITUTION` empfohlen (`[3d-08]`; Strict-Modus seit Nachtrag `[F-12a]` in den Tests fehlerfrei, Entscheidung offen). MySQL 8.x nicht getestet (`PASSWORD()` gibt es dort nicht, `[3b-03]`). Engines: InnoDB 18, Aria 32, MyISAM 7 Tabellen – Vorschlag `[3d-09]` | README, `srv:sql/Readme.txt`, `Documents/db.md` |
| Linux-Testbetrieb | seit 2a lauffähig (`select`-Backend korrigiert): `db` + `game_auth` + Kanal 1 Kern 1–3 gegen MariaDB 10.11, seit 3d auch gegen 12.3.4, auch mit ASan/UBSan; Linux braucht `libssl-dev` (OpenSSL) | `DONE.md` Schritt 2a, 3d |
| Skripte | **Python ≥ 3.11 empfohlen** (technisches Minimum 3.8; getestet 3.11–3.14 und 3.15-Beta, `[3d-10]`), nur Standardbibliothek: `install.py`, `start.py`, `stop.py`, `clear.py`, `channels.py`, Quest-`make.py`/`pre_qc.py`, `map/find_map.py` (seit 3d Python 3). `perms.py` (seit 15.12.2026 sichere Version: Binaries 0750, Zugangsdaten 0600, nie MariaDB-Datenordner; `[3d-11]`) | `srv:` |

### 2.1 System- und Laufzeitabhängigkeiten (Stand 15.12.2026, Schritt 3d)

| Abhängigkeit | Wofür | FreeBSD 15.2 (Hauptziel) | Windows | Linux (Testbetrieb) | Hinweis |
|---|---|---|---|---|---|
| CMake ≥ 3.21 | Build | Paket `cmake` (CI 3.31.12) | CMake 4.5.0 (CI) | 3.28.3 | C23 braucht 3.21 (`[3a-04]`) |
| C/C++-Compiler | Build | clang 23.1.7 aus `llvm23` (CI) | MSVC 19.52 / VS 2026 v145 (CI) | clang 18/20 | `[3a-04]` |
| Threads | `db`, `game` (`AsyncSQL`; `Lock` ungenutzt, `[1b-04]`) | `libthr` (Basis) | Windows-API | glibc | seit 3d `Threads::Threads` (`[3d-02]`) |
| OpenSSL | Connector: TLS + Anmelde-Plugins | Basissystem (3.5.9, `libssl.so.35`) | – (Schannel) | `libssl-dev` (3.0.13 getestet) | **Pflicht** unter Unix, früh geprüft (`[3d-03]`) |
| libm, C++-Laufzeit | alle | Basis (`libm.so.5`, `libc++`, `libcxxrt`) | statische CRT `/MT` | glibc, `libstdc++` | – |
| `ws2_32`, `secur32`, `crypt32`, `bcrypt` | Sockets, Schannel | – | System | – | `qc` braucht keine (`[3d-02]`) |
| `libmd` | – | **nicht mehr gelinkt** (seit 3d) | – | – | ungenutzt (`[3d-02]`) |
| MariaDB-Server | Datenbank | **`mariadb123-server` (12.3.4, Zielversion)**; `mariadb118-server` (11.8.10) ginge | MariaDB-MSI 11.8/12.3 (nicht getestet) | 10.11 (Ubuntu 24.04), 12.3.4 (aus Quellen) | `sql_mode=NO_ENGINE_SUBSTITUTION`; 10.6 ohne Updates (`[3d-05]`, `[3d-08]`) |
| Python ≥ 3.11 | Installations-, Start-, Quest-Skripte | Paket `python` | python.org | 3.11–3.14, 3.15-Beta getestet | Minimum 3.8 (`[3d-10]`) |
| gmake | nur CI (`gmake -k`) | Paket `gmake` | – | – | für den Server selbst nicht nötig |

**Laufzeit-Abhängigkeiten der Binaries** (`readelf -d`, `NEEDED`):
- FreeBSD 15.2 (CI-Lauf `49481290486`): `db`/`game` → `libthr.so.3`, `libm.so.5`, `libssl.so.35`, `libcrypto.so.35`, `libc++.so.1`, `libcxxrt.so.1`, `libgcc_s.so.1`, `libc.so.7`; `qc` → ohne `libthr`/OpenSSL. Alles Basissystem, kein Paket nötig; nach einem FreeBSD-Major-Update neu bauen.
- Linux (lokal): `libssl.so.3`, `libcrypto.so.3`, `libm.so.6`, `libstdc++.so.6`, `libgcc_s.so.1`, `libc.so.6`.

**Datenbank-Eigenheiten, die eine Server-Version erfüllen muss:** ~~`PASSWORD()`~~ seit `[F-05a]` nicht mehr nötig (die Auth prüft Passwörter selbst, Kap. 4.14), `INSERT DELAYED` auf 7 MyISAM-Log-Tabellen (nur MyISAM erlaubt, `[3d-09]`), `REPLACE`, `inet_aton`, Benutzervariablen (`SET @i`), `SHOW CREATE TABLE` (Hotbackup), Mehrfach-Anweisungen (`CLIENT_MULTI_STATEMENTS`). Zeichensätze stehen je Tabelle fest (`ascii`, `latin1`, `big5`, Altlasten `euckr`/`gb2312`); der neue `utf8mb4`-Standard ab MariaDB 11.8 wirkt nur auf neue Datenbanken/Tabellen ohne Angabe.

---

## 3. Verzeichnis- & Modulstruktur

### 3.1 `m2dev-server-src`

```
m2dev-server-src/
├── CMakeLists.txt
├── include/            stb_image(.h|_write.h)
├── vendor/             libsodium (1.0.23), mariadb-connector-c-3.4.12, spdlog-1.17.0
└── src/
    ├── common/         Gemeinsame Header für game + db: packet_headers.h (CG/GC/GD/DG/…), tables.h (DB-Strukturen),
    │                   length.h, item_length.h, service.h (Feature-Schalter), singleton/pool/noncopyable,
    │                   password_hash.h (Argon2id/Altformat PASSWORD() prüfen, seit [F-05a]),
    │                   account_rules.h (Regeln Login/Passwort/E-Mail neuer Konten, seit [F-05b])
    ├── libthecore/     Laufzeitkern: Heartbeat (Pulse/Sek.), fdwatch (kqueue/select), Sockets, Ring-Puffer,
    │                   Logging, Signale, getopt/dirent-Ersatz für Windows, Hangul-Hilfen
    ├── libsql/         CAsyncSQL (eigener Thread je Verbindung, Query-Queue)
    ├── libgame/        Attribut-Raster (Begehbarkeit), Grid (Inventar), Targa-Lader
    ├── libpoly/        Formel-Parser (Skill-Formeln)
    ├── liblua/         Lua 5.5.1 (unverändert, seit 3c)
    ├── game/           Spielserver (262 Dateien) – Details 3.2
    ├── db/             DB-Server (49 Dateien) – Details 3.3
    ├── qc/             Quest-Compiler: .quest → Lua-Zustandsdateien (eigener Lexer qc_lexer.*, liblua nur zur Syntaxprüfung)
    └── pwhash/         Werkzeug: Argon2id-Hash für account.password (neue Konten, Passwort setzen/prüfen), seit [F-05a]
└── tests/              Laufzeittests (seit [R2-15], Kap. 4.19): run.sh, harness/, client/, suites/, packets/, README.md
```

| Modul | Typ | LOC | Abhängigkeiten |
|---|---|---:|---|
| common | lib | 3,7k | – |
| libthecore | lib | 5,4k | common, spdlog |
| libsql | lib | 1,3k | MariaDB Connector/C |
| libgame | lib | 0,6k | – |
| libpoly | lib | 1,2k | – |
| liblua | lib | 30,7k (Lua 5.5.1) | – |
| **game** | exe | 133k | common, libgame, libpoly, libsql, libthecore, liblua, mariadbclient, sodium (+ pthread/md bzw. ws2_32) |
| **db** | exe | 15k | common, libgame, libpoly, libsql, libthecore, mariadbclient |
| **qc** | exe | 1,7k | liblua |
| **pwhash** | exe | 0,3k | common (`password_hash.h`), sodium |

### 3.2 `src/game` nach Bereichen

| Bereich | Dateien (Auswahl) |
|---|---|
| Start/Loop | `main.cpp` (`main`, `start`, `idle`, `io_loop`, `heartbeat`), `config.cpp` (CONFIG + `conf/game.txt`) |
| Verbindungen | `desc*.cpp` (Client/P2P/DB-Deskriptoren), `desc_manager.cpp` (Accept, Login-Keys), `SecureCipher.cpp`, `p2p.cpp`, `net_guard.cpp` (seit 2d: Verbindungs-/Paket-/Login-Limits, P2P-Allowlist, Kap. 4.7) |
| Paketverarbeitung | `input.cpp` (Framing, Dispatch), `input_login.cpp`, `input_auth.cpp`, `input_main.cpp` (3.500 Zeilen, Spielpakete), `input_db.cpp`, `input_p2p.cpp`, `packet_info.cpp` (Header → Größe/Name), `packet_structs.h`, `packet_reader/writer.h` |
| Entities | `char*.cpp` (`char.cpp` 7.500 Zeilen; Kampf, Items, Skills, Affekte, Pferd, Drachenstein), `char_manager.cpp`, `entity*.cpp`, `mob_manager.cpp`, `motion.cpp`, `vid.h` |
| Welt | `sectree*.cpp` (Sektoren 6400×6400, Zellen 50), `regen.cpp`, `dungeon.cpp`, `map_location.cpp`, `war_map.cpp`, `threeway_war.cpp`, `start_position.cpp` |
| Items/Handel | `item*.cpp`, `exchange.cpp` (seit `[F-03b]` Handelsplätze per Item-ID, `GetExchangeItem`; `[F-03a]` Gold-Obergrenze vor dem Abschluss; `[F-18]` Raster 4 × 6, Kap. 4.18), `shop*.cpp`, `safebox.cpp`, `refine.cpp`, `cube.cpp`, `DragonSoul.cpp`; nach Handel/Laden `CHARACTER_MANAGER::SaveAndFlushTrade` (sofort speichern + `GD::FLUSH_TRADE_PLAYERS`, `[F-03d]`), NPC-Verkauf/Würfel/Drachenstein speichern sofort (`[F-03c]`) |
| Soziales | `guild*.cpp`, `party.cpp`, `messenger_manager.cpp`, `marriage.cpp` (Liebespunkte-Rechnung in `marriage_point.h`, 64 Bit, `[F-07c]`), `MarkManager.cpp` (Gildenlogos; Gildensymbole – JPEG, PNG oder TGA 2/10, 64 × 128, ≤ 64 KB, Rohdaten in `guild_symbol.tga` – geprüft über `GuildSymbolCheck.h`, `[2d-c2]`, PNG/TGA seit 24.12.2026) |
| Quests/Lua | `questmanager.cpp`, `questlua.cpp` (Lua-Init), `quest_language.cpp/.h` (Quest-Texte je Sprache, seit `[F-04b]`), `questlua_compat.cpp` + `lua_incl.h` (Lua-5.0-Verhalten, seit 3c), 22 × `questlua_*.cpp` (Lua-Funktionstabellen `pc`, `npc`, `item`, `dungeon`, …), `questnpc.cpp`, `questpc.cpp`, `questevent.cpp` |
| Events | `event.cpp`, `event_queue.cpp` (zeitgesteuerte Callbacks), `weekend_schedule.cpp` + `weekend_event.cpp` (Wochenend-Events `[F-08]`, Kap. 4.11) |
| Texte/Sprachen | `locale.cpp` + `locale_text.h` (Server-Texte je Sprache, `LC_TEXT`, Mehrsprachen-Text, `[F-04a]`, Kap. 4.13), `locale_service.cpp` (Locale-Dienst aus `common.locale`, Pfade/Zeichensatz) |
| Schutz | `spam.cpp` (Chat-Spam-DB), Speed-/Combo-Hack-Prüfung in `input_main.cpp`, `banword.cpp` |
| DB-Anbindung | `db.cpp` (`DBManager`, Queries an MariaDB für Auth/Log; Abschluss des Auth-Logins `FinishAuthLogin`), `log.cpp` |
| Auth-Passwörter | `auth_password.cpp/.h` (Worker-Threads der Passwortprüfung, Warteschlange, Grenze je IP, `AUTH_PASSWORD_*`, seit `[F-05a]`, Kap. 4.14) |
| Registrierung | `account_register.cpp/.h` (Konto anlegen über die Auth, Rate-Limits `REGISTER_*`, Mail-Warteschlange, seit `[F-05b]`, Kap. 4.15) |

### 3.3 `src/db`

| Datei | Aufgabe |
|---|---|
| `Main.cpp` | Start: `conf/db.txt` (`Config.cpp`, Wort/Zeile längenbegrenzt), SQL-Verbindungen (`SQL_PLAYER`, `SQL_ACCOUNT`, `SQL_COMMON`, `SQL_HOTBACKUP`; Zeilen über `common/sql_config_line.h`), Heartbeat |
| `ClientManager*.cpp` | Verarbeitet GD-Pakete der Game-Server: Login, Spieler laden/speichern, Gilden, Party, Event-Flags, Pferdenamen; `ClientManagerBoot.cpp` lädt Tabellen (mob/item_proto aus `conf/*.txt`, Shops, Refine, Skills …) und schickt sie an jeden Game-Server (`BOOT`) |
| `Cache.cpp` | Schreib-Cache für Spieler/Items mit Flush-Intervallen (`PLAYER_CACHE_FLUSH_SECONDS` …); nach Handel/Laden sofortiges Schreiben beider Beteiligten über `GD::FLUSH_TRADE_PLAYERS` → `CClientManager::FlushTradePlayers` (`[F-03d]` Variante A, Cache bleibt) |
| `ProtoReader.cpp`, `CsvReader.cpp` | Parser für die Proto-Textdateien |
| `ItemIDRangeManager.cpp`, `ItemAwardManager.cpp`, `PrivManager.cpp`, `Marriage.cpp`, `GuildManager.cpp`, `HB.cpp` (Hot-Backup) | Fachlogik |
| `SecretGuard.cpp` (`[R2-02]`) | Fehlversuchssperre für Lager-/Mall-Passwort und Löschcode **über alle Kerne**: zählt je Konto/Geheimnis (Grenzen aus der Anfrage des Kerns), antwortet `DG::SECRET_LOCK`, laufende Sperren in `player.secret_lock` (übersteht Neustart), Uhr `steady_clock` |
| `SafeboxPassword.cpp` (`[G-11]`) | Lager-Passwort als HMAC-SHA-256 mit Pepper (`db.txt` `SAFEBOX_PASSWORD_PEPPER`), Format `sb1$<Schlüssel-ID>$<Salz>$<MAC>`, Klartext-Altbestand wird beim ersten richtigen Eingeben umgestellt |
| `Peer*.cpp`, `NetBase.cpp` | Netzwerk zu den Game-Servern (Eingangspuffer bis 2 MB) |

### 3.4 `m2dev-server`

```
m2dev-server/
├── channels.py           Kanal-/Core-Layout und Karten je Core
├── install.py            erzeugt channels/ mit CONFIGs (PORT, P2P_PORT, seit `[2d-12]` ADMIN_PORT/ADMIN_BIND_IP) und Links
├── start.py / stop.py / clear.py / perms.py
├── sql/                  account.sql (5 Tabellen), common.sql (4), log.sql (17), player.sql (32; `highscore` seit `[2b-16]`, bestehende DBs `sql/migration/2b16_highscore.sql`) – Stand 1e; hotbackup, database_create, my.cnf, Readme.txt,
│                         migration/1e_unused_tables_columns.sql (für bestehende DBs), migration/3d_engine_innodb_VORSCHLAG.sql (Entwurf, nicht angewendet), migration/f12a_proto_namen_64.sql (Proto-Namen 64 Zeichen)
└── share/
    ├── bin/              (leer im Repo) Ziel für game, db, qc
    ├── conf/             game.txt, db.txt, CMD (GM-Befehle → Rang; `game` liest `conf/CMD`, Rückfall `CMD` im Kernordner, Log „CMD: loaded …“ – `[2d-17]`), item_proto.txt, mob_proto.txt, *_names[_xx].txt (14 Sprachen)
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
3. `quest::CQuestManager::Initialize` → `luaL_newstate` + `m2lua_open_libs` (base, coroutine, table, os – nur Zeitfunktionen –, string, math + Kompatibilitätsschicht, seit 3c; Sandbox seit `[3c-06]`, Kap. 4.8) → `settings.lua` (lädt `BlueDragon.lua`, `GFquestlib.lua`) → `questlib.lua` → `translate.lua` (seit `[F-04b]` + `translate_<xx>.lua` je weiterer Sprache) → `quest/locale[_xx].lua` (je Sprache) → alle Zustandsdateien aus `quest/object/state/` (`RegisterQuest` + `m2lua_dofile`) → `m2lua_seal` (entfernt `dofile`).
4. Messenger, Gilden, Angeln, OX-Event, Cube, Blend-Items, Animationen (`ani_init`).
5. `while (idle());` – Hauptschleife.
6. Shutdown (Stand 4c): Auslöser SIGTERM/SIGINT/SIGHUP (`hupsig` setzt nur `shutdowned`, die Hauptschleife endet beim nächsten Puls), **unter Windows seit `[F-12c]`** der Konsolen-Steuerhandler (`libthecore/signal.cpp`, `[4c-11]`, Einzelheiten unten) oder `/shutdown` bzw. Admin-`SHUTDOWN` (10 s Countdown, P2P `GG::SHUTDOWN` an die anderen Kerne, Spieler bei 0 s zum Beenden aufgefordert, bei −10 s getrennt, **seit 4c** danach `thecore_shutdown()` – vorher liefen die Kerne leer weiter; der nie aufgerufene zweite Weg `ShutdownOnFatalError` samt `g_bShutdown`-Zweig in `heartbeat()` ist seit `[F-12a]` entfernt, `[2a-11]`). Ablauf danach: Auth wartet auf leere DB-Queue → `CArenaManager`/`COXEventManager::Destroy` → `CHARACTER_MANAGER::GracefulShutdown` (jeder Spieler `Disconnect` → Speichern über die `db`) → `ITEM_MANAGER::GracefulShutdown` (verzögerte Item-Speicherungen) → `db_clientdesc->FlushOutput()` und P2P-`FlushOutput` (blockierend, je höchstens 10–20 s) → `Destroy` der Manager → **seit 4c** SQL-Threads beenden (`LogManager`, `AccountDB`, `DBManager`: erst `RequestQuit` für alle, dann `Quit`/join; offene Abfragen werden geschrieben) → `destroy()` (Sockets, `fdwatch`, Ereignisse, `thecore_destroy` schließt das Log) → zuletzt `SECTREE_MANAGER::Destroy` (seit 4a); die übrigen Tabellen geben die Manager-Destruktoren frei. Gemessen (4c, Linux, Spieler online): Kerne/Auth 1,7–3 s, `db` ~2 s.
   **Windows (seit `[F-12c]`, `[4c-11]`):** `signal_setup()` meldet `SetConsoleCtrlHandler` an. `CTRL_C_EVENT`/`CTRL_BREAK_EVENT` setzen `shutdowned` (wie `hupsig`), der Prozess beendet sich danach geordnet wie oben. `CTRL_CLOSE_EVENT` (Konsolenfenster geschlossen) und `CTRL_SHUTDOWN_EVENT` (Windows fährt herunter) setzen `shutdowned`, der Handler kehrt nicht zurück, bis `main()` endet – Windows beendet den Prozess aber spätestens nach seiner Frist (bei `CTRL_CLOSE_EVENT` etwa 5 s), das Fenster zu schließen ist daher nur „bestes Bemühen“. `CTRL_LOGOFF_EVENT` bleibt unbehandelt (wie vorher; kommt beim Abmelden **jedes** Benutzers). `srv:start.py` startet jeden Prozess mit `CREATE_NEW_PROCESS_GROUP` (Gruppen-ID = PID; in so einer Gruppe ignoriert Windows Strg+C, Strg+Pause in der Konsole stoppt alle Server geordnet). `srv:stop.py` sendet `CTRL_BREAK_EVENT` über einen kurzen Hilfsprozess ohne Konsole (`AttachConsole` an die Konsole des Servers, `GenerateConsoleCtrlEvent` an dessen Gruppe – nötig, weil das Ereignis nur Prozesse derselben Konsole erreicht), wartet wie unter Unix je Gruppe bis `STOP_TIMEOUT` (90 s) und beendet erst danach mit `taskkill /F` (deutliche Warnung; ebenso, wenn kein Signal gesendet werden konnte, z. B. Prozess nicht über `start.py` gestartet). Prozessprüfung unter Windows mit `OpenProcess`/`WaitForSingleObject` (`os.kill(pid, 0)` würde dort den Prozess beenden). Die `db` kennt weiter Esc in ihrer Konsole, Kerne ebenso. **Nur im CI gebaut, Laufzeittest auf Windows steht aus (⚑).**
7. Shutdown `db`: `MainLoop` endet bei `shutdowned` → Caches leeren (`CPlayerTableCache`/`CItemCache`/`CItemPriceListTableCache::Flush` → `ReturnQuery`) → `CDBManager::Quit` (seit 4c: alle Threads zuerst benachrichtigen, dann join; jeder Thread schreibt alle offenen Abfragen) → späte Ergebnisse freigeben (`[4c-06]`) → `log_destroy`. Reihenfolge im Betrieb: erst alle Kerne, dann Auth, dann `db` – `stop.py` wartet seit 4c jeweils auf das Prozessende.

### 4.2 Hauptschleife (ein Thread)
```
idle():  thecore_idle() → heart_idle() → Anzahl fälliger Pulse
           bis der Puls fällig ist (seit 5c, MAINLOOP_EVENT_WAIT: 1):
             io_wait(Restzeit) = io_loop(fdw, Restzeit)   ← wartet auf Netzwerkereignisse
         je Puls: heartbeat()  (Events, Spielerzähler an DB, Speicher-Rotation, SQL-Ergebnisse)
         CHARACTER_MANAGER::Update(pulse)
         db_clientdesc->Update()
         io_loop(fdw, 0):  DestroyClosed, TryConnect, fdwatch
                     neue Verbindungen → AcceptDesc / AcceptP2PDesc
                     READ  → DESC::ProcessInput → CInputProcessor::Process
                     WRITE → DESC::ProcessOutput
```
Asynchron sind nur die SQL-Verbindungen (`CAsyncSQL`, je ein Thread mit Query-Queue).

**`db`: drei Verbindungen je Datenbank, Reihenfolge nur innerhalb einer (`[2b-18]`, `[2b-19]`):** `m_mainSQL` (`ReturnQuery` mit Ergebnis-Handler in `CClientManager::AnalyzeQueryResult`, dazu `OrderedQuery` = Schreiben ohne Ergebnis in **derselben** FIFO), `m_asyncSQL` (`AsyncQuery`, eigene FIFO, keine Reihenfolge gegenüber `m_mainSQL`) und `m_directSQL` (`DirectQuery`, synchron im Hauptthread). Daten, die später über `ReturnQuery` gelesen oder auf Eindeutigkeit geprüft werden, nicht per `AsyncQuery` schreiben: Affekte (`QUERY_ADD_AFFECT`/`QUERY_REMOVE_AFFECT`) und Gildenmitglieder (`GuildAddMember` → `INSERT` per `ReturnQuery`, Antwort `DG::GUILD_ADD_MEMBER` erst nach Erfolg im Handler `RESULT_GUILD_ADD_MEMBER_DATA`; `GuildRemoveMember`/`GuildDisband` per `OrderedQuery`) und seit `[F-03]` auch `QUERY_ITEM_DESTROY` mit PID 0 (Lager-/Itemshop-Items, Boden-Items; vorher `AsyncQuery` → gelöschtes Lager-Item beim nächsten Laden noch da = Duplikat) laufen deshalb auf `m_mainSQL`. **Speichern nach Besitzwechsel (`[F-03]`):** Handel und Laden-Kauf speichern beide Beteiligten sofort (`Save()` + `CHARACTER_MANAGER::FlushDelayedSave`), Items gehen schon per `ITEM_MANAGER::FlushDelayedSave` sofort an `db`; `db` selbst schreibt Spieler- und Item-Cache unabhängig (Write-back) – nach einem Absturz von `db` kann ein Handel halb gespeichert sein (`[F-03d]` ⚑, Prüfung `srv:sql/check_dupes.sql`). Rückstau oder Sperre auf `m_mainSQL` verzögert damit auch Logins/Ladevorgänge – Abfragen dort kurz halten.

**Zeitverhalten (seit 5c, `[5c-05]`):** `heart_idle` (`libthecore/heart.cpp`) rechnet die Pulse wie bisher (gleiche `last_time`, gleiche Zahl Pulse je Sekunde, `thecore_pulse` unverändert). Statt bis zum nächsten Puls zu schlafen, ruft es die Wartefunktion des Prozesses mit der Restzeit auf (`heart_set_wait_func`): Spielkern/Auth `io_wait` → `io_loop` (`game/main.cpp`), `db` `DBIoWait` → `CClientManager::ProcessIO` (`db/ClientManager.cpp`). Eintreffende Pakete werden sofort gelesen und verarbeitet, die Antwort geht beim nächsten `fdwatch` (sofort, weil der Socket schreibbar ist) hinaus. **Am Puls bleiben:** `heartbeat` (Ereignisse, Speichern), `CHARACTER_MANAGER::Update`, Cache-Flush der `db`. SQL-Ergebnisse werden seit `[F-12c]` zusätzlich zwischen den Pulsen verarbeitet (Weck-Socket, unten). Signale (EINTR) beenden das Warten wie früher den Schlaf; ein `fdwatch`-Fehler beendet das Warten (Rest wird geschlafen; Spielkern: Hauptschleife endet wie bisher). Leerlauf: weiterhin etwa ein Aufwachen je Puls (gemessen 60/s, CPU unverändert), kein Kreisen.
- **Schalter `MAINLOOP_EVENT_WAIT`:** Spielkern/Auth `conf/game.txt` oder `CONFIG` (`MAINLOOP_EVENT_WAIT: 0`), `db` `conf/db.txt` (`MAINLOOP_EVENT_WAIT = 0`). Standard `1`; `0` = Verhalten vor 5c (Schlaf bis zum Puls). Beim Start steht `MAINLOOP_EVENT_WAIT: <0|1>` in `syslog.log`.
- **`fdwatch`-Regeln (Voraussetzung, `[5a-04]`):** Schreibbeobachtung ist immer einmalig (`oneshot`): wer Daten in einen Ausgabepuffer legt, meldet sie an (`DESC::Packet`, `CLIENT_DESC::DBPacketHeader`/`DBPacket`/`Packet`, `CPeerBase::Encode*`), nach der Meldung `FDW_WRITE` ist sie weg; Rest im Puffer → `ProcessOutput`/`Send` melden neu an. Das `select`-Backend (Linux/Windows) hält sich seit 5c daran wie kqueue (FreeBSD). Eine dauerhafte Schreibbeobachtung würde die Schleife ständig wecken. kqueue: Zeitlimit wird korrekt in Nanosekunden umgerechnet (vorher Faktor 1000 zu kurz).
- **SQL-Ergebnisse zwischen den Pulsen (seit `[F-12c]`, `[5c-13]`):** `libthecore/wakeup.cpp` hält ein verbundenes Socketpaar (Unix `socketpair(AF_UNIX)`, Windows zwei TCP-Sockets über `127.0.0.1`, Gegenstelle per Port geprüft, `TCP_NODELAY`); das Lese-Ende steht mit Client-Daten `NULL` im `fdwatch` des Prozesses. `CAsyncSQL::PushResult` (nur `ReturnQuery`-Ergebnisse) ruft nach dem Einreihen die mit `SetResultNotify` gesetzte Funktion `thecore_wakeup_signal` auf: höchstens ein Byte bis zum nächsten `thecore_wakeup_consume` (Signale werden zusammengefasst, das Paar läuft nie voll; erst leeren, dann neu scharf schalten). Gesetzt für `DBManager`/`AccountDB` (Spielkern/Auth) und die Haupt-Slots der `db` (`CDBManager::SetResultNotify`); `LogManager` und die Direkt-Verbindungen bleiben ohne. Verarbeitung **im Hauptthread**: Spielkern/Auth am Ende von `io_loop` (nach den Netzwerkereignissen dieses Durchlaufs, nie innerhalb eines Pulses oder Paket-Handlers) `DBManager::Process` + `AccountDB::Process` (`ProcessSQLResultsBetweenPulses`, Messpunkt `tick.sql_results_wake`); `db` am Ende von `ProcessIO` `CClientManager::ProcessSQLResults` (dieselbe Funktion wie in `MainLoop`). `heartbeat` (`tick.sql_results`) bzw. `MainLoop` verarbeiten weiter je Puls/Durchlauf, was ohne Wecken ankam. Handler-Prüfung (`[F-12c]`): `QID_AUTH_LOGIN`, `QID_SAFEBOX_SIZE`, `QID_LOTTO`, `QID_HIGHSCORE_*`, `QID_BLOCK_CHAT_LIST`, `FuncQuery`/`FuncAfterQuery` (Gilden, Messenger), `QID_SPAM_DB`; `db`: alle `QID_*` in `AnalyzeQueryResult` – alle suchen Verbindung/Charakter über Schlüssel bzw. PID und laufen jetzt an derselben Stelle wie die Paketverarbeitung seit 5c; keine Reihenfolge, die nicht schon vorher möglich war (Paket vor/nach Ergebnis), keine Annahme über die Pulsnummer gefunden. Beim Beenden: Benachrichtigung aus, Paar schließen erst nach dem Join der SQL-Threads (`destroy()` bzw. `db/Main.cpp`). Je Prozess 2 Deskriptoren mehr; unter Windows belegt das Lese-Ende einen der 64 `select`-Plätze (`[5b-02]`).
- **Schalter `MAINLOOP_SQL_WAKE`:** wie `MAINLOOP_EVENT_WAIT` (`MAINLOOP_SQL_WAKE: 0` bzw. `MAINLOOP_SQL_WAKE = 0` in `db.txt`), Standard `1`, Startzeile `MAINLOOP_SQL_WAKE: <0|1>` in `syslog.log`. Wirkt **nur mit `MAINLOOP_EVENT_WAIT: 1`**: mit `MAINLOOP_EVENT_WAIT: 0` gibt es kein Socketpaar und die Ergebnisse bleiben am Puls wie vor 5c (Rückfallebene unverändert); `MAINLOOP_SQL_WAKE: 0` allein = Stand 5c (Netzwerk zwischen den Pulsen, SQL-Ergebnisse am Puls).
- **Gemessen (5c, Linux, 60 Pulse/s, Testclient mit `TCP_NODELAY` wie der echte Client):** Anmeldung 350 → 50 ms, Kartenwechsel 275 → 50 ms, Chat-Echo unter 30 Clients 32 → 4 ms (DONE 5c). **`[F-12c]`** (Weck-Socket): `LOGIN2` → Charakterliste 24,8 → 1,3 ms (30 Clients: 58,1 → 2,7 ms), Anmeldung gesamt 34,0 → 7,5 ms, Kartenwechsel 48,8 → 28,1 ms, `LOGIN_BY_KEY` Kern ↔ `db` 24 → 1 ms (Last 58 → 2–3 ms); Leerlauf-CPU und Aufwachen je Sekunde unverändert (DONE `[F-12c]`).
- **Plattformen:** unter Linux gemessen; FreeBSD (kqueue) und Windows (`select`) nur im CI gebaut. Windows: `select` wartet mit der Zeitgeber-Auflösung des Systems (oft ~15,6 ms) – wie vorher `Sleep()`; ein verspäteter Puls wird über die Pulsrechnung nachgeholt (Pulse je Sekunde gleich).
- **Ereignis-Warteschlange (seit 5c, `[5c-11]`):** `stable_priority_queue` (`game/stable_priority_queue.h`) ist ein Binärheap mit Einfügezähler; Reihenfolge wie vorher (kleinster Termin zuerst, bei gleichem Termin das zuerst eingereihte Ereignis).

**Zeitverhalten vor 5c (gemessen in 5a):** `thecore_idle` schlief bis zum nächsten Puls (`PASSES_PER_SEC`, im Testaufbau 60; `db`: `CLIENT_HEART_FPS`), erst danach las `fdwatch(…, 0)` die Sockets; Ausgaben wurden erst im nächsten Durchlauf geschrieben – jeder Netzwerk-Schritt wartete bis zu einem Puls.

**Threads je Prozess (gezählt in 4c, Linux):** Spielkern 6 = Hauptthread + 3 SQL-Threads (`DBManager`, `AccountDB`, `LogManager`) + 2 spdlog (Async-Pool mit 1 Thread, `flush_every`); Auth 5 (2 SQL-Threads); `db` 11 = Hauptthread + 8 SQL-Threads (4 Slots × Haupt-/Async-Verbindung; die Direkt-Verbindungen haben keinen Thread) + 2 spdlog. Sonst keine Threads (keine weiteren `std::thread`/`pthread_create`/`CreateThread`); geteilte Zustände nur in `CAsyncSQL` (Mutex `m_mtxQuery`/`m_mtxResult`/`m_mtxLocale` + Condition Variable, Atomics), `shutdowned`/`tics` (Atomics, Signal-Handler) und im Logger (spdlog-Mutex). Die früher ungenutzten `src/db/Lock.*` (`CLock`) und `src/libsql/Semaphore.*` sind seit `[F-12a]` entfernt (`[1b-04]`).

**`CAsyncSQL`-Thread (seit 4c):** baut die Verbindung selbst auf und wiederholt den Versuch bis zum Erfolg (`[4c-04]`); Verbindungsfehler (`IsConnectionError`) → die Abfrage bleibt vorn, Wiederholung nach 100 ms … 1 s ohne auf neue Abfragen zu warten, Log beim ersten und jedem 30. Versuch (`[4c-03]`); Zeichensatz nach Reconnect einmal je Versuch, kein Kreisen (`[4c-02]`). `Quit()`: alle offenen Abfragen werden noch geschrieben; ist der Server weg, höchstens `CAsyncSQL::SHUTDOWN_GRACE_SECONDS` (30 s) ab dem Ende-Signal, Reste mit vollem Text in `syserr`/stderr („query NOT written“) und gezählt in `Destroy`. `CR_SERVER_LOST` (Verbindung **während** der Abfrage weg) wird wie bisher nicht wiederholt (Ausführung unbekannt, sonst evtl. doppelt). `EscapeString` aus dem Hauptthread liest die Thread-Verbindung nicht mehr (`[4c-05]`).

**Verbindungen und Deskriptoren je Prozess (gemessen in 4b, Testaufbau `db` + Auth + Kanal 1 Kern 1–3, Linux):** Spielkern 15 fd (10 Sockets: 5 MySQL – `DBManager` Thread + direkt, `AccountDB` Thread + direkt, `LogManager` Thread; Spiel- und P2P-Port; Verbindung zur `db`; P2P zu den anderen Kernen), Auth 12 (4 MySQL), `db` 22 (12 MySQL = 4 Slots × Direkt/Haupt/Async). Dazu je 5 Dateien (`syslog.log`, `syserr.log`, `stdout`, `/dev/null`); keine Pipes. Jede Client-Verbindung belegt genau einen Socket (`DESC`), der in `DESC_MANAGER::DestroyDesc` → `DESC::Destroy` einmal geschlossen wird. **Regel seit 4b:** Die `MYSQL`-Verbindung eines `CAsyncSQL` mit eigenem Thread wird nur von diesem Thread benutzt (Zeichensatz-Änderungen aus dem Hauptthread werden vorgemerkt, `[4b-08]`); Socket-Optionshelfer (`socket_*` in `libthecore/socket.cpp`) schließen nie selbst (`[4b-04]`).

### 4.3 Paketverarbeitung
- **Framing:** `[header:uint16][length:uint16][payload]`, `PACKET_HEADER_SIZE = 4`, `MAX_INPUT_LEN = 65536` (`game/desc.h`). Null-Header werden als 2-Byte-Padding übersprungen (seit 2d höchstens 16 in Folge). Seit 2a: Frame ≥ registrierte Strukturgröße, sonst Trennung; seit 2b: Handler mit variabler Länge prüfen gegen `m_iPacketLen`; seit 2d: Paket-/Byte-Rate je Verbindung und max. 1.024 Byte je Frame vor dem Login (Kap. 4.7).
- **Dispatch:** Jede Phase hat einen eigenen `CInputProcessor` (`Handshake`, `Login`, `Auth`, `Main`, `Dead`, `DB`, `P2P`) mit `CPacketInfo`-Tabelle (Header → Größe, Name). `Process()` prüft Länge und ob der Header registriert ist, ruft `Analyze()`; Phasenwechsel beendet die Schleife.
- **Verschlüsselung:** Schlüsseltausch `KEY_CHALLENGE`/`KEY_RESPONSE`/`KEY_COMPLETE` (libsodium `crypto_kx`), danach verschlüsselter Strom (`SecureCipher`).
- **Sprache** (`[F-04a]`): `Process()` setzt um jeden `Analyze`-Aufruf die Sprache der Verbindung als `LC_TEXT`-Kontext (`locale_text::ScopedLanguage`, Kap. 4.13); `CInputDB::Process` je Paket die Sprache der Verbindung zum `handle`. Feste Pakete dürfen länger sein als registriert (Mindestlänge) – `CG::LOGIN2` nutzt das für den Sprachanhang.
- **Header-Definitionen** in `common/packet_headers.h`: Namespaces `CG`, `GC` (Client), `GD`, `DG` (Game↔DB), P2P u. a. – 374 Konstanten. **Die 183 `CG`/`GC`-Header sind identisch mit dem Client** (`cl:src/UserInterface/Packet.h` + `EterLib/ControlPackets.h`).

### 4.4 Auth ↔ DB ↔ Game
1. Client → Auth: `LOGIN3` (bzw. seit `[F-05b]` `ACCOUNT_REGISTER` für ein neues Konto, Kap. 4.15) → `CInputAuth::Login` fragt `account` per `DBManager` (MariaDB) **nur mit dem Login-Namen** ab (seit `[F-05a]`; vorher stand das Passwort in `SELECT PASSWORD('…')`). Die Passwortprüfung (Argon2id, Altformat `PASSWORD()` lokal nachgerechnet) läuft in Worker-Threads der Auth, danach `DBManager::FinishAuthLogin` im Hauptthread – Kap. 4.14.
2. Auth erzeugt einen Login-Key (`DESC_MANAGER::CreateLoginKey`, `input_auth.cpp`) und gibt die Login-Daten an den DB-Server weiter (`db.cpp`); `account.last_play` schreibt sie seit 5c asynchron (`[5c-07]`). Der Client verbindet sich dann mit dem Kanal und sendet `CG::LOGIN2` mit dem Key; `CInputLogin::LoginByKey` fragt den DB-Server per `GD::LOGIN_BY_KEY` (`input_login.cpp`).
3. Game ↔ DB über GD/DG-Pakete: Spieler laden (`PLAYER_LOAD`), speichern (`PLAYER_SAVE` im Heartbeat), Items, Gilden, Event-Flags. Der DB-Server cached und schreibt verzögert in MariaDB. Quest-Flags (`GD::QUEST_SAVE`, nur geänderte Flags) schreibt die `db` seit 5c je Paket als ein mehrzeiliges `REPLACE` plus ein `DELETE` für Wert 0 (`[5c-06]`).
4. Beim Verbinden schickt der DB-Server per `BOOT` alle Tabellen (Mob-/Item-Proto, Shops, Skills, Refine …) an den Game-Server.
5. Spiel-Logs (`LogManager`, `log.cpp`) gehen asynchron über einen eigenen SQL-Thread in die `log`-Datenbank; seit 5c ohne `INSERT DELAYED`, alle `log`-Tabellen InnoDB (`[5c-03]`, `db.md`).

### 4.5 Welt, Entities, Inventar
- Karten werden aus `locale/<land>/map/index` + `MAP_ALLOW` geladen (`SECTREE_MANAGER`); Begehbarkeit aus `server_attr` (LZO, je Sektor 128×128 Zellen à 4 Byte, Bits: Block 1, Wasser 2, Kein-PvP 4, Objekt 128).
- Monster/NPCs: `regen.txt`/`npc.txt` je Karte, Gruppen aus `group*.txt`, Werte aus `mob_proto` (über DB-Boot).
- **Proto-Neuladen `/reload p`** (seit `[F-12a]`, `[4a-17]`): `db` liest Skill-/Item-/Mob-Protos neu und schickt sie an alle Kerne (`DG::RELOAD_PROTO`). Ein `CMob` wird nie freigegeben oder ersetzt, solange der Kern läuft (`CMobManager::m_map_pkMobStorage`): vorhandene Vnums werden an Ort und Stelle aktualisiert (lebende NPCs sehen die neuen Werte sofort, Stufe/HP erst beim Neuerscheinen), neue Vnums kommen dazu, entfernte bleiben nur für lebende NPCs erhalten (kein neues Erscheinen). Items werden wie bisher neu gebunden; Items, deren Vnum entfernt wurde, behalten ihre alten Daten (`ITEM_MANAGER::m_map_retiredProto`, `syserr` je Vnum). Bewegungsdaten (`CMotionManager::Build`) und Gruppen (`group*.txt`) werden ohne Leck neu geladen. Speicher gemessen (Kern 1, Release): vorher +5,2 MB je Neuladen, nachher ab dem ersten Neuladen gleichbleibend.
- **Kosten im Betrieb** (gemessen in `[F-12d]`, `[5c-15]`): `/reload q` hält den Kern, auf dem es läuft, ~1,4 s an (alle Spieler dieses Kerns stehen); `/reload p` ~0,24 s je Kern, in der `db` ~6.900 Spiegel-`REPLACE` über die Spieler-Verbindung (Speichern wartet bis 0,6 s).
- Inventar über `libgame/grid` und `char_item.cpp`, Gürtel-/Drachenstein-Inventar mit eigenen Helfern. Seit `[F-16]` 4 Seiten (Feldaufteilung Kap. 4.17).

### 4.6 Quest-System
- Quellen: `share/locale/english/quest/*.quest` – **246 Dateien** (Stand 1d): 239 aktiv in `locale_list` (`make.py` → `pre_qc.py` → `qc` → `quest/object/`, 9.592 Ausgabedateien, 239 Zustandsdateien; Stand 2c – vorher 238, weil `guild_manage.quest` als `quest guild_building` kompiliert wurde) + 7 Saison-Events zum Aktivieren (`new_christmas`, `new_christmas_gift_box`, `new_christmas_nog`, `new_christmas_sock`, `new_easter_gift_box_gf`, `olympic_badge`, `event_mob_invasion`). 41 Test-/Alt-/`xxx_*`-Quests in 1d entfernt.
- Lua-Ladekette: `settings.lua` → `quest/questlib.lua` (53 Funktionen) → `quest/GFquestlib.lua` (5); dazu `translate.lua`, `quest/locale.lua`, `oxquiz.lua`; danach die kompilierten Zustände aus `quest/object/state`. **Seit `[F-04b]`** mit mehreren Sprachen in `LOCALE_LANGUAGES` zusätzlich `translate_<xx>.lua` je Sprache und `quest/locale.lua` je Sprache (Kap. 4.13); `oxquiz_germany.lua` und die übrigen `translate_<xx>.lua` werden nicht geladen.
- Texte: Quests verweisen auf `gameforge.<quest>.<schlüssel>` (`translate*.lua`) bzw. `locale.*` (`quest/locale.lua`); `qc` übernimmt den Ausdruck unverändert, ausgewertet wird **zur Laufzeit** – für Übersetzungen müssen Quests nicht neu übersetzt werden. Prüfwerkzeug: `srv:Documents/uebersetzung/check_translate.py` (Schlüssel, Typen, Lua-Formate gegen die Aufrufstellen).
- Lua-Hooks: 22 `questlua_*.cpp` registrieren Funktionstabellen; Events (Klick, Kill, Login, Timer, Level-up …) laufen über `questmanager.cpp`/`questevent.cpp`/`questnpc.cpp`.
- Ausführung: Ereignisse ohne Argument (login, kill, levelup …) – `with`-Bedingung steht im kompilierten Skript selbst. Ereignisse mit Argument (chat, target) – Bedingung liegt als `.when`-Datei vor und wird vor `ExecuteQuestScript` mit `IsScriptTrue` ausgewertet; seit 2c im Kontext der eigenen Quest (`IsWhenConditionTrue` in `questnpc.cpp`), damit `pc.getqf()` die richtigen Flags liest. `pc.getqf()` nimmt das **letzte** Argument als Flagnamen.
- `qc` gibt Zahlen seit 2c mit `%.14g` aus (vorher 6 Stellen). Seit 3c liest `qc` die Quest-Sprache mit eigenem Lexer und gibt **Standard-Lua** aus; Laufzeit Lua 5.5.1 – Kap. 4.8. Ziel-Pfeile: `target.vid("name", …)` + `when name.target.click` (kompiliert nach `notarget/target`); `when name.click` wäre ein NPC-Klick auf ein NPC namens `name` (`questnpc.txt`).

### 4.7 Netzwerk-Schutz (seit Schritt 2d)
Code: `src/game/net_guard.cpp/.h` (Konfiguration, Tabellen je IP), Prüfungen in `desc_manager.cpp` (Accept, P2P-Accept, `DestroyClosed`), `desc.cpp` (Token-Buckets, unvollständige Frames, Login-Key), `input.cpp` (`Process`, `HandleText`), `input_auth.cpp`/`input_login.cpp`/`input_db.cpp`/`db.cpp` (Login), `questmanager.cpp` (`Select`). Gilt für Verbindungen auf dem Spiel-/Auth-Port; P2P-Peers, DB-Verbindung, ausgehende Verbindungen und Admin-Sitzungen auf dem Spielport (nach dem Passwort) sind von den Raten ausgenommen. Sitzungen auf dem Admin-Port (`[2d-12]`) bleiben auch nach dem Passwort an Paket-/Byte-Rate, 1.024-Byte-Frames und `INCOMPLETE_PACKET_TIMEOUT` gebunden, zählen aber nicht in die Grenzen je IP (eigene Grenzen, unten). Werte je Prozess; Logs einmal je Vorfall (`NETGUARD: …` in `syserr`, Zusammenfassungen in `syslog`).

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
| `AUTH_PHASE_TIMEOUT` | 60 s | (seit `[F-12c]`, `[2d-14]`) Auth-Server: Verbindung höchstens so lange in der Auth-Phase (nach dem Schlüsseltausch) |
| `LOGIN_PHASE_TIMEOUT` | 60 s | (seit `[F-12c]`) Kern: Login-Phase bis zur Charakterliste |
| `SELECT_PHASE_TIMEOUT` | 0 (aus) | (seit `[F-12c]`) Kern: Charakterauswahl; aus, weil Spieler dort beliebig lange bleiben dürfen |
| `P2P_ALLOW_IP` | – | zusätzliche Kern-Adressen für den P2P-Port (mehrfach erlaubt) |
| `COMMAND_RATE_LIMIT` / `COMMAND_RATE_BURST` | 10/s / 30 | (seit `[G-03]`) Slash-Befehle (`CG::CHAT` „/…“) je Verbindung, nur Spieler (GMs und Quest-Befehle ausgenommen); Überschreitung verworfen, `syslog` `CMD_FLOOD` einmal je Vorfall (`DESC::ConsumeCommandBudget`) |
| `SPEEDHACK_DISCONNECT` / `_COUNT` / `_WINDOW` | 1 / 3 / 60 s | (seit `[G-04]`) Speedhack-Treffer im Bewegungspaket (`SPEEDHACK: DETECTED` / `slow timer`) → Trennung nach 3 Treffern in 60 s, `hack_log`; 0 = nur protokollieren (`DESC::CountSpeedHackDetection`) |
| `SAFEBOX_PASSWORD_FAIL_LIMIT` / `_BLOCK_TIME` / `_CHANGE_INTERVAL` | 5 / 600 s / 10 s | (seit `[G-01]`) falsche Lager-/Mall-Passwörter je **Konto** (Öffnen, Mall, Ändern gemeinsam) bis zur Sperre; Mindestabstand von `/safebox_change_password` (`netguard::Secret…`, je Kern). Seit `[R2-02]` zählt **`db`** über alle Kerne (`src/db/SecretGuard.cpp`); der Kern schickt seine Werte mit jeder Anfrage und merkt sich gemeldete Sperren (`DG::SECRET_LOCK`) |
| `DELETE_CODE_FAIL_LIMIT` / `DELETE_CODE_BLOCK_TIME` | 5 / 600 s | (seit `[G-05]`) abgelehnte Charakter-Löschungen je Konto bis zur Sperre (danach Trennen), höchstens eine Löschanfrage je Sekunde und Kern; seit `[R2-02]` über alle Kerne in `db` gezählt |

**Phasen-Zeitlimits (`[2d-14]`):** gemessen ab Beginn der Phase (`DESC::SetPhase`), Pings (`PING_EVENT_SECOND_CYCLE`, 180 s) setzen nicht zurück; geprüft in `DESC_MANAGER::DestroyClosed` (jeder `io_loop`-Durchlauf), nur Client-Verbindungen (`IsInputRateLimited`: kein P2P, kein Admin-Modus); Log `NETGUARD: <ip>: phase <n> longer than <s> s, closing` (`syslog`). Client-Verhalten (`cl:src/UserInterface/AccountConnector.cpp`, `PythonNetworkStreamPhaseLogin.cpp`, `assets/root/intrologin.py`): `LOGIN3` bzw. `LOGIN2` gehen sofort beim Phasenwechsel hinaus; nach `AUTH_SUCCESS` trennt der Client die Auth-Verbindung selbst; nach `LOGIN_FAILURE` bleibt sie offen, bis der Spieler es erneut versucht (neue Verbindung, `CNetworkStream::Connect` schließt die alte). Ein Schließen nach dem Limit ist für den Client folgenlos (Auth: kein Hinweis; Kern-Login-Phase: Rückkehr zum Login-Fenster). Die Charakterauswahl bleibt im Standard unbegrenzt.
Feste Grenzen: 16 Null-Header in Folge, 1.024 Byte je Frame in Handshake-/Auth-Phase, eine laufende Login-Abfrage je Verbindung.
**P2P-Port:** angenommen nur von `127.0.0.0/8`, allen IPv4-Adressen des Rechners, `PUBLIC_IP`/`INTERNAL_IP`/`BIND_IP`, `DB_ADDR`, `AUTH_MASTER_IP` und `P2P_ALLOW_IP`. Kerne auf anderen Rechnern müssen in `P2P_ALLOW_IP` stehen.
**Admin-Textschnittstelle (`CG::TEXT`):** aktiv nur mit `ADMINPAGE_PASSWORD` **und** `ADMINPAGE_IP` (kein eingebautes Standardpasswort mehr); `IS_SERVER_UP` für alle, alles andere nur von `ADMINPAGE_IP`, Admin-Befehle (`NOTICE`, `SHUTDOWN`, `DC`, `RELOAD…`, `EVENT`, `BLOCK_CHAT`, `PRIV_EMPIRE` …) zusätzlich mit Passwort (`PROFILE` seit `[F-12a]` entfernt, `[1b-05]`); ein Versuch je Verbindung, Passwort nie im Log.
**Admin-Port (seit `[2d-12]`, Variante B):** Code `game/main.cpp` (`start`: zweiter Listen-Socket, `io_loop`: Accept, `destroy`: Schließen), `desc_manager.cpp` (`AcceptAdminDesc`, Leerlauf in `DestroyClosed`), `desc.cpp`/`desc.h` (`IsAdminPort`), `input.cpp` (`HandleText`, `CInputHandshake::Analyze`), `libthecore/socket.cpp` (`socket_tcp_bind_exact`: bindet genau die Adresse, auch unter Linux/Windows). Ist `ADMIN_PORT` gesetzt:
- **Admin-Port:** gleiche Rahmung (`[TEXT 0x0011][Länge][Zeile\n]`) und gleiche Begrüßung (`PHASE` + `KEY_CHALLENGE`) wie der Spielport – Werkzeuge ändern nur den Port. Nur `CG::TEXT`; jedes andere Paket (auch `KEY_RESPONSE`) → Trennung. **Passwort vor jedem Befehl außer `IS_SERVER_UP`** (auch `USER_COUNT`, `CHECK_P2P_CONNECTIONS`, `PACKET_INFO`, `DELETE_AWARDID`): erste Zeile = Passwort (Antwort `UNKNOWN` wie bisher), danach beliebig viele Befehle in derselben Verbindung. Ohne/mit falschem Passwort → `UNKNOWN`, weitere Zeilen ignoriert, Trennung nach 1 s (ein Versuch je Verbindung). `ADMINPAGE_IP` gilt weiter (Standard `127.0.0.1`; über einen SSH-Tunnel kommt die Verbindung von `127.0.0.1`). Kein `HANDSHAKE_TIMEOUT` (5 s), keine Pings; stattdessen Leerlauf-Zeitlimit.
- **Spielport/Auth-Port:** beantwortet nur noch `IS_SERVER_UP` (Statusabfragen gehen weiter); jede andere Zeile (auch das richtige Passwort) → `UNKNOWN` + Trennung, `syslog` `SOCKET_CMD: … (game port, ADMIN_PORT set)`.
- **Ohne `ADMIN_PORT`:** Verhalten wie vor `[2d-12]`; einmaliger Hinweis im `syslog` (`ADMIN_PAGE: HINT: …`).

| Schlüssel | Standard | Wo | Wirkung |
|---|---|---|---|
| `ADMIN_PORT` | 0 (aus) | nur `CONFIG` je Prozess (in `game.txt` ignoriert + Hinweis) | eigener Admin-Port; `install.py` setzt 13000 / `13000 + c·10 + n` |
| `ADMIN_BIND_IP` | `127.0.0.1` | `CONFIG` oder `game.txt` | Bind-Adresse (genau diese, alle Plattformen). Keine `127.x.x.x`-Adresse → **abgewiesen** (`syserr`, Admin-Port bleibt zu), außer mit `ADMIN_BIND_ALLOW_REMOTE: 1` (dann Warnung in `syserr`; nur für eine interne/VPN-Adresse, nie öffentlich) |
| `ADMIN_BIND_ALLOW_REMOTE` | 0 | `CONFIG` oder `game.txt` | erlaubt eine Nicht-Loopback-Adresse in `ADMIN_BIND_IP` (nicht empfohlen; SSH-Tunnel verwenden) |
| `ADMIN_IDLE_TIMEOUT` | 60 s (5–3600) | `CONFIG` oder `game.txt` | Trennung nach so vielen Sekunden ohne Zeile; jede Zeile setzt zurück |
| `ADMIN_MAX_CONNECTIONS` | 8 (1–64) | `CONFIG` oder `game.txt` | gleichzeitig offene Admin-Sitzungen je Prozess; weitere werden sofort geschlossen |
| `ADMIN_CONNECT_RATE_LIMIT` | 50 je 10 s (0 = aus) | `CONFIG` oder `game.txt` | neue Admin-Verbindungen je Prozess und 10-s-Fenster (abgewiesene zählen mit) |

Fehlerfälle beim Start (Adresse ungültig/abgewiesen, Port belegt, gleich `PORT`/`P2P_PORT`): `syserr` `ADMIN_PORT: … admin port not opened`, der Kern läuft weiter, der Spielport bleibt auf `IS_SERVER_UP` beschränkt (sicherer Ausfall). Logs: `ADMIN_PORT: listening on …`, `ADMIN_PORT: connection from …`, `ADMIN_PORT: refusing connection … (ADMIN_MAX_CONNECTIONS|ADMIN_CONNECT_RATE_LIMIT …)` (einmal je Fenster, `syserr`), `ADMIN_PORT: <ip>: no line for more than N s, closing`, `SOCKET_CMD: … (admin port)`; Passwort und unbekannte Zeilen nie im Log.
**Fernzugriff:** SSH-Tunnel, z. B. `ssh -N -L 13011:127.0.0.1:13011 benutzer@server` – das Werkzeug verbindet sich dann lokal mit `127.0.0.1:13011`. Die Zeilen gehen weiter im Klartext, aber nur über die verschlüsselte SSH-Verbindung bzw. lokal.
**Quest-Auswahl:** `SCRIPT_ANSWER` außerhalb der angebotenen `select`-Optionen wird auf die letzte Option abgebildet.
**DB-Port:** `BIND_IP` (Standard `127.0.0.1`) gilt dank `socket_bind` jetzt auch unter Linux/Windows (vorher dort `INADDR_ANY`).
**Zugangsdaten-Warnung (seit Block B, `[2d-05]`, `src/common/credential_check.h`):** `game` (je SQL-Eintrag in `game.txt`) und `db` (je `SQL_*` in `db.txt`) schreiben beim Start `SECURITY WARNING: <Eintrag>: SQL password is <Grund> …` nach `syserr` **und** `syslog`, wenn das Passwort leer, kürzer als 12 Zeichen, gleich dem Benutzernamen oder gleich dem im Repository ausgelieferten Beispielwert ist, und `SECURITY WARNING: <Eintrag>: SQL user is root …`. `game` warnt außerdem, wenn `ADMINPAGE_PASSWORD` der ausgelieferte Beispielwert ist (auch bei abgeschalteter Admin-Seite), und schreibt die vorhandene Warnung „kürzer als 16 Zeichen“ jetzt zusätzlich nach `syserr`. Vergleich mit dem Beispielwert nur über SHA-256 (libsodium; im Code stehen nur die Hashes); kein Passwort, keine Länge im Log. Der Start wird nicht verhindert. Ändert sich der Beispielwert in `srv:share/conf`, die Konstanten in `credential_check.h` neu berechnen.
**SQL-Zeilen in `game.txt`/`db.txt` (seit dem `[F-03]`-Nachtrag 25.12.2026, `src/common/sql_config_line.h`):** `sqlcfg::Parse` zerlegt `ACCOUNT_SQL`/`PLAYER_SQL`/`COMMON_SQL`/`LOG_SQL` (`game.txt`: `host benutzer passwort datenbank [port]`, `"…"` fasst wie bisher zusammen) und `SQL_*` (`db.txt`: `"host datenbank benutzer passwort [port]"`) in `std::string`-Felder. Höchstlängen: Host 255, Benutzer 128 (MariaDB 10.11 `mysql.global_priv`), Passwort 255 (eigene Grenze), Datenbank 64, Port 0–65535, ganze Zeile 1.023 Zeichen. Fehlendes/zu langes Feld, ungültiger Port oder zusätzliche Felder → Startabbruch mit `syserr` `db.txt SQL_PLAYER: Feld Passwort zu lang (hoechstens 255 Zeichen) …` bzw. `game.txt ACCOUNT_SQL: …` – genannt wird nur das Feld, nie ein Wert. Eine `db.txt`-Zeile über 1.023 Zeichen wird verworfen (`conf/db.txt: SQL_PLAYER zu lang …`, danach `SQL_PLAYER not configured`).
**Kindprozesse (seit Block B, `[4b-12]`):** Alle Sockets (Listen, `accept`, ausgehende P2P-/db-Verbindungen, Weck-Socket `[5c-13]`), die MySQL-Verbindungen (nach `Connect` und nach jeder Abfrage geprüft, deckt den automatischen Reconnect ab), die Log-Dateien (`syserr.log` über spdlog, `syslog.log` über `syslog_rotate_sink.h`) und unter FreeBSD die `kqueue` werden mit close-on-exec (`FD_CLOEXEC`/`O_CLOEXEC`) geöffnet, unter Windows ohne `HANDLE_FLAG_INHERIT` (`socket_cloexec`, `libthecore/socket.cpp`). Der Server startet selbst keine Kindprozesse mehr (`MarkConvert.cpp` benennt mit `std::filesystem` um statt `system("mv …")`; Lua `os.execute`/`io.popen` gesperrt, Kap. 4.8). Kurzlebige `fopen`-Dateien (Konfiguration lesen, `usage.txt`, `pid`, `version.txt` …) werden sofort wieder geschlossen und bleiben unverändert. Prüfen unter Linux: `/proc/<pid>/fdinfo/<fd>` → `flags` mit Bit `02000000`.

### 4.8 Lua-Laufzeit (seit Schritt 3c)

**Version:** Lua 5.5.1, unveränderte Upstream-Dateien in `src/liblua/src` (Herkunft in `src/liblua/CMakeLists.txt`). Bis 3b lief eine von Ymir veränderte Lua 5.0.3; deren Lexer kannte die Quest-Wörter `quest`/`state`/`when`/`with`, `begin` (= `do`), `!=` (= `~=`), `!` (= `not`), Bezeichner mit Bytes ≥ 0xA0 und eine Zwei-Byte-Regel in Strings (Byte ≥ 0x80 + Folgebyte ungeprüft). Der alte `qc` gab `do` als `begin` aus – die Laufzeit musste diesen Dialekt lesen.

**Aufteilung seit 3c:**
- `qc` (`src/qc/qc_lexer.*`): Port des alten Lexers (gleiche Tokens, gleiche Zeilenzählung) → Ausgabe ist Standard-Lua: `do` statt `begin`, Strings als Lua-5.5-Literale mit demselben Laufzeitwert wie vorher (der alte Ablauf dekodierte Escapes zweimal: in `qc` und in der Laufzeit; `qc` rechnet das jetzt vorab aus). `check_syntax` prüft jedes erzeugte Skript mit dem Lua-5.5-Parser. Für gewöhnliche Quests ist die Ausgabe byteweise gleich; Unterschied nur `begin` → `do` (32 Dateien).
- Laufzeit (`game`): unverändertes Lua 5.5; was die Skripte vom 5.0-Verhalten brauchen, liefert die Kompatibilitätsschicht:

| Stelle | Lua 5.0 | Lua 5.5 ohne Ausgleich | Ausgleich (3c) |
|---|---|---|---|
| Zahlen aus C (`pc.get_level()` …) | double, Text „30“ | double, Text „30.0“ | `m2lua_pushnumber` (`lua_incl.h`): ganzzahlige Werte als Lua-Integer (alle 336 Stellen) |
| Zahl als Text in C (`say(x)`, Flagnamen …) | `%.14g` | „5.0“ bzw. bis 17 Stellen | `m2lua_tostring` (`%.14g`, alle 190 Stellen) |
| `string.format("%d", 7/2)` | 3 (abgeschnitten) | Fehler „no integer representation“ | `string.format` der Kompatibilitätsschicht schneidet ab (`%d %i %c %o %u %x %X`); `%s` mit Zahl wie 5.0 (`%.14g`) |
| `table.getn`, `table.foreach`, `table.foreachi`, `math.mod` | vorhanden | entfernt | in `questlua_compat.cpp` nachgebildet (`getn`: Feld `n`, sonst Elemente bis zum ersten nil) |
| `math.random(5.7)` | abgeschnitten | Fehler | abgeschnitten |
| implizite Tabelle `arg` in `function f(...)` | vorhanden | entfernt | `questlib.lua` `select`: `local arg = table.pack(...)` |
| `lua_dofile`/`lua_dobuffer`, `lua_open`, `lua_ref`/`lua_unref`, `lua_setgcthreshold`, `luaL_getn`, `luaL_reg` | 5.0-API | entfernt | `m2lua_dofile`/`m2lua_dobuffer` (Fehlertext jetzt in syserr statt stderr), `luaL_newstate`, `luaL_ref`/`luaL_unref`, `lua_gc(LUA_GCCOLLECT)`, `m2lua_getn`, `luaL_Reg` |
| `lua_resume` (Quest-Pause bei `select`/`wait`/`input`/`confirm`/`select_item`) | 0 bei yield und Ende | `LUA_YIELD` bzw. `LUA_OK` | `RunState` unterscheidet beides; vor dem Fortsetzen werden die beim yield übergebenen Werte entfernt (Handbuch 5.5) |
| Aliase der 5.0-Basis | `unpack`, `loadstring`, `string.gfind` | entfernt | `unpack`, `string.gfind` als Aliase vorhanden; `loadstring` seit `[3c-06]` gesperrt (Sandbox) |

**Lua-Sandbox (seit Block B, `[3c-06]`, `src/game/questlua_compat.cpp` `m2lua_open_libs`/`m2lua_seal`)** – was Quests und die direkt geladenen `.lua`-Dateien benutzen dürfen:

| Bereich | verfügbar | gesperrt (Wert `nil`) |
|---|---|---|
| Basis | alle übrigen Basisfunktionen (`type`, `pairs`, `pcall`, `select`, `tostring`, `tonumber`, `setmetatable`, `collectgarbage`, `print`, …) und die 5.0-Aliase `unpack`, `tostring50` | `load`, `loadstring`, `loadfile`; `dofile` nur während des Starts (`settings.lua` lädt damit `BlueDragon.lua` und `GFquestlib.lua`), danach ebenfalls `nil` |
| `os` | `os.time`, `os.date`, `os.clock`, `os.difftime` | `os.execute`, `os.getenv`, `os.remove`, `os.rename`, `os.tmpname`, `os.exit`, `os.setlocale` |
| Bibliotheken | `string`, `table`, `math`, `coroutine` (+ 5.0-Nachbildungen der Kompatibilitätsschicht) | `io`, `debug`, `package`/`require`, `utf8` (nicht geöffnet) |
| `[F-04b]` (nur mit mehreren Sprachen) | `gameforge`/`locale` als Stellvertreter-Tabellen (C-`__index`), `multilang_lines(str)`, `string.format` als C-Hülle um die 5.0-Schicht (gleiches Ergebnis, merkt Format/Argumente) | – (keine neue Lade- oder Systemfunktion; alle `translate*.lua`/`locale.lua` werden vor `m2lua_seal` mit `m2lua_dofile`, nur Text-Chunks, geladen) |

Zusätzlich laden `m2lua_dofile`, `m2lua_dobuffer` und die Quest-Objekte (`questmanager.cpp`, `ADMIN_QUEST` in `cmd_gm.cpp`) nur **Text-Chunks** (Modus `"t"`): vorkompilierter Lua-Bytecode wird abgelehnt (Lua prüft Bytecode nicht, er könnte den Prozess zum Absturz bringen). Bedarf laut Prüfung des ganzen Bestands (`.quest`-Quellen, 9.592 Objektdateien, alle `.lua`-Dateien, `quest_functions`): nur `os.time` (4×) und `os.date` (4×) sowie `dofile` in `settings.lua` (2×). Ein Aufruf einer gesperrten Funktion bricht den Quest-Abschnitt mit einem Lua-Fehler ab (`syserr`: `LUA_ERROR: … attempt to call a nil value (field 'execute')` bzw. `attempt to index a nil value (global 'io')`), der Server läuft weiter. Der Quest-Compiler `qc` ist davon nicht betroffen (er prüft nur die Syntax). Weitere Funktionen nur nach Prüfung freigeben (Eintrag `[3c-06]` in `TODO.md`).

**Hinweise für Quest-Autoren (Lua 5.5):**
- `.quest`-Dateien dürfen weiter `begin`, `!=` und `!` benutzen – `qc` übersetzt sie. **Direkt geladene `.lua`-Dateien** (`questlib.lua`, `GFquestlib.lua`, `settings.lua`, `translate*.lua`, `locale.lua`, `oxquiz.lua`, `BlueDragon.lua`) und GM-Ad-hoc-Code müssen **Standard-Lua** sein: `~=`, `not`, `do`.
- Reserviert und weder als Variablen- noch als Feldname (`x.goto`) erlaubt: `goto` (seit 5.2). `global` ist dank `LUA_COMPAT_GLOBAL` (Standard in 5.5.1) noch ein normaler Name – nicht neu verwenden.
- Die Laufvariable einer `for`-Schleife darf nicht zugewiesen werden (`for i=1,n do i = i + 1 end` → Kompilierfehler in `qc`).
- Zahlen: `7/2` = 3.5, aber `6/2` = **3.0** (Gleitkomma). In `string.format` (alle Platzhalter) und als Argument von Server-Funktionen ist das egal. Bei **Verkettung** mit `..` erscheint „3.0“: dafür `tostring50(x)` (Darstellung wie Lua 5.0) oder ganzzahlig rechnen (`math.floor(a/b)`, `a // b`). `math.floor`/`math.ceil` liefern Ganzzahlen.
- `table.getn(t)` funktioniert weiter (wie 5.0); in neuem Code `#t` nur für Tabellen ohne Lücken.
- `string.gsub` zählt leere Treffer direkt nach einem Treffer nicht mehr (zweiter Rückgabewert kann kleiner sein; der Ergebnistext der vorhandenen Muster ist gleich).
- Escapes in Strings: nur `\\`, `\"`, `\'`, `\a \b \f \n \r \t \v`, `\ddd` (5.5 zusätzlich `\xXX`, `\z`, `\u{XXX}`); andere wie `\.` sind in `.lua`-Dateien ein Ladefehler (in `.quest`-Dateien übersetzt `qc` sie wie früher).
- Keine Datei-, Shell- oder Debug-Zugriffe: `io.*`, `os.execute`/`os.getenv`/…, `debug.*`, `load`/`loadstring`/`loadfile`/`dofile`/`require` gibt es seit `[3c-06]` nicht (Tabelle oben). Zeit: `os.time`, `os.date`, `os.clock`, `os.difftime`.
- `os.time{…}` verlangt ganze Zahlen in den Feldern; `table.insert(t, pos, v)` verlangt `pos` im Bereich 1 … #t+1; `pairs` liefert Hash-Einträge in anderer Reihenfolge als 5.0 (Arrays weiter 1 … n).
- Vor dem Einspielen alle Quests mit dem **neuen** `qc` übersetzen. Ein `qc` von vor 3c (z. B. die vorkompilierten `qc`/`qc.exe` im Repo) erzeugt `begin` → 32 Objektdateien laden dann nicht (`[3c-05]`).

### 4.9 Zeitmessung (seit Schritt 5a)

`src/common/perf.h` (nur Header, Standardbibliothek). **Schalter:** `PERF_LOG` = Ausgabeintervall in Sekunden, `0` oder fehlend = aus (Standard).

| Prozess | Datei | Schreibweise |
|---|---|---|
| Spielkerne und Auth | `conf/game.txt` (für alle) oder `CONFIG` je Kern (überschreibt) | `PERF_LOG: 10` |
| `db` | `conf/db.txt` | `PERF_LOG = 10` |

Ausgeschaltet kostet ein Messpunkt eine Atomic-Lesung; die Start-Phasen (einige Dutzend Einträge) werden immer mitgeschrieben, aber nur eingeschaltet ausgegeben. Unabhängig vom Schalter steht je Prozessstart eine Zeile `<boot> …` mit der Zeit seit Prozessbeginn in `syslog.log` (`db ready`, `main loop entered`, `BOOT data processed`).

**Ausgabe** (`syslog.log`, Zeilen beginnen mit `PERF <db|game|auth>`):
- `BOOT …`: Start-Phasen verschachtelt (Dauer, Beginn), danach die `boot.*`-Zähler (Karten-, Quest-, CSV-Laden).
- Je Intervall je Messpunkt: `n`, Summe, Mittel, `p50~`/`p95~`/`p99~` (Klassengrenzen, höchstens 25 % zu hoch), Maximum, `load` = Summe / Intervall (Anteil eines Kerns). Werte ohne Einheit sind Anzahlen (z. B. `…_per_loop`, `queue_depth`, `queue_size`). Je Gruppe `pkt.*`, `quest.q.*`, `sql.q.*` höchstens 12 Zeilen (größte Summe zuerst).
- `ENTERGAME`/`WARP src` mit Wanduhr (`t_epoch_us`) je Spieler – Differenz = Kartenwechsel über zwei Kerne (gleiche Maschine).

| Name | Inhalt |
|---|---|
| `tick.wait_sleep`, `tick.work`, `tick.pulses_per_loop` (>1 = Verzug) | Zeit in `thecore_idle` (seit 5c inkl. Netzwerk-Verarbeitung zwischen den Pulsen) / Arbeit je Puls-Durchlauf |
| `tick.io_wait` (seit 5c) | Aufrufe der Wartefunktion zwischen zwei Pulsen (`n` = Aufwachen, Zeit = Warten + Verarbeitung) |
| `tick.heartbeat`, `tick.event_process`, `tick.heartbeat_periodic`, `tick.sql_results`, `tick.pvp`, `tick.chr_update`, `tick.db_desc_update`, `tick.io_loop` | Teile des Durchlaufs |
| `io.fdwatch`, `io.read_client`/`read_db`/`write_client`/`write_db`, `io.*_events_per_loop`, `io.write_events_empty_per_loop` | Netzwerk |
| `pkt.<Phase>.<Paket>` (game), `pkt.gd.<Header>` (db) | Verarbeitung je Paket |
| `sql.<db>.wait`/`exec`/`store_result`/`direct`/`queue_depth`, `sql.q.<db>: <Abfrageanfang>` (ohne Werte), `db.result.qid<N>` | Datenbank |
| `db.cache.*` | Cache-Flush der `db` (Dauer, Einträge) |
| `login.db_login_by_key`, `login.db_player_load`, `auth.login_total`/`stage1_account_sql`/`stage2_db_auth_login`, `warp.WarpSet` | Anmeldung, Kartenwechsel |
| `quest.execute_script`, `quest.lua_resume`, `quest.q.<Quest>` | Quests |

**Log-Stufen beim Laden (seit 5b):** Einzelzeilen je Mob, Gruppe, Drop-Eintrag, Quest-Skript und NPC-Ordner stehen auf Stufe 1 (`sys_log(1, …)`) und erscheinen nur im Debug-Build; je Datei gibt es eine Summenzeile. Beim Release-Start schreibt ein Kern rund 5.000 statt 35.000 Zeilen; `<boot>`-Zeilen können dadurch bis zu 1 s verzögert in `syslog.log` stehen (`flush_every(1s)`).

**Ladeverhalten (seit 5b):** `ITEM_MANAGER::GetVnumByOriginalName` nutzt einen in `Initialize` aufgebauten sortierten Namensindex (`m_vec_nameIndex`) – wer `m_vec_prototype` ändert, muss `BuildNameIndex()` aufrufen. `NPC::Set` listet jeden Skriptordner einmal auf und prüft nur vorhandene Ereignisordner.
| `event.queue_size`, `event.executed_per_pulse`, `event.cancelled_dequeued_per_pulse` | Ereignis-Warteschlange |

### 4.10 Grundbonus und Raten EXP/Yang/Drop (seit `[2a-21]`)

**Code:** `src/game/base_bonus.h/.cpp` (Konfiguration, Summe, Anzeige), angewendet in `char_battle.cpp` (`GiveExp`, `CHARACTER::RewardGold`) und `item_manager.cpp` (`ITEM_MANAGER::GetDropPct`).

| Schlüssel | Standard | Wo | Wirkung |
|---|---|---|---|
| `BONUS_EXP_PCT` | 50 | `share/conf/game.txt` (eingetragen), `CONFIG` je Kern überschreibt | EXP aus Monstern +n % für alle Spieler |
| `BONUS_GOLD_PCT` | 50 | wie oben | Yang-Dropchance +n % |
| `BONUS_DROP_PCT` | 50 | wie oben | Item-Dropchance +n % |

Gültig 0–1000 (wie priv), `0` = aus; Werte außerhalb werden begrenzt (Meldung auf `stderr`). Beim Start steht `BONUS_<X>_PCT: n` auf `stderr` (nur wenn der Schlüssel gesetzt ist). Kein Neuladen zur Laufzeit (Änderung = Kern neu starten).

**Rechnung je Rate** (`BaseBonus_GetSum`, 100 = unverändert):
`Summe = 100 + Grundbonus + priv + (Event-Flag − 100)`; Event-Flag `≤ 0` → Summe 0 (Abschalten wie bisher).
- **priv** = `CPrivManager::GetPriv` (größter Wert aus Spieler-, Alle-Reiche-, Reichs- und Gilden-priv; `/priv_empire`, Gildenbonus). Typen: EXP `PRIV_EXP_PCT`, Yang `PRIV_GOLD_DROP` (nur Spieler, wie bisher), Drop `PRIV_ITEM_DROP`.
- **Event-Flag** = `mob_exp` / `mob_gold_pct` / `mob_item` (Standard 100; Premium-Spieler `…_buyer`, über `CHARACTER_MANAGER::GetMob*Rate`).
- Grundbonus nur für Spieler (`IsPC`).
- **Weiter als Faktor** auf das Ergebnis (unverändert): EXP – Stufenabstand, Ringe/Medaillen/Reittier, Premium, Hochzeit, Mall-/Ramadan-Punkte, `POINT_EXP`, Deckel `NextExp/10`, `AdjustExpByLevel`, Gruppenverteilung; Yang – `POINT_MALL_GOLDBONUS`, Premium ×2, Deckel 100 %, Stufenabstand, **Yang-Menge** `mob_gold` (Menge, keine Chance), Yang-Explosion `PRIV_GOLD10_DROP`; Drop – Stufenabstand, Premium ×2, Unique-Item „doppelte Items“ (+100 in derselben Summe wie vorher).
- **Vorher** (bis `[2a-21]`) waren priv und Event-Flag zwei getrennte Faktoren: EXP `× (100 + priv)/100 × mob_exp/100`, Yang `× (100 + priv)/100 × mob_gold_pct/100`, Drop `iDeltaPercent × mob_item/100` und priv im Nenner von `iRandRange`.

**Anzeige im Client:** Server-Befehl (`CHAT_TYPE_COMMAND`, kein neues Paket) `BonusInfo <exp> <gold> <drop> <events>`; `<events>` = `-` oder `<rate>:<quelle>:<wert>:<restsekunden>` durch Komma getrennt (rate `exp|gold|drop|goldamt|gold10`, quelle `all|empire|guild|char|flag`, wert in Prozent mit Vorzeichen, Restsekunden 0 = kein Ende bekannt; höchstens 8 Einträge, < 300 Zeichen). Gesendet bei `ENTERGAME` (auch nach jedem Kartenwechsel), bei jeder priv-Änderung (`GiveEmpirePriv`/`GiveGuildPriv`: alle Spieler des Kerns, `GiveCharacterPriv`: nur dieser Spieler; Ablauf kommt vom `db` als Wert 0) und bei Änderung von `mob_exp`/`mob_item`/`mob_gold`/`mob_gold_pct` (+ `_buyer`). Gilden-Ein-/Austritt aktualisiert erst beim nächsten Kartenwechsel. Client: `cl:assets/root/game.py` (`__BonusInfo`), `cl:assets/root/uiaffectshower.py` (`BonusInfoImage`).
**`/state`:** Zeile `MALL:` zeigt `ITEM`/`GOLD` als Prozent (vorher `ITEMx`/`GOLDx` mit Wert/10), neue Zeile `RATES: EXP n% (base +b%) GOLD … DROP …` = Summe oben für den Zielspieler.

### 4.11 Wochenend-Events (seit `[F-08]`)

**Code:** `src/game/weekend_schedule.h/.cpp` (Zeitplan, Parser, deutsche Zeit ohne Spielabhängigkeiten – einzeln testbar), `src/game/weekend_event.h/.cpp` (Konfiguration, Phasenwechsel, Ankündigung, Anzeige, Drop-Regel, GM-Befehl). Aufrufe: `config.cpp` (Schlüssel aus `game.txt` und `CONFIG`), `main.cpp` (`WeekendEvent_Init` nach `config_init`, `WeekendEvent_Update` einmal je Sekunde im `heartbeat`, nicht im Auth-Kern), `item_manager.cpp` (`CreateDropItem` → `CreateDropItemRoll` × Würfe), `base_bonus.cpp` (`BonusInfo`), `cmd.cpp`/`cmd_gm.cpp` (`/weekend`).

**Standard (Projektinhaber 25.12.2026):** Fr, Sa, So nach deutscher Zeit 18–20 Uhr doppelter Drop von Feldbossen, 20–22 Uhr von Dungeon-Endbossen, 22–24 Uhr von Metinsteinen auf Farm-Maps; kein EXP-/Yang-Bonus.

| Schlüssel | Standard | Bedeutung |
|---|---|---|
| `WEEKEND_EVENTS` | `1` | an/aus |
| `WEEKEND_DAYS` | `fri sat sun` | Wochentage (`mon`…`sun` oder `mo`…`so`) |
| `WEEKEND_PHASES` | `18:00-20:00 fieldboss, 20:00-22:00 dungeonboss, 22:00-24:00 metin` | Tagesphasen `HH:MM-HH:MM typ`, Ende bis `24:00`, ohne Überschneidung |
| `WEEKEND_TIMEZONE` | `berlin` | `berlin` (MEZ/MESZ nach EU-Regel, unabhängig vom Rechner), `local`, `utc` |
| `WEEKEND_DROP_MULT` | `2` | Drop-Würfe je Kill in der Phase (1–10) |
| `WEEKEND_FIELDBOSS_MAP_INDICES` | `1 3 21 23 41 43 61 62 63 64 65 67 68 70 301 302 303 304` | Karten für `fieldboss` |
| `WEEKEND_FARM_MAP_INDICES` | `1 3 21 23 41 43 61 62 63 64 67 68 70 301 302 303 304` | Karten für `metin` |
| `WEEKEND_DUNGEON_BOSS_VNUMS` | `1093 2598 2493 2092 6091 6191` | Mobs für `dungeonboss` |

Eingetragen in `srv:share/conf/game.txt`; `CONFIG` je Kern überschreibt; fehlende Zeile = Standard. Geprüft beim Start, Fehler → Funktion auf dem Kern aus + `syserr` (`WEEKEND_EVENT: Konfiguration ungueltig …`), Erfolg → `syslog` `WEEKEND_EVENT: on days=… phases=…`, `stderr` `WEEKEND_EVENTS: on (mult n)`. Kein Neuladen zur Laufzeit.

**Regeln** (`WeekendEvent_GetDropRolls`): `fieldboss` = `IsMonster()` und Rang ≥ `BOSS` (BOSS/KING), nicht in der Endboss-Liste, Karte in der Feldboss-Liste; `dungeonboss` = Vnum in der Liste (jede Karte); `metin` = `IsStone()` und Karte in der Farm-Liste. Dungeon-Instanzen (Index ≥ 10000) stehen nie in den Kartenlisten. Treffer → `WEEKEND_DROP_MULT` unabhängige komplette Item-Würfe (`CreateDropItemRoll`: Rang-Drops, `drop_item_group`, `mob_drop_item`, Stufen-/Handschuh-Gruppe, `etc_drop_item`, Metin-Stein-Drop, Pferdebuch, Spezial-Drops); Yang, Lotto, Geld-Log einmal. `syslog` `WEEKEND_DROP: …` je betroffenem Kill.

**Ankündigung/Anzeige:** Phasenwechsel → `SendNotice` an die Spieler des eigenen Kerns (alle Kerne schalten über dieselbe Uhrzeit gleichzeitig, kein P2P) + `BaseBonus_BroadcastInfo`. `BonusInfo`-Eintrag `wkdrop:<fieldboss|dungeonboss|metin>:<(mult−1)·100>:<restsekunden>`. Texte `LC_TEXT` (`srv:share/locale/english/locale_string.txt`).

**GM-Befehl** `/weekend` (GOD): `status` · `start <typ> [minuten]` (Standard 60, 1–1440) · `stop` (aus bis `auto`/Neustart) · `auto`. Nur auf dem eigenen Kern, nach Neustart wieder Zeitplan.

### 4.12 EXP-Werte und Maximalstufe (seit `[F-07b]`)

**Maximalstufe:** `PLAYER_MAX_LEVEL: 115` in `srv:share/conf/game.txt` (Entscheidung Projektinhaber 28.12.2026 „max level 115, nicht 120“, vorher 120 vom 25.12.2026; ohne Zeile Code-Standard 99, `src/game/config.cpp`; Obergrenze `PLAYER_MAX_LEVEL_CONST` = 120 in `src/common/length.h`). Auf der Maximalstufe gibt es keine EXP mehr (`PointChange(POINT_EXP)` kehrt sofort zurück), `/level` begrenzt auf `PLAYER_MAX_LEVEL` (jetzt 115; Code-Obergrenze 120, Anheben bis 120 ohne Umbau nur über `game.txt`). Alle stufenabhängigen Tabellen haben 121 Einträge (`exp_table_common`, `party_exp_distribute_table`, `aiExpLossPercents`).

**Wertebereich:** EXP und NEXT_EXP sind **uint32** (0 … 4.294.967.295) – `CHARACTER::GetExp/GetNextExp` (`DWORD`), `TPlayerTable.exp`, DB-Spalte `player.exp int(10) unsigned`. Die EXP-Tabelle braucht ab Stufe 100 mehr als `INT32_MAX` (99: 2.050.000.000, 100: 2.150.000.000 … 120: 2.500.000.000). Ein Tabellenwert über `UINT32_MAX` bricht den Build ab (Narrowing in der Initialisierung, `src/game/constants.cpp`) – dann müssten Paket, DB und Client auf 64 Bit erweitert werden.

**Übertragung an den Client (Paketformat unverändert):** `GC::PLAYER_POINTS` (1.024 Byte, `int32_t points[255]`) und `GC::PLAYER_POINT_CHANGE` (17 Byte, `int32_t amount, value`) tragen EXP/NEXT_EXP als **uint32-Bitmuster** im `int32`-Feld (`CHARACTER::PointsPacket`, `PointChange`). Der Client liest beide Werte vorzeichenlos: `cl:assets/root/uitaskbar.py` (EXP-Leiste), `uicharacter.py` (EXP/Rest), `uiguild.py` (Gilden-EXP-Spende) über `unsigned32(n) = n & 0xFFFFFFFF`. Alte und neue Clients zeigen daher dasselbe; kein Client-Update nötig.

**Rechnungen in 64 Bit** (`[F-07b]`): `PointChange(POINT_EXP)` (Summe `exp + amount`, Stufenaufstieg mit Rest), `quest::PC::Reward` (EXP-Belohnung aus `pc.give_exp`/`give_exp_perc`), `DeathPenalty` (`NextExp × Prozent`), Lua `pc.give_exp2/give_exp/give_exp_perc` (Zahl begrenzt statt `(DWORD)`-Umwandlung), GM `/set <name> exp <n>` (auf `int` begrenzt). Ein einzelner EXP-Zuwachs ist weiter `int` (≤ 2.147.483.647; Monster-EXP zusätzlich ≤ `NextExp/10`).

**EXP-Balancing – wo die Werte liegen** (`[F-07]` Variante A, 25.12.2026): Stufen-EXP nur in `src/game/constants.cpp` `exp_table_common` (Locale `english`, kein Konfig-Wert → Änderung braucht neue `game`-Programme; Stufe 78–98 seit `[F-07]` geometrisch geglättet). Monster-EXP in `srv:share/conf/mob_proto.txt` Spalte `EXP` (`db` liest beim Start, spiegelt nach `player.mob_proto`, schickt an `game`; `srv:sql/player.sql` enthält nur einen alten Datenstand, der beim Start überschrieben wird). Die Client-Protos (`cl:assets/locale/locale/*/mob_proto`) haben auch eine EXP-Spalte, der Client wertet sie nicht aus – kein Abgleich nötig. Globale Raten: `BONUS_EXP_PCT` (`[2a-21]`, 4.10). Analyse, Rechenmodell und Vorher/Nachher: `srv:Documents/balancing/f07_exp_analyse.md` (Kap. 11), `f07_calc.py`.


### 4.13 Mehrsprachigkeit je Spieler (seit `[F-04a]`)

**Konfiguration** (`game.txt`, je Kern per `CONFIG` überschreibbar): `LOCALE_LANGUAGES: en de` (geladene Sprachen), `LOCALE_DEFAULT_LANGUAGE: en` (Clients ohne Sprachangabe, Texte ohne Empfängerbezug). `en` = Datei der Locale-Einstellung (`locale/english/locale_string.txt`), jede andere Sprache `locale/english/locale_string_<xx>.txt`. Ohne `LOCALE_LANGUAGES` nur die Standardsprache (wie vor `[F-04a]`). Beim Laden werden Einträge verworfen, deren Platzhalter nicht zum Schlüssel passen (`syserr` „LOCALE_PLACEHOLDER“) – Prüfwerkzeug `srv:Documents/uebersetzung/check_placeholders.py --locale-string`.

**Sprache des Spielers:** Der Client hängt an `CG::LOGIN2` 8 Byte (`TPacketCGLogin2Language`, Code aus `config/locale.cfg`) an; registriert bleibt die Mindestlänge 39, alte Clients → Standardsprache. Gespeichert je Verbindung (`DESC::GetLanguage`, `CHARACTER::GetLanguage`), jeder Kern bekommt sie beim Kernwechsel mit dem nächsten `LOGIN2`.

**Auflösung:** Rückfall Spielersprache → Englisch → Schlüssel (`@0949…`). `LC_TEXT` liefert die „aktuelle“ Sprache: `locale_text::ScopedLanguage` um jedes Client-Paket (Absender, `input.cpp`) und jede DB-Antwort für eine Verbindung (`input_db.cpp`), sonst Standardsprache. Jeder `LC_TEXT`-Zeiger ist registriert; `CHARACTER::ChatPacket`/`ChatPacketV` übersetzt ein `LC_TEXT`-Format bzw. das Argument von `"%s"` in die Sprache des Empfängers.

**Viele Empfänger:** Mehrsprachen-Text `ESC "ML"` + je Sprache `0x1F <code> 0x1D <text>` (`locale_text::BuildAll`, `AllLanguages`, Makro `LC_TEXT_ALL(fmt, …)` – übersetzt auch Argumente, die `LC_TEXT`-Zeiger sind); `ChatPacket` wählt die Fassung (`Select`). `BroadcastNotice` schickt `LC_TEXT`-Texte so über `GG::NOTICE`; `CInputP2P::Notice` nimmt Mehrsprachen-Texte bis 4 KB an. Für neue Notices mit Argumenten `LC_TEXT_ALL` statt `snprintf(LC_TEXT(..))` verwenden.

**Quest-Texte (seit `[F-04b]`, `src/game/quest_language.cpp/.h`):** ein Lua-Zustand; `translate.lua` = `en` und Rückfall, für jede weitere Sprache `translate_<xx>.lua` daneben (Untertabellen fallen per `__index` auf Englisch zurück), `quest/locale.lua` je Sprache. Die Globalen `gameforge` und `locale` sind Stellvertreter: `__index` liefert die Tabelle der Textsprache = erzwungene Sprache (`lang::ScopedTextLanguage`) > Sprache von `CQuestManager::GetCurrentCharacterPtr()` (also auch nach `pc.select`/`begin_other_pc_block`) > `locale_text::GetCurrentLanguage()`. `RunState` setzt `ScopedLanguage` der Textsprache (LC_TEXT in Quest-Timern/Login-Ereignissen). Texte an viele Spieler (`notice_all`, `notice_in_map`, `say_in_map`, `d.notice`, `d.say_diff_by_item_group`, `party.chat/syschat`, `notice_multiline` über `multilang_lines`, Monster-Sprüche) werden per `lang::ToMulti` zum Mehrsprachen-Text, wenn sie genau ein `gameforge`/`locale`-Text sind oder das Ergebnis eines der letzten 32 `string.format`-Aufrufe mit solchem Format (Argumente, die bekannte Texte sind, werden mit übersetzt); andere Texte (z. B. per `..` verkettet) bleiben unverändert. Leere Fassung eines Mehrsprachen-Texts sendet `ChatPacketV` nicht. Mit nur einer Sprache: keine Stellvertreter, `string.format` unverändert (Verhalten wie vorher). Start-Log `QUEST_LANGUAGE: …` (Texte je Sprache, Speicher). Einzelheiten `srv:Documents/uebersetzung/f04b_quest_texte.md`.

**Nicht abgedeckt** (`[F-04c]`–`[F-04e]`): Item-/Mob-Namen in Server- und Quest-Texten (nur Englisch), weitere Sprachen, OX-Quiz, im Kontext eines Spielers in Puffer formatierte Texte an andere Empfänger, gespeicherte Texte (Gildenrang-Namen, Pferdename), mit `..` verkettete Quest-Ansagen. Einzelheiten `srv:Documents/uebersetzung/f04a_mehrsprachigkeit.md`, `f04b_quest_texte.md`.

### 4.14 Passwortprüfung der Auth (seit `[F-05a]`)

**Ablauf:** `CInputAuth::Login` (`input_auth.cpp`) → `SELECT password,social_id,id,status,… FROM account WHERE login='…'` (kein Passwort im SQL) → `DBManager::AnalyzeReturnQuery` (`QID_AUTH_LOGIN`, `db.cpp`) legt einen `SAuthPasswordJob` an (gespeicherter Hash, Passwort aus dem Login-Paket, Kontodaten) → `authpw::Submit` → Worker-Thread prüft (`common/password_hash.h`) und berechnet bei Bedarf den neuen Hash → Ergebnis-Warteschlange, Wecken über den Weck-Socket (`thecore_wakeup_signal`, wie SQL-Ergebnisse seit `[5c-13]`; ohne Weck-Socket am nächsten Puls) → `DBManager::Process` → `FinishAuthLogin` (Hauptthread): falsches Passwort → `WRONGPWD` + Fehlversuch (`[2d-10]`), sonst wie bisher `NOTAVAIL`/`ALREADY`/Status/`BLKLOGIN` und Login. Die Verbindung wird über den Login-Schlüssel gesucht; ist der Client während der Prüfung gegangen, zählt ein Fehlversuch trotzdem und ein Hash wird trotzdem umgestellt. Während der Prüfung bleibt die Verbindung „Login offen“ (`DESC::IsLoginPending`, kein zweiter Versuch).

**Formate in `account.password`:** `$argon2id$v=19$m=…,t=…,p=1$…` (libsodium `crypto_pwhash_str`, Prüfung `crypto_pwhash_str_verify`; gleiches Format wie PHP `password_hash(…, PASSWORD_ARGON2ID)`), `$argon2i$…` (wird geprüft und umgestellt), Altformat `*` + 40 Hex = MySQL-`PASSWORD()` (`*`+HEX(SHA1(SHA1(pw))), lokal mit eigener SHA-1 nachgerechnet, Vergleich `sodium_memcmp`). Leer/unbekannt → Login abgelehnt + `syserr`. **Upgrade-on-Login:** Altformat, Argon2i und Argon2id mit anderen Parametern (`crypto_pwhash_str_needs_rehash`) → neuer Argon2id-Hash, `UPDATE account SET password='<neu>' WHERE id=… AND password='<alt>'`. Beim Start prüft die Auth die Breite von `account.password` (`information_schema`); unter 127 Zeichen (vor `srv:sql/migration/f05a_account_password_argon2id.sql`) wird nichts umgestellt (`syserr`-Hinweis), Logins gehen weiter.

**Konfiguration** (`game.txt`, in `CONFIG` der Auth überschreibbar; Grenzen, außerhalb → Grenzwert + `syserr`): `AUTH_PASSWORD_OPSLIMIT` 2 (1–10) und `AUTH_PASSWORD_MEMLIMIT_MB` 64 (8–1024) = libsodium `INTERACTIVE`; `AUTH_PASSWORD_THREADS` 2 (1–16, nicht mehr als CPU-Kerne – sonst `syserr`-Hinweis); `AUTH_PASSWORD_QUEUE` 256 (1–4096, Aufträge gleichzeitig; voll → `FULL`, kein Fehlversuch); `AUTH_PASSWORD_PER_IP` 4 (0 = aus, bis 64; ausgenommen `CONNECT_LIMIT_EXEMPT_IP`/`PROXY_IP`; darüber `FULL`). Start-Log: `AUTH_PASSWORD: argon2id opslimit 2 memlimit 64 MiB, 2 thread(s) (peak memory 128 MiB), queue 256, per IP 4`. Speicher: je arbeitendem Thread `MEMLIMIT_MB`. Gemessen (2 Kerne): Prüfung ≈ 60–70 ms je Login, 2 Threads ≈ 30 Logins/s.

**Geheimnisse:** Passwort im Eingangspuffer, in der Paketkopie und im Auftrag wird nach Gebrauch mit `sodium_memzero` gelöscht, nicht mehr in `TAccountTable.passwd` der Auth abgelegt. SQL-Log-Zeilen von `CAsyncSQL` (Fehler, langsame Abfrage, `QUERY_FLUSH`, „not written“) zeigen Werte nach `password=` als `***`. Kein Passwort/Hash in `syslog`/`syserr` (nur Konto-ID und Format).

**Werkzeug `pwhash`** (`src/pwhash/main.cpp`): Hash bzw. fertige `INSERT`-/`UPDATE`-Zeile für neue Konten / neues Passwort, `--verify` zum Prüfen; Passwort nur ohne Echo von der Konsole oder aus stdin, nie als Argument; 1–16 Zeichen (der Client sendet höchstens 16, `PASSWD_MAX_LEN`). Bedienung `srv:sql/Readme.txt` Abschnitt 4, `db.md` Abschnitt 4.

**Nicht Teil von `[F-05a]`:** Registrierung im Client (`[F-05b]`, Kap. 4.15), Website (gleiches Hash-Format), Lager-Passwort (`player.safebox.password`; seit `[G-11]` HMAC-SHA-256 mit Pepper in `db`, `db.md` Abschnitt 4).

### 4.15 Registrierung im Client (seit `[F-05b]`)

**Pakete** (nur Auth; Header in `common/packet_headers.h`, Strukturen `game/packet_structs.h`, Client `Packet.h` gleich, Größen per `static_assert` auf beiden Seiten): `CG::ACCOUNT_REGISTER` `0x010D`, feste Länge **125** (`login[31]`, `passwd[17]`, `email[65]`, `language[8]`, Felder NUL-terminiert, sonst ungültig; längere Rahmen erlaubt wie bei anderen Paketen, kürzere → Verbindung zu). `GC::ACCOUNT_REGISTER_RESULT` `0x010E`, **9** Byte (`bResult`, `dwDeleteCode`). Ergebniscodes `EAccountRegisterResult`: 0 `OK` (angelegt, `UNCONF`), 1 `OK_NO_CONFIRM`, 2 `DISABLED`, 3 `INVALID_LOGIN`, 4 `INVALID_PASSWORD`, 5 `INVALID_EMAIL`, 6 `LOGIN_TAKEN`, 7 `EMAIL_TAKEN`, 8 `RATE_LIMIT`, 9 `BUSY`, 10 `ERROR` – kein Freitext (Texte im Client, `locale_game.txt` `REGISTER_*`). Registriert ist der Header nur im Handler-Verzeichnis von `CInputAuth` (`PHASE_AUTH`, also **nach dem Schlüsseltausch**, verschlüsselt); in `PHASE_HANDSHAKE` meldet `CInputHandshake` „does not handle packet“ und ignoriert es, die Kerne kennen den Header in ihrer Phase nicht. Alte Clients senden ihn nie; alte Server kennen ihn nicht (Client wartet dann bis zur Zeitgrenze, 30 s).

**Ablauf** (`game/account_register.cpp`; alles im Hauptthread außer dem Hashen): `HandleRequest` → je Verbindung **eine** Registrierung (zweite Anfrage oder Anfrage während eines Logins → Verbindung zu, `DESC::IsRegisterUsed`) → `REGISTER_ENABLE` → Rate-Limits (unten, inkl. Login-Sperre `[2d-10]` der Adresse) → Prüfung nach `common/account_rules.h` (Login 4–16 `a-z0-9`, klein; Passwort 8–16 druckbares ASCII mit Buchstabe + Ziffer, ohne Login-Namen; E-Mail trim + klein, Regeln `db.md` Abschnitt 4a) → Reservierung von Login und E-Mail gegen gleichzeitige Anfragen derselben Auth → `SELECT login, email FROM account WHERE login=… OR email=…` (`QID_REGISTER_CHECK`) → vergeben → Antwort; sonst Argon2id im Passwort-Worker (`authpw::Submit`, Job mit `bRegister`, gleiche Warteschlange/Grenzen wie der Login, Kap. 4.14) → `OnHashDone` (aus `DBManager::ProcessAuthPasswordResults`): Client noch da → `INSERT INTO account SET login=…, password='<argon2id>', email=…, social_id='<7 Ziffern zufällig>', status='UNCONF'|'OK', create_time=NOW()` (`QID_REGISTER_INSERT`) → Erfolg: bei `REGISTER_EMAIL_CONFIRM: 1` eine Zeile `account_mail_queue` (`type='verify'`, Adresse, Sprache aus dem Paket, falls in `LOCALE_LANGUAGES`, sonst Standardsprache), Antwort `OK` + Löschcode; Fehler 1062 (Name/Adresse inzwischen z. B. über die Website vergeben) → erneute Prüfung, Antwort `LOGIN_TAKEN`/`EMAIL_TAKEN`. Client vor dem Hash oder vor dem `INSERT` getrennt → **kein** Konto. Die Verbindung bleibt währenddessen „Login offen“ (`DESC::IsLoginPending`).

**Login:** Status `UNCONF` → nach richtigem Passwort `LoginFailure("UNCONF")` (`db.cpp` `FinishAuthLogin`; falsches Passwort weiter `WRONGPWD`, der Status wird nicht verraten); Client: „Bitte bestätige zuerst deine E-Mail-Adresse.“ Bei `REGISTER_EMAIL_CONFIRM: 0` dürfen `UNCONF`-Konten sich anmelden. Bestätigen: Website/Mailer (`db.md` Abschnitt 4a) oder von Hand `pwhash --confirm <login>` (`srv:sql/Readme.txt` Abschnitt 5).

**Konfiguration** (`game.txt`, in `CONFIG` der Auth überschreibbar; außerhalb der Grenzen → Grenzwert + `syserr`): `REGISTER_ENABLE` 1; `REGISTER_EMAIL_CONFIRM` 1; `REGISTER_IP_ATTEMPTS` 10 (Anfragen je Adresse im Fenster, alle Anfragen zählen, 0 = aus, bis 1000) und `REGISTER_IP_WINDOW` 600 s (10–86400); `REGISTER_IP_ACCOUNTS` 3 (neue Konten je Adresse in 24 h, 0 = aus); `REGISTER_GLOBAL_PER_MINUTE` 30 (gültige Anfragen, die die Datenbank erreichen, gesamt je Minute, 0 = aus). `CONNECT_LIMIT_EXEMPT_IP`/`PROXY_IP` sind von den Grenzen je Adresse ausgenommen (nicht von der globalen). Zähler nur im Speicher (nach einem Neustart der Auth leer). Start-Log: `ACCOUNT_REGISTER: enabled, e-mail confirmation required (new accounts UNCONF), per IP 10 request(s)/600 s and 3 account(s)/24 h, global 30/min`.

**Geheimnisse/Logs:** Passwort im Eingangspuffer, in der Reservierung und im Job mit `sodium_memzero` gelöscht; im SQL nur der Hash in der Form `password='…'` (Fehler-/Langsam-Zeilen zeigen `***`, Kap. 4.14). `syslog`: `ACCOUNT_REGISTER: <ip> login <name> -> <ERGEBNIS>` und `account <id> created (login …, status …)` – keine E-Mail-Adresse, kein Passwort/Hash. Bei Fehler 1062 steht in `syserr` die MariaDB-Meldung „Duplicate entry '<wert>'“ (kann eine Adresse enthalten, nur bei gleichzeitiger Anlage über die Website).

**Abwägung Auskunft:** „Name vergeben“/„E-Mail vergeben“ werden gemeldet (Benutzbarkeit; Begründung und Alternative `db.md` Abschnitt 4a). **Passwortlänge:** höchstens 16 Zeichen, weil der Login (`CG::LOGIN3`, `PASSWD_MAX_LEN`/Client `PASS_MAX_NUM`) nur 16 überträgt – längere Passwörter erfordern eine Protokolländerung in Client **und** Server (Login- und Registrierungspaket gemeinsam).

**Client** (`cl:assets/root/uiregister.py`, `cl:assets/uiscript/uiscript/registerwindow.py`, Knopf `RegisterButton` im Login-Fenster, `cl-src:src/UserInterface/AccountConnector.cpp` `ConnectForRegister`, Python `net.ConnectToAccountServerForRegister`): prüft dieselben Regeln vorab plus Passwort-Wiederholung, eigene Verbindung zur Auth der gewählten Region (erst nach der Serverwahl), Ergebnis über `OnRegisterResult(result, deleteCode)`; Erfolg füllt den Kontonamen im Login-Feld und zeigt den Löschcode einmal an.

### 4.16 Won – zweite Geldbörse (seit `[F-15]`)

**Daten:** `player.won int unsigned` (auch `player_deleted`, Archivliste `c_szPlayerArchiveColumns`) → `TPlayerTable.won` (`common/tables.h`) → `CHARACTER_POINT::won` (`GetWon`/`SetWon`). Grenzen `WON_MAX` 999.999 und Kurs `WON_YANG_RATE` 100.000.000 in `common/length.h` (Konstanten, Client kennt dieselben Werte). Yang bleibt < `GOLD_MAX`.

**Punkte:** `POINT_WON` = 138 (Server `game/char.h`, Client `Packet.h`); Punkte-Paket `points[138]`, Änderung per `PLAYER_POINT_CHANGE`; `PointChange(POINT_WON)` bucht nur, wenn das Ergebnis in 0..`WON_MAX` liegt (sonst `[OVERFLOW_WON]`). GM `/set <name> won <n>`.

**Umtausch:** Quest `won_exchange.quest` am Lagerverwalter 9005; Lua `pc.get_won()`, `pc.yang_to_won(n)`, `pc.won_to_yang(n)` (`game/questlua_pc.cpp`) prüfen und buchen in C++ (Ergebniscodes 0–5, Log `WON_FROM_YANG`/`WON_TO_YANG`, sofort speichern).

**Handel:** `ExchangeSub::CG::WON_ADD`/`GC::WON_ADD`/`GC::LESS_WON`; `CExchange::AddWon`, Grenzprüfung vor jeder Buchung in `Accept`, Log `EXCHANGE_WON_GIVE`/`_TAKE`.

**Privatladen:** `TShopItemTable.won_price` (CG `MYSHOP`), `packet_shop_item.won_price` (GC `SHOP`), `ShopSub::GC::NOT_ENOUGH_WON`; Prüfung beim Öffnen (`CHARACTER::OpenMyShop`) und Kauf (`CShop::Buy`: Käufer-Bestand, Verkäufer-Grenze, gleicher Steuersatz), Log `SHOP_WON_BUY`/`_SELL`. NPC-Läden und ShopEx immer `won_price = 0`; die ShopEx-„Zweitwährung“ (Gegenstand) ist davon unabhängig.

### 4.17 Inventar mit 4 Seiten (seit `[F-16]`)

**Felder** (`common/length.h` Z. 18–20, 87 ff., 151, 700/701; Client `GameType.h` Z. 39–143 mit denselben Werten): Inventar 0..179 (`INVENTORY_PAGE_COUNT` 4 × `INVENTORY_PAGE_SIZE` 45, je Seite 5×9), Ausrüstung `INVENTORY_MAX_NUM + WEAR_*` = 180..211, Drachenstein angelegt 212..223, Gürtel 224..239, `INVENTORY_AND_EQUIP_SLOT_MAX` 240. Reserve für weitere Drachenstein-Decks = 0. **Regel:** alle Felder < 255 (`static_assert`), weil Schnellleiste (`TQuickslot.pos`, `player.quickslot`), `bItemGrid` (Feld + 1) und einige Parameter BYTE sind.

**Seiten:** Gegenstände reichen nie über eine Seite (`CHARACTER::IsEmptyItemGrid`: Seite = Feld / `INVENTORY_PAGE_SIZE`); `CExchange::CheckSpace` prüft mit einer 5×9-Fläche je Seite in der Reihenfolge von `GetEmptyInventory`.

**DB:** angelegte Gegenstände `window EQUIPMENT`, `pos` = WEAR-Index (unabhängig von `INVENTORY_MAX_NUM`); Inventar und Gürtel `window INVENTORY`, `pos` = Feld. Pflicht-Migrationen (seit `[R2-07]`): `schema_migration` in `player` und `account`, Namensliste `common/schema_migrations.h`; `db` startet nur mit allen Einträgen für `player` (`CClientManager::CheckSchemaMigrations`, `db/ClientManager.cpp`), die Auth nur mit allen für `account` (`DBManager::CheckSchemaMigrations`, `game/db.cpp`, Aufruf `game/config.cpp`). Übersicht und Ablauf: `srv:sql/migration/README.md`, `db.md` Abschnitt 5a.

### 4.18 Handelsfenster (seit `[F-18]`)

Raster je Seite `EXCHANGE_GRID_WIDTH` 4 × `EXCHANGE_GRID_HEIGHT` 6 = `EXCHANGE_ITEM_MAX_NUM` 24 Felder (`game/exchange.h`; Client `PythonExchange.h` und `uiscript/exchangedialog.py` gleiche Werte). `CExchange` hält je Platz Item-ID (`[F-03b]`), Inventarfeld, Größe und Rasterfeld; `AddItem` prüft Rasterfeld < 24 und freien Platz im `CGrid` (Gegenstände 1 breit, 1–3 hoch); Abschluss: `Check` → `CheckSpace` (`[F-16]`, je Inventarseite) → Gold-/Won-Grenzen → `Done` → `SaveAndFlushTrade` (`[F-03]`). Pakete: `CG EXCHANGE` `arg2` = Rasterfeld (BYTE), `GC EXCHANGE` `ITEM_ADD` mit Rasterfeld in `arg2.cell`.

### 4.19 Laufzeittests und CI (seit `[R2-15]`)

`tests/` (Anleitung `tests/README.md`): `run.sh` → `run.py` führt Gruppen aus; jede Gruppe stellt den Ausgangszustand der Wegwerf-DB her (`harness/fixture.sh`), startet `db`, Auth und 1–3 Kerne aus `$M2T_WORK/rt` (aufgebaut von `harness/runtime.py` aus dem Build-Ordner und `m2dev-server/share`, `conf` als Kopie mit erzeugten SQL-/Admin-Werten), lässt die Suiten laufen (`suites/`, Python-Testclient `client/m2client.py` mit XChaCha20-Strom, Paket-Layout aus den Headern), stoppt mit SIGTERM und wertet die ASan/UBSan/LSan-Berichte aus (`harness/check_san.py`, `lsan.supp`). Zugangsdaten nur in `$M2T_WORK/secrets` (zufällig, 0600). NETGUARD zählt je Quell-IP – jede Suite nutzt eine eigene Adresse aus `127.0.1.0/24`. `packets/compare_sizes.py` vergleicht die Paketgrößen mit `m2dev-client-src`. CI-Job `linux-asan` (ubuntu-24.04, clang, Debug + `-fsanitize=address,undefined`, MariaDB 11.8 als Service-Container) baut, prüft Paketgrößen und führt `run.sh --setup ci` aus (Stand `[B4-09]`: ganzer Job rund 40 min, Zeitlimit 55 min).

### 4.20 Gildenkriege absagen (GM; Notfall-Absage seit `[B4-07]`)

Zustände in der `db` (`CGuildManager`): Erklärung (`m_DeclareMap`) → reserviert (`m_map_kWarReserve`, `bStarted` = false) → wartend (`m_pqWaitStart`) → laufend (`m_WarMap`).

**Dauern (seit `[B4-09]`):**

| Phase | `db`-Funktion | Wert | Einstellbar |
|---|---|---|---|
| reserviert = Wettfenster | `GetGuildWarReserveSeconds` | **30 s**; Locales aus `isEurope()` ohne Schlüssel 180 s (wie vorher) | `share/conf/db.txt` `GUILD_WAR_RESERVE_SECONDS = 30` (5..3600, gilt dann für alle Locales; außerhalb → `syserr`, Standard). Startzeile `GUILD_WAR_RESERVE_SECONDS: <n>` |
| wartend | `GetGuildWarWaitStartDuration` | 5 s; `isEurope()` 60 s (unverändert) | nein |

`isEurope()` = `germany france italy spain uk turkey poland portugal greek`, verglichen mit `g_stLocale` der `db` (aus `db.txt` `LOCALE`, danach von `common.locale` `LOCALE` überschrieben; `english` → `latin1`). Die Spalte `guild_war_reservation.time` ist das Ende der Reservierung (Anlagezeit + dieselbe Dauer); ein `db`-Neustart davor lädt die Reservierung, danach werden nur die Wetten erstattet (`BootReserveWar` → `Draw`, der Kriegspreis nicht; er ist heute 0).

| Befehl | Rang | Wirkung |
|---|---|---|
| `/gwcancel <id1> <id2>` | `LOW_WIZARD` | unverändert: Erklärung bzw. laufender Krieg; **nicht** reserviert/wartend |
| `/gwstop <id1> <id2>` | `LOW_WIZARD` | unverändert: laufenden Krieg beenden |
| `/gwforcecancel <id1> <id2> <Grund>` | `IMPLEMENTOR` (`cmd_info` und `share/conf/CMD`) | Vorschau: Kriegsnummer, Zustand, Gilden, Anzahl/Summe der Wetten, Kriegspreis. Ändert nichts |
| `/gwforcecancel <id1> <id2> confirm` | `IMPLEMENTOR` | derselbe GM, derselbe Krieg, innerhalb 60 s nach der Vorschau: absagen und erstatten |

Nur **für den Notfall**; keine abgekürzte Eingabe. Grund höchstens 96 Byte. Gilden-ID: `/gstate <Gildenname>`.
Ablauf: Kern → `GD::GUILD_WAR_FORCE_CANCEL` (`TPacketGDGuildWarForceCancel`) → `db` `CGuildManager::ForceCancelWar` → `DG::GUILD_WAR_FORCE_CANCEL` (Ergebnis an den Kern des GM, eine ausgeführte Absage an alle Kerne). Ausführen: aus `m_pqWaitStart` und `m_map_kWarReserve` entfernen, `CGuildWarReserve::Draw` (Einsätze per `item_award`, Zeile `started=1, winner=0`), Kriegspreis je Gilde zurück (`DepositMoney`). Kerne: Reservierung und Kriegszustand entfernen (`CGuild::EndWar`, beendet auch eine schon angelegte Kriegskarte), Meldung an beide Meister und alle Spieler (vorhandene Texte). Sind die Wetten nicht lesbar, wird nichts geändert.
Protokoll: `db`-`syserr` `GuildWar: FORCE CANCEL by GM …`, Kern-`syserr`, Tabelle `log.command_log` (`gwforcecancel DONE war=… reason=…`); Vorschau im `db`-`syslog`.

---

## 5. Hotspots

Kurzfassung – alle Punkte mit Fundstelle in `Documents/TODO.md`.

| Bereich | Wichtigste Punkte |
|---|---|
| Dead Code | ~~nie definierte Schalter `M2_USE_POOL`, `DEBUG_ALLOC`, `USE_STACKTRACE`, `TW1X1_TEST`, `LIBPOLY_STANDALONE`~~ entfernt in 1a; 111 unreferenzierte Funktionen entfernt in 1b; verwaiste Header, 42 ungeladene Kartenordner, Backup-/Altdateien entfernt in 1c; 41 Test-/Alt-Quests und 22 tote Lua-Funktionen entfernt in 1d; 12 ungenutzte Tabellen und 9 Spalten entfernt in 1e; `USE_DEBUG_PTR`, unreferenzierte Funktionen/Strukturen und 7 Quelldateien (`CStmt`, `Tellwait`, `CBase`/`CSymbol`) entfernt in Run2 B7 |
| Crashs/Bugs | keine Mindestgröße je Paket → Lesen über Paketende `[2a-01]`; `argv[optind]` ohne Prüfung `[2a-02]` |
| Protokoll | `GC::VIEW_EQUIP` (Server 1.224 / Client 426 Byte) `[2b-03]` und `GC::PLAYER_CREATE_FAILURE` (13 statt 5 Byte, u. a. bei ungültigem Namen) `[2b-04]` brechen den Empfangsstrom des Clients; `CG::STATE_CHECKER` falsch registriert `[2d-06]` |
| DDoS/Sicherheit | ~~P2P-Port ohne Absender-Prüfung `[2d-02]`, kein Limit je IP/Paket-Rate `[2d-01]`/`[2d-03]`, offene Frames `[2d-08]`, Admin-Schnittstelle offen/Standardpasswort `[2d-07]`~~ behoben in 2d (Kap. 4.7); ~~Admin-Zeilen unverschlüsselt, `DELETE_AWARDID` nur per IP `[2d-12]`~~ eigener Admin-Port nur `127.0.0.1` mit Passwortpflicht (`[2d-12]`, Kap. 4.7); offen: P2P nur adressbasiert `[2d-13]`, Klartext-Zugangsdaten setzen `[2d-05]` (Projektinhaber); Passwort-Hash MySQL-`PASSWORD()` `[3b-03]` |
| Leaks | ~~wachsende Tabellen/Ereignisse je Login, Spam-Liste alle 10 min, `/reload q` mit offenem Dialog~~ behoben in 4a (`[4a-07]`–`[4a-16]`); Exit-Rest beim Beenden nur noch ~13 KB je Kern; `/reload p` `[4a-17]` behoben in `[F-12a]` |
| Start/Performance | Text-Protos bei jedem DB-Start `[5b-01]`; Single-Thread-Loop, Windows `select` mit 64 Sockets `[5b-02]`; gemessen in 5a: Puls-gebundene Netzwerkschleife `[5c-05]` (**behoben in 5c**), Log-Menge beim Start `[5b-03]`, Karten-/Drop-/Quest-Laden `[5b-04]`–`[5b-07]` (5b); offen: SQL-Ergebnisse am Puls `[5c-13]`, Log-Schreiblast InnoDB `[5c-14]` |
| Last (seit `[F-12d]`) | Release 63,6 min mit 250 Clients: RSS je Kern +1,7…3,1 MB/h (Caches/Monster-Zustände, begrenzt), `event.queue_size`, SQL-Warteschlangen, fds, Threads konstant, Puls-Verzug p95 = 1; 500 Clients gleichzeitig ohne Fehler (Grenze war die Client-Simulation). Abstürze `[2a-20]` (`/costume`), `[2a-23]` (`/weaken` nach `GC::WARP`) und UB `[2a-22]` behoben; Hinweise `/reload` `[5c-15]` |

---

## 6. Abgleich mit dem Client

Stand Client: `m2dev-client-src@ki` / `m2dev-client@ki` (12.12.2026). Vollständige Prüfung und Methode: `AUDIT.md` Kap. 2.

| Thema | Server | Client (`ki`) | Bewertung |
|---|---|---|---|
| C++-Standard | **C++23, C23** (seit 3a; seit 3b ohne C17-Ausnahme) | **C++23, C23** (`/std:clatest`) | **gleich** `[3a-04]` |
| Compiler | clang 23 (FreeBSD-CI), clang 18/20 (Linux-Test), MSVC 19.52 / v145 (Windows-CI) | MSVC 19.52 (VS 2026, v145), x64 | Windows-Linie gleich |
| libsodium | 1.0.23 (seit 24.12.2026) | 1.0.23 | **gleich** `[3b-11]`; `SecureCipher`-Wire-Format unverändert |
| LZO | minilzo 2.10 (eingebettet) | LZO 2.10 (vendor) | gleiche Version, `lzo1x_1`-Ausgabe byteweise gleich `[3b-08]` |
| Paket-IDs CG/GC | 71 / 114 (seit `[F-05b]`) | 71 / 114 | **identisch** (Name + Wert) |
| Paket-Strukturgrößen | – | – | 144 von 148 zugeordneten Paketen gleich; Abweichungen `VIEW_EQUIP` `[2b-03]`, `PLAYER_CREATE_FAILURE` `[2b-04]`, `STATE_CHECKER` `[2d-06]`, `GUILD` (Unterpakete, ok) |
| Längen-Konstanten | `WEAR_MAX_NUM = 32` | `WEAR_MAX_NUM = 11` | Ursache von `[2b-03]`; übrige 18 gemeinsame Konstanten gleich |
| Rahmung | `[header:2][length:2]`, `pack(1)` | gleich | gleich |
| Verbindungs-Krypto | `game/SecureCipher.*` | `EterBase/SecureCipher.*` | gleiche Logik und Nonce-Richtungen |
| Skriptsprache | Lua 5.5.1 (Quests, seit 3c) | Python 3.14.11 (UI), kein Lua | unabhängig – der Client enthält kein Lua, kein Abgleich nötig |
| Kompression Assets | – | zstd 1.6.0 | nur Client |
| Logging | spdlog 1.17.0 | eigenes Logging | – |
| Bilder | stb_image 2.34 / stb_image_write 1.19 | gleich (`extern/include`) | **gleich** (gemeinsam aktualisiert 23.12.2026, `[3b-09]`); Gildensymbol-Prüfung `GuildSymbolCheck.h` (JPEG/PNG/TGA) in beiden gleich (`[2d-c2]`) |
| Kartendaten | `server_attr` | `attr.atr` | 66 aktive Karten; t1, Skipia 1/2, Feld-Dungeon auf Client-Seite angeglichen (`cl:[2b-03]`, `cl:[2b-04]`, `cl:[2c-05]`); Karte 101 ohne Client-Daten `[2c-01]` |
| Monster-Modelle | `mob_proto.txt` (1.338 Vnums) | `npclist.txt` + Modellordner | Client-seitig bereinigt (`cl:[1c-10]`) |
| Proto-Dateien | `share/conf/*_proto.txt` | binär via `DumpProto` in `assets/locale/locale/<xx>/` | müssen nach Server-Änderungen neu erzeugt werden |
| Bonus-Anzeige (`[2a-21]`) | Server-Befehl `BonusInfo` (`base_bonus.cpp`) | `game.py` `__BonusInfo`, `uiaffectshower.py` `BonusInfoImage` | Text über `CHAT_TYPE_COMMAND`, keine Paketänderung; alter Client: `Unknown Server Command` in `syserr.txt`, sonst ohne Folgen |
| Wochenend-Event-Anzeige (`[F-08]`) | `BonusInfo`-Eintrag `wkdrop:<typ>:<prozent>:<rest>` (`weekend_event.cpp`) | `uiaffectshower.py` `_BonusWeekendLine`, Texte `BONUS_WEEKEND_*` | alter Client (`[2a-21]`) zeigt den Eintrag roh („fieldboss: wkdrop +100%“), keine Fehler |
| Registrierung (`[F-05b]`) | `CG::ACCOUNT_REGISTER` (125 Byte) / `GC::ACCOUNT_REGISTER_RESULT` (9 Byte), nur Auth nach dem Schlüsseltausch, Kap. 4.15 | `Packet.h` `TPacketCGAccountRegister`/`TPacketGCAccountRegisterResult`, `CAccountConnector::ConnectForRegister`, `uiregister.py` | gleich (beidseitig `static_assert`); Login-Fehler `UNCONF` → `LOGIN_FAILURE_UNCONFIRMED` (alter Client: „unbekannter Fehler UNCONF“) |
| Sprache des Spielers (`[F-04a]`) | `CG::LOGIN2` + 8 Byte `TPacketCGLogin2Language` (Mindestlänge 39 bleibt registriert), `LOCALE_LANGUAGES` | `Packet.h` `TPacketCGLogin2WithLanguage` (47 Byte, `SendLoginPacketNew`), Code aus `config/locale.cfg`; Sprachwahl im Login-Fenster mit Neustart (`app.RestartClient`) | beidseitig abwärtskompatibel (alter Client → Standardsprache, alter Server ignoriert den Anhang) |

**Client-Schnittstellen (Fundstellen):** Paket-IDs `cl-src:src/UserInterface/Packet.h` (+ `EterLib/ControlPackets.h`), Empfangstabellen `cl-src:src/UserInterface/PythonNetworkStream.cpp` (`h[GC::…]`), Rahmung/Dispatch `PythonNetworkStream.cpp` (`DispatchPacket`), Verschlüsselung `cl-src:src/EterBase/SecureCipher.*`, LZO `cl-src:src/EterBase/lzo.cpp`, Server-Adressen `cl:assets/root/serverinfo.py`, Karten `cl:assets/root/atlasinfo.txt`.
