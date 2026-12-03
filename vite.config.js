import { defineConfig } from 'vite';
import { createHash } from 'node:crypto';
import { readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';

// Maakt bij elke build een service worker met de lijst van alle bestanden,
// zodat het spel na de eerste keer ook zonder internet werkt.
function serviceWorker() {
  return {
    name: 'lilla-sw',
    apply: 'build',
    generateBundle(_, bundle) {
      const files = new Set(['./', 'index.html']);
      for (const name of Object.keys(bundle)) files.add(name);
      const walk = (dir, base = '') => {
        for (const f of readdirSync(dir)) {
          const p = join(dir, f);
          if (statSync(p).isDirectory()) walk(p, `${base}${f}/`);
          // app-iconen haalt de telefoon alleen op bij installeren: niet in de offline-cache
          else if (!f.startsWith('_') && f !== 'sw.js' && !/^(icon-|apple-touch-icon)/.test(f)) files.add(base + f);
        }
      };
      walk('public');
      const list = [...files].sort();
      const hash = createHash('sha1');
      for (const name of list) {
        const item = bundle[name];
        hash.update(name);
        if (item) hash.update(item.type === 'chunk' ? item.code : String(item.source?.length ?? item.source));
      }
      const version = hash.digest('hex').slice(0, 10);
      this.emitFile({ type: 'asset', fileName: 'sw.js', source: swSource(version, list) });
    },
  };
}

function swSource(version, files) {
  return `// Automatisch gemaakt bij het bouwen. Versie ${version}
const CACHE = 'guldbacken-${version}';
const FILES = ${JSON.stringify(files)};

self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(FILES)));
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k.startsWith('guldbacken-') && k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('message', (e) => {
  if (e.data === 'skipWaiting') self.skipWaiting();
});

self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;
  if (req.mode === 'navigate') {
    // eerst het netwerk (nieuwste versie), anders de opgeslagen pagina
    e.respondWith(
      fetch(req).catch(() => caches.match('index.html', { ignoreSearch: true }).then((r) => r || caches.match('./'))),
    );
    return;
  }
  e.respondWith(
    caches.match(req, { ignoreSearch: true }).then((hit) => hit || fetch(req).then((res) => {
      if (res.ok && res.type === 'basic') {
        const copy = res.clone();
        caches.open(CACHE).then((c) => c.put(req, copy));
      }
      return res;
    })),
  );
});
`;
}

export default defineConfig({
  base: './',
  plugins: [serviceWorker()],
  build: { outDir: 'dist', emptyOutDir: true, assetsInlineLimit: 0, target: 'es2019' },
});
