#!/bin/sh
# JLCPCB fab files from the routed board: gerbers (copper, mask, silkscreen on both faces, and the
# outline) and drill files, zipped flat into fab/prisma_jlcpcb.zip.
set -e
cd "$(dirname "$(readlink -f "$0")")"
# Block stale v1 boards and routing failures before touching old exports.
./kicad.sh python3 check_pcb.py
mkdir -p .render
./kicad.sh kicad-cli pcb drc --format json -o .render/fab-drc.json pcb/prisma.kicad_pcb >/dev/null
python3 - <<'PY'
import json
with open(".render/fab-drc.json") as f:
    d = json.load(f)
if any(v["severity"] == "error" for v in d["violations"]) or d["unconnected_items"]:
    raise SystemExit("Fabrication blocked: PCB has DRC errors or unconnected items")
PY
rm -rf .render/fab && mkdir -p .render/fab fab
./kicad.sh kicad-cli pcb export gerbers --no-protel-ext --subtract-soldermask \
    --layers F.Cu,B.Cu,F.Mask,B.Mask,F.Silkscreen,B.Silkscreen,Edge.Cuts \
    -o .render/fab/ pcb/prisma.kicad_pcb >/dev/null
./kicad.sh kicad-cli pcb export drill --excellon-separate-th --excellon-units mm \
    -o .render/fab/ pcb/prisma.kicad_pcb >/dev/null
rm -f fab/prisma_jlcpcb.zip
zip -jq fab/prisma_jlcpcb.zip .render/fab/*
unzip -l fab/prisma_jlcpcb.zip | tail -n +4 | head -n -2 | awk '{print $4}'
# 1:1 prints of both faces (pads outlined, silkscreen, part outlines, holes) to lay the real parts
# on before ordering: print at 100 % ("Actual size"), the board outline measures 87.55 mm across.
for face in F B; do
    ./kicad.sh kicad-cli pcb export pdf --mode-single --black-and-white --drill-shape-opt 2 --sp --ibt \
        $( [ $face = B ] && echo --mirror ) --layers $face.Silkscreen,$face.Fab,Edge.Cuts \
        -o fab/print_1to1_${face}_face.pdf pcb/prisma.kicad_pcb >/dev/null
done
