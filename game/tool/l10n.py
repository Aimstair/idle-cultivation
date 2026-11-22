"""Localization helper (game/L10N.md). Run from game/:

  py tool/l10n.py extract                 rebuild assets/l10n/content_en.json (content defs + the core's ct() lines)
  py tool/l10n.py status [lang ...]       per language: untranslated, stale and broken keys (UI arb + content json)
  py tool/l10n.py todo <lang> [--out F]   write the untranslated lines of <lang> (UI + content) to one JSON file
                                          (default l10n/todo_<lang>.json): {"arb": {key: {en, note}}, "content": {key: {en}}}
  py tool/l10n.py merge <lang> F          merge a translated file back: {"arb": {key: text}, "content": {key: text}}
                                          (the todo file with each "en" replaced by the translation also works)
  py tool/l10n.py pseudo <lang> [0.3]     before translating <lang>: English made 30% longer as that language, to find
                                          the boards that will overflow (layout test); `pseudo <lang> --clean` removes it
  py tool/l10n.py check                   exit 1 when content_en.json is out of date or a translation breaks a
                                          placeholder or tag (what tests/CI should run)

Files: lib/l10n/app_<lang>.arb (UI, gen-l10n; English template app_en.arb) and assets/l10n/content_<lang>.json
(game data: names, descriptions, the core's lines). A missing key falls back to English in the game.
"""
import json, math, os, re, subprocess, sys

GAME = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ARB = os.path.join(GAME, "lib", "l10n")
CONTENT = os.path.join(GAME, "assets", "l10n")
FLUTTER = os.environ.get("FLUTTER", r"C:\src\flutter\bin")
CT_CALL = re.compile(r"""\bct\(\s*'([^'\\]+)'\s*,\s*('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*")""")
TAG = re.compile(r"</?[a-z]+>")
PH = re.compile(r"\{(\w+)\}")


def load(path):
    return json.load(open(path, encoding="utf-8")) if os.path.exists(path) else {}


def save(path, data):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")


def langs():
    out = set()
    for f in os.listdir(ARB):
        m = re.match(r"app_(\w+)\.arb$", f)
        if m and m.group(1) != "en":
            out.add(m.group(1))
    for f in os.listdir(CONTENT):
        m = re.match(r"content_(\w+)\.json$", f)
        if m and m.group(1) != "en":
            out.add(m.group(1))
    return sorted(out)


def dart_literal(s):
    q, body = s[0], s[1:-1]
    body = body.replace("\\" + q, q).replace("\\n", "\n").replace("\\\\", "\\")
    return body.replace("\\$", "$")


def ct_lines():
    """key -> English of every ct('key', 'English') call in lib/ (the key and English must be plain literals)."""
    out = {}
    for root, _, files in os.walk(os.path.join(GAME, "lib")):
        for f in files:
            if not f.endswith(".dart"):
                continue
            p = os.path.join(root, f)
            src = open(p, encoding="utf-8").read()
            for m in CT_CALL.finditer(src):
                key, en = m.group(1), dart_literal(m.group(2))
                if key in out and out[key] != en:
                    sys.exit(f"ct key {key!r} has two English lines ({os.path.relpath(p, GAME)}): {out[key]!r} / {en!r}")
                out[key] = en
    return out


def content_en_fresh():
    exe = os.path.join(FLUTTER, "dart.bat" if os.name == "nt" else "dart")
    if not os.path.exists(exe):
        exe = "dart"
    r = subprocess.run([exe, "run", "tool/dump_content_strings.dart"], cwd=GAME, capture_output=True, text=True, encoding="utf-8")
    if r.returncode != 0:
        sys.exit(r.stderr or r.stdout)
    data = json.loads(r.stdout[r.stdout.index("{"):])
    for k, v in ct_lines().items():
        if k in data and data[k] != v:
            sys.exit(f"ct key {k!r} clashes with a content key")
        data[k] = v
    return {k: data[k] for k in sorted(data)}


def arb_en():
    return load(os.path.join(ARB, "app_en.arb"))


def placeholders_ok(en, tr, meta=None):
    """Problems of a translation vs its English: placeholders and rich tags (<b>, <j>, <r> ...) must match."""
    probs = []
    icu = re.findall(r"\{(\w+),\s*(?:plural|select)", en)
    # ICU plural/select: branch bodies like =1{first} are text, not placeholders
    want = set(icu) if icu else set(PH.findall(en))
    if meta and meta.get("placeholders"):
        want |= set(meta["placeholders"])
    got = set(re.findall(r"\{(\w+)[},]", tr))
    # ICU plural/select: the inner {n} of a branch may be absent in a language without plural forms
    if missing := want - got:
        probs.append(f"missing placeholder {sorted(missing)}")
    if extra := set(PH.findall(tr)) - set(re.findall(r"\{(\w+)[},]", en)) - {"other", "one", "few", "many", "zero", "two"}:
        if not re.search(r"\{\w+,\s*(plural|select)", en):
            probs.append(f"unknown placeholder {sorted(extra)}")
    if sorted(TAG.findall(en)) != sorted(TAG.findall(tr)):
        probs.append(f"tags differ: {TAG.findall(en)} vs {TAG.findall(tr)}")
    return probs


def status(lang, quiet=False):
    en = arb_en()
    tr = load(os.path.join(ARB, f"app_{lang}.arb"))
    cen = load(os.path.join(CONTENT, "content_en.json"))
    ctr = load(os.path.join(CONTENT, f"content_{lang}.json"))
    keys = [k for k in en if not k.startswith("@")]
    miss = [k for k in keys if k not in tr]
    extra = [k for k in tr if not k.startswith("@") and k not in en]
    bad = [(k, p) for k in keys if k in tr for p in placeholders_ok(en[k], tr[k], en.get("@" + k))]
    cmiss = [k for k in cen if k not in ctr]
    cextra = [k for k in ctr if k not in cen]
    cbad = [(k, p) for k in cen if k in ctr for p in placeholders_ok(cen[k], ctr[k])]
    print(f"{lang}: UI {len(keys) - len(miss)}/{len(keys)} translated, content {len(cen) - len(cmiss)}/{len(cen)} translated")
    if not quiet:
        for k in miss[:40]:
            print(f"  untranslated UI      {k}: {en[k]!r}")
        if len(miss) > 40:
            print(f"  ... {len(miss) - 40} more untranslated UI keys (py tool/l10n.py todo {lang})")
        for k in cmiss[:40]:
            print(f"  untranslated content {k}: {cen[k]!r}")
        if len(cmiss) > 40:
            print(f"  ... {len(cmiss) - 40} more untranslated content keys (py tool/l10n.py todo {lang})")
    for k in extra + cextra:
        print(f"  stale (no English any more, delete it) {k}")
    for k, p in bad + cbad:
        print(f"  BROKEN {k}: {p}")
    return not (bad or cbad)


def todo(lang, out):
    en = arb_en()
    tr = load(os.path.join(ARB, f"app_{lang}.arb"))
    cen = load(os.path.join(CONTENT, "content_en.json"))
    ctr = load(os.path.join(CONTENT, f"content_{lang}.json"))
    data = {
        "arb": {k: {"en": v, "note": (en.get("@" + k) or {}).get("description", "")}
                for k, v in en.items() if not k.startswith("@") and k not in tr},
        "content": {k: {"en": v} for k, v in cen.items() if k not in ctr},
    }
    save(out, data)
    print(f"{out}: {len(data['arb'])} UI lines, {len(data['content'])} content lines to translate")


def merge(lang, path):
    src = load(path)
    en, cen = arb_en(), load(os.path.join(CONTENT, "content_en.json"))
    arb_path, c_path = os.path.join(ARB, f"app_{lang}.arb"), os.path.join(CONTENT, f"content_{lang}.json")
    tr, ctr = load(arb_path), load(c_path)
    tr.setdefault("@@locale", lang)
    n = 0
    for part, base, dest in (("arb", en, tr), ("content", cen, ctr)):
        for k, v in (src.get(part) or {}).items():
            if isinstance(v, dict):
                v = v.get(lang) or v.get("text") or v.get("en")
            if k not in base or not isinstance(v, str) or not v.strip():
                print(f"  skipped {part} {k}")
                continue
            probs = placeholders_ok(base[k], v, base.get("@" + k) if part == "arb" else None)
            if probs:
                print(f"  NOT merged {part} {k}: {'; '.join(probs)}")
                continue
            dest[k] = v
            n += 1
    order = [k for k in en if not k.startswith("@")]
    save(arb_path, {"@@locale": lang, **{k: tr[k] for k in order if k in tr}})
    save(c_path, {k: ctr[k] for k in cen if k in ctr})
    print(f"merged {n} lines into {os.path.relpath(arb_path, GAME)} and {os.path.relpath(c_path, GAME)}")


def pseudo(lang, rate, clean):
    """A stand-in for a language not translated yet: English with every word made [rate] longer, written as
    app_<lang>.arb + content_<lang>.json so the layout test shows where that language will overflow."""
    arb_path, c_path = os.path.join(ARB, f"app_{lang}.arb"), os.path.join(CONTENT, f"content_{lang}.json")
    gen = os.path.join(ARB, f"app_localizations_{lang}.dart")
    if clean:
        for p in (arb_path, c_path, gen):
            if os.path.exists(p):
                os.remove(p)
        print(f"removed the pseudo {lang} files (run `flutter gen-l10n`)")
        return
    if os.path.exists(arb_path) and "@@x-pseudo" not in load(arb_path):
        sys.exit(f"{arb_path} is a real translation: pick a language that has none yet")

    def grow(s):
        parts = re.split(r"(\{[^{}]*\}|<[^>]+>|\\n)", s)
        return "".join(p if not p or p[0] in "{<\\" else
                       re.sub(r"[A-Za-z]+", lambda m: m.group(0) + "é" * math.ceil(len(m.group(0)) * rate), p) for p in parts)

    en, cen = arb_en(), load(os.path.join(CONTENT, "content_en.json"))
    save(arb_path, {"@@locale": lang, "@@x-pseudo": "true", **{k: v if re.search(r"\{\w+,\s*(plural|select)", v) else grow(v)
                                                          for k, v in en.items() if not k.startswith("@")}})
    save(c_path, {k: grow(v) for k, v in cen.items()})
    print(f"pseudo {lang} (+{rate:.0%}) written: `flutter test test/app/board_layout_test.dart --dart-define=L10N_LOCALES={lang}`,"
          f" then `py tool/l10n.py pseudo {lang} --clean`")


def check():
    ok = True
    fresh = content_en_fresh()
    if fresh != load(os.path.join(CONTENT, "content_en.json")):
        print("assets/l10n/content_en.json is out of date: run `py tool/l10n.py extract`")
        ok = False
    for lang in langs():
        ok &= status(lang, quiet=True)
    sys.exit(0 if ok else 1)


def main():
    args = sys.argv[1:]
    if not args or args[0] in ("-h", "--help"):
        print(__doc__)
        return
    cmd = args[0]
    if cmd == "extract":
        data = content_en_fresh()
        save(os.path.join(CONTENT, "content_en.json"), data)
        print(f"assets/l10n/content_en.json: {len(data)} lines")
    elif cmd == "status":
        for lang in args[1:] or langs():
            status(lang)
    elif cmd == "todo":
        lang = args[1]
        out = args[args.index("--out") + 1] if "--out" in args else os.path.join(GAME, "l10n", f"todo_{lang}.json")
        todo(lang, out)
    elif cmd == "merge":
        merge(args[1], args[2])
    elif cmd == "pseudo":
        rate = next((float(a) for a in args[2:] if re.fullmatch(r"[0-9.]+", a)), 0.3)
        pseudo(args[1], rate, "--clean" in args)
    elif cmd == "check":
        check()
    else:
        print(__doc__)
        sys.exit(2)


if __name__ == "__main__":
    main()
