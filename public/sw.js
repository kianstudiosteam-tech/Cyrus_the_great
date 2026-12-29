const CACHE = "cyrus-offline-v1";
const BASE = new URL(self.registration.scope);
self.addEventListener("install", event => event.waitUntil((async () => {
  const cache = await caches.open(CACHE);
  await cache.add(new Request(BASE.href, { cache: "reload" }));
  await self.skipWaiting();
})()));
self.addEventListener("activate", event => event.waitUntil((async () => {
  for (const key of await caches.keys()) if (key !== CACHE) await caches.delete(key);
  await self.clients.claim();
})()));
self.addEventListener("fetch", event => {
  const req = event.request, url = new URL(req.url);
  if (req.method !== "GET" || url.origin !== self.location.origin) return;
  event.respondWith((async () => {
    const cache = await caches.open(CACHE), hit = await cache.match(req);
    if (hit) return hit;
    try {
      const response = await fetch(req);
      if (response.ok && (response.type === "basic" || response.type === "default")) cache.put(req, response.clone());
      return response;
    } catch (err) {
      if (req.mode === "navigate") return (await cache.match(BASE.href)) || Response.error();
      throw err;
    }
  })());
});
