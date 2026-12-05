// De loppis in het dorp: je eigen tweedehandskraam. Je legt vondsten, oude pannen, lampen en meubels neer
// met een prijs. Kopers (eenvoudige rekenregels, geen echte AI) komen langs als je werkt en 's ochtends.
// Vondsten hebben een kwaliteit van 1 tot 5 sterren; hoe hoger, hoe zeldzamer en hoe meer waard.
import { FINDS, PANS, LIGHTS, FURNITURE, priceOf } from './data.js';

export const QUALITY_COUNT = 5;
// Kans per kwaliteit (gewoon, mooi, fraai, prachtig, uniek)
const Q_WEIGHTS = {
  normal: [60, 25, 10, 4, 1],
  nugget: [52, 26, 13, 7, 2], // klompjes hebben vaak een bijzondere vorm
  uv: [38, 30, 19, 10, 3], // edelstenen en erts gevonden onder UV-licht
};
// Wat een vondst op de loppis waard is, t.o.v. de prijs bij de goudsmid
export const Q_MULT = [1, 1.35, 1.9, 3.2, 6];
// Kleine gouddeeltjes verkoop je bij de goudsmid; die horen niet op de loppis
export const LOPPIS_FINDS = ['nugget', 'garnet', 'quartz', 'amethyst', 'copper', 'magnetite', 'fossil', 'coin', 'bead', 'meteorite'];
export const STALL_SLOTS = 6;
// Prijsstand: snel verkopen (onder de waarde), eerlijk, of hoog (wachten op een liefhebber)
export const MODES = { quick: 0.8, fair: 1, high: 1.45 };
const MODE_CHANCE = { quick: 0.75, fair: 0.45, high: 0.14 };

// Kopers: waar ze in geïnteresseerd zijn en hoeveel ze hooguit uitgeven
export const BUYERS = [
  { id: 'gunnar', likes: ['relic', 'nugget'], minQ: 1, budget: 4000, loves: 3 }, // verzamelaar: wil iets bijzonders
  { id: 'ingrid', likes: ['gem', 'ore'], minQ: 0, budget: 1200, loves: 2 }, // stenen en mineralen
  { id: 'nils', likes: ['pan', 'light', 'furn'], minQ: 0, budget: 1500, loves: 9 }, // tweedehands spullen
  { id: 'tourist', likes: ['gem', 'ore', 'relic', 'nugget', 'furn'], minQ: 0, budget: 220, loves: 9 }, // klein budget, koopt van alles
];

/** Kwaliteit voor een nieuwe vondst (0..4). uv = gevonden onder UV-licht. */
export function rollQuality(type, uv) {
  const kind = FINDS[type].kind;
  const w = type === 'nugget' ? Q_WEIGHTS.nugget : uv && (kind === 'gem' || kind === 'ore') ? Q_WEIGHTS.uv : Q_WEIGHTS.normal;
  let r = Math.random() * w.reduce((a, b) => a + b, 0);
  for (let i = 0; i < w.length; i++) { r -= w[i]; if (r <= 0) return i; }
  return 0;
}

/** Kwaliteitsverdeling van een soort in de rugzak; oude standen (zonder kwaliteit) tellen als gewoon. */
export function qArr(state, type) {
  if (!state.q) state.q = {};
  let a = state.q[type];
  if (!a) a = state.q[type] = [0, 0, 0, 0, 0];
  const have = state.inv[type] || 0;
  const sum = a.reduce((x, y) => x + y, 0);
  if (sum < have) a[0] += have - sum;
  if (sum > have) { let over = sum - have; for (let i = 0; i < 5 && over > 0; i++) { const d = Math.min(a[i], over); a[i] -= d; over -= d; } }
  return a;
}

export function findKind(type) { return type === 'nugget' ? 'nugget' : FINDS[type].kind; }

/** Waarde op de loppis van één item. */
export function valueOf(item, day, state) {
  if (item.kind === 'find') return Math.max(1, Math.round(priceOf(item.key, day) * Q_MULT[item.q]));
  if (item.kind === 'pan') {
    const p = PANS[item.key];
    return Math.max(15, Math.round(p.price * 0.5 + (state?.large?.includes(item.key) || item.large ? p.upgrade * 0.5 : 0)));
  }
  if (item.kind === 'light') return Math.round(LIGHTS[item.key].price * 0.5);
  if (item.kind === 'furn') return Math.round(FURNITURE.find((f) => f.id === item.key).price * 0.6);
  return 0;
}

function categoryOf(item) {
  if (item.kind === 'find') return findKind(item.key);
  return item.kind; // pan, light, furn
}

/**
 * Een koper komt langs en bekijkt de kraam. Geeft het verkochte item terug (of null).
 * Hoe lager de prijs t.o.v. de waarde, hoe groter de kans. Verzamelaars betalen graag voor hoge kwaliteit.
 */
export function visit(state, rnd = Math.random) {
  if (!state.stall?.length) return null;
  const buyer = BUYERS[Math.floor(rnd() * BUYERS.length)];
  const options = state.stall.filter((it) => buyer.likes.includes(categoryOf(it)) && it.price <= buyer.budget && (it.kind !== 'find' || it.q >= buyer.minQ));
  if (!options.length) return null;
  options.sort((a, b) => (b.q || 0) - (a.q || 0));
  const it = rnd() < 0.6 ? options[0] : options[Math.floor(rnd() * options.length)];
  let p = MODE_CHANCE[it.mode] ?? 0.45;
  if (it.kind === 'find' && it.q >= buyer.loves) p = Math.min(0.95, p + 0.25); // liefhebber
  if (rnd() > p) return null;
  state.stall = state.stall.filter((x) => x !== it);
  return { item: it, buyer: buyer.id };
}
