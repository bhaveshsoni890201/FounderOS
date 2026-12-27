process.on('uncaughtException',e=>{console.error(e.message,e.stack?.slice(0,400));process.exit(1)})
globalThis.window=globalThis.top=globalThis
globalThis.localStorage={setItem(){},getItem(){return null}}
globalThis.addEventListener=()=>{}
await import('./web/public/demo.js')
for(const path of ['auth/config','auth/session','fos/home','fos/graph?view=brain','fos/graph?view=knowledge','fos/modules']){
 const r=await fetch('https://demo.invalid/api/v1/'+path)
 console.log(path,r.status);if(!r.ok||!await r.json()) throw Error('Demo failed: '+path+' '+r.status)
 console.log('OK',path)
}