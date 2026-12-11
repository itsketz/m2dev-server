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
