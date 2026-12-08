#!/bin/sh
# shots.sh SIMDIR PYTHON - the PC simulator's screens -> SIMDIR/run/*.png (make shots). Look at every one.
S=$1; PY=${2:-python3}
rm -rf $S/run && mkdir -p $S/run/simdisk
cd $S/run || exit 1
# the plot (computed at the start), the table, LIVE (the limit found, a thruster off, a group lost), the map,
# the vessel, printing (IR, into print.pbm / print.txt), the menu and about
timeout 120 ../sim WAIT:300 SNAP:start F1 SNAP:ask ENTER SNAP:plot F1 SNAP:plot_full ADD SNAP:plot_kn F1 SNAP:plot_kn_small ADD F2 SNAP:table DOWN SNAP:table2 \
    F3 SNAP:live ENTER SNAP:live_limit 4 SNAP:live_off 0 DOT SNAP:live_fail 0 \
    F4 SNAP:map0 ENTER SNAP:map F5 SNAP:vessel F6 1 SNAP:printed F6 3 SNAP:printed_ir \
    F1 DOT ENTER SNAP:abs_plot F6 1 F2 SNAP:abs_table \
    EXIT SNAP:menu 5 SNAP:about EXIT EXIT SNAP:back || exit 1
test -f simdisk/DPCAP47/EXAMPLE.DPV || { echo "shots: the example vessel file was not written"; exit 1; }
test -s simdisk/DPCAP47/DNV-L1.CSV -a -s simdisk/DPCAP47/DNV-L1.RTF || { echo "shots: no report files"; exit 1; }
test -s print.pbm || { echo "shots: nothing printed"; exit 1; }
grep -q "method=1" simdisk/DPCAP47/DPCAP47.CFG || { echo "shots: the method was not saved"; exit 1; }
# level 2 and a semisub: vessels/SEMISUB.DPV (its own cw= cc= cd= tables, bowdeg 90: a box on LIVE), loaded from the menu
rm -f simdisk/DPCAP47/DPCAP47.CFG
cp ../../../vessels/SEMISUB.DPV simdisk/DPCAP47/
DPCAP47_FILE=/DPCAP47/SEMISUB.DPV timeout 120 ../sim WAIT:300 EXIT WAIT:200 1 F5 SNAP:semi_vessel \
    F1 ENTER SNAP:semi_plot F2 SNAP:semi_table F3 ENTER SNAP:semi_live 3 SNAP:semi_live_off 3 \
    F4 ENTER SNAP:semi_map F6 1 EXIT WAIT:200 SNAP:semi_menu 5 SNAP:semi_about EXIT EXIT || exit 1
test -s simdisk/DPCAP47/DNV-L2.CSV || { echo "shots: no level 2 report"; exit 1; }
grep -q "level 2 (own tables: wind current drift)" simdisk/DPCAP47/DNV-L2.CSV || { echo "shots: the report is not level 2"; exit 1; }
for n in semi_menu semi_vessel semi_plot semi_table semi_live semi_live_off semi_map semi_about; do
  $PY ../../../test/sim/render.py $n $n.png || exit 1
done
for n in start ask plot plot_full plot_kn plot_kn_small table table2 live live_limit live_off live_fail map0 map vessel printed menu about back \
         abs_plot abs_table; do
  $PY ../../../test/sim/render.py $n $n.png || exit 1
done
$PY - <<'PY'
from PIL import Image
lines = open("print.pbm").read().split("\n")
w, h = map(int, lines[1].split())
img = Image.new("L", (w, h), 255)
for y in range(h):
    for x in range(w):
        if lines[2 + y][x] == "1":
            img.putpixel((x, y), 0)
img.resize((w * 2, h * 2)).save("print.png")
PY
echo "shots: $(pwd)/*.png"
