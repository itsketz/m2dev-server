# `[F-07]` EXP-Raten und Level-Dauer – Analyse

- **Stand:** 25.12.2026 · Claude Opus 5.5 (Unteragent) · Kap. 0–10: Analyse des Stands **vor** der Umsetzung (`src@9e352dd`, `srv@22f1a2e`)
- **Umsetzung Variante A:** 25.12.2026 (Entscheidung Projektinhaber) – **Kap. 11** (Werte, Vorher/Nachher-Stunden, Tests)
- **Grundlage:** `srv@ki` (Daten) und `src@ki` (Code, nur gelesen), Grundbonus `[2a-21]` (DONE „Feature `[2a-21]`“)
- **Rechenmodell:** `Documents/balancing/f07_calc.py` (Standardbibliothek + `numpy`, für Bilder `matplotlib`). Stand vor A: Ausgabe `f07_ausgabe.txt`, Bilder `f07_exp_table.png`, `f07_kumuliert.png`; Stand nach A (Kap. 11): `f07_ausgabe_variante_a.txt`, `f07a_exp_table.png`, `f07a_kumuliert.png`
- **Neu rechnen:** nach A `python3 f07_calc.py` (aktuelle Dateien); vor A `python3 f07_calc.py --ref-src 9e352dd --ref-srv 22f1a2e` (liest `constants.cpp`/`mob_proto.txt` nur lesend aus diesen git-Ständen). Weitere Parameter: `--png` (Bilder in `--out`, Standard dieser Ordner), `--tref-scale`, `--overhead`, `--share`, `--maxdelta`, `--target`, `--json`

> **Lesehinweis:** Die EXP-Tabelle, Mob-Werte, Spawns und Quest-Belohnungen sind exakt aus den Dateien gelesen.
> Die **Spielzeiten sind ein Modell** mit offengelegten Annahmen (Kap. 3) – sie zeigen Größenordnungen und
> vor allem **Verhältnisse** (wo wird es plötzlich langsam, was bringt welcher Bonus). Absolute Stunden
> schwanken je nach Spielweise um Faktor 3–5, darum stehen überall Spannen.

## 0. Kurzfassung

| Ziel (kumuliert, Stunden online, solo) | ohne Grundbonus (alt) | **Grundbonus +50 % (jetzt)** | jetzt + Event +50 % |
|---|---|---|---|
| Stufe 75 | 128 – 754 (mittel 485) | **85 – 502 (mittel 323)** | 64 – 377 (mittel 242) |
| Stufe 90 | 498 – 2.936 (mittel 1.891) | **332 – 1.958 (mittel 1.261)** | 249 – 1.468 (mittel 946) |
| Stufe 99 | 1.014 – 6.000 (mittel 3.887) | **676 – 4.000 (mittel 2.592)** | 507 – 3.000 (mittel 1.944) |
| Stufe 105 | 2.136 – 12.651 | **1.424 – 8.434 (mittel 5.478)** | 1.068 – 6.326 |
| Stufe 110 | 4.315 – 25.591 | **2.877 – 17.061 (mittel 11.111)** | 2.157 – 12.796 |
| Stufe 120 | 41.897 – 248.727 | **27.952 – 165.943 (mittel 108.269)** | 20.948 – 124.363 |

(Spanne = Szenario „Profi (Pulls)“ bis „langsam“, Kap. 3.)

**Wichtigste Befunde**

1. **Der Grundbonus wirkt fast exakt linear:** alle Zeiten × 1/1,5 (−33 %), mit Event × 1/2 (−50 %). Der Deckel
   `NextExp/10` je Kill greift bei normalen Karten praktisch nie. Am Verhältnis der Stufen untereinander ändert der Bonus nichts –
   die Mauern bleiben Mauern.
2. **Top-3-Mauern** (Kap. 5):
   - **Stufe 76–82:** Die EXP/h fällt im Modell von ≈ 8 Mio. (Stufe 60–72) auf ≈ 2,7 Mio. (Stufe 77–81), weil für dieses Band
     keine gute Karte existiert (Rote Geisterbäume `trent02` und Teufelskatakombe liefern 0,12–0,33 EXP je HP, die Grotte 1
     erst ab ≈ 82 nutzbar). Zugleich springt die Tabelle bei **78 um +43 %** (165,7 → 237,0 Mio.). Je Stufe 40–145 h statt 10–15 h.
   - **Stufe 91–99:** Tabelle springt bei **91 um +40 %** (743,7 Mio. → 1,04 Mrd.), danach +10 %/Stufe; die beste Karte bleibt die
     Grotte 2 (Mobs Stufe 87–97), deren EXP durch den Stufenabstand sinkt. 105 → 276 h je Stufe.
   - **Ab Stufe ≈ 100 (bis 120):** Die neuen Karten (Kap des Drachenfeuers, Nephritbucht, Donnerberge, Gautamakliff, Rotdrachen-Festung) haben
     Mobs Stufe 95–107 mit **≈ 0,2 EXP je HP – rund 5 × weniger als die Grotte 2 (≈ 1,0)**. Ab ≈ 105 gibt es keine Mobs mehr über
     der eigenen Stufe, der Stufenabstand drückt die EXP (Stufe 115: Mobs 15 Stufen tiefer → 1 %). Ergebnis: 110 → 120
     ist im heutigen Datenstand **praktisch unerreichbar** (Modell: ~ 97.000 h). Die EXP-Tabelle selbst ist ab 99 fast flach
     (2,05 → 2,50 Mrd.), das hilft nicht, weil die Mob-EXP fehlt.
3. **Quests** decken 1–30 rund 30 % der benötigten EXP, danach nur noch 7–14 %, ab 105 fast nichts (Kap. 4).
4. **Gruppe:** 2–4 Spieler gleicher Stufe bekommen je Kopf ≈ 0,7–1,05 × der Solo-EXP, 7–8 Spieler 1,05–1,64 × (Kap. 6). Gruppenspiel lohnt sich erst ab 5 Spielern deutlich.
5. **Maximalstufe:** Der Code setzt `gPlayerMaxLevel = 99` (`src/game/config.cpp` Z. 127), überschreibbar mit `PLAYER_MAX_LEVEL` in
   `game.txt`. `game.txt` wurde in diesem Lauf **nicht gelesen** (Datei enthält Zugangsdaten). Für den Ausrüstungspfad `[F-09]`
   (75 → 90 → **110**) muss `PLAYER_MAX_LEVEL` ≥ 110 gesetzt sein – bitte prüfen.
6. **Empfehlung:** **Variante A** (gezielte Datenkorrektur der drei Mauern, Kap. 8) zuerst, danach mit Testspielern messen und
   den globalen Wert `BONUS_EXP_PCT` fein einstellen. Variante C (neue Tabelle aus Zielzeiten) als spätere größere Überarbeitung.

## 1. Datenquellen und EXP-Formel

| Was | Datei / Stelle |
|---|---|
| EXP-Tabelle | `src/game/constants.cpp` `exp_table_common[121]` (Z. 61). Locale `english` setzt keine eigene Tabelle (`locale_service.cpp` Z. 426 ff.), daher greift `LocaleService_TransferDefaultSetting` Z. 1159 → `exp_table_common`. Locale aus `sql/common.sql` (`LOCALE` = `english`). |
| Stufenabstand | `aiPercentByDeltaLev_euckr` (`constants.cpp` Z. 353), Makro `CALCULATE_VALUE_LVDELTA` (`constants.h` Z. 110) |
| Gruppenbonus | `CHN_aiPartyBonusExpPercentByMemberCount` (`constants.cpp` Z. 855, gilt weil `g_iUseLocale = TRUE`), `party.cpp` Z. 1637 ff., +5 % Langzeitbonus Z. 1363 |
| Todesverlust | `aiExpLossPercents` (`constants.cpp` Z. 812), `char_battle.cpp` Z. 330, Deckel 800.000 (`LC_IsEurope`, `english` zählt dazu) |
| EXP-Vergabe | `GiveExp` (`char_battle.cpp` Z. 2455–2590), Verteilung `DistributeExp` Z. 2736 ff. |
| Monster | `share/conf/mob_proto.txt` (Stufe, Rang, HP, EXP) |
| Spawns | `share/locale/english/map/<karte>/regen.txt`, `stone.txt`, `boss.txt`; Gruppen `group.txt`, `group_group.txt`; aktive Karten `channels.py` `MAP_ALLOW_NORMAL` (36 Karten mit Monstern) |
| Quests | aktive Quests laut `quest/locale_list`; `pc.give_exp2`/`give_exp`/`give_exp_perc`; Stufenquest `levelup.quest` + `questlib.lua` `special.levelup_*` |

**Reihenfolge in `GiveExp` (Spieler bekommt EXP für einen Kill):**

```
e = MobEXP × Stufenabstand%/100                       (CALCULATE_VALUE_LVDELTA)
e = e × (100 + Grundbonus + priv + (mob_exp − 100)) / 100   ([2a-21], BaseBonus_GetSum)
e += Ringe/Medaillen/Reittier/Premium/Hochzeit/Mall-Punkte  (je eigener Faktor; hier nicht angesetzt)
e = min(e, NextExp/10)                                 (Deckel je Kill)
e = AdjustExpByLevel(e)                                 (nur Stufe > 120 → hier ohne Wirkung)
```

Quest-EXP (`pc.give_exp2`) wird **ohne** Grundbonus direkt gutgeschrieben (`questlua_pc.cpp` Z. 1066). Metin-Steine:
Monster, die ein Stein ruft, geben die Hälfte ihrer EXP an den Stein, der sie beim Zerstören verteilt (`char_battle.cpp` Z. 2818) – in Summe gleich.

## 2. EXP-Tabelle Stufe 1–120

> Stand **vor** Variante A. Neue Werte Stufe 78–98: Kap. 11.1.

![EXP je Stufe](f07_exp_table.png)

*„benötigt“ = EXP von Stufe L nach L+1 (`exp_table_common[L]`); „kumuliert“ = Summe bis zum Erreichen von Stufe L.*

| Stufe | benötigt | kumuliert | Stufe | benötigt | kumuliert | Stufe | benötigt | kumuliert |
|---|---|---|---|---|---|---|---|---|
| 1 | 300 | 0 | 2 | 800 | 300 | 3 | 1.500 | 1.100 |
| 4 | 2.500 | 2.600 | 5 | 4.300 | 5.100 | 6 | 7.200 | 9.400 |
| 7 | 11.000 | 16.600 | 8 | 17.000 | 27.600 | 9 | 24.000 | 44.600 |
| 10 | 33.000 | 68.600 | 11 | 43.000 | 101.600 | 12 | 58.000 | 144.600 |
| 13 | 76.000 | 202.600 | 14 | 100.000 | 278.600 | 15 | 130.000 | 378.600 |
| 16 | 169.000 | 508.600 | 17 | 219.000 | 677.600 | 18 | 283.000 | 896.600 |
| 19 | 365.000 | 1.179.600 | 20 | 472.000 | 1.544.600 | 21 | 610.000 | 2.016.600 |
| 22 | 705.000 | 2.626.600 | 23 | 813.000 | 3.331.600 | 24 | 937.000 | 4.144.600 |
| 25 | 1.077.000 | 5.081.600 | 26 | 1.237.000 | 6.158.600 | 27 | 1.418.000 | 7.395.600 |
| 28 | 1.624.000 | 8.813.600 | 29 | 1.857.000 | 10.437.600 | 30 | 2.122.000 | 12.294.600 |
| 31 | 2.421.000 | 14.416.600 | 32 | 2.761.000 | 16.837.600 | 33 | 3.145.000 | 19.598.600 |
| 34 | 3.580.000 | 22.743.600 | 35 | 4.073.000 | 26.323.600 | 36 | 4.632.000 | 30.396.600 |
| 37 | 5.194.000 | 35.028.600 | 38 | 5.717.000 | 40.222.600 | 39 | 6.264.000 | 45.939.600 |
| 40 | 6.837.000 | 52.203.600 | 41 | 7.600.000 | 59.040.600 | 42 | 8.274.000 | 66.640.600 |
| 43 | 8.990.000 | 74.914.600 | 44 | 9.753.000 | 83.904.600 | 45 | 10.560.000 | 93.657.600 |
| 46 | 11.410.000 | 104.217.600 | 47 | 12.320.000 | 115.627.600 | 48 | 13.270.000 | 127.947.600 |
| 49 | 14.280.000 | 141.217.600 | 50 | 15.340.000 | 155.497.600 | 51 | 16.870.000 | 170.837.600 |
| 52 | 18.960.000 | 187.707.600 | 53 | 19.980.000 | 206.667.600 | 54 | 21.420.000 | 226.647.600 |
| 55 | 22.930.000 | 248.067.600 | 56 | 24.530.000 | 270.997.600 | 57 | 26.200.000 | 295.527.600 |
| 58 | 27.960.000 | 321.727.600 | 59 | 29.800.000 | 349.687.600 | 60 | 32.780.000 | 379.487.600 |
| 61 | 36.060.000 | 412.267.600 | 62 | 39.670.000 | 448.327.600 | 63 | 43.640.000 | 487.997.600 |
| 64 | 48.000.000 | 531.637.600 | 65 | 52.800.000 | 579.637.600 | 66 | 58.080.000 | 632.437.600 |
| 67 | 63.890.000 | 690.517.600 | 68 | 70.280.000 | 754.407.600 | 69 | 77.310.000 | 824.687.600 |
| 70 | 85.040.000 | 901.997.600 | 71 | 93.540.000 | 987.037.600 | 72 | 102.900.000 | 1.080.577.600 |
| 73 | 113.200.000 | 1.183.477.600 | 74 | 124.500.000 | 1.296.677.600 | 75 | 137.000.000 | 1.421.177.600 |
| 76 | 150.700.000 | 1.558.177.600 | 77 | 165.700.000 | 1.708.877.600 | 78 | 236.990.000 | 1.874.577.600 |
| 79 | 260.650.000 | 2.111.567.600 | 80 | 286.780.000 | 2.372.217.600 | 81 | 315.380.000 | 2.658.997.600 |
| 82 | 346.970.000 | 2.974.377.600 | 83 | 381.680.000 | 3.321.347.600 | 84 | 419.770.000 | 3.703.027.600 |
| 85 | 461.760.000 | 4.122.797.600 | 86 | 508.040.000 | 4.584.557.600 | 87 | 558.740.000 | 5.092.597.600 |
| 88 | 614.640.000 | 5.651.337.600 | 89 | 676.130.000 | 6.265.977.600 | 90 | 743.730.000 | 6.942.107.600 |
| 91 | 1.041.222.000 | 7.685.837.600 | 92 | 1.145.344.200 | 8.727.059.600 | 93 | 1.259.878.620 | 9.872.403.800 |
| 94 | 1.385.866.482 | 11.132.282.420 | 95 | 1.524.453.130 | 12.518.148.902 | 96 | 1.676.898.443 | 14.042.602.032 |
| 97 | 1.844.588.288 | 15.719.500.475 | 98 | 2.029.047.116 | 17.564.088.763 | 99 | 2.050.000.000 | 19.593.135.879 |
| 100 | 2.150.000.000 | 21.643.135.879 | 101 | 2.210.000.000 | 23.793.135.879 | 102 | 2.250.000.000 | 26.003.135.879 |
| 103 | 2.280.000.000 | 28.253.135.879 | 104 | 2.310.000.000 | 30.533.135.879 | 105 | 2.330.000.000 | 32.843.135.879 |
| 106 | 2.350.000.000 | 35.173.135.879 | 107 | 2.370.000.000 | 37.523.135.879 | 108 | 2.390.000.000 | 39.893.135.879 |
| 109 | 2.400.000.000 | 42.283.135.879 | 110 | 2.410.000.000 | 44.683.135.879 | 111 | 2.420.000.000 | 47.093.135.879 |
| 112 | 2.430.000.000 | 49.513.135.879 | 113 | 2.440.000.000 | 51.943.135.879 | 114 | 2.450.000.000 | 54.383.135.879 |
| 115 | 2.460.000.000 | 56.833.135.879 | 116 | 2.470.000.000 | 59.293.135.879 | 117 | 2.480.000.000 | 61.763.135.879 |
| 118 | 2.490.000.000 | 64.243.135.879 | 119 | 2.490.000.000 | 66.733.135.879 | 120 | 2.500.000.000 | 69.223.135.879 |


**Auffälligkeiten der Tabelle**

| Stelle | Wert | Bemerkung |
|---|---|---|
| 21 → 22 | +16 % (statt +29 % davor) | Knick nach unten, harmlos |
| 52 → 53 | +5 % (18,96 → 19,98 Mio.) | Knick nach unten, harmlos |
| **77 → 78** | **+43 %** (165,7 → 237,0 Mio.) | sonst +10 %/Stufe – harter Sprung |
| **90 → 91** | **+40 %** (743,7 Mio. → 1,04 Mrd.) | harter Sprung |
| 98 → 99 | +1 % (2,029 → 2,05 Mrd.) | ab hier fast flach |
| 99 → 120 | 2,05 → 2,50 Mrd. (+0,5–4 %/Stufe) | 118 und 119 gleich (2,49 Mrd.) |
| ab 100 | > 2.147.483.647 | Wert passt nicht mehr in `int32` – siehe Kap. 9 |

Summe 1 → 99: 19,6 Mrd. EXP; 99 → 110: 25,1 Mrd.; 110 → 120: 24,5 Mrd. (99 → 110 allein kostet mehr EXP als 1 → 99).

## 3. Modell EXP/Stunde – Annahmen

Alle Annahmen stehen in `ASSUMPTIONS` am Anfang von `f07_calc.py` und können per Parameter geändert werden.

| Annahme | Wert („mittel“) | Begründung / Unsicherheit |
|---|---|---|
| **Referenz-Tötezeit `t_ref`** für ein Monster mit Referenz-HP der eigenen Stufe (effektiv, inkl. Flächenschaden auf Gruppen) | 2,5 s (1–30), 3,0 s (31–60), 3,5 s (61–90), 4,0 s (91–120) | **größte Unsicherheit** (Klasse, Ausrüstung, Fertigkeiten) |
| Referenz-HP je Stufe | Ausgleichskurve log(HP) über alle `MONSTER` mit Rang PAWN/S_PAWN und EXP > 0 aus `mob_proto` (nicht fallend) | aus Daten; z. B. Stufe 50 ≈ 3.200, 90 ≈ 10.500 HP |
| Tötezeit je Monster | `overhead + t_ref × min(40, HP_mob / HP_ref(Spielerstufe))` | schwächere Mobs gehen schneller, Bosse/Steine teurer |
| Zusatzzeit je Monster `overhead` (Laufen, Ziehen, Aufheben) | 1,2 s | Annahme |
| Szenarien (Faktor auf `t_ref` / `overhead`) | langsam 1,5/1,7 · mittel 1/1 · schnell 0,5/0,5 · **Profi (Pulls)** 0,25/0,3 | ergibt im Modell (5.–95. Perzentil über die Stufen) ≈ 310–690 / 480–1.090 / 950–2.170 / 1.850–4.050 Kills/h |
| Nachschub-Grenze | Spawns/h der Karte aus `regen/stone/boss.txt` (Anzahl × 3600 / Respawnzeit) × **Anteil 0,5** (andere Spieler) | greift nur im Profi-Szenario an 2 Stufen |
| Metin-Steine | jeder Stein ruft im Mittel **15** Gruppen aus seinem Bereich [`ATTACK_SPEED`, `MOVE_SPEED`] (Code: bis 22, `char_state.cpp` Z. 367–481) | Steine sind im Kartenmittel selten; gezieltes Stein-Farmen ist nicht modelliert |
| Gemiedene Mobs | Mobs > Spielerstufe + 5 werden ausgelassen; Karte nur geeignet, wenn ≥ 60 % ihres Nachschubs übrig bleiben | Annahme |
| Kartenwahl | je Stufe die Karte mit der höchsten EXP/h (aktive Karten aus `channels.py`, auch Dungeon-Karten wie Grotte/Spinnen) | Laufwege zwischen Karten, Zugangsquests und Dungeon-Sperren nicht berücksichtigt |
| Leveln je Online-Stunde | 80 % (Stadt, Handel, Reparatur) | Annahme |
| Nicht angesetzt | Ringe/Medaillen/Reittier-/Hochzeitsbonus, Premium, Tode (Verlust ≤ 800.000 je Tod), Biologe, Dungeon-Abschlüsse, Gruppe | bewusst „nackt“, damit nur Tabelle + Mobs + Grundbonus wirken |

**Typische EXP/h der besten Karte je Band** (Szenario mittel; Spanne über die Stufen im Band; Werte für „langsam“ ×0,64, „schnell“ ×2, „Profi“ ×3,8):

| Band | beste Karte(n) im Modell | Ø Mobstufe | ohne Bonus | **jetzt (+50 %)** | jetzt + Event |
|---|---|---|---|---|---|
| 1–29 | Karte 1 (a1/b1/c1) → Gildenkarte → Affen-Dungeon (leicht) → Karte 2 (b3) | 3–28 | 0,02–0,73 Mio. | **0,02–1,09 Mio.** | 0,03–1,46 Mio. |
| 30–49 | Karte 2 (a3) → Dreiwege-Pass → Wüste | 29–45 | 0,75–2,44 Mio. | **1,12–3,66 Mio.** | 1,49–4,89 Mio. |
| 50–74 | Spinnendungeon 1 → Spinnendungeon 2 | 52–64 | 2,43–5,45 Mio. | **3,64–8,17 Mio.** | 4,85–10,89 Mio. |
| 75–89 | Spinnen 2 → Rote Geisterbäume (`trent02`) → Grotte 1 → Grotte 2 | 64–90 | 1,78–8,55 Mio. | **2,67–12,83 Mio.** | 3,56–17,10 Mio. |
| 90–98 | Grotte 2 (`skipia_dungeon_02`) | 90 | 6,32–8,51 Mio. | **9,49–12,76 Mio.** | 12,65–17,02 Mio. |
| 99–104 | Grotte 2 | 90 | 2,18–5,87 Mio. | **3,27–8,81 Mio.** | 4,36–11,74 Mio. |
| 105–109 | Gautamakliff (`dawnmistwood`) | 99 | 1,42–2,00 Mio. | **2,13–3,00 Mio.** | 2,83–4,01 Mio. |
| 110–119 | Donnerberge / Gautamakliff | 99–100 | 0,10–1,18 Mio. | **0,15–1,77 Mio.** | 0,20–2,36 Mio. |

Je-Stufe-Liste (Karte, Kills/h, EXP/h, Stunden) für das Szenario „jetzt | mittel“: `f07_ausgabe.txt`.

## 3a. Spielzeit je Band (Stunden online, solo)

| Band | langsam (jetzt) | **mittel (jetzt)** | schnell (jetzt) | Profi (jetzt) | mittel ohne Bonus | mittel + Event |
|---|---|---|---|---|---|---|
| 1 → 30 | 25 | **16** | 8 | 4 | 25 | 12 |
| 30 → 50 | 130 | **84** | 42 | 22 | 126 | 63 |
| 50 → 75 | 347 | **223** | 112 | 59 | 335 | 167 |
| 75 → 90 | 1.455 | **938** | 469 | 247 | 1.406 | 703 |
| 90 → 99 | 2.042 | **1.331** | 665 | 344 | 1.996 | 998 |
| 99 → 105 | 4.434 | **2.887** | 1.443 | 748 | 4.330 | 2.165 |
| 105 → 110 | 8.627 | **5.632** | 2.816 | 1.453 | 8.448 | 4.224 |
| 110 → 120 | 148.882 | **97.158** | 48.579 | 25.076 | 145.615 | 72.808 |

![Kumulierte Spielzeit](f07_kumuliert.png)

**Bezug zu `[F-09]` (Ausrüstung 75 → 90 → 110):** Mit heutigen Daten liegt die Stufe 75 bei ≈ 85–500 h, 90 bei ≈ 330–1.960 h,
110 bei ≈ 2.900–17.000 h. Der Weg 90 → 110 (mittel ≈ 9.850 h) ist im Modell **≈ 8 × so lang** wie 1 → 90 (≈ 1.260 h); ein Stufe-110-Set wäre für
fast alle Spieler unerreichbar, solange Kap. 5 (Mauer ab 100) nicht behoben ist.

## 4. Quest-EXP je Band

Ausgewertet nur Quests aus `locale_list`. `pc.give_exp2`-Zahlen direkt aus dem Quelltext; Variablen über `define NAME wert` bzw.
`name = zahl` aufgelöst. Gleiche Beträge in einer Datei werden **einmal** gezählt (fast immer Alternativ-Zweige). Stufenquest
(`levelup.quest`, Stufe 2–89, eine je Stufe): Erwartungswert aus `special.levelup_reward_exp*` (Stufe 2–20: 10 %, 21–30: 4,72 %,
31–50: 3,30 %, 51–83: 2,25 %, 84–89: 7,15 % der Stufen-EXP). Quest-EXP bekommt **keinen** Grundbonus.

| Band | EXP gebraucht | Haupt-/Nebenquests | Stufenquest | Anteil gesamt |
|---|---|---|---|---|
| 1 → 30 | 12,3 Mio. | 2,99 Mio. (24,3 %) | 0,69 Mio. (5,6 %) | **29,9 %** |
| 30 → 50 | 143 Mio. | 10,4 Mio. (7,3 %) | 4,7 Mio. (3,3 %) | **10,6 %** |
| 50 → 75 | 1,27 Mrd. | 75,2 Mio. (5,9 %) | 28,6 Mio. (2,3 %) | **8,2 %** |
| 75 → 90 | 5,52 Mrd. | 511 Mio. (9,3 %) | 283 Mio. (5,1 %) | **14,4 %** |
| 90 → 99 | 12,65 Mrd. | 1,27 Mrd. (10,0 %) | – (endet bei 89) | **10,0 %** |
| 99 → 105 | 13,25 Mrd. | 921 Mio. (7,0 %) | – | **7,0 %** |
| 105 → 110 | 11,84 Mrd. | 109 Mio. (0,9 %) | – | **0,9 %** |
| 110 → 120 | 24,54 Mrd. | 0 | – | **0 %** |

Größte Einzelposten: `new_quest_lv80` (190 Mio.), `main_quest_lv84` (147 Mio.), `new_quest_lv75` (90 Mio.), `main_quest_lv78` (84 Mio.),
`main_quest_lv90`–`98` (74–203 Mio. je Datei), `main_quest_flame_lv99`–`105` (86–214 Mio. je Datei). Unsicherheit: Zweige, die sich
nicht ausschließen, oder Wiederholungen werden unter- bzw. überschätzt (±20 % je Band realistisch). Einzelaufstellung: Funktion
`quest_exp` (mit `--json` in `f07_result.json` → `quest_details`).

## 5. Mauern (Stufen, an denen die Zeit springt)

Stunden je Stufe im Szenario „jetzt | mittel“ (aus `f07_ausgabe.txt`):

| Stufe | 60 | 70 | 73 | 74 | 75 | **76** | **77** | **78** | **79** | **81** | 82 | 85 | 90 | **91** | 95 | 99 | 100 | 104 | **105** | 110 | 115 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| h | 4,4 | 13,5 | 22,3 | 28,0 | 12,4* | **51,8** | **72,0** | **66,3** | **116** | **144** | 51,3 | 66,7 | 65,5 | **105** | 158 | 276 | 323 | 801 | **924** | 1.700 | 10.152 |

\* Stufe 75 billig wegen `new_quest_lv75` (90 Mio.).

1. **Mauer 1 – Stufe 76–81 (Kartenlücke + Tabellensprung 78):** Spinnendungeon 2 wird zu schwach (Ø Mobstufe 64 → Stufenabstand
   −10 bis −15 = 50 % … 1 %), die Nachfolgekarten sind schlecht:
   - Rote Geisterbäume (`trent02`, Mobs 74–82): 0,26–0,33 EXP je HP;
   - Teufelskatakombe (`devilcatacomb`, Mobs 79–83): **0,12–0,15 EXP je HP**;
   - Grotte 1 (`skipia_dungeon_01`, Mobs 81–89): 0,56–0,77 EXP je HP, aber erst ab ≈ 82 im Modell nutzbar.
   EXP/h fällt von ≈ 8 Mio. auf ≈ 2,7 Mio. Gleichzeitig +43 % EXP-Bedarf bei 78.
2. **Mauer 2 – Stufe 91–99:** +40 % Tabellensprung bei 91, danach +10 %/Stufe; die Grotte 2 (Ø 90) wird mit jeder Stufe schlechter
   (Stufenabstand −5 … −9 → 92 % … 70 %), eine Nachfolgekarte mit guter EXP gibt es nicht.
3. **Mauer 3 – ab ≈ 100 (bis 120): neue Karten geben zu wenig EXP.** Mobs auf Kap des Drachenfeuers / Nephritbucht / Donnerberge / Gautamakliff
   (Stufe 95–103, z. B. 3002 *Gnoll Archer* L96: 14.388 HP / 3.049 EXP) und in der Rotdrachen-Festung (Stufe 97–107) liegen bei **0,14–0,25 EXP je HP**,
   die Grotte 2 bei **0,5–1,3** (z. B. 2411 *Setaou Soldier* L91: 17.000 HP / 19.474 EXP). Normale Mobs gibt es nur bis Stufe ≈ 103,
   darüber nur Bosse/Könige (bis 110). Ab Spielerstufe ≈ 110 sind alle normalen Mobs ≥ 7–15 Stufen tiefer (85 % … 1 %).

## 6. Stufenabstand, Gruppe, Todesverlust

**Stufenabstand** (`aiPercentByDeltaLev_euckr`, Index = Mobstufe + 15 − Spielerstufe; gilt für alle Mobs, die Boss-Tabelle wird für EXP nicht benutzt):

| Mob gegenüber Spieler | −15 | −12 | −10 | −8 | −6 | −5 | −4 | −3 | −2 | −1/0 | +1 | +3 | +5 | +10 | +15 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| EXP % | 1 | 20 | 50 | 80 | 90 | 92 | 94 | 96 | 98 | 100 | 105 | 115 | 125 | 150 | 180 |

Wirkung: Ab 10 Stufen Abstand halbiert, ab 13 fast null – das ist gewollt (kein „Low-Level-Farmen“), macht aber jede **Kartenlücke**
sofort zur Mauer (Kap. 5). Mobs über der eigenen Stufe geben bis +80 % – eine Karte mit Mobs 3–5 Stufen über dem Spieler ist der
schnellste Weg, wenn die Ausrüstung reicht.

**Gruppe** (alle Mitglieder in Reichweite, gleiche Stufe; Bonus = CHN-Tabelle + 5 % nach `PARTY_ENOUGH_MINUTE_FOR_EXP_BONUS`;
Bonus nur, wenn der Kill nahe beim Leiter ist – `IsPositionNearLeader`). Annahme: Je Kopf tötet eine Gruppe 60–80 % so effizient wie solo (Überlappung, Laufen):

| Mitglieder | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|
| Gruppenbonus | +17 % | +23 % | +31 % | +45 % | +58 % | +75 % | +105 % |
| EXP je Kopf vs. solo | 0,70–0,94 | 0,74–0,98 | 0,79–1,05 | 0,87–1,16 | 0,95–1,26 | 1,05–1,40 | 1,23–1,64 |

Bei unterschiedlichen Stufen wird nach `party_exp_distribute_table` gewichtet (z. B. Stufe 90: 8.800 vs. Stufe 50: 1.800) – der
Stufenabstand gilt je Mitglied gegen den Mob. Große Gruppen brauchen entsprechend Nachschub (Karte muss 8 × so viele Kills/h liefern).
Mit dem Gegenstand „Gruppen-EXP-Bonus“ des Leiters kommen pauschal +30 % hinzu (`party.cpp` Z. 1655).

**Todesverlust:** 5 % (Stufe 1–9) … 1 % (ab 63) der Stufen-EXP, aber höchstens **800.000** (Europa-Zweig). Ab Stufe ≈ 50 unter
5 % einer Stunde Spielzeit je Tod – für die Level-Dauer bedeutungslos.

## 7. Vergleich mit offiziellen Servern (nur grob)

- Gameforge nennt für Metin2 **80–200 Stunden** für die „Hauptlevelphase bis zum Endgame“ ([Gameforge, „MMO with years of content“](https://gameforge.com/en-GB/games/mmo-with-years-content.html)) und
  „Stufe 90 in wenigen Wochen“ mit konzentriertem Grinden, Quests und optionalen EXP-Ringen ([Gameforge, Metin2 Level Guide](https://gameforge.com/en-GB/games/metin2-level-guide.html)); Stufe 1–30
  „in wenigen Stunden“ ([Gameforge, Leveling Guide 1–30](https://gameforge.com/en-GB/games/metin2-leveling-guide-1-30.html)).
- In den ersten Jahren der offiziellen Server war Stufe 99 über lange Zeit kaum erreichbar ([mein-mmo.de](https://mein-mmo.de/en/pure-nostalgia-from-2005-how-good-was-the-mmorpg-metin2-really,858076/)).
- **Einordnung:** Das Modell (jetzt, „schnell“ bis „Profi“) liegt für 1 → 30 bei 4–8 h (passt), für 1 → 90 bei 330–630 h – also
  über den heutigen offiziellen Angaben, aber unter dem frühen Offiziell-Stand. Heutige offizielle Server haben viele zusätzliche
  EXP-Quellen (Ringe, Tränke, Happy Hours, neue Karten/Dungeons mit höherer EXP), die hier bewusst fehlen. Die Zahlen sind Marketing-
  bzw. Ratgeberangaben ohne Messmethode – **nur grobe Orientierung**.

## 8. Vorschläge (Variante A am 25.12.2026 umgesetzt → Kap. 11; B und C nicht umgesetzt)

Ziel und gewünschte Spielzeit legt der Projektinhaber fest. `f07_calc.py --target "stufe:stunden,…"` rechnet für beliebige
Zielzeiten den nötigen Faktor je Abschnitt aus. Beispiel-Ziel (nur zur Veranschaulichung, „jetzt | mittel“):
30 → 15 h, 50 → 60 h, 75 → 150 h, 90 → 400 h, 99 → 700 h, 105 → 1.000 h, 110 → 1.400 h, 120 → 2.400 h:

| Abschnitt | Modell heute | Ziel | nötiger Faktor |
|---|---|---|---|
| 1 → 30 | 16 h | 15 h | 1,09 |
| 30 → 50 | 84 h | 45 h | 1,86 |
| 50 → 75 | 223 h | 90 h | 2,48 |
| 75 → 90 | 938 h | 250 h | 3,75 |
| 90 → 99 | 1.331 h | 300 h | 4,44 |
| 99 → 105 | 2.887 h | 300 h | 9,6 |
| 105 → 110 | 5.632 h | 400 h | 14,1 |
| 110 → 120 | 97.158 h | 1.000 h | 97 |

### Variante A – gezielte Korrektur der drei Mauern (empfohlen, zuerst)

Nur Daten, kleiner Eingriff, Verhältnis der übrigen Stufen bleibt. Im Modell nachgerechnet mit
`python3 f07_calc.py --variante A` (wird **nur im Speicher** angewendet, Werte in `VARIANT_A` im Skript):

1. **EXP-Tabelle glätten:** Stufe 78–98 geometrisch zwischen den unveränderten Werten von 77 (165,7 Mio.) und 99 (2,05 Mrd.),
   also gleichmäßig **+12,1 %/Stufe** statt der Sprünge +43 % (78) und +40 % (91). Beispiele: 78 → 185,8 Mio. (statt 237,0),
   85 → 413,6 Mio. (461,8), 90 → 732,6 Mio. (743,7), 91 → 821,3 Mio. (1.041), 95 → 1,30 Mrd. (1,52), 98 → 1,83 Mrd. (2,03).
2. **Mob-EXP der Karten ab Stufe 95** (vnum 3000–3899 = Kap des Drachenfeuers/Nephritbucht/Donnerberge/Gautamakliff, 6001–6009 = Rotdrachen-Festung)
   **× 4,5** (0,2 → ≈ 0,9 EXP je HP, Niveau Grotte 2).
3. **Kartenlücke 76–82:** Rote Geisterbäume (2311–2315) **× 2**, Teufelskatakombe (2501–2505) **× 3,5** (auf ≈ 0,5–0,6 EXP je HP).
4. **Stufe 110–120:** Ohne neue Mobs ab Stufe 105+ bleibt der Bereich wegen des Stufenabstands blockiert (auch mit A: ~ 40.000 h).
   Entweder `PLAYER_MAX_LEVEL` vorerst bei **105 oder 110** festlegen (passt zu `[F-09]` Stufe 110) oder neue Inhalte planen (`[F-06]`).

**Ergebnis Modell (jetzt, kumulierte Stunden):**

| Stufe | heute langsam / **mittel** / Profi | mit A langsam / **mittel** / Profi | Änderung (mittel) |
|---|---|---|---|
| 75 | 502 / **323** / 85 | 502 / **323** / 85 | – |
| 90 | 1.958 / **1.261** / 332 | 1.442 / **930** / 244 | −26 % |
| 99 | 4.000 / **2.592** / 676 | 2.748 / **1.782** / 464 | −31 % |
| 105 | 8.434 / **5.478** / 1.424 | 4.493 / **2.920** / 758 | −47 % |
| 110 | 17.061 / **11.111** / 2.877 | 6.500 / **4.230** / 1.096 | −62 % |

Abschnitte (mittel): 75 → 90: 938 → 607 h, 90 → 99: 1.331 → 852 h, 99 → 105: 2.887 → 1.138 h, 105 → 110: 5.632 → 1.309 h.
Die Kurve ist danach ohne Mauer; das **Gesamttempo** stellt man anschließend über `BONUS_EXP_PCT` ein (Variante B als Feinschliff).
- **Aufwand/Risiko:** `mob_proto.txt` (Server) und `exp_table_common` (`src/game/constants.cpp`, Neubau). Der Client bekommt die
  Stufen-EXP über `POINT_NEXT_EXP` (kein Client-Eingriff für die Tabelle; ob der Client eigene Mob-EXP-Anzeigen hat, beim Umsetzen prüfen).
  Nur auf `ki` und mit Testspielern einführen; Spieler mitten in Stufe 78–98 behalten ihre absoluten EXP (relativ dann etwas weiter).

### Variante B – nur globale Raten (schnell, kein Datenumbau)

- `BONUS_EXP_PCT` in `game.txt` anheben, z. B. 50 → 150 (Summe 250 %, × 1,67 gegenüber heute); Wochenend-Events über `[F-08]`.
- **Modell (Summe 250 %, mittel):** 75 → 194 h, 90 → 757 h, 99 → 1.555 h, 110 → 6.666 h (Profi: 51 / 199 / 406 / 1.726 h).
- Wirkung: **alle** Zeiten linear, Mauern bleiben im Verhältnis gleich; 1 → 30 wird sehr kurz (≈ 10 h mittel, 2,6 h Profi);
  110–120 bleibt blockiert (Stufenabstand).
- Vorteil: nur Konfiguration (Neustart), sofort umkehrbar, im Client als Server-Bonus sichtbar. Nachteil: löst die Ursachen nicht.
- **Kombination A + B** (`--variante A --bonus-extra 250`): 75 → 194 h, 90 → 558 h, 99 → 1.069 h, 105 → 1.752 h, 110 → 2.538 h (mittel).

### Variante C – neue EXP-Tabelle aus Zielzeiten (größerer Umbau, später)

- Zielzeiten je Band festlegen (Beispiel oben), mit `--target` die Faktoren rechnen und **Tabelle ÷ Faktor** (bzw. Mob-EXP × Faktor)
  je Abschnitt; Übergänge glätten, Ergebnis wieder durch `f07_calc.py` prüfen.
- Dazu zwingend Mob-EXP 95+ (wie A.2) und Entscheidung zur Maximalstufe – eine Tabelle allein kann den Stufenabstand ab 105 nicht ausgleichen.
- Wirkung: beliebig genau einstellbar; Aufwand: Tabelle 120 Werte + Abstimmung + längerer Test. Auch die Quest-Belohnungen
  (absolute Zahlen) müssten anteilig mitwachsen bzw. -schrumpfen.

**Quest-Belohnungen (zu A oder C):** Die Stufenquest endet bei 89 – eine Verlängerung bis 105/110 (z. B. 5–7 % der Stufen-EXP
wie 84–89) brächte 90+ etwa 5–7 % je Stufe. Die Hauptquests 30–75 liefern nur 6–7 % – hier könnten die Beträge × 2 steigen, ohne die
Kurve zu verbiegen.

## 9. Nebenbefunde (für das TODO, nicht geändert)

- **`int32`-Grenze:** `exp_table_common` ab Stufe 100 ≥ 2.150.000.000 > 2.147.483.647. `TPacketGCPointChange`/`TPacketGCPoints`
  übertragen Punkte als `int32_t` (`packet_structs.h` Z. 713) – `POINT_NEXT_EXP` kommt für Stufe ≥ 100 im Client vermutlich
  **negativ** an (EXP-Balken/Anzeige). Außerdem `int iLoss` in `char_battle.cpp` Z. 330 (hier wegen Deckel 800.000 unkritisch).
  Vor einer Maximalstufe > 99 prüfen (Vorschlag: neuer TODO-Punkt).
- **Maximalstufe** `gPlayerMaxLevel` Standard 99 (`config.cpp` Z. 127); bei Maximalstufe bekommt der Spieler keine EXP mehr
  (`char.cpp` Z. 3139). Wert in `game.txt` nicht geprüft.
- **Metin-Steine:** Eigene EXP der Steine ist sehr klein (z. B. 8026 *Metin Tu-Young* L85: 48 EXP); ihr Wert liegt in den
  gerufenen Gruppen. Gezieltes Stein-Farmen wäre ein eigenes Szenario (nicht modelliert).
- `group_group.txt`: Die Wahrscheinlichkeits-Spalte wird vom Server gelesen, aber **nicht benutzt** (`mob_manager.cpp` Z. 344–351,
  `AddMember(dwMobVnum)` ohne `prob`) – alle Gruppen einer Gruppen-Gruppe sind gleich wahrscheinlich.

## 10. Grenzen des Modells

- Kein echter Kampf: Klasse, Fertigkeiten, Ausrüstung, Mob-Schaden/Verteidigung und Laufwege stecken in zwei Zahlen (`t_ref`, `overhead`).
- Kartenwahl ist „ideal“ (jede Stufe die beste Karte, sofort dort); Zugangsbedingungen (z. B. Grotte, Spinnen 2, Dämonenturm), Dungeon-Abschlüsse und Bosse nicht als eigene Läufe gerechnet.
- Nachschub je Karte ist ein Durchschnitt über die ganze Karte; lokale Dichte (gute Spots) und Kanalzahl nicht modelliert.
- **Kalibrierung:** Nach dem Test mit echten Spielern (`/state` zeigt die Raten, `LevelLog` in der Log-DB enthält Stufe und Spielzeit)
  `t_ref`/`overhead` per `--tref-scale`/`--overhead` anpassen, bis das Modell die gemessenen Zeiten trifft – dann sind die Vorschläge
  belastbar.

## 11. Umsetzung Variante A (25.12.2026)

- **Entscheidung Projektinhaber (25.12.2026):** „EXP Abstimmung Variante A (welche Maps sind nach Grotte eingeplant?)“. Klarstellung
  (TODO `[F-07]`): Mob-EXP-Faktor ×4,5 gilt für **alle Mobs der Karten ab Stufe 95**, ausdrücklich auch 3905–3913 (Gautamakliff);
  Kartennamen nach dem deutschen Client (`cl:assets/locale/locale/de/locale_game.txt` `MAP_*`, Zuordnung `cl:assets/root/localeinfo.py`).
- **Umgesetzt:** `src@408a65e` (`src/game/constants.cpp`, EXP-Tabelle), `srv@ccf2850` (`share/conf/mob_proto.txt`, Spalte `EXP`, 101 Zeilen).
  Nicht geändert: `BONUS_EXP_PCT`, Quests, Stufenabstand, Maximalstufe, `[F-07c]`.
- **Die Stunden unten sind weiterhin ein Modell** (Annahmen Kap. 3, unverändert). Sie zeigen die Wirkung der Änderung im Verhältnis;
  absolute Zeiten erst nach Messung mit Testspielern belastbar (Kap. 10 „Kalibrierung“).

### 11.0 Kartennamen (offizieller deutscher Client) und Karten nach der Grotte

| Kartenordner (`srv:share/locale/english/map/`) | Index | `MAP_*`-Schlüssel (`localeinfo.py`) | Name im deutschen Client | früher in dieser Analyse | Mobstufen |
|---|---|---|---|---|---|
| `Metin2_map_CapeDragonHead` | 301 | `MAP_CAPE` | **Kap des Drachenfeuers** | „Drachenfeuer-Kap“ | 95–105 |
| `metin2_map_dawnmistwood` | 302 | `MAP_DAWN` | **Gautamakliff** | „Nebelwald“ | 97–110 |
| `metin2_map_BayBlackSand` | 303 | `MAP_BAY` | **Nephritbucht** | – | 95–105 |
| `metin2_map_Mt_Thunder` | 304 | `MAP_THUNDER` | **Donnerberge** | – | 97–107 |
| `metin2_map_n_flame_dungeon_01` | 351 | `MAP_N_FLAME_DUNGEON_01` | **Rotdrachen-Festung** | „Feuerdungeon“ | 97–108 |
| `metin2_map_trent02` | 68 | `MAP_TREE2` (in `de/locale_game.txt` nur `MAP_TRENT02` = „Roter Wald“) | Roter Wald | „Rote Geisterbäume“ (Mobnamen) | 74–82 |
| `metin2_map_devilcatacomb` | 216 | `MAP_DEVILCATACOMB` | „Devil's Catacomb“ (im deutschen Client unübersetzt) | „Teufelskatakombe“ | 79–83 |
| `metin2_map_skipia_dungeon_01` / `_02` | – | `MAP_SKIPIA_DUNGEON_01/02` | Grotte der Verbannung / Grotte der Verbannung 2 | „Grotte 1/2“ | 81–97 |

Nach der Grotte der Verbannung 2 (Mobs bis Stufe 97) sind im aktiven Datenstand genau die fünf Karten ab Stufe 95 eingeplant
(Kap des Drachenfeuers, Gautamakliff, Nephritbucht, Donnerberge, Rotdrachen-Festung). `MAP_DAWNMIST_DUNGEON_01`
„Verwunschener Wald“ steht nur in der Client-Namensliste (dazu im Client nur `ETC/ymir work/environment/dawnmistwood_dungeon.msenv`); Kartendaten, Server-Kartenordner und Eintrag in `map/index` gibt es nicht.

### 11.1 EXP-Tabelle (`src:src/game/constants.cpp`, `exp_table_common`)

Stufe 78–98 geometrisch zwischen den **unveränderten** Werten von Stufe 77 (165.700.000) und 99 (2.050.000.000):
`neu(L) = round(165.700.000 × q^(L−77))`, `q = (2.050.000.000 / 165.700.000)^(1/22) = 1,121130` → +12,1 % je Stufe (vorher +43 % bei 78
und +40 % bei 91). Stufe 1–77 und 99–120 unverändert; größter Tabellenwert bleibt 2.500.000.000 (< 4.294.967.295, `[F-07b]`).

| Stufe | alt | neu | Änderung | Stufe | alt | neu | Änderung |
|---|---|---|---|---|---|---|---|
| 78 | 236.990.000 | 185.771.240 | −21,6 % | 89 | 676.130.000 | 653.422.606 | −3,4 % |
| 79 | 260.650.000 | 208.273.708 | −20,1 % | 90 | 743.730.000 | 732.571.681 | −1,5 % |
| 80 | 286.780.000 | 233.501.901 | −18,6 % | 91 | 1.041.222.000 | 821.308.082 | −21,1 % |
| 81 | 315.380.000 | 261.785.984 | −17,0 % | 92 | 1.145.344.200 | 920.793.123 | −19,6 % |
| 82 | 346.970.000 | 293.496.118 | −15,4 % | 93 | 1.259.878.620 | 1.032.328.786 | −18,1 % |
| 83 | 381.680.000 | 329.047.300 | −13,8 % | 94 | 1.385.866.482 | 1.157.374.763 | −16,5 % |
| 84 | 419.770.000 | 368.904.797 | −12,1 % | 95 | 1.524.453.130 | 1.297.567.558 | −14,9 % |
| 85 | 461.760.000 | 413.590.232 | −10,4 % | 96 | 1.676.898.443 | 1.454.741.905 | −13,2 % |
| 86 | 508.040.000 | 463.688.413 | −8,7 % | 97 | 1.844.588.288 | 1.630.954.780 | −11,6 % |
| 87 | 558.740.000 | 519.854.987 | −7,0 % | 98 | 2.029.047.116 | 1.828.512.319 | −9,9 % |
| 88 | 614.640.000 | 582.825.017 | −5,2 % | | | | |

Summen: 78 → 91 5,81 → 5,25 Mrd. (−9,7 %), 91 → 99 11,91 → 10,14 Mrd. (−14,8 %), 1 → 99 19,59 → 17,26 Mrd. (−11,9 %).

**Warum dort:** Die Tabelle ist eine C++-Konstante; Locale `english` setzt keine eigene Tabelle → `exp_table_common` (Kap. 1).
Es gibt keine Konfigurationsdatei dafür – Änderung wirkt erst mit neuen `game`-Programmen. Der Client bekommt NEXT_EXP über
`POINT_NEXT_EXP` (keine Client-Tabelle).

### 11.2 Mob-EXP (`srv:share/conf/mob_proto.txt`, Spalte `EXP`)

Regel: `neu = abgerundet(alt × Faktor)` (×4,5 = `alt·9 div 2`, ×3,5 = `alt·7 div 2`, ×2), wie im Modell (`apply_variant_a`).

**Umfang (geprüft gegen `regen.txt`/`boss.txt`/`stone.txt` je Karte, `group.txt`/`group_group.txt`, Dungeon-Regen
`share/data/dungeon/flame_dungeon/fd_*.txt` und `flame_dungeon.quest`):**
- **Alle Ränge** (PAWN bis KING) – Variante A nennt die Mobs der Karten ohne Rang-Ausnahme; Bosse/Könige behalten so ihr Verhältnis zu den normalen Mobs.
- vnum 3000–3899: alle 70 vorhandenen Einträge (3001–3891; vnum 3000 existiert nicht) spawnen auf den Karten 301–304.
- 3905–3913 (Gautamakliff, Entscheidung Projektinhaber).
- **Zusätzlich nach der Regel „alle Mobs der Karten ab Stufe 95“** (außerhalb der Bereiche der Analyse, bitte bestätigen – Rücknahme = 3 Zeilen):
  **3904** *Captain Hooks* (KNIGHT 101, Gruppe 20001 auf den Donnerbergen, auch Ziel in `main_quest_lv95`),
  **6051** *Ignitor* (Ziel Stufe 4 der Rotdrachen-Festung, `flame_dungeon.quest` `LEVEL4_TARGET`), **6091** *Razador* (Endboss, `FINAL_BOSS`).
  Ohne sie wären diese drei Mobs 4,5 × schwächer belohnt als ihre Nachbarn auf derselben Karte.
- **Nicht geändert:** 3901–3903 (*Willowman*, *Eoten*, *Skouman*, KING 110 – kein Spawn in Karten, Gruppen oder Quests gefunden);
  Metin-Steine 8051–8056 (Typ STONE, eigene EXP 51 – ihr Wert liegt in den gerufenen Gruppen, die skaliert sind); Dungeon-Ziele 8057,
  20385–20393; NPCs.
- **Nebenwirkung:** 6002–6004 spawnen auch in der **Yongbi-Wüste** (`metin2_map_n_desert_01`, 4 Regen-Zeilen Gruppe 6006, Respawn 100 s)
  und geben dort ebenfalls ×4,5 (`mob_proto` gilt je vnum, nicht je Karte). Wirkung klein (Stufe 99–100, 4 Gruppen).
- 2311–2315 nur im Roten Wald, 2501–2505 nur in Devil's Catacomb (geprüft).

**Summe: 101 vnum** – 70 (3001–3891) + 10 (3904–3913) + 11 (6001–6009, 6051, 6091) je ×4,5, 5 (2311–2315) ×2, 5 (2501–2505) ×3,5:

| vnum | Name (mob_proto) | Rang | Stufe | EXP alt | EXP neu | Faktor | Karte(n) |
|---|---|---|---|---|---|---|---|
| 2311 | Red Ghost Tree | S_PAWN | 74 | 1.069 | 2.138 | ×2 | Roter Wald |
| 2312 | Red Ghost Stump | KNIGHT | 76 | 1.830 | 3.660 | ×2 | Roter Wald |
| 2313 | Red Dryad | KNIGHT | 77 | 1.854 | 3.708 | ×2 | Roter Wald |
| 2314 | Red Ghost Willow | S_KNIGHT | 80 | 3.852 | 7.704 | ×2 | Roter Wald |
| 2315 | Red Evil Tree | S_KNIGHT | 82 | 3.948 | 7.896 | ×2 | Roter Wald |
| 2501 | Jellyfish of Hell | PAWN | 79 | 739 | 2.586 | ×3,5 | Devil's Catacomb |
| 2502 | Hell Hound | S_PAWN | 80 | 896 | 3.136 | ×3,5 | Devil's Catacomb |
| 2503 | Zombie | S_PAWN | 81 | 906 | 3.171 | ×3,5 | Devil's Catacomb |
| 2504 | Hell Officer | KNIGHT | 82 | 1.526 | 5.341 | ×3,5 | Devil's Catacomb |
| 2505 | Hell Guard | KNIGHT | 83 | 1.542 | 5.397 | ×3,5 | Devil's Catacomb |
| 3001 | Gnoll Warrior | PAWN | 95 | 1.257 | 5.656 | ×4,5 | Kap des Drachenfeuers |
| 3002 | Gnoll Archer | S_PAWN | 96 | 3.049 | 13.720 | ×4,5 | Kap des Drachenfeuers |
| 3003 | Gnoll Defender | S_PAWN | 97 | 3.080 | 13.860 | ×4,5 | Kap des Drachenfeuers |
| 3004 | Gnoll Magician | KNIGHT | 98 | 9.336 | 42.012 | ×4,5 | Kap des Drachenfeuers |
| 3005 | Gnoll General | S_KNIGHT | 99 | 22.533 | 101.398 | ×4,5 | Kap des Drachenfeuers |
| 3090 | Gnoll Lord | BOSS | 103 | 112.984 | 508.428 | ×4,5 | Kap des Drachenfeuers |
| 3091 | Supreme Gnoll Guard | KING | 105 | 414.705 | 1.866.172 | ×4,5 | Kap des Drachenfeuers |
| 3101 | One-eyed Slugger | PAWN | 98 | 1.296 | 5.832 | ×4,5 | Gautamakliff, Donnerberge |
| 3102 | Cyclops Soldier | S_PAWN | 99 | 3.143 | 14.143 | ×4,5 | Gautamakliff, Donnerberge |
| 3103 | Cyclops Magician | S_PAWN | 100 | 3.175 | 14.287 | ×4,5 | Gautamakliff, Donnerberge |
| 3104 | Cyclops Executioner | KNIGHT | 101 | 9.622 | 43.299 | ×4,5 | Gautamakliff, Donnerberge |
| 3105 | General Outis | S_KNIGHT | 102 | 23.214 | 104.463 | ×4,5 | Gautamakliff, Donnerberge |
| 3190 | Arges | BOSS | 104 | 114.077 | 513.346 | ×4,5 | Donnerberge |
| 3191 | Polyphemos | KING | 106 | 418.645 | 1.883.902 | ×4,5 | Donnerberge |
| 3201 | Manticore Warrior | PAWN | 96 | 1.270 | 5.715 | ×4,5 | Kap des Drachenfeuers |
| 3202 | Manticore Soldier | S_PAWN | 97 | 3.080 | 13.860 | ×4,5 | Kap des Drachenfeuers |
| 3203 | Manticore Magus | S_PAWN | 98 | 3.111 | 13.999 | ×4,5 | Kap des Drachenfeuers |
| 3204 | Manticore Executioner | KNIGHT | 99 | 9.432 | 42.444 | ×4,5 | Kap des Drachenfeuers |
| 3205 | General Cor | S_KNIGHT | 101 | 22.987 | 103.441 | ×4,5 | Kap des Drachenfeuers |
| 3290 | Rakshasa | BOSS | 103 | 112.984 | 508.428 | ×4,5 | Kap des Drachenfeuers |
| 3291 | Martyaxwar | KING | 105 | 414.705 | 1.866.172 | ×4,5 | Kap des Drachenfeuers |
| 3301 | Lemures Warrior | PAWN | 97 | 1.283 | 5.773 | ×4,5 | Gautamakliff |
| 3302 | Lemures Soldier | S_PAWN | 98 | 3.111 | 13.999 | ×4,5 | Gautamakliff |
| 3303 | Lemures Magician | S_PAWN | 99 | 3.143 | 14.143 | ×4,5 | Gautamakliff |
| 3304 | Lemures Executioner | KNIGHT | 100 | 9.527 | 42.871 | ×4,5 | Gautamakliff |
| 3305 | Lemures General | S_KNIGHT | 101 | 22.987 | 103.441 | ×4,5 | Gautamakliff |
| 3390 | Lemures Prince | BOSS | 103 | 112.984 | 508.428 | ×4,5 | Gautamakliff |
| 3391 | Lemures Bodyguard | KING | 105 | 414.705 | 1.866.172 | ×4,5 | Gautamakliff |
| 3401 | Tritonic Moray | PAWN | 96 | 1.270 | 5.715 | ×4,5 | Nephritbucht |
| 3402 | Shark Soldier | S_PAWN | 97 | 3.080 | 13.860 | ×4,5 | Nephritbucht |
| 3403 | Tritonic Magician | S_PAWN | 98 | 3.111 | 13.999 | ×4,5 | Nephritbucht |
| 3404 | Tritonic Hunter | KNIGHT | 99 | 9.432 | 42.444 | ×4,5 | Nephritbucht |
| 3405 | Tritonic Slasher | S_KNIGHT | 101 | 22.987 | 103.441 | ×4,5 | Nephritbucht |
| 3490 | General Kappa | BOSS | 103 | 112.984 | 508.428 | ×4,5 | Nephritbucht |
| 3491 | Triton | KING | 105 | 414.705 | 1.866.172 | ×4,5 | Nephritbucht |
| 3501 | Red Thief Amazon | PAWN | 95 | 1.257 | 5.656 | ×4,5 | Kap des Drachenfeuers, Nephritbucht |
| 3502 | Red Thief Assassin | S_PAWN | 96 | 3.049 | 13.720 | ×4,5 | Kap des Drachenfeuers, Nephritbucht |
| 3503 | Red Thief Magician | S_PAWN | 97 | 3.080 | 13.860 | ×4,5 | Kap des Drachenfeuers, Nephritbucht |
| 3504 | Red Thief Executioner | KNIGHT | 98 | 9.336 | 42.012 | ×4,5 | Kap des Drachenfeuers, Nephritbucht |
| 3505 | Black General | S_KNIGHT | 99 | 22.533 | 101.398 | ×4,5 | Kap des Drachenfeuers, Nephritbucht |
| 3551 | Brutal Red Thief Amazon | PAWN | 97 | 1.283 | 5.773 | ×4,5 | Donnerberge |
| 3552 | Brut. Red Thief Assassin | S_PAWN | 98 | 3.111 | 13.999 | ×4,5 | Donnerberge |
| 3553 | Brut. Red Thief Magician | S_PAWN | 99 | 3.143 | 14.143 | ×4,5 | Donnerberge |
| 3554 | Brut.RedThiefExecutioner | KNIGHT | 100 | 9.527 | 42.871 | ×4,5 | Donnerberge |
| 3555 | White General | S_KNIGHT | 101 | 22.987 | 103.441 | ×4,5 | Donnerberge |
| 3590 | Bone Face | BOSS | 103 | 112.984 | 508.428 | ×4,5 | Kap des Drachenfeuers, Nephritbucht |
| 3591 | Red Chief | KING | 105 | 414.705 | 1.866.172 | ×4,5 | Nephritbucht |
| 3595 | Brutal Bone Face | BOSS | 105 | 115.172 | 518.274 | ×4,5 | Donnerberge |
| 3596 | Brutal Red Chief | KING | 107 | 422.585 | 1.901.632 | ×4,5 | Donnerberge |
| 3601 | Crab Warrior | PAWN | 96 | 1.270 | 5.715 | ×4,5 | Nephritbucht |
| 3602 | Scorpion Marksman | S_PAWN | 97 | 3.080 | 13.860 | ×4,5 | Nephritbucht |
| 3603 | Shrimp Soldier | S_PAWN | 98 | 3.111 | 13.999 | ×4,5 | Nephritbucht |
| 3604 | Diabolical Hermit | KNIGHT | 99 | 9.432 | 42.444 | ×4,5 | Nephritbucht |
| 3605 | Armoured Crab | S_KNIGHT | 101 | 22.987 | 103.441 | ×4,5 | Nephritbucht |
| 3690 | General Lobster | BOSS | 103 | 112.984 | 508.428 | ×4,5 | Nephritbucht |
| 3691 | King Crab | KING | 105 | 414.705 | 1.866.172 | ×4,5 | Nephritbucht |
| 3701 | Gigantic Biter | PAWN | 100 | 1.323 | 5.953 | ×4,5 | Donnerberge |
| 3702 | Gigantic Slaughterer | S_PAWN | 101 | 3.207 | 14.431 | ×4,5 | Donnerberge |
| 3703 | Gigantic Magus | S_PAWN | 103 | 3.270 | 14.715 | ×4,5 | Donnerberge |
| 3704 | Twiant | KNIGHT | 104 | 9.907 | 44.581 | ×4,5 | Donnerberge |
| 3705 | Captain Hooks | S_KNIGHT | 105 | 23.895 | 107.527 | ×4,5 | Donnerberge |
| 3790 | Gargoyle | BOSS | 106 | 116.266 | 523.197 | ×4,5 | Donnerberge |
| 3791 | King Wubba | KING | 107 | 422.585 | 1.901.632 | ×4,5 | Donnerberge |
| 3801 | Hangork | PAWN | 99 | 1.310 | 5.895 | ×4,5 | Gautamakliff |
| 3802 | Archie Ogre | S_PAWN | 100 | 3.175 | 14.287 | ×4,5 | Gautamakliff |
| 3803 | Brawl Ogre | S_PAWN | 101 | 3.207 | 14.431 | ×4,5 | Gautamakliff |
| 3804 | Ogre Magus | KNIGHT | 102 | 9.717 | 43.726 | ×4,5 | Gautamakliff |
| 3805 | General Ogg | S_KNIGHT | 103 | 23.441 | 105.484 | ×4,5 | Gautamakliff |
| 3890 | Captain Shruk | BOSS | 105 | 115.172 | 518.274 | ×4,5 | Gautamakliff |
| 3891 | The Great Ogre | KING | 107 | 422.585 | 1.901.632 | ×4,5 | Gautamakliff |
| 3904 | Captain Hooks | KNIGHT | 101 | 8.748 | 39.366 | ×4,5 | Donnerberge |
| 3905 | Mu-Shu | KING | 110 | 394.915 | 1.777.117 | ×4,5 | Gautamakliff |
| 3906 | Yah-Ki | KING | 110 | 394.915 | 1.777.117 | ×4,5 | Gautamakliff |
| 3907 | Moghu | S_PAWN | 99 | 2.858 | 12.861 | ×4,5 | Gautamakliff |
| 3908 | Carnifex | KNIGHT | 100 | 8.661 | 38.974 | ×4,5 | Gautamakliff |
| 3909 | General Albus | S_KNIGHT | 101 | 20.898 | 94.041 | ×4,5 | Gautamakliff |
| 3910 | Skeletos | BOSS | 103 | 102.713 | 462.208 | ×4,5 | Gautamakliff |
| 3911 | Aku-Boku | BOSS | 105 | 104.702 | 471.159 | ×4,5 | Gautamakliff |
| 3912 | Arboretum | BOSS | 105 | 104.702 | 471.159 | ×4,5 | Gautamakliff |
| 3913 | Sycomore | BOSS | 105 | 104.702 | 471.159 | ×4,5 | Gautamakliff |
| 6001 | Ember Flame Ghost | PAWN | 97 | 1.323 | 5.953 | ×4,5 | Rotdrachen-Festung |
| 6002 | Ember Flame Tiger | PAWN | 99 | 3.207 | 14.431 | ×4,5 | Rotdrachen-Festung, Yongbi-Wüste |
| 6003 | Ember Flame | S_PAWN | 100 | 3.270 | 14.715 | ×4,5 | Rotdrachen-Festung, Yongbi-Wüste |
| 6004 | Ember Flame Warrior | S_PAWN | 100 | 1.323 | 5.953 | ×4,5 | Rotdrachen-Festung, Yongbi-Wüste |
| 6005 | Ember Flame King | KNIGHT | 103 | 3.207 | 14.431 | ×4,5 | Rotdrachen-Festung |
| 6006 | Ember Flame Golem | KNIGHT | 103 | 3.270 | 14.715 | ×4,5 | Rotdrachen-Festung |
| 6007 | Ember Flame Beard | KNIGHT | 105 | 9.907 | 44.581 | ×4,5 | Rotdrachen-Festung |
| 6008 | Ember Flame General | S_KNIGHT | 105 | 23.895 | 107.527 | ×4,5 | Rotdrachen-Festung |
| 6009 | Ember Flame Chieftain | S_KNIGHT | 107 | 116.266 | 523.197 | ×4,5 | Rotdrachen-Festung |
| 6051 | Ignitor | S_KNIGHT | 107 | 116.266 | 523.197 | ×4,5 | Rotdrachen-Festung (Quest `flame_dungeon`) |
| 6091 | Razador | BOSS | 108 | 422.585 | 1.901.632 | ×4,5 | Rotdrachen-Festung |

**Wo die Werte wirken:** `db` liest beim Start `conf/mob_proto.txt` (`src:src/db/ClientManagerBoot.cpp` `InitializeMobTable`,
`ProtoReader.cpp` → `TMobTable.dwExp`, `uint32_t`), spiegelt sie in die Tabelle `player.mob_proto` (`MirrorMobTableIntoDB`, `replace into`)
und schickt sie an `game` (`CHARACTER::SetExp(t->dwExp)` beim Erzeugen, `char.cpp` Z. 1886). Der Datenstand in `srv:sql/player.sql`
(alte EXP-Werte) wird dadurch bei jedem `db`-Start überschrieben – **nicht geändert**.

**Client:** `cl:assets/locale/locale/*/mob_proto` enthält eine EXP-Spalte (erzeugt mit `cl-src:src/DumpProto`). Der Client liest sie in
`TMobTable.dwExp` (`cl-src:src/UserInterface/PythonNonPlayer.h` Z. 71), **benutzt sie aber nirgends** (keine weitere Fundstelle in
`cl-src/src`; Python nutzt nur `nonplayer.GetMonsterName`/`GetLevelByVID`/`GetGradeByVID` und Rang-Konstanten). → **Kein Client-Update
nötig.** Die Client-Protos zeigen weiter die alten EXP-Werte (ohne Wirkung); beim nächsten Neuerzeugen der Client-Protos (z. B. `[F-04]`)
gleichen sie sich an.

### 11.3 Überlauf-Prüfung

| Stelle | Größter Wert nach A | Grenze | Ergebnis |
|---|---|---|---|
| `TMobTable.dwExp` / `CHARACTER::GetExp` (`uint32`) | 1.901.632 (3596, 3791, 3891, 6091) | 4.294.967.295 | ok |
| `DistributeExp` `int iExpToDistribute`, Gruppe `iExp × (100 + Bonus)` | 1.901.632 × 240 (Gruppe 8 + Langzeit + Gegenstand) = 456,4 Mio. | 2.147.483.647 | ok |
| `CALCULATE_VALUE_LVDELTA` `val × Prozent` (`int`) | 1.901.632 × 180 = 342,3 Mio. | 2.147.483.647 | ok |
| `GiveExp` Bonus-Summe (`long long`), weitere Zuschläge, Deckel `NextExp/10` | ≤ 250.000.000 nach Deckel | `int` | ok |
| **`[F-07c]` Liebespunkte** `DWORD dwUpdatePoint = 2000*iExp/…` (`char_battle.cpp` Z. ~2599, `int`-Rechnung) | iExp nach allen Boni | **1.073.741** | **siehe unten** |

**Auswirkung auf `[F-07c]` (nicht behoben, eigener Schritt):** Der Überlauf tritt nur bei verheirateten Spielern auf, deren Partner online ist
(`GetMarryPartner`), und betrifft nur die Liebespunkte, nicht die EXP. Vor A brauchte es dafür Mobs mit ≥ 422.585 EXP **und** Zusatzfaktor ≥ 2,54
(z. B. Stufenabstand +15 = 180 % × Grundbonus 150 % oder Ringe/Premium). **Nach A:** Könige/Razador (1.777.117–1.901.632) liegen schon mit dem
Grundbonus allein bei 2,67–2,85 Mio. → **jeder solche Kill** eines verheirateten Spielers rechnet undefiniert; Bosse (462.208–523.197 × 150 % =
0,69–0,78 Mio.) ab Stufenabstand +5 oder mit EXP-Ring/Premium. Normale Mobs (max. 107.527) nie. → `[F-07c]` sollte vor dem Live-Betrieb der
Karten ab Stufe 95 erledigt werden.

### 11.4 Modell vorher / nachher (Szenario „Grundbonus +50 % (jetzt)“, solo, Stunden online)

Gerechnet mit `f07_calc.py` ohne Modelländerung: vorher `--ref-src 9e352dd --ref-srv 22f1a2e` (Ausgabe identisch mit `f07_ausgabe.txt`),
nachher auf den neuen Dateien (`f07_ausgabe_variante_a.txt`). Gegenprobe: `--ref-src 9e352dd --ref-srv 22f1a2e --variante A` (im Speicher)
ergibt **dieselbe** Ausgabe wie die umgesetzten Dateien.

**Stunden je Band**

| Band | langsam vorher → nachher | **mittel vorher → nachher** | schnell vorher → nachher | Profi vorher → nachher | mittel ohne Grundbonus | mittel + Event |
|---|---|---|---|---|---|---|
| 1 → 30 | 25 → 25 | **16 → 16** | 8 → 8 | 4 → 4 | 25 → 25 | 12 → 12 |
| 30 → 50 | 130 → 130 | **84 → 84** | 42 → 42 | 22 → 22 | 126 → 126 | 63 → 63 |
| 50 → 75 | 347 → 347 | **223 → 223** | 112 → 112 | 59 → 59 | 335 → 335 | 167 → 167 |
| 75 → 90 | 1.455 → 940 | **938 → 607** (−35 %) | 469 → 304 | 247 → 159 | 1.406 → 911 | 703 → 455 |
| 90 → 99 | 2.042 → 1.303 | **1.331 → 850** (−36 %) | 665 → 425 | 344 → 220 | 1.996 → 1.274 | 998 → 637 |
| 99 → 105 | 4.434 → 1.732 | **2.887 → 1.131** (−61 %) | 1.443 → 565 | 748 → 292 | 4.330 → 1.696 | 2.165 → 848 |
| 105 → 110 | 8.627 → 1.917 | **5.632 → 1.251** (−78 %) | 2.816 → 626 | 1.453 → 323 | 8.448 → 1.877 | 4.224 → 939 |
| 110 → 120 | 148.882 → 33.034 | **97.158 → 21.558** (−78 %) | 48.579 → 10.779 | 25.076 → 5.564 | 145.615 → 32.332 | 72.808 → 16.166 |

**Kumuliert bis Stufe X**

| Stufe | vorher langsam / **mittel** / schnell / Profi | nachher langsam / **mittel** / schnell / Profi |
|---|---|---|
| 75 | 502 / **323** / 162 / 85 | 502 / **323** / 162 / 85 |
| 90 | 1.958 / **1.261** / 630 / 332 | 1.442 / **930** / 465 / 244 |
| 99 | 4.000 / **2.592** / 1.296 / 676 | 2.745 / **1.780** / 890 / 464 |
| 105 | 8.434 / **5.478** / 2.739 / 1.424 | 4.477 / **2.911** / 1.455 / 755 |
| 110 | 17.061 / **11.111** / 5.555 / 2.877 | 6.394 / **4.162** / 2.081 / 1.078 |
| 120 | 165.943 / **108.269** / 54.134 / 27.952 | 39.428 / **25.720** / 12.860 / 6.642 |

![Kumulierte Spielzeit nach Variante A](f07a_kumuliert.png)

**Stunden je Stufe (mittel) an den früheren Mauern** und beste Karte nachher:

| Stufe | 75 | 76 | 77 | 78 | 79 | 80 | 81 | 82 | 85 | 90 | 91 | 95 | 99 | 100 | 104 | 105 | 108 | 110 | 112 | 115 | 119 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| vorher | 12,4 | 51,8 | 72,0 | 66,2 | 116 | 41,8 | 144 | 51,3 | 66,7 | 65,5 | 105 | 158 | 276 | 323 | 801 | 924 | 1.204 | 1.699 | 2.928 | 10.152 | 20.604 |
| nachher | 9,9 | 34,0 | 36,0 | 21,9 | 46,3 | 8,9 | 59,8 | 43,4 | 59,7 | 64,5 | 80,6 | 99,2 | 169 | 181 | 201 | 205 | 268 | 377 | 651 | 2.254 | 4.569 |

Beste Karte im Modell nachher: 75–81 Roter Wald (vorher erst ab 77), 82–85 Grotte der Verbannung, 86–91 Grotte der Verbannung 2,
**92–95 Nephritbucht**, 96–99 und 101–109 Gautamakliff, 100 und 110–115 Donnerberge, 116–119 Gautamakliff (vorher: Grotte 2 bis 104).
Devil's Catacomb wird im Modell auch mit ×3,5 nicht gewählt (Roter Wald bleibt besser), ist aber jetzt eine brauchbare Ausweichkarte.
EXP/h der besten Karte (mittel): 90–99 11,1–14,9 Mio. (vorher 9,5–12,8), 99–105 13,1–14,4 Mio. (3,3–8,8), 105–110 9,6–13,5 Mio. (2,1–3,0).

**Vergleich mit der Vorschau in Kap. 8** (nur vnum-Bereiche der Analyse): 99 → 1.782 h, 105 → 2.920 h, 110 → 4.230 h, 120 → 44.200 h (mittel).
Umgesetzt (mit 3904–3913, 6051, 6091): 1.780 / 2.911 / 4.162 / **25.720 h** – der Unterschied liegt fast nur bei 110 → 120 (Könige Stufe 110
auf dem Gautamakliff).

**Bewertung:** Die Mauern bei 78, 91 und ab 100 sind im Modell weg (keine Stufe 76–110 mehr über ≈ 380 h mittel). **110 → 120 bleibt sehr lang**
(mittel ≈ 21.600 h, Profi ≈ 5.600 h), weil es über Stufe 105 kaum Mobs gibt und der Stufenabstand die EXP drückt (Kap. 8 Punkt 4) – mit
Maximalstufe 120 (`[F-09]`) braucht dieser Bereich neue Inhalte (`[F-06]`) oder eine eigene Entscheidung. Gesamttempo danach über
`BONUS_EXP_PCT` (Variante B, nicht Teil dieses Auftrags).

### 11.5 Prüfung

- **Build:** Release (clang 18) ohne Warnung; vorher/nachher-Binaries reproduzierbar (nur `constants.cpp` neu übersetzt).
  **CI `51780733340`** (`src@408a65e`) **grün:** FreeBSD clang 23 **0 Warnungen**, MSVC **384** eindeutige Warnstellen (wie vor dem Auftrag).
- **Laufzeit** (Test-Server Kern 1, GM `KiTest`, Test-Client `/tmp/f07a/f07atest.py`, nicht im Repo; vorher = gleicher Build mit alter Tabelle
  + alte `mob_proto.txt`, nachher = `src@408a65e` + `srv@ccf2850`). Kill: `/level` auf Mobstufe (Stufenabstand 100 %), `/mob`, `/weaken`,
  ein Angriff; gemessen wird der EXP-Zuwachs aus `GC::PLAYER_POINT_CHANGE`; erwartet `MobEXP × 150 / 100` (`/state`: `RATES: EXP 150%`).

  | Fall | vorher | nachher |
  |---|---|---|
  | Stufe 77 → 78 (NEXT_EXP 165.700.000, dann +1.001 über Grenze) | Stufe 78, Rest 1.000, NEXT 236.990.000 | Stufe 78, Rest 1.000, **NEXT 185.771.240** |
  | Stufe 90 → 91 | NEXT 743.730.000 → 1.041.222.000 | **732.571.681 → 821.308.082** |
  | Stufe 98 → 99 | NEXT 2.029.047.116 → 2.050.000.000 | **1.828.512.319 → 2.050.000.000** |
  | NEXT−1 EXP → kein Aufstieg (77, 90, 98) | ok | ok |
  | 3101 *One-eyed Slugger* auf 98 | 1.944 | **8.748** (= 5.832 × 1,5) |
  | 3005 *Gnoll General* auf 99 | 33.799 | **152.097** |
  | 3705 *Captain Hooks* auf 105 | 35.842 | **161.290** |
  | 3904 *Captain Hooks* (Gruppe Donnerberge) auf 101 | 13.122 | **59.049** |
  | 3907 *Moghu* / 3909 *General Albus* (Gautamakliff) auf 99 / 101 | 4.287 / 31.347 | **19.291 / 141.061** |
  | 6001 / 6008 (Rotdrachen-Festung) auf 97 / 105 | 1.984 / 35.842 | **8.929 / 161.290** |
  | 2311 / 2315 (Roter Wald) auf 74 / 82 | 1.603 / 5.922 | **3.207 / 11.844** |
  | 2501 / 2505 (Devil's Catacomb) auf 79 / 83 | 1.108 / 2.313 | **3.879 / 8.095** |
  | Ergebnis | 21/21 PASS (5 Kills erst im zweiten Lauf mit 8 statt 3 Versuchen – Test-Client traf nicht immer) | **21/21 PASS** |

  Bosse/Könige ließen sich mit dem unbewaffneten GM nicht töten (Schaden 0 gegen Verteidigung 497); ihre Werte sind über die von `db`
  gespiegelte Tabelle geprüft: `player.mob_proto` nach dem Start mit neuer Datei – **alle 101 geänderten vnum stimmen** mit `mob_proto.txt`
  überein (z. B. 3596 1.901.632, 3905 1.777.117, 6091 1.901.632; vorher 422.585 / 394.915 / 422.585). Die Rechnung im Code ist für alle Mobs dieselbe.
- **Bestandsspieler** (`/tmp/f07a/bestand.py`): in der DB Stufe 91 mit 900.000.000 EXP (nach alter Tabelle gültig, nach neuer > NEXT 821.308.082)
  → Login zeigt 91 / 900.000.000 / 821.308.082; der nächste EXP-Zuwachs (+1) → **Stufe 92, Rest 78.691.919**, NEXT 920.793.123 (Sonderfall aus `[F-07b]`).
  Spieler mitten in Stufe 78–98 behalten ihre absoluten EXP (relativ weiter vorn); wer schon über der neuen Grenze liegt, steigt beim nächsten Kill auf.
- **Regression** (nachher-Build + neue `mob_proto.txt`): `reg5.sh` an: `tload.py` 11/11, `tadmin.py` 38/38, `flow2b.py` (Kernwechsel hin/zurück,
  `view_equip` 426), `actions.py` „alive after 65 commands: True“ ohne Rahmungsfehler, `t2d16.py` 51/51, Fuzzer 4/4 „alive“; `t2d.py all` 51/51;
  `/tmp/n6/sw.py` 15/15; `/tmp/f03/dup.py` 13 Fälle ohne FAIL; `/tmp/f07b/exptest.py` a 12/12, b 1/1 (Erwartungen unverändert – betreffen nur
  Stufe ≥ 99, deren Werte gleich bleiben; Modus q braucht die entfernte Test-Quest `f07b_test` und wurde nicht ausgeführt).
- **Zurückgesetzt:** Laufzeit `/tmp/rt` (`mob_proto.txt`, `game`, `db`, `CONFIG`) wie vor dem Auftrag; Test-DB `player` aus dem Abzug vom
  Auftragsbeginn; Test-MariaDB beendet.

### 11.6 Offene Punkte
- ⚑ **Einspielen (Projektinhaber):** neue `game`-Programme (alle Kerne, EXP-Tabelle) **und** neue `share/conf/mob_proto.txt` (danach `db` und
  Kerne neu starten). Kein DB-Skript, kein Client-Update.
- ⚑ **Bestätigen:** 3904, 6051, 6091 zusätzlich ×4,5 (Kap. 11.2); Nebenwirkung Yongbi-Wüste (6002–6004).
- `[F-07c]` (Liebespunkte) wird durch die Könige ab jetzt regelmäßig ausgelöst – vor Live-Betrieb beheben (eigener Schritt).
- Stufe 110 → 120 bleibt lang (Kap. 11.4) – Entscheidung/neue Inhalte (`[F-06]`). Feinabstimmung des Gesamttempos über `BONUS_EXP_PCT` (Variante B)
  erst nach Messung mit Testspielern.
- Nebenbefund Client (nicht geändert): `cl:assets/root/localeinfo.py` ordnet `metin2_map_trent02` dem Schlüssel `MAP_TREE2` zu, den
  `de/locale_game.txt` nicht kennt (dort `MAP_TRENT02` „Roter Wald“) – Kartenname des Roten Walds im Client prüfen (`[F-04]`).
