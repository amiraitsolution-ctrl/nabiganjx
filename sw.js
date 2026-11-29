const CACHE='nabiganjx-v10';
const STATIC_ASSETS=['./assets/css/style.css','./assets/js/app.js','./manifest.webmanifest'];
self.addEventListener('install',event=>{
  event.waitUntil(caches.open(CACHE).then(cache=>cache.addAll(STATIC_ASSETS)).then(()=>self.skipWaiting()));
});
self.addEventListener('activate',event=>{
  event.waitUntil((async()=>{
    const keys=await caches.keys();
    await Promise.all(keys.filter(key=>key.startsWith('nabiganjx-')&&key!==CACHE).map(key=>caches.delete(key)));
    await self.clients.claim();
  })());
});
self.addEventListener('fetch',event=>{
  const request=event.request;
  if(request.method!=='GET')return;
  const url=new URL(request.url);
  if(url.origin!==self.location.origin)return;
  if(request.mode==='navigate'){
    event.respondWith((async()=>{
      try{return await fetch(request,{cache:'no-store'});}
      catch(error){const cached=await caches.match(request);if(cached)return cached;return new Response('<!doctype html><html lang="bn"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>সংযোগ নেই</title><body style="font-family:system-ui;padding:2rem"><h2>ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না</h2><p>সংযোগ ফিরে এলে পেজটি আবার রিফ্রেশ করুন।</p></body></html>',{headers:{'Content-Type':'text/html; charset=utf-8'},status:503});}
    })());
    return;
  }
  if(!STATIC_ASSETS.some(path=>url.pathname.endsWith(path.replace('./','/'))))return;
  event.respondWith((async()=>{
    const cache=await caches.open(CACHE);
    const cached=await cache.match(request);
    const network=fetch(request).then(response=>{if(response.ok)cache.put(request,response.clone());return response;});
    return cached||network;
  })());
});