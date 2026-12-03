// Zweedse landschappen, het dorp en de stuga. Waar een geschilderd plaatje is, wordt dat gebruikt
// (met licht voor ochtend, avond en nacht eroverheen); anders tekenen we het nog in SVG.
import { art, findImg } from './art.js';
import { lightFor } from './titlefx.js';

const SKY = [
  [0.0, '#f3a97f', '#fde0c2'],
  [0.16, '#6db4e4', '#d3ecf8'],
  [0.72, '#6db4e4', '#d3ecf8'],
  [0.86, '#d9714f', '#f8c07f'],
  [0.95, '#2b2f63', '#7a5a8a'],
  [1.01, '#0c1430', '#1f2a52'],
];

function mix(a, b, k) {
  const pa = parseInt(a.slice(1), 16); const pb = parseInt(b.slice(1), 16);
  const r = Math.round(((pa >> 16) & 255) * (1 - k) + ((pb >> 16) & 255) * k);
  const g = Math.round(((pa >> 8) & 255) * (1 - k) + ((pb >> 8) & 255) * k);
  const bl = Math.round((pa & 255) * (1 - k) + (pb & 255) * k);
  return '#' + ((1 << 24) + (r << 16) + (g << 8) + bl).toString(16).slice(1);
}

export function skyColors(t) {
  for (let i = 0; i < SKY.length - 1; i++) {
    const [t0, a0, b0] = SKY[i];
    const [t1, a1, b1] = SKY[i + 1];
    if (t >= t0 && t <= t1) {
      const k = (t - t0) / (t1 - t0);
      return [mix(a0, a1, k), mix(b0, b1, k)];
    }
  }
  return [SKY[SKY.length - 1][1], SKY[SKY.length - 1][2]];
}

export function nightAmount(t) {
  if (t < 0.8) return 0;
  return Math.min(1, (t - 0.8) / 0.18);
}

function rng(seed) {
  let a = seed >>> 0;
  return () => {
    a |= 0; a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function pine(x, y, h, c) {
  const w = h * 0.42;
  let s = `<rect x="${x - h * 0.03}" y="${y - h * 0.12}" width="${h * 0.06}" height="${h * 0.14}" fill="#3b2a1e"/>`;
  for (let i = 0; i < 3; i++) {
    const top = y - h + i * h * 0.26;
    const ww = w * (0.55 + i * 0.25);
    s += `<polygon points="${x},${top} ${x - ww / 2},${top + h * 0.42} ${x + ww / 2},${top + h * 0.42}" fill="${c}"/>`;
  }
  return s;
}

function birch(x, y, h, crown) {
  let s = `<rect x="${x - 1.6}" y="${y - h}" width="3.2" height="${h}" fill="#f1eee6"/>`;
  for (let i = 1; i < 5; i++) s += `<rect x="${x - 1.6}" y="${y - h + i * h * 0.19}" width="${i % 2 ? 2.2 : 3.2}" height="1.4" fill="#2b2b2b"/>`;
  s += `<ellipse cx="${x}" cy="${y - h * 0.85}" rx="${h * 0.22}" ry="${h * 0.3}" fill="${crown}"/>`;
  s += `<ellipse cx="${x - h * 0.12}" cy="${y - h * 0.62}" rx="${h * 0.16}" ry="${h * 0.2}" fill="${crown}" opacity=".85"/>`;
  return s;
}

export function stuga(x, y, s = 1, color = '#9b2a22', lit = 0) {
  const W = 46 * s; const H = 26 * s;
  const win = lit > 0.3 ? '#ffd889' : '#cfe3ee';
  return `<g>
    <rect x="${x + W * 0.62}" y="${y - H - 20 * s}" width="${6 * s}" height="${14 * s}" fill="#5b4a42"/>
    <polygon points="${x - 4 * s},${y - H} ${x + W / 2},${y - H - 20 * s} ${x + W + 4 * s},${y - H}" fill="#2f3033"/>
    <rect x="${x}" y="${y - H}" width="${W}" height="${H}" fill="${color}"/>
    <rect x="${x}" y="${y - H}" width="${2.5 * s}" height="${H}" fill="#fff"/>
    <rect x="${x + W - 2.5 * s}" y="${y - H}" width="${2.5 * s}" height="${H}" fill="#fff"/>
    <rect x="${x + 7 * s}" y="${y - H + 7 * s}" width="${9 * s}" height="${9 * s}" fill="${win}" stroke="#fff" stroke-width="${1.6 * s}"/>
    <rect x="${x + 30 * s}" y="${y - H + 7 * s}" width="${9 * s}" height="${9 * s}" fill="${win}" stroke="#fff" stroke-width="${1.6 * s}"/>
    <rect x="${x + 19 * s}" y="${y - H + 9 * s}" width="${8 * s}" height="${17 * s}" fill="#5a3324" stroke="#fff" stroke-width="${1.2 * s}"/>
  </g>`;
}

function stars(n, seed, alpha) {
  const r = rng(seed);
  let s = '';
  for (let i = 0; i < n; i++) s += `<circle cx="${r() * 400}" cy="${r() * 80}" r="${0.5 + r() * 0.9}" fill="#fff" opacity="${alpha * (0.4 + r() * 0.6)}"/>`;
  return s;
}

function aurora(alpha, u) {
  if (alpha <= 0) return '';
  return `<g opacity="${alpha}">
    <path d="M-10 60 C60 10 120 70 190 30 S300 10 410 45 L410 70 C300 40 260 80 190 60 S70 50 -10 85Z" fill="url(#aur${u})"/>
    <path d="M40 40 C100 0 160 50 230 18 S330 5 410 25 L410 40 C330 25 290 55 230 40 S110 30 40 60Z" fill="url(#aur2${u})" opacity=".7"/>
  </g>`;
}

/* ---- geschilderde plekken ---- */
// view: welk stuk van het (900x900) schilderij in de strook past, zonder de pan in het water.
// win: verlichte ramen voor de avond. cat: plek van Kanelbulle (onderkant midden, hoogte).
const PAINTED = {
  adelfors: { img: 'loc-adelfors', view: [0, 0, 900, 280], win: [[568, 100, 9], [655, 155, 11]], cat: [628, 252, 64] },
  falun: { img: 'loc-falun', view: [0, 0, 900, 330], win: [[175, 135, 8], [225, 135, 8], [300, 96, 9], [300, 136, 9], [360, 136, 8], [405, 140, 8], [612, 125, 9], [705, 185, 9]], cat: [668, 306, 62] },
  lannavaara: { img: 'loc-lannavaara', view: [0, 0, 900, 360], win: [[505, 140, 11]], aurora: true, cat: [655, 330, 66] },
  village: { img: 'loc-village', view: [0, 170, 900, 300], win: [[295, 383, 9], [377, 315, 7], [527, 316, 7], [585, 357, 8], [668, 248, 8], [735, 268, 8]] },
};

const smooth01 = (a, b, x) => { const k = Math.min(1, Math.max(0, (x - a) / (b - a))); return k * k * (3 - 2 * k); };

function paintedScene(key, t, catSvg) {
  const P = PAINTED[key];
  const u = ++uid;
  const [x, y, w, h] = P.view;
  const { night, dusk } = lightFor(t);
  const dawn = 1 - smooth01(0.03, 0.16, t);
  let s = `<svg viewBox="${x} ${y} ${w} ${h}" preserveAspectRatio="xMidYMid slice" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
  <defs><radialGradient id="pw${u}"><stop offset="0" stop-color="#ffe2a0"/><stop offset=".35" stop-color="#ffb851" stop-opacity=".8"/><stop offset="1" stop-color="#ff9a30" stop-opacity="0"/></radialGradient>
  <linearGradient id="pa${u}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5df0a0" stop-opacity="0"/><stop offset=".45" stop-color="#5df0a0" stop-opacity=".55"/><stop offset="1" stop-color="#9c7cff" stop-opacity="0"/></linearGradient>
  <filter id="pb${u}" x="-20%" y="-50%" width="140%" height="200%"><feGaussianBlur stdDeviation="16"/></filter></defs>
  <image href="${art(P.img)}" width="900" height="900"/>`;
  const box = `x="${x}" y="${y}" width="${w}" height="${h}"`;
  if (dawn > 0.01) s += `<rect ${box} fill="#ffb98a" opacity="${(dawn * 0.35).toFixed(3)}" style="mix-blend-mode:multiply"/>`;
  if (dusk > 0.01) s += `<rect ${box} fill="#ff9f68" opacity="${(dusk * 0.55).toFixed(3)}" style="mix-blend-mode:multiply"/>`;
  if (night > 0.01) {
    s += `<rect ${box} fill="#34407e" opacity="${(night * 0.85).toFixed(3)}" style="mix-blend-mode:multiply"/>`;
    s += `<rect ${box} fill="#0b1238" opacity="${(night * 0.3).toFixed(3)}"/>`;
    if (P.aurora) s += `<path d="M${x - 20} ${y + 70} C${x + 200} ${y - 10} ${x + 420} ${y + 120} ${x + 640} ${y + 30} S${x + 880} ${y + 10} ${x + w + 20} ${y + 60} L${x + w + 20} ${y + 150} C${x + 700} ${y + 90} ${x + 500} ${y + 190} ${x + 260} ${y + 120} S${x + 60} ${y + 110} ${x - 20} ${y + 170}Z" fill="url(#pa${u})" filter="url(#pb${u})" opacity="${(night * 0.75).toFixed(3)}" style="mix-blend-mode:screen"/>`;
  }
  const lit = Math.max(night, dusk * 0.6);
  if (lit > 0.05) {
    for (const [wx, wy, r] of P.win) s += `<circle cx="${wx}" cy="${wy}" r="${r * 2}" fill="url(#pw${u})" opacity="${(lit * 0.85).toFixed(3)}" style="mix-blend-mode:screen"/><rect x="${wx - r * 0.6}" y="${wy - r * 0.6}" width="${r * 1.2}" height="${r * 1.2}" fill="#ffd77a" opacity="${(lit * 0.9).toFixed(3)}"/>`;
  }
  if (P.cat && catSvg) s += catSvg(P.cat, night);
  return s + '</svg>';
}

/** Kanelbulle als geschilderd plaatje: (onderkant-midden x, y, hoogte). */
function catImage([cx, by, h], night = 0) {
  const w = h * 150 / 256;
  return `<g class="scene-cat" data-cat="1"><ellipse cx="${cx}" cy="${by - 2}" rx="${w * 0.55}" ry="${h * 0.07}" fill="#000" opacity=".25"/><image href="${art('cat')}" x="${cx - w / 2}" y="${by - h}" width="${w}" height="${h}"${night ? ` style="filter:brightness(${(1 - night * 0.45).toFixed(2)})"` : ''}/></g>`;
}

/** Landschap boven de pan, per plek en tijdstip. */
let uid = 0;

export function locationScene(locKey, scene, t) {
  if (PAINTED[locKey]) return paintedScene(locKey, t, catImage);
  const u = ++uid;
  const [top, bottom] = skyColors(t);
  const night = nightAmount(t);
  const r = rng(locKey.length * 977 + 13);
  const sunX = 30 + t * 340;
  const sunY = 120 - Math.sin(Math.PI * Math.min(1, t)) * 100;
  let s = `<svg viewBox="0 0 400 170" preserveAspectRatio="xMidYMid slice" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
  <defs>
    <linearGradient id="sky${u}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${top}"/><stop offset="1" stop-color="${bottom}"/></linearGradient>
    <linearGradient id="riv${u}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4f8fa0"/><stop offset="1" stop-color="#2d5b68"/></linearGradient>
    <linearGradient id="aur${u}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7cffb2" stop-opacity="0"/><stop offset=".6" stop-color="#5df0a0" stop-opacity=".75"/><stop offset="1" stop-color="#3cc6a8" stop-opacity="0"/></linearGradient>
    <linearGradient id="aur2${u}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#c58cff" stop-opacity="0"/><stop offset=".6" stop-color="#9c7cff" stop-opacity=".6"/><stop offset="1" stop-color="#5df0a0" stop-opacity="0"/></linearGradient>
  </defs>
  <rect width="400" height="170" fill="url(#sky${u})"/>`;
  s += stars(60, 7, night);
  if (scene === 'aurora') s += aurora(0.25 + night * 0.75, u);
  else if (scene === 'fell') s += aurora(night * 0.8, u);
  if (t < 0.93) s += `<circle cx="${sunX}" cy="${sunY}" r="13" fill="#fff4c9" opacity="${1 - night}"/>`;
  if (night > 0.3) s += `<circle cx="320" cy="30" r="9" fill="#f1f0e6" opacity="${night}"/><circle cx="324" cy="27" r="8" fill="${top}" opacity="${night}"/>`;

  if (scene === 'fell' || scene === 'aurora') {
    s += `<path d="M0 110 L60 55 L95 80 L150 35 L205 85 L250 50 L310 95 L355 60 L400 90 L400 170 L0 170Z" fill="${mix('#6f8496', top, 0.25)}"/>
      <path d="M150 35 L135 50 L150 47 L165 52Z M60 55 L48 66 L60 63 L72 68Z M250 50 L238 62 L251 59 L262 64Z M355 60 L345 69 L356 67 L366 71Z" fill="#f4f6f8"/>
      <path d="M0 120 Q100 95 200 115 T400 108 L400 170 L0 170Z" fill="#5a7457"/>`;
    for (let i = 0; i < 22; i++) {
      const x = r() * 400;
      s += r() < 0.6 ? birch(x, 128 + r() * 4, 22 + r() * 14, r() < 0.5 ? '#9fbf5a' : '#c2c95a') : pine(x, 128 + r() * 4, 20 + r() * 12, '#2f5a3e');
    }
    s += `<rect x="0" y="126" width="400" height="10" fill="#6c7f5a"/>`;
    s += stuga(40, 132, 0.7, scene === 'aurora' ? '#7d5a3c' : '#9b2a22', night);
  } else if (scene === 'dala') {
    s += `<path d="M0 100 Q80 70 170 95 T400 85 L400 170 L0 170Z" fill="${mix('#4b7b6b', top, 0.3)}"/>
      <path d="M0 118 Q120 98 230 115 T400 110 L400 170 L0 170Z" fill="#4f7a43"/>`;
    for (let i = 0; i < 16; i++) { const x = r() * 400; if (x > 210 && x < 300) continue; s += pine(x, 126, 24 + r() * 16, i % 2 ? '#24503a' : '#2e6045'); }
    // oude mijntoren
    s += `<g><polygon points="250,126 258,78 266,126" fill="none" stroke="#5a4334" stroke-width="3"/><rect x="250" y="76" width="16" height="8" fill="#7d2a20"/><circle cx="258" cy="80" r="5" fill="none" stroke="#3a2a20" stroke-width="2"/></g>`;
    s += stuga(205, 132, 0.6, '#8f2a20', night) + stuga(275, 132, 0.75, '#9b2a22', night);
    s += `<rect x="0" y="126" width="400" height="10" fill="#5c7d4a"/>`;
  } else {
    s += `<path d="M0 95 Q90 70 190 92 T400 80 L400 170 L0 170Z" fill="${mix('#3f6d5b', top, 0.3)}"/>`;
    for (let i = 0; i < 30; i++) { const x = r() * 420 - 10; s += pine(x, 120 + r() * 8, 28 + r() * 26, i % 3 ? '#21452f' : '#2b583b'); }
    s += `<rect x="0" y="126" width="400" height="10" fill="#4e6e3c"/>`;
    s += stuga(300, 134, 0.8, '#9b2a22', night);
  }
  // beek
  s += `<path d="M0 134 Q100 128 200 134 T400 132 L400 170 L0 170Z" fill="url(#riv${u})"/>`;
  for (let i = 0; i < 7; i++) s += `<path d="M${r() * 380} ${142 + r() * 24} q10 -3 20 0" stroke="#cfeaf2" stroke-width="1.4" fill="none" opacity=".55"/>`;
  s += `<ellipse cx="350" cy="140" rx="20" ry="7" fill="#7b7f7a"/><ellipse cx="346" cy="137" rx="14" ry="4" fill="#9a9e98"/>`;
  s += catImage([352, 139, 30]);
  if (night > 0) s += `<rect width="400" height="170" fill="#0b1238" opacity="${night * 0.35}"/>`;
  s += '</svg>';
  return s;
}

/** Het dorp met de winkeltjes. */
export function villageScene(t) {
  if (PAINTED.village) return paintedScene('village', t);
  const u = ++uid;
  const [top, bottom] = skyColors(t);
  const night = nightAmount(t);
  let s = `<svg viewBox="0 0 400 150" preserveAspectRatio="xMidYMid slice" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
    <defs><linearGradient id="vsky${u}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${top}"/><stop offset="1" stop-color="${bottom}"/></linearGradient></defs>
    <rect width="400" height="150" fill="url(#vsky${u})"/>${stars(40, 3, night)}
    <path d="M0 90 Q100 65 200 85 T400 75 L400 150 L0 150Z" fill="${mix('#3f6d5b', top, 0.3)}"/>`;
  const r = rng(99);
  for (let i = 0; i < 14; i++) s += pine(r() * 400, 104, 24 + r() * 18, '#24503a');
  // kerk
  s += `<g><rect x="180" y="70" width="34" height="44" fill="#f3f0e8"/><polygon points="176,72 197,52 218,72" fill="#3a3a3e"/>
    <rect x="190" y="30" width="14" height="40" fill="#f3f0e8"/><polygon points="188,32 197,8 206,32" fill="#2c2c30"/><circle cx="197" cy="42" r="3.5" fill="#d9b23a"/>
    <rect x="193" y="92" width="9" height="22" fill="#6b3d26"/></g>`;
  s += stuga(20, 120, 1, '#9b2a22', night) + stuga(88, 122, 0.85, '#d1a23a', night) + stuga(240, 122, 0.9, '#9b2a22', night) + stuga(312, 121, 1, '#3d6b8f', night);
  s += `<rect x="0" y="118" width="400" height="32" fill="#7b6d5c"/><rect x="0" y="118" width="400" height="4" fill="#5f5347"/>`;
  for (let i = 0; i < 5; i++) s += `<g><rect x="${30 + i * 85}" y="96" width="2.5" height="24" fill="#2a2a2a"/><circle cx="${31 + i * 85}" cy="95" r="4" fill="${night > 0.2 ? '#ffd56b' : '#e8e2c9'}"/></g>`;
  // vlag
  s += `<rect x="150" y="60" width="2" height="60" fill="#ddd"/><rect x="152" y="60" width="22" height="14" fill="#006aa7"/><rect x="158" y="60" width="4" height="14" fill="#fecc00"/><rect x="152" y="65" width="22" height="4" fill="#fecc00"/>`;
  if (night > 0) s += `<rect width="400" height="150" fill="#0b1238" opacity="${night * 0.35}"/>`;
  return s + '</svg>';
}

/** De kamer in de stuga. owned = Set met meubel-id's. */
// Geschilderde meubels: [x, y, breedte, hoogte] in de kamer (360 x 300).
const FURN_SPOT = {
  rug: [96, 214, 168, 100],
  stove: [2, 70, 104, 156],
  books: [226, 118, 84, 104],
  shelf: [236, 62, 78, 52],
  dalahorse: [280, 44, 30, 32],
  clock: [304, 70, 54, 152],
  table: [128, 182, 104, 86],
  bed: [248, 190, 110, 100],
  catbed: [4, 228, 74, 68],
};

function sprite(name, [x, y, w, h], extra = '') {
  return `<image href="${art(name)}" x="${x}" y="${y}" width="${w}" height="${h}" preserveAspectRatio="xMidYMax meet"${extra}/>`;
}

export function roomScene(owned, t, label) {
  const has = (k) => owned.has(k);
  const [top, bottom] = skyColors(t);
  const night = nightAmount(t);
  const warm = has('lamp') || has('advent') || has('stove');
  let s = `<svg viewBox="0 0 360 300" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="${label || ''}">
  <defs>
    <linearGradient id="win" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${top}"/><stop offset="1" stop-color="${bottom}"/></linearGradient>
    <pattern id="flowers" width="24" height="24" patternUnits="userSpaceOnUse"><rect width="24" height="24" fill="#efe2c8"/><circle cx="6" cy="6" r="2.2" fill="#d58c8c"/><circle cx="18" cy="18" r="2.2" fill="#8fb0c8"/><path d="M6 8 v5 M18 20 v4 M18 0 v2" stroke="#7d9a6a" stroke-width="1"/></pattern>
    <pattern id="woodwall" width="150" height="150" patternUnits="userSpaceOnUse"><image href="${art('wood')}" width="150" height="150"/></pattern>
    <pattern id="woodfloor" width="120" height="120" patternUnits="userSpaceOnUse" patternTransform="translate(0 220)"><image href="${art('wood')}" width="120" height="120"/></pattern>
    <radialGradient id="glow" cx="50%" cy="50%" r="50%"><stop offset="0" stop-color="#ffd98a" stop-opacity=".55"/><stop offset="1" stop-color="#ffd98a" stop-opacity="0"/></radialGradient>
    <linearGradient id="floorshade" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2a160a" stop-opacity=".45"/><stop offset="1" stop-color="#2a160a" stop-opacity=".1"/></linearGradient>
    <linearGradient id="wallshade" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3a2410" stop-opacity=".28"/><stop offset=".7" stop-color="#3a2410" stop-opacity="0"/><stop offset="1" stop-color="#3a2410" stop-opacity=".18"/></linearGradient>
  </defs>
  <rect width="360" height="225" fill="${has('wallpaper') ? 'url(#flowers)' : 'url(#woodwall)'}"/>
  <rect width="360" height="225" fill="url(#wallshade)"/>
  <rect y="220" width="360" height="80" fill="url(#woodfloor)"/><rect y="220" width="360" height="80" fill="url(#floorshade)"/>
  <rect y="214" width="360" height="9" fill="#e9dcc3"/><rect y="221" width="360" height="2" fill="#a88a62"/>`;
  // raam
  s += `<rect x="140" y="38" width="84" height="80" fill="#f4efe4"/><rect x="146" y="44" width="72" height="68" fill="url(#win)"/>`;
  s += stars(10, 5, night).replace(/cx="([\d.]+)" cy="([\d.]+)"/g, (m, x, y) => `cx="${146 + (x / 400) * 72}" cy="${44 + (y / 80) * 40}"`);
  s += `<path d="M146 100 q18 -14 36 -4 t36 -6 v22 h-72z" fill="#3b6a4a"/>${pine(160, 108, 22, '#24503a')}${pine(205, 110, 18, '#2b583b')}`;
  s += `<rect x="180" y="44" width="4" height="68" fill="#f4efe4"/><rect x="146" y="76" width="72" height="4" fill="#f4efe4"/><rect x="134" y="116" width="96" height="7" fill="#efe8da"/>`;
  if (has('curtains')) {
    s += `<pattern id="check" width="8" height="8" patternUnits="userSpaceOnUse"><rect width="8" height="8" fill="#f4f0ea"/><rect width="4" height="4" fill="#5f88b8"/><rect x="4" y="4" width="4" height="4" fill="#5f88b8"/></pattern>
      <rect x="126" y="30" width="112" height="6" fill="#7a5233" rx="2"/>
      <path d="M128 36 h22 q-6 40 2 86 h-24z" fill="url(#check)"/><path d="M236 36 h-22 q6 40 -2 86 h24z" fill="url(#check)"/>`;
  }
  if (has('advent')) s += `<line x1="182" y1="44" x2="182" y2="56" stroke="#333" stroke-width="1"/><circle cx="182" cy="66" r="22" fill="url(#glow)"/><polygon points="182,55 185,63 193,64 187,69 189,77 182,72 175,77 177,69 171,64 179,63" fill="#ffe7a1" stroke="#f5c15a" stroke-width="1"/>`;
  if (has('plant')) s += `<rect x="198" y="102" width="16" height="14" fill="#b5653e"/><circle cx="200" cy="96" r="6" fill="#4f8a3d"/><circle cx="210" cy="94" r="6" fill="#5b9a46"/><circle cx="204" cy="90" r="5" fill="#d8344a"/><circle cx="212" cy="88" r="4" fill="#e04a5a"/>`;
  if (has('painting')) s += `<g transform="translate(-2 -32)"><rect x="244" y="44" width="58" height="44" fill="#b8892e"/><rect x="248" y="48" width="50" height="36" fill="#cfe3ee"/><path d="M248 74 q12 -8 25 -2 t25 -4 v16 h-50z" fill="#5f8a55"/><path d="M262 70 h14 l3 -6 l4 6 v8 h-2 v-5 h-14 v5 h-2z" fill="#5a3a22"/><path d="M276 62 l-3 -5 m3 5 l4 -5 m-6 0 l-2 -2 m8 2 l2 -2" stroke="#5a3a22" stroke-width="1.5"/></g>`;
  // meubels tegen de muur, van achter naar voor
  for (const k of ['stove', 'books', 'shelf', 'dalahorse', 'clock']) if (has(k)) s += sprite('furn-' + k, FURN_SPOT[k]);
  if (has('rug')) s += sprite('furn-rug', FURN_SPOT.rug, ' preserveAspectRatio="none"');
  if (has('lamp')) {
    const [lx, ly] = has('table') ? [180, 194] : [118, 268];
    s += `<circle cx="${lx}" cy="${ly - 20}" r="44" fill="url(#glow)"/>`;
    if (!has('table')) s += sprite('furn-lamp', [lx - 12, ly - 38, 24, 38]);
  }
  if (has('chairs')) s += sprite('furn-chairs', [96, 196, 50, 78]);
  if (has('table')) {
    s += sprite('furn-table', FURN_SPOT.table);
    if (has('lamp')) s += sprite('furn-lamp', [168, 156, 24, 38]);
  }
  if (has('chairs')) s += sprite('furn-chairs', [-264, 196, 50, 78], ' transform="scale(-1 1)"');
  if (has('bed')) s += sprite('furn-bed', FURN_SPOT.bed);
  if (has('catbed')) s += sprite('furn-catbed', FURN_SPOT.catbed);
  else s += `<ellipse cx="56" cy="288" rx="18" ry="4" fill="#000" opacity=".25"/>` + sprite('cat', [38, 236, 36, 54]);
  if (night > 0) s += `<rect width="360" height="300" fill="#0b1238" opacity="${night * (warm ? 0.2 : 0.4)}"/>`;
  if (night > 0 && warm) s += `<rect width="360" height="300" fill="#ffb347" opacity="${night * 0.08}"/>`;
  return s + '</svg>';
}

export function findIcon(type, info, size = 34) {
  return findImg(type, size);
}
