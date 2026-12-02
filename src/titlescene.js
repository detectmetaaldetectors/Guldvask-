// Beginscherm: geïllustreerde beek met het rode huisje, de goudpan en vossenbessen.
// Alles is SVG-code (geen afbeeldingen), zodat het scherp blijft en offline werkt.

function rng(seed) {
  let s = seed >>> 0;
  return () => {
    s = (s * 1664525 + 1013904223) >>> 0;
    return s / 4294967296;
  };
}

// Spar met getande takken, van onder (y) naar boven (y - h)
function fir(x, y, h, color, trunk = '#3b2a1c') {
  const w = h * 0.42;
  const tiers = 5;
  let d = '';
  for (let i = 0; i < tiers; i++) {
    const k = i / tiers;
    const by = y - h * 0.12 - k * h * 0.78;
    const ty = by - h * 0.32;
    const bw = w * (1 - k * 0.78);
    d += `M${x - bw} ${by} L${x - bw * 0.55} ${by - h * 0.05} L${x - bw * 0.7} ${by - h * 0.09} L${x} ${ty} L${x + bw * 0.7} ${by - h * 0.09} L${x + bw * 0.55} ${by - h * 0.05} L${x + bw} ${by} Z`;
  }
  return `<rect x="${x - h * 0.025}" y="${y - h * 0.14}" width="${h * 0.05}" height="${h * 0.14}" fill="${trunk}"/><path d="${d}" fill="${color}"/>`;
}

function forestRow(seed, n, y0, y1, hMin, hMax, color, x0 = -20, x1 = 420) {
  const r = rng(seed);
  let s = '';
  for (let i = 0; i < n; i++) {
    const x = x0 + ((i + r() * 0.8) / n) * (x1 - x0);
    const y = y0 + r() * (y1 - y0);
    s += fir(x, y, hMin + r() * (hMax - hMin), color);
  }
  return s;
}

// Varenblad: gebogen nerf met blaadjes
function fern(x, y, len, angle, flip = 1, color = '#4f9a3a') {
  const r = (angle * Math.PI) / 180;
  const n = 11;
  let leaves = '';
  for (let i = 1; i < n; i++) {
    const k = i / n;
    const px = x + Math.cos(r) * len * k + flip * Math.sin(k * 2.4) * len * 0.08;
    const py = y - Math.sin(r) * len * k + k * k * len * 0.25;
    const l = len * 0.2 * (1 - k * 0.75);
    const nx = -Math.sin(r);
    const ny = -Math.cos(r);
    leaves += `<path d="M${px} ${py} q${(nx * l) / 2 + 3} ${(ny * l) / 2 - 2} ${nx * l} ${ny * l}" stroke="${color}" stroke-width="${3.4 - k * 2}" stroke-linecap="round" fill="none"/>`;
    leaves += `<path d="M${px} ${py} q${(-nx * l) / 2 + 3} ${(-ny * l) / 2 + 2} ${-nx * l} ${-ny * l}" stroke="${color}" stroke-width="${3.4 - k * 2}" stroke-linecap="round" fill="none"/>`;
  }
  const ex = x + Math.cos(r) * len + flip * Math.sin(2.4) * len * 0.08;
  const ey = y - Math.sin(r) * len + len * 0.25;
  return `<g>${leaves}<path d="M${x} ${y} Q${(x + ex) / 2} ${(y + ey) / 2 - len * 0.12} ${ex} ${ey}" stroke="#3d7a2c" stroke-width="2" fill="none"/></g>`;
}

// Vossenbessen: blaadjes met glanzende rode bessen
function lingon(x, y, s = 1, seed = 1) {
  const r = rng(seed);
  let g = '';
  for (let i = 0; i < 7; i++) {
    const a = r() * Math.PI * 2;
    const d = (8 + r() * 10) * s;
    const lx = x + Math.cos(a) * d;
    const ly = y + Math.sin(a) * d * 0.7;
    const rot = (a * 180) / Math.PI + 90;
    g += `<g transform="translate(${lx} ${ly}) rotate(${rot})"><ellipse rx="${5.5 * s}" ry="${9 * s}" fill="url(#tsLeaf)"/><path d="M0 ${-8 * s} L0 ${8 * s}" stroke="#a8d27a" stroke-width="${0.8 * s}" opacity=".7"/></g>`;
  }
  const berries = 3 + Math.floor(r() * 2);
  for (let i = 0; i < berries; i++) {
    const bx = x + (r() - 0.5) * 14 * s;
    const by = y + (r() - 0.5) * 10 * s;
    const br = (4.5 + r() * 1.5) * s;
    g += `<circle cx="${bx}" cy="${by}" r="${br}" fill="url(#tsBerry)" stroke="#6a0f14" stroke-width="${0.6 * s}"/><circle cx="${bx - br * 0.35}" cy="${by - br * 0.4}" r="${br * 0.28}" fill="#fff" opacity=".75"/>`;
  }
  return g;
}

function rock(x, y, w, h, moss = true) {
  return `<g>
    <ellipse cx="${x}" cy="${y + h * 0.35}" rx="${w * 0.62}" ry="${h * 0.22}" fill="#0d4a55" opacity=".35"/>
    <path d="M${x - w / 2} ${y + h * 0.3} Q${x - w * 0.5} ${y - h * 0.4} ${x - w * 0.1} ${y - h * 0.5} Q${x + w * 0.35} ${y - h * 0.55} ${x + w / 2} ${y} Q${x + w * 0.52} ${y + h * 0.35} ${x} ${y + h * 0.38} Q${x - w * 0.35} ${y + h * 0.4} ${x - w / 2} ${y + h * 0.3} Z" fill="url(#tsRock)"/>
    <path d="M${x - w * 0.3} ${y - h * 0.25} Q${x} ${y - h * 0.48} ${x + w * 0.28} ${y - h * 0.3}" stroke="#c6cfca" stroke-width="1.5" fill="none" opacity=".6"/>
    ${moss ? `<path d="M${x - w * 0.42} ${y - h * 0.12} Q${x - w * 0.3} ${y - h * 0.58} ${x + w * 0.05} ${y - h * 0.52} Q${x + w * 0.35} ${y - h * 0.5} ${x + w * 0.4} ${y - h * 0.12} Q${x + w * 0.2} ${y - h * 0.22} ${x + w * 0.05} ${y - h * 0.1} Q${x - w * 0.2} ${y - h * 0.24} ${x - w * 0.42} ${y - h * 0.12} Z" fill="url(#tsMoss)"/>` : ''}
    <path d="M${x - w * 0.62} ${y + h * 0.36} q${w * 0.3} ${-h * 0.08} ${w * 0.6} 0 M${x + w * 0.1} ${y + h * 0.42} q${w * 0.25} ${-h * 0.06} ${w * 0.5} 0" stroke="#d9f4f2" stroke-width="1.6" fill="none" opacity=".55" stroke-linecap="round"/>
  </g>`;
}

function trunk(x, w, flip = 1) {
  let bark = '';
  const r = rng(Math.round(x) + 3);
  for (let i = 0; i < 7; i++) {
    const bx = x + w * (0.15 + r() * 0.7);
    bark += `<path d="M${bx} ${-5} Q${bx + (r() - 0.5) * 8} 120 ${bx + (r() - 0.5) * 6} 260" stroke="#2a1a0f" stroke-width="${1 + r() * 1.5}" fill="none" opacity=".55"/>`;
  }
  const rootX = flip > 0 ? x + w : x;
  return `<g>
    <path d="M${x} -10 L${x + w} -10 L${x + w + (flip > 0 ? 6 : 0)} 230 Q${rootX + flip * 22} 262 ${rootX + flip * 30} 270 L${x - (flip < 0 ? 24 : 4)} 270 Z" fill="url(#tsTrunk)"/>
    ${bark}
    <path d="M${x + w * 0.2} 0 L${x + w * 0.28} 240" stroke="#a87a50" stroke-width="2" opacity=".35"/>
  </g>`;
}

function stuga() {
  return `<g transform="translate(-52 0)">${stugaInner()}</g>`;
}
function stugaInner() {
  // rood Zweeds huisje met witte randen, rechtsboven op de oever
  let planks = '';
  for (let x = 292; x < 356; x += 5) planks += `<path d="M${x} 104 V150" stroke="#7d1f18" stroke-width="1" opacity=".55"/>`;
  let tiles = '';
  for (let i = 0; i < 6; i++) tiles += `<path d="M${280 + i * 3.5} ${96 - i * 6.5} L${366 - i * 3.5} ${96 - i * 6.5}" stroke="#3b2418" stroke-width="1" opacity=".5"/>`;
  return `<g>
    <ellipse cx="324" cy="156" rx="62" ry="9" fill="#2c5a2a" opacity=".55"/>
    <rect x="345" y="52" width="9" height="22" fill="#8a3b2a"/><rect x="343" y="50" width="13" height="4" fill="#5c2a1e"/>
    <path d="M290 104 L290 150 L358 150 L358 104 Z" fill="url(#tsFalu)"/>
    ${planks}
    <path d="M286 106 L324 64 L362 106 Z" fill="url(#tsFalu)"/>
    <path d="M300 100 L324 74 L348 100 Z" fill="none" stroke="#7d1f18" stroke-width="1" opacity=".5"/>
    <path d="M274 104 L324 52 L374 104 L366 106 L324 62 L282 106 Z" fill="url(#tsRoof)"/>
    ${tiles}
    <path d="M278 104 L324 56 L370 104" fill="none" stroke="#f4efe4" stroke-width="3"/>
    <path d="M300 92 Q312 84 318 70" stroke="#86a83b" stroke-width="4" stroke-linecap="round" fill="none" opacity=".75"/>
    <rect x="288" y="104" width="4" height="47" fill="#f4efe4"/><rect x="356" y="104" width="4" height="47" fill="#f4efe4"/>
    <rect x="316" y="78" width="16" height="14" fill="#f4efe4"/><rect x="318.5" y="80.5" width="11" height="9" fill="#2c4a5a"/><path d="M324 80 V90 M318 85 H330" stroke="#f4efe4" stroke-width="1.6"/>
    <rect x="296" y="114" width="16" height="18" fill="#f4efe4"/><rect x="298.5" y="116.5" width="11" height="13" fill="url(#tsGlass)"/><path d="M304 116 V130 M298 123 H310" stroke="#f4efe4" stroke-width="1.6"/>
    <rect x="336" y="114" width="16" height="18" fill="#f4efe4"/><rect x="338.5" y="116.5" width="11" height="13" fill="url(#tsGlass)"/><path d="M344 116 V130 M338 123 H350" stroke="#f4efe4" stroke-width="1.6"/>
    <rect x="316" y="118" width="16" height="32" fill="#f4efe4"/><rect x="318.5" y="120.5" width="11" height="29.5" fill="#8a5a33"/><path d="M321 124 H327 M321 136 H327" stroke="#6b4224" stroke-width="1"/><circle cx="327" cy="136" r="1" fill="#e9b63c"/>
    <path d="M312 150 h24 v3 h-24 z M309 153 h30 v3 h-30 z" fill="#a8835a"/>
  </g>`;
}

function goldPan() {
  return `<g>
    <ellipse cx="200" cy="268" rx="96" ry="22" fill="none" stroke="#e8fbf8" stroke-width="1.6" opacity=".35"/>
    <ellipse cx="200" cy="268" rx="118" ry="30" fill="none" stroke="#e8fbf8" stroke-width="1.2" opacity=".2"/>
    <ellipse cx="200" cy="262" rx="78" ry="16" fill="#0b4552" opacity=".45"/>
    <path d="M124 238 Q128 268 200 270 Q272 268 276 238 Z" fill="url(#tsPanOut)"/>
    <ellipse cx="200" cy="238" rx="76" ry="22" fill="url(#tsPanRim)"/>
    <path d="M134 236 Q200 224 266 236 M140 245 Q200 256 260 245" stroke="#5e3a1c" stroke-width="1" fill="none" opacity=".6"/>
    <ellipse cx="200" cy="239" rx="66" ry="17" fill="#4a2c14"/>
    <ellipse cx="200" cy="241" rx="61" ry="14.5" fill="url(#tsSand)"/>
    <g fill="#ffe27a" opacity=".85">${Array.from({ length: 40 }, (_, i) => {
      const r = rng(i + 11);
      const a = r() * Math.PI * 2;
      const d = Math.sqrt(r());
      return `<circle cx="${200 + Math.cos(a) * d * 56}" cy="${241 + Math.sin(a) * d * 12}" r="${0.6 + r() * 0.9}"/>`;
    }).join('')}</g>
    <path d="M183 236 Q182 228 190 225 Q198 220 208 223 Q218 224 220 232 Q222 240 213 244 Q204 248 194 246 Q184 244 183 236 Z" fill="#c98a12" stroke="#8a560a" stroke-width="1"/><path d="M186 234 Q187 228 194 226 Q202 223 210 226 Q216 229 214 235 Q206 232 198 236 Q192 239 186 234 Z" fill="url(#tsGold)"/><path d="M191 230 Q197 226 204 227 Q199 230 195 233 Z" fill="#fffbe0" opacity=".9"/><path d="M198 240 Q206 238 213 240 Q207 244 200 243 Z" fill="#f6c437" opacity=".8"/>
    <path d="M160 242 q4 -6 11 -4 q5 4 0 8 q-8 2 -11 -4 z" fill="url(#tsGold)" stroke="#a8680c" stroke-width=".8"/>
    <path d="M228 244 q5 -5 11 -2 q3 5 -2 7 q-7 1 -9 -5 z" fill="url(#tsGold)" stroke="#a8680c" stroke-width=".8"/>
    <path d="M214 249 q3 -3 6 -1 q1 3 -2 4 q-4 0 -4 -3 z" fill="url(#tsGold)"/>
    <path d="M176 249 q3 -3 6 -1 q1 3 -2 4 q-4 0 -4 -3 z" fill="url(#tsGold)"/>
    <path d="M136 232 Q200 214 264 232" stroke="#d9a36a" stroke-width="2" fill="none" opacity=".6"/>
    <g class="ts-sparkle"><path d="M208 214 l2 8 l8 2 l-8 2 l-2 8 l-2 -8 l-8 -2 l8 -2 z" fill="#fffbe0"/></g>
    <g class="ts-sparkle ts-s2"><path d="M232 226 l1.4 5 l5 1.4 l-5 1.4 l-1.4 5 l-1.4 -5 l-5 -1.4 l5 -1.4 z" fill="#fffbe0"/></g>
  </g>`;
}

export function titleScene() {
  const rays = [
    [96, 150, 30, 120], [128, 175, 60, 220], [160, 196, 150, 300], [190, 214, 240, 340], [214, 230, 310, 400],
  ].map(([a, b, c, d], i) => `<path d="M${a} -10 L${b} -10 L${d} 360 L${c} 360 Z" fill="url(#tsRay)" opacity="${[0.5, 0.35, 0.45, 0.3, 0.25][i]}"/>`).join('');

  return `<svg viewBox="0 0 400 330" preserveAspectRatio="xMidYMid slice" class="ts-scene" role="img" aria-label="Een beek in een Zweeds bos met een rood huisje en een goudpan">
  <defs>
    <linearGradient id="tsSky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e8f1cf"/><stop offset=".35" stop-color="#a9cba3"/><stop offset=".7" stop-color="#5f9277"/><stop offset="1" stop-color="#3b6d56"/></linearGradient>
    <radialGradient id="tsGlow" cx=".36" cy="0" r=".7"><stop offset="0" stop-color="#fffbe2" stop-opacity=".95"/><stop offset=".5" stop-color="#fff2b8" stop-opacity=".35"/><stop offset="1" stop-color="#fff2b8" stop-opacity="0"/></radialGradient>
    <linearGradient id="tsRay" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fffbe0" stop-opacity=".7"/><stop offset="1" stop-color="#fffbe0" stop-opacity="0"/></linearGradient>
    <linearGradient id="tsWater" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8fd6cf"/><stop offset=".3" stop-color="#4fb1b6"/><stop offset=".75" stop-color="#2a8b98"/><stop offset="1" stop-color="#1c6a7a"/></linearGradient>
    <linearGradient id="tsBank" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8dbb4a"/><stop offset="1" stop-color="#4f8a35"/></linearGradient>
    <linearGradient id="tsRock" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a7b0ab"/><stop offset="1" stop-color="#58625f"/></linearGradient>
    <linearGradient id="tsMoss" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#c4e05a"/><stop offset="1" stop-color="#6e9b2e"/></linearGradient>
    <linearGradient id="tsTrunk" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#3a2414"/><stop offset=".45" stop-color="#7a5233"/><stop offset="1" stop-color="#3a2414"/></linearGradient>
    <linearGradient id="tsFalu" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#c2412f"/><stop offset="1" stop-color="#9b2a22"/></linearGradient>
    <linearGradient id="tsRoof" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7a4a32"/><stop offset="1" stop-color="#4e2c1e"/></linearGradient>
    <linearGradient id="tsGlass" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#d8eef2"/><stop offset=".5" stop-color="#5b8796"/><stop offset="1" stop-color="#2c4a5a"/></linearGradient>
    <linearGradient id="tsPanOut" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7a4c26"/><stop offset="1" stop-color="#4a2c14"/></linearGradient>
    <linearGradient id="tsPanRim" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#b98450"/><stop offset="1" stop-color="#7a4c26"/></linearGradient>
    <radialGradient id="tsSand" cx=".5" cy=".35" r=".7"><stop offset="0" stop-color="#f3cf6a"/><stop offset=".6" stop-color="#c99a3c"/><stop offset="1" stop-color="#7d5a22"/></radialGradient>
    <linearGradient id="tsGold" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff3a6"/><stop offset=".45" stop-color="#f6c437"/><stop offset="1" stop-color="#c98a12"/></linearGradient>
    <radialGradient id="tsPanGlow" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#ffe9a0" stop-opacity=".55"/><stop offset="1" stop-color="#ffe9a0" stop-opacity="0"/></radialGradient>
    <linearGradient id="tsLeaf" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#5fae45"/><stop offset="1" stop-color="#245e26"/></linearGradient>
    <radialGradient id="tsBerry" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="#ff6a5c"/><stop offset=".55" stop-color="#d4202a"/><stop offset="1" stop-color="#8a0f18"/></radialGradient>
  </defs>

  <rect width="400" height="330" fill="url(#tsSky)"/>
  <rect width="400" height="200" fill="url(#tsGlow)"/>
  ${forestRow(4, 14, 120, 132, 70, 110, '#8fb9a0')}
  ${forestRow(9, 11, 140, 150, 80, 130, '#5e9277')}
  ${forestRow(17, 8, 158, 166, 90, 150, '#3c7058', -10, 270)}

  <!-- oevers -->
  <path d="M0 168 Q90 150 170 156 Q230 160 262 152 Q320 146 400 150 L400 210 Q300 196 250 178 Q215 168 180 172 Q100 182 0 204 Z" fill="url(#tsBank)"/>
  <path d="M0 168 Q90 150 170 156 Q230 160 262 152 Q320 146 400 150" stroke="#b7d86a" stroke-width="2" fill="none" opacity=".7"/>

  <!-- beek -->
  <path d="M0 204 Q100 182 180 172 Q215 168 250 178 Q300 196 400 210 L400 330 L0 330 Z" fill="url(#tsWater)"/>
  <path d="M30 214 q30 -6 60 0 M120 196 q24 -5 48 0 M250 192 q26 -4 52 2 M300 228 q30 -6 60 0 M60 300 q34 -6 68 0 M270 304 q30 -6 60 0 M150 186 q16 -3 32 0" stroke="#e6fbf8" stroke-width="1.8" fill="none" opacity=".5" stroke-linecap="round"/>

  ${stuga()}
  ${forestRow(23, 3, 158, 164, 50, 70, '#2f6247', 300, 360)}
  ${lingon(222, 160, 0.55, 5)}${lingon(318, 160, 0.55, 8)}

  ${rays}

  ${trunk(-30, 34, 1)}${trunk(40, 30, 1)}
  ${trunk(330, 36, -1)}${trunk(392, 34, -1)}
  <path d="M20 -10 Q70 30 50 74 Q96 44 130 18 Q110 0 100 -10 Z" fill="#2c5e3a" opacity=".9"/>
  <path d="M380 -10 Q330 40 350 84 Q306 54 280 18 Q296 0 300 -10 Z" fill="#2c5e3a" opacity=".9"/>

  <!-- stenen -->
  ${rock(-10, 214, 50, 26)}${rock(410, 230, 60, 30)}
  ${rock(100, 228, 66, 32)}
  ${rock(66, 202, 40, 22)}
  ${rock(306, 222, 56, 28)}
  ${rock(338, 268, 66, 38)}
  ${rock(160, 186, 28, 13, false)}
  ${rock(92, 312, 72, 32)}

  <!-- varens en bessen -->
  ${fern(52, 202, 58, 40, 1)}${fern(56, 208, 52, 16, 1, '#5aa845')}${fern(48, 198, 44, 66, 1, '#468f35')}${fern(0, 196, 50, 40, 1)}
  ${fern(350, 212, 56, 140, -1)}${fern(354, 218, 50, 162, -1, '#5aa845')}${fern(404, 206, 50, 140, -1)}
  ${lingon(74, 192, 0.8, 2)}${lingon(100, 200, 0.6, 3)}

  <ellipse cx="200" cy="244" rx="110" ry="46" fill="url(#tsPanGlow)"/>
  ${goldPan()}

  ${lingon(326, 298, 1.5, 12)}${lingon(296, 324, 1.1, 14)}${lingon(66, 328, 1.1, 21)}${lingon(400, 300, 1.4, 31)}${lingon(0, 320, 1.2, 33)}
</svg>`;
}

// Houten bord met de titel, bessen aan de randen
export function titleSign() {
  return `<svg viewBox="0 0 360 170" role="img" aria-label="Lilla Guldbäcken">
  <defs>
    <linearGradient id="sgWood" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a8733f"/><stop offset=".5" stop-color="#8a5a32"/><stop offset="1" stop-color="#5e3a1c"/></linearGradient>
    <linearGradient id="sgGold" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff4a8"/><stop offset=".45" stop-color="#ffd23f"/><stop offset=".55" stop-color="#f2b324"/><stop offset="1" stop-color="#c77d10"/></linearGradient>
    <linearGradient id="sgLeaf" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#5fae45"/><stop offset="1" stop-color="#245e26"/></linearGradient>
    <radialGradient id="sgBerry" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="#ff6a5c"/><stop offset=".55" stop-color="#d4202a"/><stop offset="1" stop-color="#8a0f18"/></radialGradient>
  </defs>
  <path d="M18 70 Q14 58 26 56 L334 52 Q348 52 346 66 L342 146 Q342 158 330 158 L30 160 Q18 160 18 148 Z" fill="#3a2212"/>
  <path d="M22 66 Q20 58 30 58 L330 55 Q342 55 340 66 L337 142 Q337 152 326 152 L32 154 Q22 154 22 144 Z" fill="url(#sgWood)"/>
  <path d="M30 82 Q120 76 200 82 T334 78 M28 104 Q140 98 230 106 T336 100 M28 128 Q110 122 190 130 T336 124" stroke="#5e3a1c" stroke-width="1.6" fill="none" opacity=".55"/>
  <path d="M30 62 L330 59" stroke="#d6a26a" stroke-width="2" opacity=".55"/>
  <g fill="#c9ccd0" stroke="#5a5d61" stroke-width="1"><circle cx="36" cy="70" r="3.4"/><circle cx="324" cy="68" r="3.4"/><circle cx="38" cy="142" r="3.4"/><circle cx="322" cy="140" r="3.4"/></g>
  <path d="M120 58 q10 -6 22 -1 q-8 5 -22 1z M250 56 q8 -5 18 0 q-8 4 -18 0z" fill="#8cbf3f"/>
  <g font-family="'Lilita One', 'Nunito', sans-serif" text-anchor="middle" paint-order="stroke" stroke-linejoin="round">
    <text x="180" y="66" font-size="60" fill="#3a1d08" stroke="#3a1d08" stroke-width="12" transform="translate(0 4)">Lilla</text>
    <text x="180" y="66" font-size="60" fill="url(#sgGold)" stroke="#6b3a10" stroke-width="7">Lilla</text>
    <text x="180" y="136" font-size="64" fill="#3a1d08" stroke="#3a1d08" stroke-width="12" transform="translate(0 4)" textLength="300" lengthAdjust="spacingAndGlyphs">Guldbäcken</text>
    <text x="180" y="136" font-size="64" fill="url(#sgGold)" stroke="#6b3a10" stroke-width="7" textLength="300" lengthAdjust="spacingAndGlyphs">Guldbäcken</text>
  </g>
  <path d="M142 26 q8 -2 14 2 M200 92 q14 -3 26 2" stroke="#fffbe0" stroke-width="3" stroke-linecap="round" fill="none" opacity=".75"/>
  ${[[18, 150, 1], [342, 150, -1], [118, 46, 1]].map(([x, y, f], i) => berryCluster(x, y, f, i === 2 ? 0.7 : 1)).join('')}
  <g class="ts-sparkle"><path d="M300 30 l2.5 9 l9 2.5 l-9 2.5 l-2.5 9 l-2.5 -9 l-9 -2.5 l9 -2.5 z" fill="#fffbe0"/></g>
  <path d="M250 50 Q280 36 300 40" stroke="#ffe27a" stroke-width="2" stroke-dasharray="1 5" stroke-linecap="round" fill="none" opacity=".9"/>
</svg>`;
}

function berryCluster(x, y, flip, s) {
  const leaves = [[-14, -6, -40], [12, -10, 30], [-4, 12, 160], [16, 8, 110]]
    .map(([dx, dy, rot]) => `<g transform="translate(${x + dx * s * flip} ${y + dy * s}) rotate(${rot * flip})"><ellipse rx="${6 * s}" ry="${10 * s}" fill="url(#sgLeaf)"/><path d="M0 ${-9 * s} V${9 * s}" stroke="#a8d27a" stroke-width=".8" opacity=".7"/></g>`).join('');
  const berries = [[-4, -2, 7], [6, 2, 6.5], [0, 8, 6]]
    .map(([dx, dy, r]) => `<circle cx="${x + dx * s * flip}" cy="${y + dy * s}" r="${r * s}" fill="url(#sgBerry)" stroke="#6a0f14" stroke-width=".7"/><circle cx="${x + dx * s * flip - r * s * 0.35}" cy="${y + dy * s - r * s * 0.4}" r="${r * s * 0.28}" fill="#fff" opacity=".8"/>`).join('');
  return leaves + berries;
}

// Kies het zichtbare deel van de scène zo dat het huisje en de pan altijd in beeld zijn,
// ongeacht de schermverhouding (smalle telefoon, korte telefoon, tablet).
const DRAW = { x: 0, y: 0, w: 400, h: 330 };
const FOCUS = { x: 44, y: 50, w: 312, h: 250 };
export function fitTitleScene(svg) {
  const box = svg?.getBoundingClientRect();
  if (!box || !box.width || !box.height) return;
  const a = box.width / box.height;
  let w, h;
  if (a > FOCUS.w / FOCUS.h) { h = FOCUS.h; w = h * a; if (w > DRAW.w) { w = DRAW.w; h = w / a; } }
  else { w = FOCUS.w; h = w / a; if (h > DRAW.h) { h = DRAW.h; w = h * a; } }
  const cx = FOCUS.x + FOCUS.w / 2;
  const clamp = (v, lo, hi) => Math.min(Math.max(v, lo), hi);
  const x = clamp(cx - w / 2, DRAW.x, DRAW.x + DRAW.w - w);
  // bij te weinig hoogte de onderkant (de pan) bewaren
  const y = clamp(FOCUS.y + FOCUS.h - h + Math.max(0, (h - FOCUS.h) / 2), DRAW.y, DRAW.y + DRAW.h - h);
  svg.setAttribute('viewBox', `${x.toFixed(1)} ${y.toFixed(1)} ${w.toFixed(1)} ${h.toFixed(1)}`);
}
