const {chromium}=require("playwright-core"),fs=require("node:fs"),assert=require("node:assert/strict")
async function main(){
const markup=require("node:child_process").execFileSync("moon",["run","examples/showcase"],{encoding:"utf8"}).split("\n")[0]
const binary=fs.readFileSync("_build/wasm-gc/release/build/tests/fixtures/live/live.wasm")
const bridge=fs.readFileSync("tests/fixtures/live/bridge.js","utf8")
const host=fs.readFileSync("browser/internal/host.js","utf8")
const browser=await chromium.launch({...process.env.CHROME?{executablePath:process.env.CHROME}:{channel:"chrome"},args:["--js-flags=--expose-gc","--enable-precise-memory-info"]})
try {
const page=await browser.newPage({viewport:{width:375,height:550}})
await page.setContent(markup)
await page.addScriptTag({content:host.replaceAll("export ","")+"\n"+bridge.slice(bridge.indexOf("\n")).replace("export async","async")})
let net;const fixture=process.env.PROJECTION?fs.readFileSync(process.env.PROJECTION,"utf8").trim().split("\n").map(line=>{const f=JSON.parse(line);net=f.data["network.status"]??net;return [f.type==="snapshot"?0:Number(f.revision)-1,net.traffic?Math.floor(net.traffic.download_bps/1000000):-1,net.controller==="Current"]}):[]
const gzip=require("node:zlib").gzipSync,all=require("node:child_process").execFileSync("moon",["run","examples/showcase"],{encoding:"utf8"}).trim().split("\n")
console.log("gzip bytes per page with embedded CSS, Wasm, adapter, host, combined",all.map(html=>{const sizes=[html,binary,bridge,host].map(data=>gzip(data).length);return [...sizes,sizes.reduce((a,b)=>a+b)]}))
const [results,trace]=await page.evaluate(async ([b,frames])=>{
let writes=0,refreshes=0
const api=await bind(Uint8Array.fromBase64(b),document,()=>writes++,()=>refreshes++)
const check=(ok)=>{if(!ok)throw Error("live invariant failed")}
const input=document.querySelector("#regular-2"), metric=document.querySelector("#regular-1")
input.value="draft";input.focus();input.setSelectionRange(1,3)
let receive=api.start()
const click=()=>document.querySelector("#regular-3").click();click();check(refreshes===1)
for(const [seq,rx,ok] of frames){receive(seq,rx,ok);check(metric.textContent===(rx<0?"—":rx+" Mbps"));check(document.querySelector("#regular-0").textContent===(ok?"Online":"Unavailable"))}
receive(0,128,true);const scroll=scrollY
api.language("ar")
check(document.querySelector("#palette h2").textContent==="ألوان الواجهة")
check(metric.textContent==="١٢٨ Mbps" && document.dir==="rtl" && document.activeElement===input && input.selectionStart===1 && input.value==="draft" && scroll===scrollY)
receive(2,1,true);check(metric.textContent==="—")
receive(3,2,true);check(metric.textContent==="—")
receive(0,128,true);check(metric.textContent==="١٢٨ Mbps")
let resolve,signal;const previous=api.history(1,(_,s)=>{signal=s;return new Promise(r=>resolve=r)})
await api.history(2,async()=>42);resolve(99);await previous;check(signal.aborted)
receive(1,300,true);check(metric.textContent==="٤٢ Mbps")
receive(-1,0,false);check(metric.textContent==="٤٢ Mbps");receive(0,300,true)
api.language("en");check(metric.textContent==="42 Mbps")
await api.history(-1);check(metric.textContent==="300 Mbps")
api.language("zh-CN");check(document.title==="网络概览")
api.language("en");api.stop()
const stale=receive;receive=api.start();stale(0,300,true);check(metric.textContent==="—")
const heap=()=>{gc();gc();return Math.round(performance.memory.usedJSHeapSize/1024)}
const runs=[]
for(const selected of [false,true,true,false]){
receive=api.start(selected)
for(let i=0;i<200;i++) receive(i,i,true)
writes=0;const times=[]
for(let n=0;n<100;n++){
const t=performance.now();for(let k=0;k<100;k++){const i=200+n*100+k;receive(i,i%200,true)}times.push(performance.now()-t)
}
check(metric.textContent==="199 Mbps")
times.sort((a,b)=>a-b)
const calls=writes;api.stop();const before=heap()
for(let j=0;j<500;j++){const push=api.start(selected);push(0,j,true);api.stop();const n=writes;push(1,0,true);check(writes===n)}
click();check(refreshes===1)
runs.push({selected,calls,p50:times[49],p95:times[94],before,after:heap()})
}
return [runs,api.coverage()]
},[binary.toString("base64"),fixture])
for(const r of results)assert.equal(r.calls,r.selected?20000:40000)
console.log(binary.length,Buffer.byteLength(markup),JSON.stringify(results))
require("./coverage.cjs")("live",trace)
}finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1})
