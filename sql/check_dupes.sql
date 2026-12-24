-- [F-03] Konsistenzpruefung Items/Yang (nur lesend, aendert nichts).
-- Aufruf (Server darf laufen; aussagekraeftig erst nach dem Beenden von db, weil db Spieler und Items
-- bis zu einigen Minuten im Speicher haelt und erst dann schreibt):
--   mysql -u <admin> -p player < sql/check_dupes.sql
-- Jede Abfrage sollte KEINE Zeile liefern (Ausnahme: Abschnitt 6 ist eine Uebersicht).
-- Treffer sind ein Hinweis, kein Beweis: im Item-Log (log.log, Spalte what = Item-ID) nachsehen,
-- woher das Item kam (z. B. EXCHANGE_GIVE/EXCHANGE_TAKE, SAFEBOX PUT/GET, SHOP_BUY, ITEM_SPLIT).

-- 1. Zwei Items auf demselben Platz (Besitzer, Fenster, Position). Lager/Itemshop gehoeren dem Konto,
--    alles andere dem Charakter. Typisches Zeichen eines wiederbelebten oder doppelt gespeicherten Items.
SELECT '1 gleicher Platz' AS pruefung, owner_id, `window`, pos, COUNT(*) AS anzahl, GROUP_CONCAT(id) AS ids
FROM item
GROUP BY owner_id, `window`, pos
HAVING COUNT(*) > 1;

-- 2. Items ohne gueltigen Besitzer (Charakter bzw. Konto existiert nicht mehr).
SELECT '2 Besitzer fehlt (Charakter)' AS pruefung, i.id, i.owner_id, i.`window`, i.vnum, i.count
FROM item i LEFT JOIN player p ON p.id = i.owner_id
WHERE i.`window` NOT IN ('SAFEBOX', 'MALL') AND p.id IS NULL;

SELECT '2 Besitzer fehlt (Konto)' AS pruefung, i.id, i.owner_id, i.`window`, i.vnum, i.count
FROM item i LEFT JOIN player_index x ON x.id = i.owner_id
WHERE i.`window` IN ('SAFEBOX', 'MALL') AND x.id IS NULL;

-- 3. Unmoegliche Anzahl (0 oder ueber 200; Spalte ist tinyint unsigned).
SELECT '3 Anzahl' AS pruefung, id, owner_id, `window`, pos, vnum, count
FROM item
WHERE count = 0 OR count > 200;

-- 4. Nicht stapelbare Items mit identischen Boni und Sockeln (vnum + alle Sockel + alle Boni gleich,
--    mindestens ein Bonus gesetzt). Zufallsboni wiederholen sich praktisch nie - ein Treffer ist ein
--    starker Hinweis auf eine Kopie. Items ohne Boni (frisch gekauft) werden bewusst nicht gezaehlt.
SELECT '4 gleiche Boni' AS pruefung, vnum, socket0, socket1, socket2,
       attrtype0, attrvalue0, attrtype1, attrvalue1, attrtype2, attrvalue2,
       COUNT(*) AS anzahl, GROUP_CONCAT(CONCAT(id, '@', owner_id, '/', `window`)) AS items
FROM item
WHERE attrtype0 <> 0
GROUP BY vnum, socket0, socket1, socket2,
         attrtype0, attrvalue0, attrtype1, attrvalue1, attrtype2, attrvalue2,
         attrtype3, attrvalue3, attrtype4, attrvalue4, attrtype5, attrvalue5, attrtype6, attrvalue6
HAVING COUNT(*) > 1;

-- 5. Yang ausserhalb des erlaubten Bereichs (GOLD_MAX = 2.000.000.000, src/common/length.h).
SELECT '5 Yang' AS pruefung, id, name, gold
FROM player
WHERE gold < 0 OR gold >= 2000000000;

-- 6. Uebersicht (keine Fehlerpruefung): Gesamt-Yang und die 20 reichsten Charaktere. Vor und nach
--    einem Wartungsfenster vergleichen; ein Sprung ohne Erklaerung (Event, GM) verdient einen Blick
--    ins Log (log.log how IN ('EXCHANGE_GOLD_GIVE','EXCHANGE_GOLD_TAKE','DROP_GOLD','OVERFLOW_GOLD')).
SELECT '6 Gesamt-Yang' AS uebersicht, COUNT(*) AS charaktere, SUM(gold) AS yang FROM player;
SELECT '6 reichste' AS uebersicht, id, name, gold FROM player ORDER BY gold DESC LIMIT 20;
