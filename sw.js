// Online die neueste Version, ohne oder mit sehr langsamem Internet die zuletzt geladene
const C = 'saxophon', D = ['./', 'manifest.webmanifest', 'icon-192.png?v=2'];
self.addEventListener('install', e => { self.skipWaiting(); e.waitUntil(caches.open(C).then(c => c.addAll(D))); });
self.addEventListener('activate', e => e.waitUntil(self.clients.claim()));
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET' || !e.request.url.startsWith(self.registration.scope)) return;
  const netz = fetch(e.request, { cache: 'no-cache' }).then(async r => {
    if (r.ok) { const k = r.clone(), c = await caches.open(C); await c.put(e.request, k); }
    return r;
  });
  e.waitUntil(netz.catch(() => {}));
  const alt = () => caches.match(e.request, { ignoreSearch: true });
  const warten = new Promise(ok => setTimeout(ok, 3000)).then(alt).then(r => r || netz);
  e.respondWith(Promise.race([netz, warten]).catch(async () => (await alt()) || Response.error()));
});
