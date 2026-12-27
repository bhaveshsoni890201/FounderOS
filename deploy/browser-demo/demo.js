import {layoutStates} from './tests/e2e/mocks/usage'
import {mockApi,API_URL,E2E_WORKSPACE_ID} from './tests/e2e/mock-api'
import {mockComputer} from './tests/e2e/mocks/compute'
const handlers=[]
const page={
 addInitScript:(fn,arg)=>fn(arg),
 routeWebSocket:()=>{},
 route:(pattern,handle)=>handlers.unshift({pattern,handle})
}
localStorage.setItem('fos-workspace-id',E2E_WORKSPACE_ID)
const ready=mockApi(page,{
 ...layoutStates.ready.api,
 agents:{agents:[{id:'agent-ada',slug:'ada',name:'Ada',role:'Sales pipeline and follow-ups'},{id:'agent-bo',slug:'bo',name:'Bo',role:'Research and market analysis'},{id:'agent-mira',slug:'mira',name:'Mira',role:'Content planning and production'}],deliverables:[{agent_id:'agent-bo',title:'Weekly market brief',summary:'Review three customer segments for the next campaign.'}]},
 connections:'live',home:{world:'rich'},skills:{fixture:79},
 studio:{fixture:'library'},lab:{world:'full'},
 compute:{source:'live',computers:[mockComputer({id:'cmp-mac',name:'Studio Mac',kind:'own_machine',status:'running'}),mockComputer({id:'cmp-cloud',name:'Studio worker',kind:'miosa_sandbox',status:'asleep'})]}
})
const nativeFetch=window.fetch.bind(window)
window.fetch=async(input,init)=>{
 const r=new Request(input,init),u=new URL(r.url)
 if(!u.pathname.startsWith('/api/'))return nativeFetch(input,init)
 await ready
 const url=API_URL+u.pathname+u.search
 const bytes=new Uint8Array(await r.arrayBuffer()),body=new TextDecoder().decode(bytes)
 const req={url:()=>url,method:()=>r.method,headers:()=>Object.fromEntries(r.headers),postData:()=>body||null,postDataJSON:()=>JSON.parse(body),postDataBuffer:()=>bytes}
 let result
 const fulfill=async ({status=200,body,json,headers,contentType})=>{
  const h=new Headers(headers)
  if(json!==undefined){body=JSON.stringify(json);contentType='application/json'}
  if(contentType)h.set('content-type',contentType)
  result=new Response([204,205,304].includes(status)?null:body,{status,headers:h})
 }
 for(const {pattern,handle} of handlers){
  if(!pattern.startsWith(API_URL))continue
  const parts=pattern.split('*')
  if(!url.startsWith(parts[0])||(parts.length===1&&url!==pattern))continue
  if(pattern.includes('approvals/*/*')&&!/approvals\/[^/]+\/[^/]+/.test(url))continue
  await handle({request:()=>req,fulfill,fallback:async()=>{},abort:async()=>fulfill({status:503})})
  if(result)return result
 }
 return Response.json({error:'Unavailable in demo'},{status:501})
}
addEventListener('DOMContentLoaded',()=>{
 const label=document.createElement('button')
 label.textContent='Demo · Sample data'
 label.style.cssText='position:fixed;right:10px;bottom:6px;z-index:2147483647;font:12px system-ui;background:#173646;color:white;border:1px solid #8194a1;padding:4px 10px;border-radius:20px;cursor:pointer'
 label.onclick=()=>alert('FounderOS browser demo. All connections and actions are simulated. Refresh to reset sample API data. Do not enter real credentials. Native terminals, cloud computers and external delivery require a separate installation.')
 document.body.append(label)
})