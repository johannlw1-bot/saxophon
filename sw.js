// Online immer die neueste Version, offline die zuletzt geladene
const C = 'saxophon', D = ['./', 'manifest.webmanifest', 'icon-192.png?v=2'];
self.addEventListener('install', e => { self.skipWaiting(); e.waitUntil(caches.open(C).then(c => c.addAll(D))); });
self.addEventListener('activate', e => e.waitUntil(self.clients.claim()));
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET' || !e.request.url.startsWith(self.registration.scope)) return;
  e.respondWith(fetch(e.request, { cache: 'no-cache' }).then(r => {
    if (r.ok) { const k = r.clone(); e.waitUntil(caches.open(C).then(c => c.put(e.request, k))); }
    return r;
  }).catch(() => caches.match(e.request, { ignoreSearch: true })));
});
