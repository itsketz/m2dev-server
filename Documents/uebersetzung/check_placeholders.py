#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Prüft Übersetzungs-Prüflisten (CSV, UTF-8, Trennzeichen ';').

Aufruf:
    python3 check_placeholders.py 2b14_fehlende_texte.csv [weitere.csv ...]
    python3 check_placeholders.py --leer-erlaubt Hinweis datei.csv

Geprüft wird je Datei:
  1. Pflichtspalten vorhanden (mindestens "Schlüssel"; Textspalten sind alle
     Spalten "Englisch", "Deutsch" und weitere Sprachspalten, die mit --text
     angegeben werden).
  2. Keine leeren Felder (außer in Spalten, die mit --leer-erlaubt
     freigegeben sind; Standard: "Hinweis").
  3. Keine doppelten Schlüssel (exakter Vergleich, Groß-/Kleinschreibung zählt).
  4. Platzhalter (printf-Format, wie sie `ChatPacket`/`snprintf` lesen) jeder
     Textspalte stimmen in Anzahl, Reihenfolge und Typ mit dem Schlüssel
     überein. Verglichen wird die Umwandlung samt Längenangabe (z. B. `d`,
     `ld`, `s`, `u`, `.1f` → `f`); Flags/Breite/Genauigkeit sind egal.
     `%%` (wörtliches Prozentzeichen) zählt nicht als Platzhalter, ein
     einzelnes `%` ohne gültige Umwandlung ist ein Fehler.
  5. Optional (Spalte "Quelle"): nur bekannte Kategorien.

Zusätzlich ([F-04a]) Server-Textdateien direkt prüfen:
    python3 check_placeholders.py --locale-string share/locale/english/locale_string.txt \
                                  --locale-string share/locale/english/locale_string_de.txt
  Gelesen wie im Server (`src/game/locale.cpp`: Paare "Schlüssel"; "Text";, `\"` und `\n`,
  andere Zeilen werden übersprungen). Geprüft: Platzhalter Text = Schlüssel (wie oben),
  doppelte Schlüssel (Warnung, der Server nimmt den ersten). Der Server lädt Einträge mit
  abweichenden Platzhaltern seit [F-04a] gar nicht (`syserr` „LOCALE_PLACEHOLDER“).

Rückgabewert: 0 = alles in Ordnung, 1 = Fehler gefunden, 2 = Aufruf-/Dateifehler.
Nur Python-Standardbibliothek.
"""
import argparse
import csv
import re
import sys

# printf-Umwandlung: %[flags][breite][.genauigkeit][länge]umwandlung
SPEC = re.compile(
    r"%(?P<all>%|(?P<flags>[-+ #0]*)(?P<width>\*|\d+)?(?:\.(?P<prec>\*|\d+))?"
    r"(?P<len>hh|h|ll|l|z|j|t|L)?(?P<conv>[diouxXeEfgGcspn]))"
)

QUELLEN = (
    "vorhanden (Platzhalter angepasst)",
    "vorhanden (Leerzeichen abweichend)",
    "bereits englisch",
    "eigene Übersetzung",
)


def placeholders(text):
    """Liefert (Liste der Platzhalter, Anzahl %%, Liste einzelner %-Positionen)."""
    found, literal, pos = [], 0, 0
    stray = []
    while True:
        i = text.find("%", pos)
        if i < 0:
            break
        m = SPEC.match(text, i)
        if not m:
            stray.append(i)
            pos = i + 1
            continue
        if m.group("all") == "%":
            literal += 1
        else:
            found.append((m.group("len") or "") + m.group("conv"))
        pos = m.end()
    return found, literal, stray


def check_file(path, text_cols_extra, allow_empty):
    errors, warnings = [], []
    try:
        fh = open(path, encoding="utf-8-sig", newline="")
    except OSError as exc:
        print(f"{path}: kann nicht gelesen werden: {exc}")
        return None
    with fh:
        reader = csv.DictReader(fh, delimiter=";")
        cols = reader.fieldnames or []
        if "Schlüssel" not in cols:
            print(f"{path}: Spalte 'Schlüssel' fehlt (gefunden: {cols})")
            return None
        text_cols = [c for c in cols if c in ("Englisch", "Deutsch")] + [
            c for c in text_cols_extra if c in cols
        ]
        if not text_cols:
            warnings.append("keine Textspalte (Englisch/Deutsch) – nur Leer-/Doppelprüfung")
        seen = {}
        rows = 0
        for lineno, row in enumerate(reader, start=2):
            rows += 1
            if None in row:  # mehr Felder als Kopfzeile
                errors.append(f"Z. {lineno}: mehr Felder als Spalten ({row[None]!r})")
            nr = row.get("Nr") or f"Z.{lineno}"
            for c in cols:
                v = row.get(c)
                if (v is None or v.strip() == "") and c not in allow_empty:
                    errors.append(f"Nr {nr}: Feld '{c}' leer")
            key = row.get("Schlüssel") or ""
            if key in seen:
                errors.append(f"Nr {nr}: Schlüssel doppelt (zuerst Nr {seen[key]}): {key!r}")
            else:
                seen[key] = nr
            kph, klit, kstray = placeholders(key)
            if kstray:
                warnings.append(f"Nr {nr}: einzelnes '%' im Schlüssel an Stelle {kstray}")
            for c in text_cols:
                val = row.get(c) or ""
                if not val:
                    continue
                vph, vlit, vstray = placeholders(val)
                if vph != kph:
                    errors.append(
                        f"Nr {nr}: Platzhalter in '{c}' {vph} passen nicht zum Schlüssel {kph}"
                    )
                if vstray:
                    errors.append(f"Nr {nr}: einzelnes '%' in '{c}' an Stelle {vstray} (als Format gelesen!)")
                if vlit != klit:
                    warnings.append(f"Nr {nr}: Anzahl '%%' in '{c}' ({vlit}) ≠ Schlüssel ({klit})")
                if val != val.strip():
                    warnings.append(f"Nr {nr}: '{c}' hat Leerzeichen am Anfang/Ende")
            q = row.get("Quelle")
            if q is not None and q.strip():
                if not (q in QUELLEN or q.startswith("offiziell (Quelle: ")):
                    errors.append(f"Nr {nr}: unbekannte Quelle {q!r}")
    return rows, errors, warnings


def parse_locale_string(path):
    """Liest locale_string*.txt wie der Server (Paare "Schlüssel"; "Text";)."""
    data = open(path, "rb").read().decode("utf-8-sig")
    n = len(data)

    def read_str(i):
        j, quote, out = i, False, []
        while j < n:
            c = data[j]
            if quote and c == "\\" and j + 1 < n and data[j + 1] == '"':
                out.append('"')
                j += 2
                continue
            if c == '"':
                quote = not quote
                j += 1
                continue
            if not quote and c == ";":
                return "".join(out), j + 1
            if quote:
                if c == "\\" and j + 1 < n and data[j + 1] == "n":
                    out.append("\n")
                    j += 2
                    continue
                out.append(c)
            j += 1
        return None, n

    pairs, i = [], 0
    while i < n:
        if data[i] == '"':
            k, i = read_str(i)
            while i < n and data[i] in "\r\n ":
                i += 1
            if k is None or i >= n or data[i] != '"':
                break
            v, i = read_str(i)
            if v is None:
                break
            pairs.append((k, v))
        else:
            j = data.find("\n", i)
            i = n if j < 0 else j + 1
    return pairs


def check_locale_string(path):
    errors, warnings = [], []
    try:
        pairs = parse_locale_string(path)
    except (OSError, UnicodeDecodeError) as exc:
        print(f"{path}: kann nicht gelesen werden: {exc}")
        return None
    seen = set()
    for idx, (key, val) in enumerate(pairs, start=1):
        if key in seen:
            warnings.append(f"Eintrag {idx}: Schlüssel doppelt (Server nimmt den ersten): {key!r}")
        seen.add(key)
        kph, _, kstray = placeholders(key)
        vph, _, vstray = placeholders(val)
        if vph != kph:
            errors.append(f"Eintrag {idx}: Platzhalter {vph} passen nicht zum Schlüssel {kph}: {key!r} -> {val!r}")
        if vstray:
            errors.append(f"Eintrag {idx}: einzelnes '%' im Text an Stelle {vstray} (als Format gelesen!): {val!r}")
        if kstray:
            warnings.append(f"Eintrag {idx}: einzelnes '%' im Schlüssel an Stelle {kstray} (Text ist maßgeblich): {key!r}")
        if any(m.group("conv") == "n" for m in SPEC.finditer(val)):
            errors.append(f"Eintrag {idx}: %n im Text: {val!r}")
    return len(pairs), errors, warnings


def main():
    ap = argparse.ArgumentParser(description="Prüft Platzhalter, doppelte Schlüssel und leere Felder in Übersetzungs-CSVs.")
    ap.add_argument("csv", nargs="*", help="CSV-Datei(en), UTF-8, ';' getrennt")
    ap.add_argument("--locale-string", action="append", default=[],
                    help="Server-Textdatei locale_string*.txt prüfen (mehrfach möglich)")
    ap.add_argument("--text", action="append", default=[], help="weitere Textspalte prüfen (mehrfach möglich)")
    ap.add_argument("--leer-erlaubt", action="append", default=None,
                    help="Spalte darf leer sein (mehrfach möglich; Standard: Hinweis)")
    args = ap.parse_args()
    allow_empty = set(args.leer_erlaubt) if args.leer_erlaubt is not None else {"Hinweis"}
    if not args.csv and not args.locale_string:
        ap.error("keine Datei angegeben")
    rc = 0
    jobs = [(p, False) for p in args.csv] + [(p, True) for p in args.locale_string]
    for path, is_ls in jobs:
        res = check_locale_string(path) if is_ls else check_file(path, args.text, allow_empty)
        if res is None:
            rc = max(rc, 2)
            continue
        rows, errors, warnings = res
        status = "OK" if not errors else "FEHLER"
        unit = "Einträge" if is_ls else "Zeilen"
        print(f"{path}: {rows} {unit}, {len(errors)} Fehler, {len(warnings)} Warnungen – {status}")
        for e in errors:
            print("  FEHLER  ", e)
        for w in warnings:
            print("  Warnung ", w)
        if errors:
            rc = max(rc, 1)
    return rc


if __name__ == "__main__":
    sys.exit(main())
