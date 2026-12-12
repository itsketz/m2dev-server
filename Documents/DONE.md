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
