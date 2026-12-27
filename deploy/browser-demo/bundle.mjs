import {build} from 'esbuild'
import {globSync,readFileSync,writeFileSync} from 'node:fs'
import {resolve} from 'node:path'
const files={}
for(const pattern of ['web/tests/fixtures/{graph/brain-*,graph/knowledge-230,funnel/*,skills/skills-tree-79}.json','desktop/backend-go/internal/founderos/{modules/manifests,cintel/testdata/worlds,contentlab/testdata/shells}/*.json','contracts/canvas/kinds.json','web/src/canvas/lod/budgets.json']){
 for(const p of globSync(pattern,{cwd:'..'}))files['/'+p]=readFileSync('../'+p,'utf8')
}
console.log('Demo fixtures',Object.keys(files).length)
writeFileSync('shim.js',`
const files=${JSON.stringify(files)}
export const fileURLToPath=u=>new URL(u).pathname
export const dirname=p=>p.slice(0,p.lastIndexOf('/'))
export const join=(...args)=>new URL('https://demo.invalid/'+args.join('/').split('/').filter(Boolean).join('/')).pathname
export const existsSync=p=>p in files
export const readFileSync=p=>{if(!existsSync(p))throw Error('Missing fixture '+p);return files[p]}
export const readdirSync=p=>Object.keys(files).filter(k=>dirname(k)===p).map(k=>k.slice(p.length+1))
`)
await build({entryPoints:['demo.js'],bundle:true,minify:true,outfile:'public/demo.js',
 alias:Object.fromEntries(['node:path','node:url','node:fs'].map(k=>[k,resolve('shim.js')])),
 define:{'import.meta.url':'"https://demo.invalid/web/tests/e2e/mocks/file.ts"','process.env':'{}'},
 banner:{js:'var Buffer={from:(s,e)=>Uint8Array.from(e==="base64"?atob(s):s,c=>c.charCodeAt(0))};'}})