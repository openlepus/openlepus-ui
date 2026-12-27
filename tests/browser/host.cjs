const {chromium}=require("playwright-core"),fs=require("node:fs"),assert=require("node:assert/strict")
async function main(){
const browser=await chromium.launch(process.env.CHROME?{executablePath:process.env.CHROME}:{channel:"chrome"})
try {
const page=await browser.newPage()
await page.route("**/*",route=>{
const path=new URL(route.request().url()).pathname
if(path==="/events")return route.fulfill({contentType:"text/event-stream",body:"retry: 60000\ndata: مرحبا\n\n"})
if(path==="/host.js")return route.fulfill({contentType:"text/javascript",body:fs.readFileSync("browser/host.js")})
if(path==="/dom.js")return route.fulfill({contentType:"text/javascript",body:fs.readFileSync("browser/dom.js")})
if(path==="/bindings.js")return route.fulfill({contentType:"text/javascript",body:fs.readFileSync("browser/bindings.js")})
return route.fulfill({contentType:"text/html",body:'<button id="start">start</button><button id="stop">stop</button>'})
})
await page.goto("http://localhost/")
const result=await page.evaluate(async bytes=>{
const {host,closureImports}=await import("/host.js")
let source,timer
const events=host.events
host.events=(path,receive,failed)=>{return source=events(path,receive,failed)}
const delay=host.timer
host.timer=(ms,f)=>timer=delay(ms,f)
const log=[]
const {instance}=await WebAssembly.instantiate(Uint8Array.fromBase64(bytes),{host,"moonbit:ffi":closureImports,probe:{report:s=>log.push(s)}},{builtins:["js-string"],importedStringConstants:"_"})
instance.exports._start()
document.querySelector("#start").click()
const fire=()=>{for(const type of ["pagehide","pageshow"])dispatchEvent(new PageTransitionEvent(type,{persisted:true}))}
fire()
for(let i=0;i<100&&!log.includes("مرحبا");i++)await new Promise(r=>setTimeout(r,20))
document.querySelector("#stop").click()
document.querySelector("#stop").click()
fire()
return [log.filter(x=>x!=="error"),source.active,source.callbacks.length,timer.active,timer.callbacks.length]
},fs.readFileSync("_build/wasm-gc/release/build/examples/host/host.wasm").toString("base64"))
assert.deepEqual(result,[["hide","restore","مرحبا"],false,0,false,0])
await page.setContent('<html lang="en"><body><button id="lang"></button><span id="label" data-l-0="مرحبا">Hello</span><section id="rows"></section><template id="row"><div><input><input><button></button></div></template><div id="plot"></div></body></html>')
const trace=await page.evaluate(async()=>{
const {host,listen}=await import("/host.js")
const {createDOM}=await import("/dom.js")
const {createBindings}=await import("/bindings.js")
const dom=createDOM({listen})
const root=dom.element("rows")
const fragment=dom.clone(dom.element("row"))
const cell=fragment.firstElementChild
let hits=0
dom.attr(cell,"aria-label","kept")
dom.bindEvent(cell,"click",()=>hits++)
root.append(fragment)
cell.click()
dom.text(root,"<b>text</b>")
cell.click()
if(hits!==1||root.children.length!==0||root.textContent!=="<b>text</b>"||cell.getAttribute("aria-label")!=="kept")throw Error("DOM lifetime")
dom.clear(root)
const ui=createBindings(dom,{host,languageButton:"lang",direction:lang=>lang==="ar"?"rtl":"ltr"})
const log=[]
ui.appendTemplate("rows","row",[{selector:"input",id:"left"},{selector:"button",id:"del",event:"click",action:index=>log.push(index)}])
ui.setValue("left","draft")
ui.swapLanguage("ar")
log.push(document.documentElement.dir,document.getElementById("label").textContent,ui.value("left"))
const old=document.getElementById("del")
old.click()
ui.trimRows("rows",0)
old.click()
ui.bindTap("plot",()=>{},k=>log.push(k))
const key=()=>document.getElementById("plot").dispatchEvent(new KeyboardEvent("keydown",{key:"Home"}))
key()
ui.dispose()
key()
return log
})
assert.deepEqual(trace,["rtl","مرحبا","draft",0,"Home"])
}finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1})
