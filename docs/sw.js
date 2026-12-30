const name='productivity-studio-v1'
self.oninstall=e=>e.waitUntil(caches.open(name).then(c=>c.addAll(['./','index.html','studio.js','192.png','512.png','manifest.webmanifest','csv.js','gif.js','pdf.html','pdf-lib.min.js'])))
self.onactivate=e=>e.waitUntil(self.clients.claim())
self.onfetch=e=>{if(e.request.method==='GET'&&e.request.url.startsWith(self.registration.scope))e.respondWith(caches.open(name).then(async c=>(await c.match(e.request))||fetch(e.request)))}
