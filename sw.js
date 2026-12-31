// Guarda o jogo no aparelho para abrir sem internet. Com internet, busca sempre a versão nova.
const C='easypoker-link',F=['./','manifest.webmanifest','icone-180.png','icone-192.png','icone-512.png'];
self.addEventListener('install',e=>{self.skipWaiting();e.waitUntil(caches.open(C).then(c=>c.addAll(F)))});
self.addEventListener('activate',e=>e.waitUntil(self.clients.claim()));
self.addEventListener('fetch',e=>{
  if(e.request.method!=='GET')return;
  const u=new URL(e.request.url);
  if(u.origin!==location.origin&&!/^fonts\./.test(u.hostname))return;
  e.respondWith((async()=>{
    const c=await caches.open(C),key=e.request.mode==='navigate'?'./':e.request;
    if(u.hostname==='fonts.gstatic.com'){const h=await c.match(key);if(h)return h}
    try{const r=await fetch(e.request);if(r.ok||r.type==='opaque')c.put(key,r.clone());return r}
    catch(x){const h=await c.match(key);if(h)return h;throw x}
  })());
});
