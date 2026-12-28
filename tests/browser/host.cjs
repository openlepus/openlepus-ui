const {chromium}=require("playwright-core"),fs=require("node:fs"),assert=require("node:assert/strict")
async function main(){
const browser=await chromium.launch(process.env.CHROME?{executablePath:process.env.CHROME}:{channel:"chrome"})
try {
const page=await browser.newPage()
await page.route("**/*",route=>{
const path=new URL(route.request().url()).pathname
if(path==="/events")return route.fulfill({contentType:"text/event-stream",body:"retry: 60000\ndata: مرحبا\n\n"})
if(path==="/host.js")return route.fulfill({contentType:"text/javascript",body:fs.readFileSync("browser/internal/host.js","utf8")+'\nexport const adapters={"ui.nodes":{}};\n'+fs.readFileSync("browser/internal/nodes.js","utf8")})
return route.fulfill({contentType:"text/html",body:`
<form><button id=submit>Save</button></form>
<template id=done><span id=state></span><a hidden href="/details" id=details>Details</a></template>
<div id=report></div><template><table><thead><tr><th></th></tr></thead><tbody><tr><td dir=auto></td></tr></tbody></table></template>
<button data-bind=ping>ping</button><div id=metrics><span></span></div><ul id=items></ul><template><li><input><button>remove</button></li></template><button>add</button><span id=label></span><span id=literal></span><label><input type="file" id="upload"></label><button id="start">start</button><button id="stop">stop</button>`})
})
await page.goto("http://localhost/")
const [result,trace]=await page.evaluate(async bytes=>{
const {host,closureImports,adapters}=await import("/host.js")
let source,timer,flush
const events=host.events
host.events=(path,receive,failed)=>{return source=events(path,receive,failed)}
const delay=host.timer
host.timer=(ms,f)=>timer=delay(ms,f)
const log=[],coverage=[]
const {instance}=await WebAssembly.instantiate(Uint8Array.fromBase64(bytes),{console:{log:s=>coverage.push(s)},...adapters,host,"moonbit:ffi":closureImports,probe:{on_finish:f=>flush=f,click:node=>node.click(),report:s=>log.push(s)}},{builtins:["js-string"],importedStringConstants:"_"})
instance.exports._start()
document.querySelector("#start").click()
const fire=()=>{for(const type of ["pagehide","pageshow"])dispatchEvent(new PageTransitionEvent(type,{persisted:true}))}
fire()
for(let i=0;i<100&&!log.includes("مرحبا");i++)await new Promise(r=>setTimeout(r,20))
const input=document.querySelector("#upload")
const drag=(type,count=1)=>{
  const dataTransfer=new DataTransfer()
  for(let i=0;i<count;i++)dataTransfer.items.add(new File(["test"],"test.bin"))
  const event=new DragEvent(type,{bubbles:true,cancelable:true,dataTransfer})
  input.dispatchEvent(event)
  return [event.defaultPrevented,input.parentElement.dataset.drag??"",input.files.length]
}
const drops=[drag("dragenter"),drag("dragleave"),drag("drop",2)]
input.disabled=true
drops.push(drag("dragover"),drag("drop"))
input.disabled=false
drops.push(drag("dragover"),drag("drop"),drag("dragenter"))
document.querySelector("#stop").click()
document.querySelector("#stop").click()
fire()
drops.push(drag("drop"))
flush()
return [[document.getElementById("label").textContent,document.getElementById("literal").textContent,drops,log.filter(x=>x!=="error"),source.active,source.callbacks.length,timer.active,timer.callbacks.length],coverage]
},fs.readFileSync("_build/wasm-gc/release/build/tests/fixtures/host/host.wasm").toString("base64"))
assert.deepEqual(result,["two","one",
[[true,"over",0],[false,"",0],[true,"",0],[true,"",0],[true,"",0],[true,"over",0],[true,"",1],[true,"over",1],[false,"",1]],
["writes=200","hide","restore","مرحبا","test.bin"],false,0,false,0])
assert.equal(await page.locator("form").count(),0)
assert.equal(await page.locator("#state[data-state=ok]").textContent(),"Saved")
assert.equal(await page.locator("#details").isVisible(),true)
const table=page.locator("#report table")
assert.equal(await table.getAttribute("aria-label"),"الأجهزة")
assert.deepEqual(await table.locator('th[scope=col]').allTextContents(),["名称","地址"])
assert.deepEqual(await table.locator('tbody td[dir=auto]').allTextContents(),["<router>","192.0.2.1"])
require("./coverage.cjs")("host",trace)
}finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1})
