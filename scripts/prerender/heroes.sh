#!/usr/bin/env bash
# Welcome stills (public/hero) for the web cars: exports each car's scene from the engine, renders render_car.py --hero
# and packs the result. The four reference stills (M4 CS, M2 CS, M5, M5 Touring: catalogue indexes 0-3) are never touched.
#
#   bunx vite --host 127.0.0.1 --port 5173                       # dev server, in another shell
#   node scripts/plates/decode-rims.mjs <rims dir>               # plain copies of the rim GLBs for Blender
#   scripts/prerender/heroes.sh <rims dir> <work dir> [car id ...]   # no ids: every web car with a slide
#
# Each still shows the slide's paint (HERO_SLIDES in components/journey/HeroStage.tsx) on FSA003 in the Hyper Black
# photo recipe, a stock combination. Env: SAMPLES (32), WIDTH (1600), RIM (forged_fsa_03-v2.glb), HERO_* as render_car.py.
# About 1.5 minutes a car on two CPU cores. Bump HERO_VERSION in HeroStage.tsx afterwards.
set -euo pipefail
RIMS=${1:?usage: heroes.sh <decoded rims dir> <work dir> [car ...]}
WORK=${2:?usage: heroes.sh <decoded rims dir> <work dir> [car ...]}
shift 2
cd "$(dirname "$0")/../.."
mkdir -p "$WORK"
rim="$RIMS/${RIM:-forged_fsa_03-v2.glb}"
[ -f "$rim" ] || { echo "no rim file $rim (decode the rims first)"; exit 1; }
# --python-exit-code: without it Blender exits 0 when the script raises, and a failed render would pass for a good one
if python3 -c 'import bpy' 2>/dev/null; then run=(python3); else run=(blender -b --python-exit-code 1 -P scripts/prerender/blender_run.py --); fi
slides="$(bun scripts/prerender/hero-slides.ts)" || { echo "could not read the slides (scripts/prerender/hero-slides.ts)"; exit 1; }
done_cars=()
while IFS=$'\t' read -r idx car hex kind; do
  [ "$idx" -lt 4 ] && continue
  if [ $# -gt 0 ] && [[ " $* " != *" $car "* ]]; then continue; fi
  if [ ! -f "$WORK/$car.glb" ]; then
    IDLE_FRAMES=400 node scripts/prerender/export-scene.cjs "$idx" "$WORK/$car.glb" > "$WORK/export-$car.log" 2>&1 || { echo "$car: export failed, see $WORK/export-$car.log"; exit 1; }
  fi
  rm -f "$WORK/out/$car/hero.png"   # never pack a still left by an earlier run
  HERO_RIMFINISH="${HERO_RIMFINISH:-#727276,1,0.38,0}" "${run[@]}" scripts/prerender/render_car.py "$WORK/$car.glb" "$WORK/out/$car" --car "$car" \
    --studio dark --samples "${SAMPLES:-32}" --width "${WIDTH:-1600}" --hero "$hex,$kind" --rims "$rim" > "$WORK/render-$car.log" 2>&1 \
    || { echo "$car: render failed, see $WORK/render-$car.log"; exit 1; }
  [ -f "$WORK/out/$car/hero.png" ] || { echo "$car: no hero.png, see $WORK/render-$car.log"; exit 1; }
  echo "$car rendered"; done_cars+=("$car")
done <<< "$slides"
[ ${#done_cars[@]} -gt 0 ] || { echo "no car matched"; exit 1; }
python3 scripts/prerender/pack-heroes.py "$WORK/out" "${done_cars[@]}"
