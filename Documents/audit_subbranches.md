# Audit: Unterschiede der übrigen Branches zu `ki`

> Erstellt am 15.12.2026 auf Wunsch des Projektinhabers. **Nur Bericht** – es wurde nichts übernommen, gemergt oder an anderen Branches verändert.
> Vergleichsbasis ist ausschließlich der aktuelle Stand von `ki`: `m2dev-server-src` **`dd77a12`**, `m2dev-server` **`6cbbd07`**.
> Die Datei liegt inhaltsgleich in beiden Server-Repos unter `Documents/audit_subbranches.md`.

## 1. Welche Branches gibt es?

| Repo | Branch | Stand | Herkunft |
|---|---|---|---|
| `m2dev-server-src` | `main` | `ff37302` (24.07.2026) | Ausgangsstand des Projekts: **ein einziger Commit** (Momentaufnahme des Upstream-Projekts) |
| `m2dev-server-src` | `rtw1x1-patch-1` | `65ef80a` (26.12.2025) | Upstream-Verlauf des Open-Source-Projekts (132 Commits, Aug.–Dez. 2025) |
| `m2dev-server-src` | `rtw1x1-patch-2` | `7a59fdd` (27.12.2025) | wie `patch-1` plus 6 weitere Commits vom 26./27.12.2025 |
| `m2dev-server` | `main` | `baece27` (24.07.2026) | Ausgangsstand der Serverdateien |
| `m2dev-server` | – | – | keine weiteren Branches |

**Wichtigste Erkenntnis vorab:** Die beiden `rtw1x1-patch-*`-Branches sind **ältere Stände** desselben Projekts (Dezember 2025). `main` (Juli 2026) ist eine spätere Momentaufnahme, auf der `ki` aufbaut. Die Branches haben keinen gemeinsamen Git-Vorgänger mit `main`/`ki` (`main` besteht aus nur einem Commit), deshalb zeigt ein direkter Vergleich riesige Unterschiede (rund 200 Dateien außerhalb von `vendor/`), obwohl fast alles davon in `ki` bereits in neuerer Form steckt.

## 2. Vorgehen

1. Jeden der 104 inhaltlichen Commits von `rtw1x1-patch-2` einzeln geprüft: Sind die hinzugefügten Zeilen in `ki` vorhanden, und sind die entfernten Zeilen in `ki` weg? (Zeilenvergleich ohne Leerzeichen, ohne `vendor/` und Doku.)
2. Commits mit nur teilweiser Übereinstimmung von Hand nachgesehen.
3. Zusätzlich die Endstände verglichen: Dateien, GM-Befehle, Konfigurationsschlüssel und Quest-Funktionen (Lua), die es **nur im Branch** gibt.
4. `patch-1` ist vollständig in `patch-2` enthalten (0 eigene Commits) und wird deshalb zusammen bewertet.

## 3. `m2dev-server-src`: `rtw1x1-patch-1` / `rtw1x1-patch-2`

### 3.1 Die Fehlerbehebungen und Verbesserungen der Branches – alle schon in `ki`

| Branch | Unterschied | Verständliche Erklärung | Möglicher Nutzen | Bewertung |
|---|---|---|---|---|
| patch-2 | UTF-8/Arabisch (`7a59fdd`) | Texte mit arabischen und anderen Mehrbyte-Zeichen werden korrekt behandelt | Mehrsprachigkeit | **BEREITS VORHANDEN** |
| patch-2 | PK-Modus-Fehler, Logout-Abbruch durch Skills (`11ef2f5`, `3b71200`) | Spieler konnten den Logout-Countdown mit Skills umgehen; PK-Modus-Wechsel war fehlerhaft | Fairness im PvP | **BEREITS VORHANDEN** (in `ki` zusätzlich toter PvP-Code entfernt, Schritt 1b) |
| patch-1/2 | TCP_NODELAY, größere Socket-Puffer (`dd7d66f`, `e2f4699`, `366d97d`, `0f21118`) | Netzwerkpakete werden sofort gesendet statt gesammelt; weniger Verzögerung | Spürbar flüssigeres Spiel | **BEREITS VORHANDEN** (`libthecore/socket.cpp`) |
| patch-1/2 | Zufallszahlen schneller (`cd6100c`, `ab382ca`) | Der Zufallsgenerator wird nicht bei jedem Aufruf neu gestartet | Weniger Rechenzeit | **BEREITS VORHANDEN** (XoshiroCpp in `libthecore/utils.cpp`) |
| patch-1/2 | Auto-Trank-Absicherung (`5e25a47`) | Prüfungen gegen ungültige Inventarplätze und Missbrauch bei automatischen Tränken | Verhindert Abstürze/Ausnutzen | **BEREITS VORHANDEN** |
| patch-1/2 | `QUEST_CANCEL`-Paket (`6ac3d1a`) | Bricht der Spieler einen Quest-Dialog ab, wird der Quest-Zustand sauber zurückgesetzt | Keine „hängenden“ Quests | **BEREITS VORHANDEN** (`CInputMain::QuestCancel`) |
| patch-1/2 | Kampfstatus endet nach Inaktivität (`e6b609c`, `b6c11aa`, MR-2-Commits) | Nach einiger Zeit ohne Kampf verlässt der Charakter den Kampfmodus automatisch | Logout/Teleport nicht dauerhaft blockiert | **BEREITS VORHANDEN** (`EnterCombat`, `m_dwLastCombatTime`), ohne den früheren Schalter `FIX_BATTLE_INACTIVITY_TIMEOUT` |
| patch-1/2 | Messenger- und Skill-Fixes (MRMJ-1, MR-3) | Freundesliste und mehrere Skill-Abläufe korrigiert | Weniger Fehler im Alltag | **BEREITS VORHANDEN** – Teile davon später upstream überarbeitet; die alten Fassungen im Branch sind **VERALTET** |
| patch-1/2 | Pufferüberlauf, Angel-Array, Win64 (`86b6aa4`), Überlauf `QUERY_PLAYER_CREATE` (`aded93f`) | Schreibzugriffe über Puffergrenzen hinaus verhindert | Absturzschutz | **BEREITS VORHANDEN** |
| patch-1/2 | Login-Fehler (`f414e39`, `92e4182`), Paket-Absturz (`faf6b74`), Ehe-Absturz (`ed92e91`), Lua-Zeiger auf 64 Bit (`581605e`) | Diverse Absturz- und Login-Fehler | Stabilität | **BEREITS VORHANDEN** (teils in `ki` in Schritt 2a/2b nochmals weiter verbessert) |
| patch-1/2 | Gilden-Pakete, Ausrüstungs-Sync, feste Integer-Größen in Paketen | Client und Server benutzen dieselben Paketgrößen | Keine Verbindungsfehler | **BEREITS VORHANDEN** – in `ki` zusätzlich neues Paketformat mit Länge (`packet_structs.h`, Schritt 2a/2b) |
| patch-1/2 | Entfernte Altsysteme (Billing, Passpod, PC-Bang, OpenID, Auktion, Hackshield/XTrap, Matrix, Brasilien-Auth, VCard, IP-Sperrlisten …) | Ungenutzte Systeme aus der Original-Software gelöscht | Weniger Angriffsfläche, übersichtlicher Code | **BEREITS VORHANDEN** (`ki` hat in Schritt 1 noch mehr entfernt) |
| patch-1/2 | Logging mit spdlog, C++20, ASan-Unterstützung, FreeBSD-CI, Git-Versionsinfo | Modernisierung des Builds | Wartbarkeit | **BEREITS VORHANDEN** – in `ki` neuer: C++23/C23, spdlog 1.17.0, CI für FreeBSD (clang 23) **und** Windows (Schritt 3a/3b) |

**Ergebnis 3.1:** Keine einzige Fehlerbehebung oder Verbesserung aus den beiden Branches fehlt in `ki`. Wo der Zeilenvergleich nur teilweise passte, wurde der Code upstream später umgeschrieben (z. B. Kampfstatus ohne Präprozessor-Schalter, neues Paketformat) – die Fassung in `ki` ist die neuere.

### 3.2 Was es nur im Branch gibt (in `ki` nicht vorhanden)

| Branch | Unterschied | Verständliche Erklärung | Möglicher Nutzen | Bewertung |
|---|---|---|---|---|
| patch-1/2 | Altes Paketformat `packet.h` (`bHeader`, `HEADER_CG_*`) | Pakete ohne Längenfeld, 1-Byte-Kennung | keiner – passt nicht zum aktuellen Client | **VERALTET** (ersetzt durch `packet_structs.h` + `common/packet_headers.h`) |
| patch-1/2 | Alte Verschlüsselung `cipher.cpp`, `des.cpp`, `tea.cpp`, `gost*.cpp`, `xmd5.cpp`, `panama.cpp`, `ClientPackageCryptInfo` | Frühere Verbindungs- und Client-Paket-Verschlüsselung (DES, TEA, GOST, MD5, Panama) | keiner – schwächer und mit dem aktuellen Client nicht kompatibel | **VERALTET** (ersetzt durch `SecureCipher` mit libsodium 1.0.22) |
| patch-1/2 | Monarch-System (`monarch.cpp`, `db/Monarch.cpp`, `questlua_monarch.cpp`, `questlua_mgmt.cpp`; Befehle `setmonarch`, `rmmonarch`, `elect`, `mnotice`, `mtax` …; Lua `ismonarch`, `monarchbless` …) | Reichsherrscher-Wahl mit Steuern, Segen und Sonderbefehlen | Nur wenn ein Herrscher-System gewünscht ist | **VERALTET** – upstream entfernt; die DB-Tabellen dazu wurden in `ki` Schritt 1e gelöscht. Als Feature-Idee **NIEDRIG**: Für eine Neuauflage wäre ein Neuaufbau sinnvoller als dieser Altcode |
| patch-1/2 | „Speed-Server“ (`SpeedServer.cpp`, `questlua_speedserver.cpp`, Konfig `speed_server`; Lua `get_holiday`, `set_wday`, `get_current_exp_priv` …) | EXP-Bonus je Reich nach Uhrzeit, Wochentag und Feiertagen | Passt thematisch zu `[F-07]` (EXP-Raten steuern) | **MITTEL** als Ideenquelle: Prinzip „zeitgesteuerte EXP-Boni“ ist interessant; der Code selbst ist alt (Koreanisch, eigene Datumslogik) und von keiner Quest genutzt – bei `[F-07]` besser neu umsetzen |
| patch-1/2 | „Over-9-Veredelung“ (`over9refine.cpp`; Lua `over9refine`, `change_to_over9`, `enable_over9refine` …) | Items über Stufe +9 hinaus in andere Items umwandeln/weiterveredeln | Zusätzliches Veredelungs-Ziel für Spieler | **NIEDRIG** – keine Quest nutzt es, bräuchte Item-Daten; nur bei ausdrücklichem Wunsch neu prüfen |
| patch-1/2 | `TrafficProfiler` (Konfig `traffic_profile`) | Zählt Menge und Größe jeder Paketart und schreibt sie in eine Datei | Hilft, Netzlast zu verstehen | **NIEDRIG/VERALTET** – für die geplante Leistungsanalyse (Schritt 5) gibt es heute bessere Werkzeuge; Code ist auf das alte 1-Byte-Paketformat ausgelegt |
| patch-1/2 | UDP-Eingang `input_udp.cpp` | Beantwortet Status-/Handshake-Anfragen über UDP | keiner | **VERALTET** – Statusabfrage läuft in `ki` über TCP (`CG::STATE_CHECKER`, Schritt 2a) |
| patch-1/2 | `sequence.cpp` | Alte Prüfsummen-Tabelle für Paketreihenfolge | keiner | **VERALTET** (upstream schon im Branch durch Zufallsfolge ersetzt; `ki` hat Längenfeld + Verschlüsselung) |
| patch-1/2 | `dev_log.cpp`, `login_sim.h`, `pool.h`, `debug_ptr.h`, `object_allocator.h`, `fifo_allocator.h`, `malloc_allocator.h`, `debug_allocator_adapter.h`, `libsql/Tellwait.h`, `common/noncopyable.h`, `libpoly/main.cpp`, `libthecore/buffer.*` | Alte Hilfs- und Debug-Dateien | keiner | **VERALTET** – in `ki` als verwaist entfernt (Schritt 1a/1c) bzw. ersetzt (`libthecore/ring_buffer.h`) |
| patch-1/2 | `include/pcg_*.hpp` | Zweiter Zufallsgenerator (PCG) | keiner | **VERALTET** – `ki` nutzt XoshiroCpp |
| patch-1/2 | `item_manager_read_tables.cpp.bak` | Sicherungskopie einer Quelldatei | keiner | **VERALTET** (Datenmüll) |
| patch-1/2 | Konfig `distribution_test_server` | Testschalter der Originalfirma | keiner | **VERALTET** |
| patch-1/2 | Koreanische Testbefehle `로그를보여줘`, `몬스터보여줘`, `주사위` | Entwickler-Abkürzungen („zeig Log“, „zeig Monster“, „Würfel“) | keiner | **VERALTET** (Würfeln gibt es als `/dice`) |
| patch-1/2 | Lua `spawnmob`, `spawnguard`, `transfer`, `transfer2`, `info`, `frog_to_empire_money` | Teil des Monarch-/Mgmt-Moduls | keiner, keine Quest nutzt sie | **VERALTET** |
| patch-1/2 | Alte Lua 5.0.3 mit Ymir-Erweiterungen in `src/liblua` | Frühere Quest-Laufzeit | keiner | **VERALTET** (ersetzt durch Lua 5.5.1, Schritt 3c) |
| patch-1/2 | Alte Fremdbibliotheken in `vendor/` (u. a. libsodium, MariaDB-Connector, spdlog älter) | Ältere Versionen derselben Bibliotheken | keiner | **VERALTET** (`ki`: libsodium 1.0.22, Connector 3.4.12, spdlog 1.17.0) |

### 3.3 Was `ki` gegenüber den Branches zusätzlich hat (zur Einordnung)

Alles aus Schritt 0–3d (siehe `DONE.md`), u. a.: neues Paketformat mit Längenprüfung, libsodium-Verschlüsselung, DDoS-/Login-Schutz, Absturz- und Speicherfehler-Fixes, Quest-Fixes, C++23/C23, Lua 5.5.1, aktuelle Bibliotheken, Windows- und FreeBSD-CI. Dazu einige neuere Upstream-Funktionen, die es in den Branches noch nicht gibt: GM-Befehle `mob_aggresive`, `mob_map`, `mon_coward` und Quest-Funktionen für Schadens-Immunität und Spawns mit VIDs (`set_damage_immunity`, `spawn_group_with_vids` …).

## 4. `main` (beide Repos)

| Branch | Unterschied | Verständliche Erklärung | Möglicher Nutzen | Bewertung |
|---|---|---|---|---|
| `main` (src) | Ausgangsstand ohne die Arbeit der Schritte 0–3d | Alle Fixes, Schutzmaßnahmen und Aktualisierungen aus `ki` fehlen | keiner – `main` dient laut Regel nur als unveränderte Referenz | **VERALTET** |
| `main` (srv) | Ausgangsstand der Serverdateien (vor Bereinigung, Quest-Fixes, neuen Konfig-Schlüsseln, DB-Bereinigung) | Enthält z. B. noch 40 Test-/Alt-Quests, 42 ungenutzte Kartenordner, 12 ungenutzte DB-Tabellen | keiner | **VERALTET** |

`main` enthält **nichts**, was in `ki` fehlt: `ki` ist aus `main` hervorgegangen, jede Abweichung ist eine dokumentierte Änderung in `DONE.md`.

## 5. Zusammenfassung

| Branch | Fehlt in `ki` etwas Nützliches? | Empfehlung |
|---|---|---|
| `rtw1x1-patch-1` | Nein | nichts übernehmen |
| `rtw1x1-patch-2` | Nein – nur zwei **Ideen** für spätere Features | nichts übernehmen; Ideen bei Bedarf neu umsetzen |
| `main` (src/srv) | Nein | bleibt unveränderte Referenz |

**Ideen für später (keine Übernahme von Code):**
- **MITTEL – zeitgesteuerte EXP-Boni** (Prinzip aus „Speed-Server“): z. B. Wochenend- oder Abend-Bonus je Reich. Passt zu `[F-07]` (EXP-Raten und Level-Dauer).
- **NIEDRIG – Herrscher-System oder Veredelung über +9**: nur bei ausdrücklichem Wunsch und dann neu gebaut.

Die beiden `rtw1x1-patch-*`-Branches könnten auf GitHub gelöscht werden, wenn sie nicht mehr als Upstream-Referenz gebraucht werden – **das ist eine Entscheidung des Projektinhabers**; hier wurde nichts verändert.
