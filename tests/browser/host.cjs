const {chromium}=require("playwright-core"),fs=require("node:fs"),assert=require("node:assert/strict")
async function main(){
const browser=await chromium.launch(process.env.CHROME?{executablePath:process.env.CHROME}:{channel:"chrome"})
try {
const page=await browser.newPage()
await page.route("**/*",route=>{
const path=new URL(route.request().url()).pathname
if(path==="/events")return route.fulfill({contentType:"text/event-stream",body:"retry: 60000\ndata: مرحبا\n\n"})
if(path==="/host.js")return route.fulfill({contentType:"text/javascript",body:fs.readFileSync("browser/internal/host.js","utf8")+'\nexport const adapters={"ui.nodes":{}};\n'+fs.readFileSync("browser/internal/nodes.js","utf8")})
return route.fulfill({contentType:"text/html",body:'<button id="start">start</button><button id="stop">stop</button>'})
})
await page.goto("http://localhost/")
const result=await page.evaluate(async bytes=>{
const {host,closureImports,adapters}=await import("/host.js")
let source,timer
const events=host.events
host.events=(path,receive,failed)=>{return source=events(path,receive,failed)}
const delay=host.timer
host.timer=(ms,f)=>timer=delay(ms,f)
const log=[]
const {instance}=await WebAssembly.instantiate(Uint8Array.fromBase64(bytes),{...adapters,host,"moonbit:ffi":closureImports,probe:{report:s=>log.push(s)}},{builtins:["js-string"],importedStringConstants:"_"})
instance.exports._start()
document.querySelector("#start").click()
const fire=()=>{for(const type of ["pagehide","pageshow"])dispatchEvent(new PageTransitionEvent(type,{persisted:true}))}
fire()
for(let i=0;i<100&&!log.includes("مرحبا");i++)await new Promise(r=>setTimeout(r,20))
document.querySelector("#stop").click()
document.querySelector("#stop").click()
fire()
return [log.filter(x=>x!=="error"),source.active,source.callbacks.length,timer.active,timer.callbacks.length]
},fs.readFileSync("_build/wasm-gc/release/build/tests/fixtures/host/host.wasm").toString("base64"))
assert.deepEqual(result,[["writes=200","hide","restore","مرحبا"],false,0,false,0])
}finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1})
