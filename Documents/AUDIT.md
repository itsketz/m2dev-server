# AUDIT – Technischer Audit-Bericht Server (Schritt 0a)

> Liegt inhaltsgleich in `itsketz/m2dev-server-src` und `itsketz/m2dev-server` unter `Documents/AUDIT.md` (Branch `ki`).
> Stand: 12.12.2026 · Basis `m2dev-server-src@ff37302`, `m2dev-server@baece27` (= `main`; auf `ki` bisher nur `Documents/`).
> Client-Referenz: `m2dev-client-src@ki` (`f573753`), `m2dev-client@ki` – inkl. deren `Documents/STRUKTUR.md`, `DONE.md`, `TODO.md`.
> Rolle: Lead System Architect & Security Auditor · Modell: Claude Opus 5.5.
> Kürzel: `src:` = `m2dev-server-src`, `srv:` = `m2dev-server`, `cl-src:`/`cl:` = Client-Repos. IDs `[xx-nn]` verweisen auf `Documents/TODO.md`.

---

## 1. Technischer Ist-Zustand

### 1.1 Build & Toolchain
| Punkt | Server | Nachweis |
|---|---|---|
| Build-System | CMake ≥ 3.15, Ausgabe `build/bin` (`game`, `db`, `qc`) | `src:CMakeLists.txt` |
| Sprachstandard | **C++20, C17** (REQUIRED) | `src:CMakeLists.txt` Z. 4–6 |
| Zielplattformen | FreeBSD (Hauptziel, `kqueue`), Windows (MSVC, `select`); Linux laut README „nicht voll unterstützt“ | README, `src:src/libthecore/fdwatch.cpp` |
| Verifizierter Build | **Linux, clang 18 + Ninja, RelWithDebInfo: 458/458 Schritte, 0 Fehler** (12.12.2026 erneut geprüft: aktuell) | `/home/claude/build/server` (außerhalb des Repos) |
| Warnungen | 370, alle in Vendor-Code; eigener Code 0 – **aber `-Wall` ist nicht aktiv** | DONE 0b (11.12.2026) |
| CI | GitHub Actions, FreeBSD-VM, **nur Push auf `main`**, kein `workflow_dispatch` | `src:.github/workflows/main.yml` |
| Code-Umfang | ~156k Zeilen `.cpp/.h` unter `src/` (davon `game` ~133k) | `wc -l` |

### 1.2 Bibliotheken
| Bibliothek | Server (eingebettet) | Neueste stabile Version (12.12.2026) | Client (`ki`) |
|---|---|---|---|
| libsodium | 1.0.20 | 1.0.22 | **1.0.22** |
| LZO | minilzo 2.10 (`src/game`) | 2.10 | LZO 2.10 (voll) |
| spdlog | 1.15.3 | 1.17.0 | – |
| MariaDB Connector/C | 3.4.5 | 3.4.12 | – |
| Lua | **5.0.3** (2006) | 5.5.1 | – (Client: Python 3.14.11) |
| stb_image / stb_image_write | in `include/` (Gildenlogos) | – | 2.30 / 1.16 |

### 1.3 Prozesse, DB, Konfiguration
- Ein Binary `game` in zwei Rollen (Auth mit `AUTH_SERVER: master`, Spielkanäle), dazu `db` (Cache, Proto-Boot) und `qc` (Quest-Compiler).
- 13 Spielkerne (Kanal 1–4 × 3 Cores + Kanal 99), **66 aktive Karten** (`srv:channels.py`, `map/index`).
- MariaDB (empfohlen 11.8): Datenbanken `account`, `player`, `common`, `log`; Zugriff synchron/asynchron über `src/libsql` (`CAsyncSQL`-Threads).
- Konfiguration: `srv:share/conf/game.txt`, `db.txt` mit **Standard-SQL-Zugangsdaten im Klartext** (Werte hier bewusst nicht wiedergegeben) → `[2d-05]`.

### 1.4 Lua-Quests
- 286 `.quest`-Dateien, **239 in `locale_list`** (werden kompiliert), 47 nie kompiliert `[1d-01]`, davon Testquests; 2 Testquests werden **doch** kompiliert `[1d-02]`.
- Ladekette: `settings.lua` → `questlib.lua` → `GFquestlib.lua`; 22 `questlua_*.cpp` registrieren C-Funktionen (Lua-5.0-C-API).
- Werkzeuge `make.py`/`pre_qc.py` (Python 3), `test.py` noch Python 2 `[1c-04]`.

---

## 2. Abgleich Server ↔ Client (Deltas)

### 2.1 Protokoll – geprüft 12.12.2026
| Prüfung | Ergebnis |
|---|---|
| Paket-IDs `CG::*` / `GC::*` (Name + Wert) | **70/70 und 113/113 identisch** (`src:src/common/packet_headers.h` ↔ `cl-src:src/UserInterface/Packet.h`, `EterLib/ControlPackets.h`) |
| Rahmung | beide `[header:2][length:2][payload]`, `PACKET_HEADER_SIZE = 4`, durchgängig `#pragma pack(1)`; `time_t` auf beiden Plattformen 8 Byte; keine `long`-Felder in Paketen |
| **Strukturgrößen je Paket** (Sender ↔ Empfänger, `sizeof` beider Header-Sätze unter Linux kompiliert) | **144 von 148 zugeordneten Paketen gleich groß**, 4 Abweichungen (unten) |
| Gemeinsame Längen-Konstanten (`*_MAX_LEN`, `*_MAX_NUM`, …) | 19 gemeinsam, **1 abweichend: `WEAR_MAX_NUM` Server 32 / Client 11** |
| Verschlüsselung | `SecureCipher` (libsodium `crypto_kx` + XChaCha20-Poly1305/`xor_ic`) auf beiden Seiten **gleiche Logik und Richtungs-Nonces**; Client hat zusätzlich `GetRxKey()` |
| Kompression | LZO 2.10 auf beiden Seiten (`lzo1x_1_compress`/`decompress_safe`) |

**Abweichungen der Strukturgrößen:**
1. **`GC::VIEW_EQUIP` – echter Fehler:** Server `TPacketViewEquip` mit `equips[WEAR_MAX_NUM=32]` = 1.224 Byte, Client `TPacketGCViewEquip` mit `equips[11]` = 426 Byte. Der Client liest nur 426 Byte; die restlichen 798 Byte bleiben im Empfangspuffer und werden als nächster Header gelesen → „Unknown packet header“, Empfangspuffer wird geleert. Auslöser: Ausrüstung eines anderen Spielers ansehen. `[2b-03]`
2. **`GC::PLAYER_CREATE_FAILURE` – echter Fehler:** `src:src/game/input_login.cpp` (`CharacterCreate`) sendet in vier Fehlerpfaden `TPacketGCLoginFailure` (13 Byte): Erstellung gesperrt, ungültiger Slot, **ungültiger Name/Shape** (häufigster Fall, außer bei `LC_IsCanada()`) und Fehler in `NewPlayerTable2`. Der Client erwartet `TPacketGCCreateFailure` (5 Byte) → 8 Byte Rest im Puffer, gleiche Folge wie oben. Korrekt (5 Byte) senden nur der Kanada-Zweig, „Name = Login“ (Europa) und `input_db.cpp`. `[2b-04]`
3. **`CG::STATE_CHECKER` – latent:** Client sendet 4 Byte (`TPacketGCBlank`), Server registriert 12 Byte (`TPacketCGStateCheck`), der Handler liest keine Nutzdaten. Funktioniert nur, weil der Server die registrierte Größe nicht prüft `[2a-01]`. **Wird die Größenprüfung in 2a/2d eingeführt, ist diese Registrierung vorher auf 4 Byte zu korrigieren.** `[2d-06]`
4. `GC::GUILD`: Server sendet `TPacketGCGuild` + Unterpakete (Gildenname, Krieg), Client liest Kopf + Unterheader-Dispatch – plausibel, kein Befund.

**Nur auf einer Seite gefundene Handler** (heuristische Zuordnung, Kandidaten für 1b auf beiden Seiten): Server empfängt `CG::TEXT`, `WARP`, `CHARACTER_POSITION`, die der Client nicht (mehr) sendet; Client registriert 22 `GC::*`-Handler (u. a. `MALL_SET/DEL`, `SAFEBOX_SET/DEL`, `OBSERVER_*`, `SKILL_LEVEL`), für die keine Sendestelle im Server zugeordnet werden konnte. `[1b-03]`

### 2.2 Toolchain & Libraries
| Thema | Server | Client (`ki`) | Delta |
|---|---|---|---|
| C++ / C | C++20 / C17 | **C++23 / C23** (`/std:clatest`) | Server anheben `[3a-04]` |
| Compiler | clang (FreeBSD), MSVC (Windows) | MSVC 19.52 (VS 2026, v145) | Linie angleichen `[3a-04]` |
| libsodium | 1.0.20 | 1.0.22 | `[3b-04]` |
| LZO | minilzo 2.10 | LZO 2.10 | gleich |
| CI | nur `main`, FreeBSD | `main` + `ki`, manuell startbar, Release/Debug | `[3a-01]` |
| Paket-Rahmung/Krypto | s. 2.1 | s. 2.1 | gleich |

### 2.3 Daten
- 66 aktive Server-Karten; Client wurde auf `ki` für t1, Skipia 1/2, Feld-Dungeon angeglichen (`cl:[2b-03]`, `cl:[2b-04]`, `cl:[2c-05]`). **Server-Karte 101 `metin2_map_resources_zon` hat keine Client-Daten** (`cl:[2c-05]` BLOCKIERT) `[2c-01]`.
- Protos: Server `share/conf/*_proto.txt` ↔ Client binär (DumpProto) – nach Änderungen neu erzeugen.

---

## 3. Risiken & Hotspots (priorisiert)

| Prio | Bereich | Befund | ID |
|---|---|---|---|
| **P1** | Sicherheit | P2P-Port auf öffentlicher IP, jede Verbindung wird als Peer akzeptiert → Fremde können Server-zu-Server-Pakete einspeisen | `[2d-02]` |
| **P1** | Sicherheit/Crash | Paketgröße wird nicht gegen die registrierte Struktur geprüft → Handler lesen über das Paketende | `[2a-01]`, `[2d-01]` |
| **P1** | Protokoll | `VIEW_EQUIP` und `PLAYER_CREATE_FAILURE` mit falscher Größe → Client-Empfangsstrom bricht | `[2b-03]`, `[2b-04]` |
| P2 | DDoS | kein Verbindungslimit pro IP, keine Accept-Rate, kein Paket-Rate-Limit | `[2d-03]`, `[2d-01]` |
| P2 | Sicherheit | Passwörter über MySQL-`PASSWORD()` (SHA1-basiert) | `[3b-03]` → erledigt in `[F-05a]` (25.12.2026, Argon2id) |
| P2 | Konfiguration | Standard-Zugangsdaten im Klartext, `bind-address = *`, SQL-User mit allen Rechten | `[2d-05]` |
| P2 | Crash | `-I`/`-p` lesen `argv[optind]` ungeprüft | `[2a-02]` |
| P2 | Leaks | ~240 Roh-Allokationen (`M2_NEW`/`M2_DELETE`), ASan-Lauf ausstehend | `[4a-01]` |
| P3 | Robustheit | `abort()` bei inkonsistenter Karte in `LoadAttribute` | `[4a-02]` |
| P3 | Dead Code | nie definierte Schalter (`M2_USE_POOL`, `DEBUG_ALLOC` je 21×, …), 47 ungeladene Karten-Ordner, 47 nie kompilierte Quests, Backup-Dateien | `[1a-*]`, `[1c-*]`, `[1d-*]` |
| P3 | Veraltet | Lua 5.0.3 (2006); `-Wall` nicht aktiv | `[3c-01]`, `[3a-05]` |
| P3 | Performance | Text-Protos bei jedem DB-Start, Single-Thread-Loop, ungenutzte Profiler-Zähler | `[5a-01]`, `[5b-01]`, `[5b-02]` |

---

## 4. Modell- & Agenten-Empfehlung je Schritt

| Schritt | Modell | Rolle | Begründung für dieses Setup |
|---|---|---|---|
| 0a–0c | Opus 5.5 | Lead System Architect & Security Auditor | erledigt |
| 1a | Sonnet 5.5 | Refactoring & Cleanup Engineer | mechanisch: nie definierte Schalter, Build als Prüfung |
| 1b | Sonnet 5.5 (Opus für Paket-Handler) | Cleanup Engineer | Paket-Handler betreffen das Protokoll → Client-Gegenstück prüfen `[1b-03]` |
| 1c | Sonnet 5.5 | Cleanup Engineer | Dateien/Karten: Referenzsuche in Quests, `index`, Dungeon-Code |
| 1d | Sonnet 5.5 | Cleanup Engineer (Lua) | gegen `locale_list` + `qc`-Lauf prüfen |
| 2a | **Opus 5.5** | Core Systems Engineer | Paketgrößen-Prüfung, Lebenszyklus – Absturzrisiko |
| 2b | **Opus 5.5** | Core & Protocol Engineer | Strukturgrößen-Fehler, Client-Gegenstücke dokumentieren |
| 2c | Opus 5.5 | Lua Engineer | Quest-States/Timer |
| 2d | **Opus 5.5** | Security Engineer | P2P-Härtung, Limits; `STATE_CHECKER` beachten `[2d-06]` |
| 3a | Opus 5.5 | Build & Toolchain Engineer | C++23/C23 wie Client, `-Wall`, CI |
| 3b | Opus 5.5 | ABI Migration Engineer | libsodium/spdlog/MariaDB-Connector, Passwort-Hash |
| 3c | Opus 5.5 | Lua Runtime Engineer | Lua 5.0 → 5.4/5.5 berührt C-API, `qc` und alle Quests – größter Einzelschritt |
| 3d | Opus 5.5 | Build Engineer | MariaDB-Server/Treiber, restliche Abhängigkeiten |
| 4a–4c | Opus 5.5 | Memory & Resource Lifecycle Specialist | ASan-Build, Threads/Shutdown |
| 5a–5b | Sonnet 5.5 | Performance & I/O Engineer | Messpunkte, Boot-Ketten |
| 5c | Sonnet 5.5 / Opus 5.5 | Performance Engineer | bei Tick-/DB-Engpässen Opus |

**Prüfmöglichkeiten in dieser Umgebung:** Server-Build unter Linux (clang 18) nach jedem Schritt; `qc`-Lauf für Quests; Strukturvergleich der Pakete per Kompilat (Werkzeug wiederverwendbar). **Nicht prüfbar hier:** echter Server-Start mit MariaDB und Clients (Login, Map-Wechsel) – dafür ist ein Test beim Projektinhaber nötig, oder eine lokale MariaDB-Instanz in der Arbeitsumgebung (zu klären).
