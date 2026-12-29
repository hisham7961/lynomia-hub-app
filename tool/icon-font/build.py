#!/usr/bin/env python3
"""يولّد مجموعة الأيقونات الجزئية من Lucide: python3 build.py <lucide-static/font> (من جذر المستودع)."""
import json, re, sys
from fontTools import subset
from fontTools.ttLib import TTFont

src = sys.argv[1]
info = json.load(open(f"{src}/info.json"))
names = open("tool/icon-font/icons.txt").read().split()
codes = [int(info[n]["encodedCode"][1:], 16) for n in names]
font = TTFont(f"{src}/lucide.ttf")
for t in ("GSUB", "GPOS", "GDEF"):
    if t in font: del font[t]
s = subset.Subsetter(subset.Options(notdef_outline=True))
s.populate(unicodes=codes); s.subset(font); font.save("assets/fonts/LynomiaIcons.ttf")

rtl = {"chevron-left", "chevron-right", "arrow-left", "arrow-right", "reply", "send", "undo-2", "log-out",
       "log-in", "external-link", "chart-line", "trending-up", "trending-down", "list-checks", "file-text"}
def camel(n):
    h, *t = n.split("-")
    s = h + "".join(q.capitalize() for q in t)
    return {"x": "close"}.get(s, s)
out = ["/// أيقونات الواجهة — مجموعةٌ جزئيةٌ من Lucide (ISC). مولَّدة: `tool/icon-font/build.py`.",
       "/// العائلة نفسها التي تستعملها واجهة الويب، فالرمز واحد على السطحين.", "library;", "",
       "import 'package:flutter/widgets.dart';", "", "abstract final class LynIcons {"]
for n, c in zip(names, codes):
    out += [f"  static const {camel(n)} = IconData({hex(c)}, fontFamily: 'LynomiaIcons'"
            + (", matchTextDirection: true" if n in rtl else "") + ");"]
open("lib/design/icons.dart", "w").write("\n".join(out + ["}", ""]))
