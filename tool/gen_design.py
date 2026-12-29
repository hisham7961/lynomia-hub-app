#!/usr/bin/env python3
"""يولّد رموز التصميم ووجوه الوحدات من مستودع الواجهة الخلفية (قراءة فقط).

    python3 tool/gen_design.py ../lynomia-hub

المخرجات (لا تُحرَّر يدوياً): lib/design/tokens.g.dart وlib/features/modules/faces.g.dart
"""
import json, re, subprocess, sys

web = sys.argv[1]
sha = subprocess.run(["git", "-C", web, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
ver = open(f"{web}/VERSION").read().strip()
head = f"// مولَّد من واجهة الويب v{ver} ({sha[:12]}) بأداة tool/gen_design.py — لا يُحرَّر يدوياً.\n"
t = json.load(open(f"{web}/design/tokens.json"))


def camel(k):
    a, *r = k.split("-")
    return {"in": "moneyIn", "out": "moneyOut"}.get(a, a) + "".join(x.capitalize() for x in r)


def col(v):
    v = v.lstrip("#")
    return f"Color(0x{(v[6:] if len(v) == 8 else 'ff')}{v[:6]})".replace("0x", "0x").upper().replace("COLOR", "Color").replace("0X", "0x")


o = [head, "library;", "", "import 'package:flutter/painting.dart';", "",
     "/// أدوار الألوان كما في design/tokens.json (`colour`).", "abstract final class LightTokens {"]
keep = ["page", "tile", "up", "float", "line", "edge", "body", "text", "text-2", "text-3", "bone", "on-bone", "signal",
        "on-signal", "signal-ink", "good", "watch", "critical", "scrim"]
for mode in ("light", "dark"):
    if mode == "dark":
        o += ["}", "", "abstract final class DarkTokens {"]
    o += [f"  static const {camel(k)} = {col(t['colour'][k][mode])};" for k in keep]
o += ["}", "", "/// صبغة: ثلاث درجات للرسم، حبر للنص، وكتلة ممتلئة بلون ما يُكتب عليها.", "class HueTokens {",
      "  const HueTokens(this.lit, this.mark, this.deep, this.ink, this.blockA, this.blockB, this.on);",
      "  final Color lit, mark, deep, ink, blockA, blockB, on;", "}", "",
      "enum Hue { " + ", ".join(t["hue"]) + " }", ""]
for mode in ("light", "dark"):
    o += [f"const k{mode.capitalize()}Hues = <Hue, HueTokens>{{"]
    for k, h in t["hue"].items():
        o.append(f"  Hue.{k}: HueTokens(" + ", ".join(map(col, h[mode] + [h["ink"][mode]] + h["block"] + [h["on"]])) + "),")
    o += ["};", ""]
o += ["abstract final class TypeScale {"] + [f"  static const double s{k} = {v};" for k, v in t["type"].items()] + ["}", ""]
o += ["abstract final class Corner {"] + [f"  static const double {k} = {v};" for k, v in t["corner"].items()] + ["}", ""]
o += ["abstract final class TimeTokens {"] + [f"  static const {k} = Duration(milliseconds: {v});" for k, v in t["time"].items()] + ["}", ""]
words = re.search(r"const WORDS = \[(.*?)\n    \];", open(f"{web}/app/Support/Platform/Modules/StatusHue.php").read(), re.S).group(1)
sts = [(h, re.findall(r"'([^']+)'", w)) for h, w in re.findall(r"'(\w+)' => \[(.*?)\]", words, re.S)]
q = lambda s: "'" + s + "'"
o += ["/// كلمات الحالة ← صبغتها (StatusHue بالويب).", "const kStatusWords = <(Hue, List<String>)>["]
o += [f"  (Hue.{h}, [" + ", ".join(map(q, w)) + "])," for h, w in sts] + ["];", ""]
open("lib/design/tokens.g.dart", "w").write("\n".join(o))

src = open(f"{web}/app/Support/Platform/Modules/Face.php").read()
faces = re.findall(r"^\s*'(\w+)' => \['(\w+)', \[(.*?)\]\],", src, re.M)
assert len(faces) > 70, len(faces)
nav = json.loads(subprocess.run(["php", "artisan", "tinker", "--execute",
    "echo json_encode(array_map(fn($g)=>[$g['g'],$g['items']],config('hub_nav')),JSON_UNESCAPED_UNICODE);"],
    cwd=web, capture_output=True, text=True).stdout.strip())
helpers = open(f"{web}/app/Support/helpers.php").read()
block = re.search(r"static \$groupHue = \[(.*?)\];", helpers, re.S).group(1)
ghue = dict(re.findall(r"'([^']+)' => '(\w+)'", block))
kinds = sorted({f for _, f, _ in faces})
o = [head, "library;", "", "import '../../design/tokens.g.dart';", "", "/// وجه قائمة الوحدة: كل عائلة تُقرأ بتركيبها.",
     "enum Face { " + ", ".join(kinds) + " }", "", "/// الوحدة ← الوجه وأدوار حقوله. حقل محجوب يغيب من المخطط فيغيب دوره.",
     "const kFaces = <String, (Face, Map<String, String>)>{"]
for m, f, r in faces:
    o.append(f"  '{m}': (Face.{f}, {{" + ", ".join(f"'{a}': '{b}'" for a, b in re.findall(r"'(\w+)' => '(\w+)'", r)) + "}),")
o += ["};", "", "/// صبغة الوحدة من مجموعتها في تنقل الويب.", "const kModuleHues = <String, Hue>{"]
seen = set()
for g, items in nav:
    for m in items:
        if m not in seen and g in ghue:
            seen.add(m); o.append(f"  '{m}': Hue.{ghue[g]},")
o += ["};", ""]
open("lib/features/modules/faces.g.dart", "w").write("\n".join(o))
print(ver, sha[:12], len(faces), "وجهاً،", len(seen), "صبغة")
