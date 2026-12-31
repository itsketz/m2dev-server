#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Prüft die Quest-Texte translate.lua / translate_<xx>.lua ([F-04b]).

Aufruf (aus m2dev-server):
    python3 Documents/uebersetzung/check_translate.py                 # en + de
    python3 Documents/uebersetzung/check_translate.py --lang de --lang fr
    python3 Documents/uebersetzung/check_translate.py --list-missing   # fehlende Schlüssel je Sprache ausgeben
    python3 Documents/uebersetzung/check_translate.py --csv out.csv    # Befunde als CSV (';', UTF-8)

Gelesen wird wie im Server (src/game/quest_language.cpp lädt die Dateien mit Lua):
`gameforge.<a>.<b> = "Text"` bzw. `= {}`, Lua-Zeichenketten in doppelten Anführungszeichen
mit Lua-Escapes, Kommentar `--` am Zeilenende. Basis ist translate.lua (Sprache en, auch
Rückfall für alle anderen Sprachen).

Fehler (Rückgabewert 1):
  E-PARSE    Zeile nicht lesbar (weder Zuweisung noch Kommentar/Leerzeile)
  E-UTF8     Datei kein gültiges UTF-8 (der Client erwartet UTF-8, wie locale_game.txt)
  E-CTRL     Steuerzeichen 0x1B/0x1D/0x1F im Text (Trennzeichen des Mehrsprachen-Texts [F-04a])
  E-TYPE     Schlüssel ist Tabelle {} statt Text, obwohl eine Quest ihn als Text benutzt
             (en: Tabelle, andere Sprache Text; bzw. xx: Tabelle, en Text)
  E-FORMAT   Text wird mit string.format benutzt und
               - enthält eine in Lua ungültige Umwandlung (Lua-Fehler beim Aufruf), oder
               - braucht mehr Argumente, als eine Aufrufstelle übergibt (Lua-Fehler "no value").
             Geprüft für jede Sprache gegen die Aufrufstellen (nicht gegen den englischen Text:
             mehrere englische Texte haben Platzhalter verloren, die deutschen nicht).
  E-CONCAT   Text mit Platzhalter (%s, %d, ... in irgendeiner translate*.lua) wird von einer Quest ohne
             string.format angehängt: mit `..` oder als weiteres Argument von say/say_title/say_reward/
             raw_script (der Platzhalter stünde wörtlich im Dialog, [B4-12]). Immer alle Sprachen.
  E-NOFORMAT Text mit Platzhalter wird von einer Quest direkt ausgegeben, also nicht als erstes Argument von
             string.format (say, say_title, q.set_counter_name, send_letter, ..., [B4-15]). Gezählt werden nur
             Platzhalter ohne Flags (%s, %d, %.1f), damit z. B. ungarisch „100%-os“ nicht zählt. Ausgenommen
             ist die reine Zuweisung in locale.lua. Immer alle Sprachen.
Warnungen (kein Fehler):
  W-MISSING  Schlüssel fehlt in der Sprache (Server zeigt Englisch)
  W-EXTRA    Schlüssel nur in der Sprache (nie benutzt, solange er in translate.lua fehlt)
  W-PH       Text ohne string.format mit abweichenden %-Folgen (wird wörtlich angezeigt)
  W-CALL     Aufrufstelle übergibt zu wenige Argumente, obwohl alle Sprachen und andere
             Aufrufstellen übereinstimmen (Fehler der Quest, nicht des Textes)
  W-TYPE     wie E-TYPE, Schlüssel aber von keiner Quest benutzt
  W-INTSTR   gleiche Anzahl, andere Art (%d ↔ %s) – Lua (mit 5.0-Schicht) formatiert Zahlen mit beiden
  W-ARGS     Aufrufstelle übergibt mehr Argumente als der Text liest (Angabe fehlt in der Anzeige);
             für xx nur, wenn der Text weniger Platzhalter hat als der englische
  W-EMPTY    Text leer bzw. nur Leerzeichen, obwohl der englische Text Wörter hat
  W-LANG     (de) Text vermutlich französisch (é, è, „vous“, „Entrer“ …)
  W-SAME     Text gleich dem englischen (mindestens 4 Wörter) – vermutlich nicht übersetzt
  W-MOJIBAKE typische Zeichen doppelt kodierter UTF-8-Texte (Ã¤, â€ …)

Benutzungsstellen: alle *.quest, questlib.lua, GFquestlib.lua, locale.lua unter
share/locale/english/quest (auch nicht in locale_list eingetragene Quests). Erkannt wird
`string.format(gameforge.<a>.<b>, …)` und `string.format(locale.<x>, …)` mit locale.<x> =
gameforge.<…> aus locale.lua.

Nur Python-Standardbibliothek.
"""
import argparse
import csv
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
LOCALE_DIR = os.path.join(ROOT, "share", "locale", "english")
QUEST_DIR = os.path.join(LOCALE_DIR, "quest")

ASSIGN = re.compile(r'^(gameforge(?:\.[A-Za-z0-9_]+)+)\s*=\s*(.*?)\s*$')
OTHER_OK = re.compile(r'^(?:--.*|exportTestForCharset\s*=\s*".*"|gameforge\s*=\s*\{\})$')
ESC = {'n': '\n', 't': '\t', 'r': '\r', '\\': '\\', '"': '"', "'": "'",
       'a': '\a', 'b': '\b', 'f': '\f', 'v': '\v'}


class ParseError(Exception):
    pass


def lua_string(src):
    """Lua-Zeichenkette in doppelten Anführungszeichen am Anfang von src -> (Text, Rest)."""
    if not src.startswith('"'):
        raise ParseError("kein Text in doppelten Anführungszeichen")
    out, i = [], 1
    while i < len(src):
        c = src[i]
        if c == '"':
            return ''.join(out), src[i + 1:].strip()
        if c == '\\':
            if i + 1 >= len(src):
                raise ParseError("Escape am Zeilenende")
            n = src[i + 1]
            if n in ESC:
                out.append(ESC[n])
                i += 2
                continue
            if n.isdigit():
                j, d = i + 1, ''
                while j < len(src) and len(d) < 3 and src[j].isdigit():
                    d += src[j]
                    j += 1
                if int(d) > 255:
                    raise ParseError("Escape \\%s > 255" % d)
                out.append(chr(int(d)))
                i = j
                continue
            raise ParseError("unbekanntes Escape \\%s" % n)
        out.append(c)
        i += 1
    raise ParseError("Anführungszeichen nicht geschlossen")


def load(path, findings, lang):
    """-> (texte {schlüssel: (text, zeile)}, tabellen {schlüssel: zeile})"""
    texts, tables = {}, {}
    try:
        raw = open(path, 'rb').read()
        data = raw.decode('utf-8')
    except UnicodeDecodeError as e:
        findings.append(('E-UTF8', lang, os.path.basename(path), 0, str(e)))
        data = raw.decode('utf-8', errors='replace')
    if data.startswith('\ufeff'):
        findings.append(('W-MOJIBAKE', lang, '(BOM)', 1, 'Datei beginnt mit BOM'))
        data = data[1:]
    for no, line in enumerate(data.split('\n'), 1):
        s = line.strip().rstrip('\r')
        if not s or OTHER_OK.match(s):
            continue
        m = ASSIGN.match(s)
        if not m:
            findings.append(('E-PARSE', lang, '', no, s[:80]))
            continue
        key, val = m.group(1), m.group(2)
        if val == '{}' or val.startswith('{}'):
            tables[key] = no
            continue
        try:
            text, rest = lua_string(val)
            if rest not in ('', ';') and not rest.startswith('--') and not rest.startswith(';'):
                raise ParseError("Rest nach dem Text: %r" % rest[:30])
        except ParseError as e:
            findings.append(('E-PARSE', lang, key, no, str(e)))
            continue
        texts[key] = (text, no)
    return texts, tables


# Lua-5.5-string.format (lstrlib.c str_format/getformat): nach '%' Zeichen aus "-+#0 123456789."
# und dann die Umwandlung; gültig: c d i u o x X a A f e E g G p q s
SPAN = set("-+#0 123456789.")
# typische Merkmale französischer Texte (in translate_de.lua gefunden, [F-04b])
FRENCH = re.compile(r"[éèêàçœ’]|\b(vous|votre|Entrer|Annuler|Peut-être|Temps restant|Tâche)\b")

KIND = {'d': 'int', 'i': 'int', 'u': 'int', 'o': 'int', 'x': 'int', 'X': 'int', 'c': 'int',
        'a': 'num', 'A': 'num', 'f': 'num', 'e': 'num', 'E': 'num', 'g': 'num', 'G': 'num',
        's': 'str', 'q': 'q', 'p': 'p'}


def lua_format_sig(text):
    """-> (liste der Arten, liste ungültiger Umwandlungen)"""
    sig, bad = [], []
    i = 0
    while True:
        i = text.find('%', i)
        if i < 0:
            break
        if text[i + 1:i + 2] == '%':
            i += 2
            continue
        j = i + 1
        while j < len(text) and text[j] in SPAN:
            j += 1
        conv = text[j] if j < len(text) else ''
        spec = text[i:j + 1]
        if conv not in KIND or len(spec) > 22:
            bad.append(spec if spec else '%')
            sig.append('?')
        else:
            if conv == 'q' and len(spec) > 2:
                bad.append(spec)
            sig.append(KIND[conv])
        i = j + 1
    return sig, bad


def printf_like(text):
    return re.findall(r'%[-+ #0]*\d*(?:\.\d+)?[a-zA-Z]', text.replace('%%', ''))


def split_args(s):
    """Argumente eines Aufrufs ab der öffnenden Klammer -> Liste (Text je Argument)."""
    depth, cur, args, i = 0, '', [], 0
    quote = None
    while i < len(s):
        c = s[i]
        if quote:
            cur += c
            if c == '\\':
                cur += s[i + 1:i + 2]
                i += 2
                continue
            if c == quote:
                quote = None
        elif c in '"\'':
            quote = c
            cur += c
        elif c in '([{':
            depth += 1
            if depth > 1:
                cur += c
        elif c in ')]}':
            depth -= 1
            if depth == 0:
                args.append(cur.strip())
                return args
            cur += c
        elif c == ',' and depth == 1:
            args.append(cur.strip())
            cur = ''
        else:
            if depth >= 1:
                cur += c
        i += 1
    return None


def scan_usage():
    """-> {schlüssel: [(datei, zeile, anzahl_argumente)]} für string.format-Formate."""
    locale_map = {}
    lpath = os.path.join(QUEST_DIR, 'locale.lua')
    if os.path.exists(lpath):
        for line in open(lpath, encoding='utf-8', errors='replace'):
            m = re.match(r'\s*(locale(?:\.[A-Za-z0-9_]+)+)\s*=\s*(gameforge(?:\.[A-Za-z0-9_]+)+)\s*$', line)
            if m:
                locale_map[m.group(1)] = m.group(2)
    files = [f for f in sorted(os.listdir(QUEST_DIR)) if f.endswith('.quest')]
    files += ['questlib.lua', 'GFquestlib.lua', 'locale.lua']
    usage = {}
    for f in files:
        p = os.path.join(QUEST_DIR, f)
        if not os.path.exists(p):
            continue
        text = open(p, encoding='utf-8', errors='replace').read()
        lines = text.split('\n')
        for no, line in enumerate(lines, 1):
            code = line.split('--', 1)[0] if '--' in line and '"' not in line.split('--', 1)[0] else line
            for m in re.finditer(r'string\.format\s*\(', code):
                rest = code[m.end() - 1:]
                k = 1
                while split_args(rest) is None and no - 1 + k < len(lines) and k < 6:
                    rest += ' ' + lines[no - 1 + k]
                    k += 1
                args = split_args(rest)
                if not args:
                    continue
                first = args[0].replace(' ', '')
                key = None
                if re.fullmatch(r'gameforge(?:\.[A-Za-z0-9_]+)+', first):
                    key = first
                elif first in locale_map:
                    key = locale_map[first]
                if key:
                    usage.setdefault(key, []).append((f, no, len(args) - 1))
    return usage


def scan_all_keys():
    """Alle Schlüssel, auf die Quests/Bibliotheken zugreifen (gameforge.<…>). In locale.lua zählt
    eine einfache Zuweisung locale.<x> = gameforge.<y> nur, wenn locale.<x> irgendwo benutzt wird."""
    refs = re.compile(r'gameforge(?:\s*\.\s*[A-Za-z0-9_]+)+')
    keys, texts = set(), []
    files = [f for f in os.listdir(QUEST_DIR) if f.endswith('.quest')] + ['questlib.lua', 'GFquestlib.lua']
    for f in files:
        p = os.path.join(QUEST_DIR, f)
        if os.path.exists(p):
            texts.append(open(p, encoding='utf-8', errors='replace').read())
    code = '\n'.join(l for t in texts for l in t.split('\n') if not l.lstrip().startswith('--'))
    keys.update(k.replace(' ', '') for k in refs.findall(code))
    lpath = os.path.join(QUEST_DIR, 'locale.lua')
    if os.path.exists(lpath):
        lines = open(lpath, encoding='utf-8', errors='replace').read().split('\n')
        rest = '\n'.join(lines)
        for line in lines:
            if line.lstrip().startswith('--'):
                continue
            m = re.match(r'\s*(locale(?:\.[A-Za-z0-9_]+)+)\s*=\s*(gameforge(?:\.[A-Za-z0-9_]+)+)\s*$', line)
            if m:
                name = m.group(1)
                pat = re.compile(r"(?<![A-Za-z0-9_.])" + re.escape(name) + r"(?![A-Za-z0-9_])")
                if pat.search(code) or len(pat.findall(rest)) > 1:
                    keys.add(m.group(2))
            else:
                keys.update(k.replace(' ', '') for k in refs.findall(line))
    return keys


# echter Platzhalter; ohne Leerzeichen-Flag, damit "10% of" nicht zählt
PLACEHOLDER = re.compile(r'%[-+#0]*\d*(?:\.\d+)?[cdiouxXaAfeEgGsq]')
SAY_CALLS = ('say', 'say_title', 'say_reward', 'raw_script')
# fuer E-NOFORMAT ohne Flags
PLAIN_PLACEHOLDER = re.compile(r'%\d*(?:\.\d+)?[cdiouxXfgsq]')


def strip_code(text):
    """Kommentare entfernen und Zeichenketten leeren; Zeilenumbrüche bleiben (Zeilennummern)."""
    def sub(m):
        t = m.group(0)
        if t.startswith('--'):
            return '\n' * t.count('\n')
        return t[0] + t[0]
    return re.sub(r'--\[\[.*?\]\]|--[^\n]*|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'', sub, text, flags=re.S)


def enclosing_call(code, pos):
    """Name des Aufrufs, in dessen Argumentliste pos steht, und ob dieser mehrere Argumente hat."""
    depth, commas, i = 0, 0, pos - 1
    while i >= 0:
        c = code[i]
        if c in ')]}':
            depth += 1
        elif c in '([{':
            if depth == 0:
                break
            depth -= 1
        elif c == ',' and depth == 0:
            commas += 1
        i -= 1
    if i < 0 or code[i] != '(':
        return None, False
    name = re.search(r'([A-Za-z_][A-Za-z0-9_.]*)\s*$', code[max(0, i - 80):i])
    depth, j = 0, pos
    while j < len(code):
        c = code[j]
        if c in '([{':
            depth += 1
        elif c in ')]}':
            if depth == 0:
                break
            depth -= 1
        elif c == ',' and depth == 0:
            commas += 1
        j += 1
    return (name.group(1) if name else None), commas > 0


def scan_concat():
    """-> [(art, schlüssel, datei, zeile, sprachen)] Platzhalter-Texte, die angehängt (E-CONCAT) oder direkt
    ausgegeben werden (E-NOFORMAT)."""
    keys = {}
    for f in sorted(os.listdir(LOCALE_DIR)):
        m = re.fullmatch(r'translate(?:_([a-z]+))?\.lua', f)
        if m:
            for k, (text, _no) in load(os.path.join(LOCALE_DIR, f), [], m.group(1) or 'en')[0].items():
                if PLACEHOLDER.search(text.replace('%%', '')):
                    keys.setdefault(k, {})[m.group(1) or 'en'] = text
    locale_map = {}
    lpath = os.path.join(QUEST_DIR, 'locale.lua')
    if os.path.exists(lpath):
        for line in open(lpath, encoding='utf-8', errors='replace'):
            m = re.match(r'\s*(locale(?:\.[A-Za-z0-9_]+)+)\s*=\s*(gameforge(?:\.[A-Za-z0-9_]+)+)\s*(?:--.*)?$', line)
            if m:
                locale_map[m.group(1)] = m.group(2)
    ref = re.compile(r'(?<![A-Za-z0-9_])(?<![A-Za-z0-9_]\.)(?:gameforge|locale)(?:\.[A-Za-z0-9_]+)+')
    files = [f for f in sorted(os.listdir(QUEST_DIR)) if f.endswith('.quest')]
    files += ['questlib.lua', 'GFquestlib.lua', 'locale.lua']
    found = []
    for f in files:
        p = os.path.join(QUEST_DIR, f)
        if not os.path.exists(p):
            continue
        code = strip_code(open(p, encoding='utf-8', errors='replace').read())
        for m in ref.finditer(code):
            key = locale_map.get(m.group(0), m.group(0))
            if key not in keys:
                continue
            before = code[:m.start()].rstrip()
            after = code[m.end():].lstrip()
            bad = before.endswith('..') or after.startswith('..')
            if not bad:
                name, several = enclosing_call(code, m.start())
                bad = several and name in SAY_CALLS and before.endswith(('(', ',')) and after.startswith((',', ')'))
            if bad:
                found.append(('E-CONCAT', key, f, code.count('\n', 0, m.start()) + 1, keys[key]))
                continue
            if re.search(r'string\.format\s*\($', before) or (f == 'locale.lua' and (before.endswith('=') or re.match(r'=(?!=)', after))):
                continue
            plain = [l for l, t in keys[key].items() if PLAIN_PLACEHOLDER.search(t.replace('%%', ''))]
            if plain:
                found.append(('E-NOFORMAT', key, f, code.count('\n', 0, m.start()) + 1, plain))
    return found


def check(langs, list_missing=False):
    findings = []
    base_path = os.path.join(LOCALE_DIR, 'translate.lua')
    en, en_tab = load(base_path, findings, 'en')
    usage = scan_usage()
    stats = {'en': (len(en), len(en_tab))}

    def check_ctrl(lang, d):
        for k, (v, no) in d.items():
            if any(ch in v for ch in '\x1b\x1d\x1f'):
                findings.append(('E-CTRL', lang, k, no, repr(v[:40])))
            if re.search('Ã.|Â.|â€|\ufffd', v):
                findings.append(('W-MOJIBAKE', lang, k, no, v[:60]))

    check_ctrl('en', en)
    langs_data = [('en', en, en_tab)]
    for lang in langs:
        if lang == 'en':
            continue
        path = os.path.join(LOCALE_DIR, 'translate_%s.lua' % lang)
        if not os.path.exists(path):
            findings.append(('E-PARSE', lang, '', 0, 'Datei %s fehlt' % os.path.basename(path)))
            continue
        xx, xx_tab = load(path, findings, lang)
        stats[lang] = (len(xx), len(xx_tab))
        check_ctrl(lang, xx)
        langs_data.append((lang, xx, xx_tab))

    used_keys = scan_all_keys()

    for kind, key, f, no, with_ph in scan_concat():
        what = 'hängt den Text ohne string.format an' if kind == 'E-CONCAT' else 'gibt den Text ohne string.format aus'
        findings.append((kind, 'all', key, no, '%s:%d %s (Platzhalter in: %s)' % (f, no, what, ' '.join(with_ph))))

    # Formate: jede Sprache gegen die Aufrufstellen (Lua-Fehler "no value", ungültige Umwandlung)
    for lang, d, tab in langs_data:
        for key, uses in sorted(usage.items()):
            if key in tab:
                if lang == 'en' or key in en:
                    findings.append(('E-TYPE', lang, key, tab[key], 'Tabelle {} statt Text, mit string.format benutzt (%s:%d)' % uses[0][:2]))
                continue
            if key not in d:
                continue
            text, no = d[key]
            sig, bad = lua_format_sig(text)
            if bad:
                findings.append(('E-FORMAT', lang, key, no, 'ungültige Umwandlung %s' % ' '.join(bad)))
                continue
            nmin = min(u[2] for u in uses)
            nmax = max(u[2] for u in uses)
            if len(sig) > nmin:
                u = [x for x in uses if x[2] == nmin][0]
                counts = set()
                for _l, _d, _t in langs_data:
                    if key in _d:
                        counts.add(len(lua_format_sig(_d[key][0])[0]))
                if len(counts) == 1 and any(x[2] == len(sig) for x in uses):
                    # alle Sprachen gleich, andere Aufrufstellen passen: Fehler der Quest, nicht des Textes
                    if lang == 'en':
                        findings.append(('W-CALL', lang, key, no, '%s:%d übergibt %d statt %d Argument(e) (Quest-Fehler, Lua-Fehler in allen Sprachen)' % (u[0], u[1], nmin, len(sig))))
                else:
                    findings.append(('E-FORMAT', lang, key, no, '%d Platzhalter, %s:%d übergibt nur %d Argument(e)' % (len(sig), u[0], u[1], nmin)))
            elif len(sig) < nmax:
                u = [x for x in uses if x[2] == nmax][0]
                if lang == 'en' or key not in en or len(sig) < len(lua_format_sig(en[key][0])[0]):
                    # xx: nur melden, wenn die Sprache weniger zeigt als Englisch
                    findings.append(('W-ARGS', lang, key, no, '%d Platzhalter, %s:%d übergibt %d Argument(e) (Rest nicht angezeigt)' % (len(sig), u[0], u[1], nmax)))
            if lang != 'en' and key in en:
                se, be = lua_format_sig(en[key][0])
                if not be and len(se) == len(sig) and se != sig:
                    findings.append(('W-INTSTR', lang, key, no, 'en %s, %s %s (Lua formatiert Zahlen mit beiden)' % (se, lang, sig)))

    # Schlüssel/Typen je Sprache gegen en
    for lang, xx, xx_tab in langs_data[1:]:
        for key in sorted(set(en) | set(en_tab)):
            if key in en_tab:
                if key in xx:
                    kind = 'E-TYPE' if (key in used_keys and key not in usage) else 'W-TYPE'
                    if key in usage:
                        continue  # schon oben gemeldet
                    findings.append((kind, 'en', key, en_tab[key], 'en: Tabelle {}, %s: Text %r%s' % (lang, xx[key][0][:40], '' if kind == 'E-TYPE' else ' (nicht benutzt)')))
                continue
            if key not in xx:
                if key in xx_tab:
                    findings.append(('E-TYPE', lang, key, xx_tab[key], 'en: Text, %s: Tabelle {}' % lang))
                else:
                    findings.append(('W-MISSING', lang, key, en[key][1], en[key][0][:60]))
                continue
            e, x = en[key][0], xx[key][0]
            if key not in usage and printf_like(e) != printf_like(x):
                findings.append(('W-PH', lang, key, xx[key][1], 'en %s, %s %s' % (printf_like(e), lang, printf_like(x))))
            if not x.strip() and re.search(r'[A-Za-z]', e):
                findings.append(('W-EMPTY', lang, key, xx[key][1], repr(x)))
            if lang == 'de' and FRENCH.search(x):
                findings.append(('W-LANG', lang, key, xx[key][1], 'vermutlich französisch: %s' % x[:60]))
            elif x == e and len(re.findall(r'[A-Za-z]{3,}', x)) >= 4:
                findings.append(('W-SAME', lang, key, xx[key][1], 'wie Englisch: %s' % x[:60]))
        for key in sorted(set(xx) - set(en) - set(en_tab)):
            findings.append(('W-EXTRA', lang, key, xx[key][1], xx[key][0][:60]))
    return findings, stats, usage


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--lang', action='append', help='Sprachcode (Standard: de); en wird immer geprüft')
    ap.add_argument('--list-missing', action='store_true', help='fehlende/zusätzliche Schlüssel einzeln ausgeben')
    ap.add_argument('--verbose', '-v', action='store_true', help='alle Warnungen einzeln ausgeben')
    ap.add_argument('--csv', help='alle Befunde als CSV schreiben')
    a = ap.parse_args()
    langs = a.lang or ['de']
    findings, stats, usage = check(langs, a.list_missing)
    for lang, (n, t) in stats.items():
        print('%s: %d Texte, %d Tabellen' % (lang, n, t))
    print('string.format-Formate erkannt: %d Schlüssel, %d Aufrufstellen'
          % (len(usage), sum(len(v) for v in usage.values())))
    counts = {}
    for f in findings:
        counts[(f[0], f[1])] = counts.get((f[0], f[1]), 0) + 1
    errors = [f for f in findings if f[0].startswith('E-')]
    for f in findings:
        show = f[0].startswith('E-') or a.verbose
        if f[0] in ('W-MISSING', 'W-EXTRA') and a.list_missing:
            show = True
        if show:
            print('%-10s %-3s %s:%s  %s' % (f[0], f[1], f[2], f[3], f[4]))
    print('Zusammenfassung: ' + (', '.join('%s %s: %d' % (k[0], k[1], v) for k, v in sorted(counts.items())) or 'keine Befunde'))
    print('Fehler: %d' % len(errors))
    if a.csv:
        with open(a.csv, 'w', encoding='utf-8', newline='') as fh:
            w = csv.writer(fh, delimiter=';')
            w.writerow(['Art', 'Sprache', 'Schlüssel', 'Zeile', 'Befund'])
            w.writerows(findings)
    return 1 if errors else 0


if __name__ == '__main__':
    sys.exit(main())
