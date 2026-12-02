// Beginscherm (hybride): een geschilderde achtergrond als afbeelding,
// met daaroverheen een laag code voor alles wat beweegt (twinkelend goud,
// glinsterend water, zacht bewegend zonlicht). Tekst en knoppen blijven HTML.
import sceneUrl from './assets/title-scene.webp';

// Afmetingen van de afbeelding; alle posities hieronder zijn in deze pixels.
const W = 896;
const H = 736;

// Twinkelende sterretjes: op het goud in de pan en langs het gouden spoor bij het logo
const SPARKLES = [
  [428, 336, 16, 0], [470, 362, 10, 0.9], [362, 384, 9, 1.7], [410, 398, 7, 2.3],
  [568, 538, 13, 0.5], [668, 562, 11, 1.4], [612, 548, 7, 2.1],
];
// Glinsteringen op het water
const GLINTS = [
  [118, 420, 26], [232, 470, 20], [620, 470, 24], [560, 298, 18], [690, 420, 22], [330, 300, 16],
];
// Zonnestralen vanuit linksboven
const RAYS = [
  [210, 300, 120, 360, 0], [300, 360, 330, 520, 2.5], [360, 420, 520, 660, 5],
];

const star = (x, y, r) => `M${x} ${y - r} L${x + r * 0.22} ${y - r * 0.22} L${x + r} ${y} L${x + r * 0.22} ${y + r * 0.22} L${x} ${y + r} L${x - r * 0.22} ${y + r * 0.22} L${x - r} ${y} L${x - r * 0.22} ${y - r * 0.22} Z`;

export function titleScene() {
  const rays = RAYS.map(([a, b, c, d, delay]) =>
    `<path class="ts-ray" style="animation-delay:${delay}s" d="M${a} -20 L${b} -20 L${d} ${H} L${c} ${H} Z"/>`).join('');
  const glints = GLINTS.map(([x, y, w], i) =>
    `<ellipse class="ts-glint" style="animation-delay:${(i * 0.73).toFixed(2)}s" cx="${x}" cy="${y}" rx="${w}" ry="${(w * 0.16).toFixed(1)}"/>`).join('');
  const sparkles = SPARKLES.map(([x, y, r, delay]) =>
    `<path class="ts-sparkle" style="animation-delay:${delay}s" d="${star(x, y, r)}"/>`).join('');

  return `<svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="xMidYMax slice" aria-hidden="true">
  <defs>
    <linearGradient id="tsRay" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#fff6cf" stop-opacity=".9"/><stop offset="1" stop-color="#fff6cf" stop-opacity="0"/>
    </linearGradient>
  </defs>
  <image href="${sceneUrl}" width="${W}" height="${H}"/>
  <g class="ts-rays">${rays}</g>
  <g class="ts-glints">${glints}</g>
  <g class="ts-sparkles">${sparkles}</g>
</svg>`;
}

// Afbeelding alvast laden en decoderen, zodat het beginscherm niet in stukjes verschijnt
export function preloadTitleScene() {
  const img = new Image();
  img.src = sceneUrl;
  return img.decode ? img.decode().catch(() => {}) : Promise.resolve();
}

// Laat de houten palen en het paneel onder de afbeelding precies aansluiten:
// zelfde breedte, zelfde schaal en dezelfde uitsnede als de afbeelding zelf.
export function syncTitleFrame(titleEl) {
  const svg = titleEl?.querySelector('.title-scene svg');
  if (!svg) return;
  const { width: w, height: h } = svg.getBoundingClientRect();
  if (!w || !h) return;
  const scale = Math.max(w / W, h / H);
  const imgW = W * scale;
  const cropX = (imgW - w) / 2;
  const st = titleEl.style;
  st.setProperty('--scene-h', `${h}px`);
  st.setProperty('--img-w', `${imgW}px`);
  st.setProperty('--tile-w', `${52 * scale}px`);
  st.setProperty('--post-w', `${Math.max(0, 52 * scale - cropX)}px`);
}
