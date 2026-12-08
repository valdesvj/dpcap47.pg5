#!/usr/bin/env python3
"""sheet.py - docs/screens-l2.png: eight of make shots' screens (the semisub at level 2), 4 x 2, a label under each.
   make sheet (after make shots). Copyright (C) 2026 Victor Valdes - GPL-3.0-or-later."""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

RUN = sys.argv[1] if len(sys.argv) > 1 else "build/sim/run"
OUT = sys.argv[2] if len(sys.argv) > 2 else "docs/screens-l2.png"
TITLE = "DPCAP47 0.8 on the DM42n: a made-up 90 x 90 m semisub at DNV level 2 (her own cw= cc= cd= tables)"
ITEMS = [("semi_vessel", "VESL: level 2 tables read"), ("semi_plot", "PLOT: DP Capability-L2"),
         ("semi_table", "TABLE: each group lost"), ("semi_live", "LIVE: a box, beam weather"),
         ("semi_live_off", "LIVE: AZ3 off, power short"), ("semi_map", "MAP: current x direction"),
         ("semi_menu", "menu: DNV-ST-0111 L2"), ("semi_about", "about")]
FONT = "/usr/share/fonts/TTF/DejaVuSans-Bold.ttf"
if not os.path.exists(FONT):
    FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
CW, CH, GAP, LAB, TOP = 400, 240, 10, 26, 44
INK = (40, 40, 40)

out = Image.new("RGB", (4 * CW + 5 * GAP, TOP + 2 * (CH + LAB) + 2 * GAP), (246, 244, 238))
d = ImageDraw.Draw(out)
d.text((GAP, 10), TITLE, fill=INK, font=ImageFont.truetype(FONT, 22))
f = ImageFont.truetype(FONT, 15)
for i, (name, label) in enumerate(ITEMS):
    im = Image.open(os.path.join(RUN, name + ".png")).convert("RGB").resize((CW, CH), Image.NEAREST)
    x, y = GAP + (i % 4) * (CW + GAP), TOP + (i // 4) * (CH + LAB + GAP)
    out.paste(im, (x, y))
    d.rectangle((x - 1, y - 1, x + CW, y + CH), outline=(150, 150, 150))
    d.text((x + CW // 2, y + CH + 5), label, fill=INK, font=f, anchor="mt")
out.convert("P", palette=Image.ADAPTIVE, colors=64).save(OUT, optimize=True)
print(OUT)
