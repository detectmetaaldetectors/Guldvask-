// Getekende Zweedse landschappen, het dorp en de stuga (allemaal SVG, geen plaatjes nodig).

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

export function cat(x, y, s = 1, sleeping = false) {
  if (sleeping) {
    return `<g transform="translate(${x},${y}) scale(${s})">
      <ellipse cx="0" cy="0" rx="13" ry="7.5" fill="#d07a2e"/>
      <path d="M-11 2 q-6 -2 -2 -8" stroke="#d07a2e" stroke-width="3.5" fill="none" stroke-linecap="round"/>
      <circle cx="9" cy="-3" r="6" fill="#d98a3d"/>
      <polygon points="5,-7 7,-13 10,-8" fill="#d98a3d"/><polygon points="10,-8 14,-12 14,-6" fill="#d98a3d"/>
      <path d="M6 -3 q1.5 1 3 0 M10.5 -3 q1.5 1 3 0" stroke="#4a2c14" stroke-width=".9" fill="none"/>
      <path d="M-6 -3 q3 -2 6 0 M-2 -5 q3 -2 6 0" stroke="#b5631f" stroke-width="1" fill="none"/>
    </g>`;
  }
  return `<g transform="translate(${x},${y}) scale(${s})">
    <path d="M7 0 q12 -2 9 -14" stroke="#d07a2e" stroke-width="3" fill="none" stroke-linecap="round"/>
    <ellipse cx="0" cy="-6" rx="8" ry="9" fill="#d07a2e"/>
    <circle cx="0" cy="-17" r="6.5" fill="#d98a3d"/>
    <polygon points="-6,-20 -5,-27 -1,-22" fill="#d98a3d"/><polygon points="1,-22 5,-27 6,-20" fill="#d98a3d"/>
    <circle cx="-2.3" cy="-17.5" r="1" fill="#2a1a0c"/><circle cx="2.3" cy="-17.5" r="1" fill="#2a1a0c"/>
    <path d="M-3 -6 q3 -2 6 0 M-3 -2 q3 -2 6 0" stroke="#b5631f" stroke-width="1" fill="none"/>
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

/** Landschap boven de pan, per plek en tijdstip. */
let uid = 0;

export function locationScene(locKey, scene, t) {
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
  s += `<g class="scene-cat" data-cat="1">${cat(352, 136, 0.9)}</g>`;
  if (night > 0) s += `<rect width="400" height="170" fill="#0b1238" opacity="${night * 0.35}"/>`;
  s += '</svg>';
  return s;
}

/** Het dorp met de winkeltjes. */
export function villageScene(t) {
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
export function roomScene(owned, t, label) {
  const has = (k) => owned.has(k);
  const [top, bottom] = skyColors(t);
  const night = nightAmount(t);
  const warm = has('lamp') || has('advent') || has('stove');
  const wall = has('wallpaper') ? '#efe2c8' : '#c9a676';
  let s = `<svg viewBox="0 0 360 300" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="${label || ''}">
  <defs>
    <linearGradient id="win" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${top}"/><stop offset="1" stop-color="${bottom}"/></linearGradient>
    <pattern id="flowers" width="24" height="24" patternUnits="userSpaceOnUse"><rect width="24" height="24" fill="#efe2c8"/><circle cx="6" cy="6" r="2.2" fill="#d58c8c"/><circle cx="18" cy="18" r="2.2" fill="#8fb0c8"/><path d="M6 8 v5 M18 20 v4 M18 0 v2" stroke="#7d9a6a" stroke-width="1"/></pattern>
    <radialGradient id="glow" cx="50%" cy="50%" r="50%"><stop offset="0" stop-color="#ffd98a" stop-opacity=".55"/><stop offset="1" stop-color="#ffd98a" stop-opacity="0"/></radialGradient>
  </defs>
  <rect width="360" height="225" fill="${has('wallpaper') ? 'url(#flowers)' : wall}"/>`;
  if (!has('wallpaper')) for (let i = 0; i < 12; i++) s += `<line x1="${i * 30 + 15}" y1="0" x2="${i * 30 + 15}" y2="225" stroke="#a9875a" stroke-width="1.5" opacity=".6"/>`;
  s += `<rect y="220" width="360" height="80" fill="#a77b4f"/>`;
  for (let i = 0; i < 6; i++) s += `<line x1="0" y1="${228 + i * 13}" x2="360" y2="${228 + i * 13}" stroke="#8a6440" stroke-width="1.2"/>`;
  s += `<rect y="216" width="360" height="7" fill="#f2ece0"/>`;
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
  // kachel
  if (has('stove')) {
    s += `<g><rect x="18" y="40" width="62" height="180" fill="#f6f4ee"/><rect x="14" y="34" width="70" height="10" fill="#e8e4da"/><path d="M18 44 h62 M18 70 h62 M18 96 h62 M18 122 h62 M18 148 h62 M18 174 h62 M49 44 v176" stroke="#c9d5e4" stroke-width="1.5"/>`;
    for (let i = 0; i < 6; i++) s += `<circle cx="33" cy="${57 + i * 26}" r="5" fill="none" stroke="#5a7fb0" stroke-width="1.5"/><circle cx="65" cy="${57 + i * 26}" r="5" fill="none" stroke="#5a7fb0" stroke-width="1.5"/>`;
    s += `<rect x="36" y="150" width="26" height="22" fill="#3a3a3a" rx="2"/><rect x="39" y="154" width="20" height="14" fill="#ff9a3c" opacity=".85"/><rect x="18" y="210" width="62" height="10" fill="#d9d3c5"/></g>`;
  }
  if (has('books')) {
    s += `<g><rect x="90" y="96" width="42" height="122" fill="#7a5233"/><rect x="94" y="100" width="34" height="114" fill="#5c3c24"/>`;
    const cols = ['#a8473a', '#3d6b8f', '#d1a23a', '#4f7a43', '#8d5bc1', '#c46a35'];
    for (let sh = 0; sh < 4; sh++) {
      s += `<rect x="94" y="${126 + sh * 28}" width="34" height="3" fill="#7a5233"/>`;
      for (let b = 0; b < 5; b++) s += `<rect x="${96 + b * 6.3}" y="${106 + sh * 28 - (b % 2) * 3}" width="5" height="${20 + (b % 2) * 3}" fill="${cols[(b + sh) % 6]}"/>`;
    }
    s += `</g>`;
  }
  if (has('painting')) s += `<g><rect x="244" y="44" width="58" height="44" fill="#b8892e"/><rect x="248" y="48" width="50" height="36" fill="#cfe3ee"/><path d="M248 74 q12 -8 25 -2 t25 -4 v16 h-50z" fill="#5f8a55"/><path d="M262 70 h14 l3 -6 l4 6 v8 h-2 v-5 h-14 v5 h-2z" fill="#5a3a22"/><path d="M276 62 l-3 -5 m3 5 l4 -5 m-6 0 l-2 -2 m8 2 l2 -2" stroke="#5a3a22" stroke-width="1.5"/></g>`;
  if (has('shelf')) {
    s += `<g><rect x="244" y="108" width="62" height="5" fill="#7a5233"/><path d="M250 113 l6 8 M300 113 l-6 8" stroke="#7a5233" stroke-width="2"/>
      <rect x="250" y="94" width="10" height="14" fill="#e9e2d0"/><rect x="250" y="92" width="10" height="3" fill="#c8202f"/><rect x="264" y="98" width="9" height="10" fill="#3d6b8f"/><rect x="277" y="90" width="11" height="18" fill="#d1a23a"/></g>`;
  }
  if (has('dalahorse')) s += `<g transform="translate(292,84)"><path d="M0 24 v-8 l2 -6 h10 l3 -5 l4 -1 l-1 5 l-3 3 v12 h-3 v-6 h-8 v6z" fill="#c8202f"/><path d="M4 14 q3 -2 6 0" stroke="#f0d070" stroke-width="1.2" fill="none"/><circle cx="16" cy="7" r=".8" fill="#fff"/></g>`;
  if (has('clock')) {
    s += `<g><path d="M316 56 q16 -18 32 0 v20 q-4 30 4 60 q-10 50 -2 80 h-32 q8 -30 -2 -80 q8 -30 4 -60z" fill="#7d9bb5"/><path d="M316 56 q16 -18 32 0" fill="none" stroke="#d1a23a" stroke-width="2"/>
      <circle cx="332" cy="66" r="11" fill="#f5efe0" stroke="#d1a23a" stroke-width="2"/><path d="M332 66 v-7 M332 66 l5 3" stroke="#222" stroke-width="1.4"/><circle cx="332" cy="150" r="5" fill="#d1a23a"/><line x1="332" y1="100" x2="332" y2="146" stroke="#d1a23a" stroke-width="1.2"/>
      <path d="M322 196 q10 -10 20 0" stroke="#c8202f" stroke-width="2" fill="none"/></g>`;
  }
  if (has('rug')) {
    s += `<g><ellipse cx="170" cy="268" rx="110" ry="24" fill="#e9e2d0"/>`;
    const cols = ['#c8202f', '#3d6b8f', '#d1a23a', '#4f7a43'];
    for (let i = 0; i < 6; i++) s += `<ellipse cx="170" cy="268" rx="${100 - i * 15}" ry="${21 - i * 3.2}" fill="none" stroke="${cols[i % 4]}" stroke-width="4"/>`;
    s += `</g>`;
  }
  if (has('bed')) {
    s += `<g><rect x="236" y="186" width="114" height="50" fill="#6b4529"/><rect x="236" y="168" width="10" height="72" fill="#5a3a22"/><rect x="342" y="178" width="10" height="62" fill="#5a3a22"/>
      <rect x="246" y="180" width="24" height="14" fill="#f4f0ea" rx="5"/><rect x="250" y="190" width="94" height="30" fill="#5f88b8" rx="4"/>`;
    for (let i = 0; i < 6; i++) s += `<rect x="${252 + i * 15}" y="192" width="12" height="12" fill="${['#c8202f', '#d1a23a', '#f4f0ea'][i % 3]}" opacity=".85"/>`;
    s += `</g>`;
  }
  if (has('table')) {
    s += `<g><rect x="126" y="196" width="90" height="8" fill="#c7955c"/><rect x="132" y="204" width="6" height="44" fill="#a77544"/><rect x="204" y="204" width="6" height="44" fill="#a77544"/>
      <rect x="140" y="188" width="10" height="9" fill="#f4f0ea"/><path d="M150 190 h3 v4 h-3" stroke="#f4f0ea" fill="none"/><circle cx="185" cy="193" r="5" fill="#c46a35"/><circle cx="196" cy="193" r="4" fill="#d98a3d"/></g>`;
  }
  if (has('chairs')) {
    s += `<g><rect x="104" y="160" width="6" height="88" fill="#3d6b8f"/><rect x="104" y="208" width="28" height="6" fill="#3d6b8f"/><rect x="126" y="214" width="5" height="34" fill="#3d6b8f"/><path d="M106 168 h8 M106 180 h8 M106 192 h8" stroke="#2f5571" stroke-width="2"/>
      <rect x="232" y="160" width="6" height="88" fill="#3d6b8f"/><rect x="210" y="208" width="28" height="6" fill="#3d6b8f"/><rect x="211" y="214" width="5" height="34" fill="#3d6b8f"/><path d="M228 168 h8 M228 180 h8 M228 192 h8" stroke="#2f5571" stroke-width="2"/></g>`;
  }
  if (has('lamp')) s += `<g><circle cx="152" cy="150" r="40" fill="url(#glow)"/><rect x="150" y="160" width="3" height="30" fill="#2a2a2a"/><rect x="144" y="188" width="15" height="4" fill="#2a2a2a"/><path d="M140 160 l6 -18 h11 l6 18z" fill="#f2d79a"/></g>`;
  if (has('catbed')) s += `<g><ellipse cx="72" cy="258" rx="34" ry="12" fill="#a0763e"/><ellipse cx="72" cy="254" rx="28" ry="8" fill="#c8202f"/></g>` + cat(72, 250, 1.1, true);
  else s += cat(70, 262, 1.1, false);
  if (night > 0) s += `<rect width="360" height="300" fill="#0b1238" opacity="${night * (warm ? 0.2 : 0.4)}"/>`;
  if (night > 0 && warm) s += `<rect width="360" height="300" fill="#ffb347" opacity="${night * 0.08}"/>`;
  return s + '</svg>';
}

export function findIcon(type, info, size = 34) {
  const c = info.color;
  let inner;
  if (type === 'coin') inner = `<circle cx="20" cy="20" r="11" fill="#7a4a22"/><circle cx="20" cy="20" r="9.5" fill="${c}"/><circle cx="20" cy="20" r="6" fill="none" stroke="#7a4a22" stroke-width="1"/>`;
  else if (type === 'bead') inner = `<circle cx="20" cy="20" r="10" fill="${c}"/><rect x="10" y="18" width="20" height="4" fill="#f0d070"/><circle cx="20" cy="20" r="3" fill="#1c1a18"/>`;
  else if (type === 'fossil') inner = `<ellipse cx="20" cy="20" rx="14" ry="6" fill="${c}"/><path d="M10 15v10M14 15v10M18 15v10M22 15v10M26 15v10M30 16v8" stroke="#6f6252"/>`;
  else if (type === 'flake') inner = `<path d="M12 22 l5 -8 l9 -1 l3 6 l-6 7 l-8 1z" fill="${c}" stroke="#a9781c"/>`;
  else if (type === 'grain') inner = `<path d="M11 21 l4 -8 l10 -2 l5 7 l-4 8 l-10 2z" fill="${c}" stroke="#a9781c" stroke-width="1.5"/><ellipse cx="17" cy="17" rx="3" ry="1.6" fill="#fff6c8"/>`;
  else if (type === 'nugget') inner = `<path d="M7 22 l3 -9 l8 -5 l10 2 l6 8 l-3 9 l-9 4 l-10 -2z" fill="${c}" stroke="#a9781c" stroke-width="1.5"/><ellipse cx="16" cy="15" rx="4" ry="2" fill="#fff6c8"/><circle cx="25" cy="23" r="1.6" fill="#a9781c"/>`;
  else inner = `<path d="M11 23 l4 -10 l9 -3 l6 7 l-3 10 l-9 3z" fill="${c}" stroke="rgba(0,0,0,.35)" stroke-width="1.2"/><ellipse cx="18" cy="16" rx="3" ry="1.5" fill="rgba(255,255,255,.6)"/>`;
  return `<svg viewBox="0 0 40 40" width="${size}" height="${size}" aria-hidden="true">${inner}</svg>`;
}
