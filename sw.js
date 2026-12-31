const TU_MANILLA_CACHE='tu-manilla-checktiva-v3-nube-anclada';
const TU_MANILLA_SHELL=['./','./index.html','./manifest.webmanifest','./icon-192.png','./icon-512.png','./icon-maskable-512.png','./apple-touch-icon.png','./logo-tu-manilla-checktiva.png','./logo-tu-manilla-checktiva-1024.png'];

self.addEventListener('install',event=>{
  event.waitUntil(caches.open(TU_MANILLA_CACHE).then(cache=>cache.addAll(TU_MANILLA_SHELL)).then(()=>self.skipWaiting()));
});

self.addEventListener('activate',event=>{
  event.waitUntil(
    caches.keys()
      .then(keys=>Promise.all(keys.filter(key=>key.startsWith('tu-manilla-checktiva-')&&key!==TU_MANILLA_CACHE).map(key=>caches.delete(key))))
      .then(()=>self.clients.claim())
  );
});

self.addEventListener('fetch',event=>{
  const request=event.request;
  if(request.method!=='GET')return;
  const url=new URL(request.url);
  if(url.origin!==self.location.origin)return;
  event.respondWith(
    fetch(request,{cache:'no-store'})
      .then(response=>{
        if(response&&response.ok){
          const copy=response.clone();
          caches.open(TU_MANILLA_CACHE).then(cache=>cache.put(request,copy));
        }
        return response;
      })
      .catch(async()=>{
        const cached=await caches.match(request,{ignoreSearch:true});
        if(cached)return cached;
        if(request.mode==='navigate')return caches.match('./index.html');
        throw new Error('Sin conexión y sin copia guardada');
      })
  );
});
