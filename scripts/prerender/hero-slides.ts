/**
 * The welcome slides as heroes.sh reads them: catalogue index, car id, paint hex and render_car.py's paint kind, tab-separated.
 *   bun scripts/prerender/hero-slides.ts
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { BMW_MODELS, BMW_PAINTS } from '../../data/configuratorData';

const file = fileURLToPath(new URL('../../components/journey/HeroStage.tsx', import.meta.url));
let src = '';
try {
  src = readFileSync(file, 'utf8');
} catch (err) {
  console.error(`could not read ${file}: ${(err as Error).message}`);
  process.exit(1);
}
const re = /carId: '([^']+)'[^}]*paintId: '([^']+)'/g;
let m: RegExpExecArray | null;
let n = 0;
while ((m = re.exec(src))) {
  const idx = BMW_MODELS.findIndex((c) => c.id === m![1]);
  const paint = BMW_PAINTS.find((p) => p.id === m![2]);
  if (idx < 0 || !paint) {
    console.error(`slide ${m[1]} / ${m[2]}: not in the bundled catalogue`);
    process.exit(1);
  }
  console.log([idx, m[1], paint.hex, paint.type === 'Uni' ? 'Solid' : paint.type === 'Frozen' ? 'Frozen' : 'Metallic'].join('\t'));
  n++;
}
if (!n) {
  console.error('no slides found in HeroStage.tsx');
  process.exit(1);
}
