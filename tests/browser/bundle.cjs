const {chromium} = require("playwright-core")
const fs = require("node:fs"), assert = require("node:assert/strict")
const dir = process.argv[2]
// Use a loopback-only static server. Interception would disable Chrome caching.
async function cacheTest(browser) {
  const versions = ["history","changed","inline"]
  const entries = new Map()
  const policies = new Map()
  let deployed = "history"
  for(const version of versions) {
    const config=fs.readFileSync(dir+"/"+version+"/_headers","utf8")
    const policy=new Map([...config.matchAll(/^(\/.*)\n  Cache-Control: (.+)$/gm)].map(m=>[m[1],m[2]]))
    assert.equal(policy.get("/"),"no-store")
    assert.equal(policy.get("/index.html"),"no-store")
    policies.set(version,policy)
    for(const name of fs.readdirSync(dir+"/"+version)){
      entries.set("/"+version+"/"+name,fs.readFileSync(dir+"/"+version+"/"+name))
    }
  }
  const asset=(version,ext)=>fs.readdirSync(dir+"/"+version).find(f=>f.endsWith(ext))
  for(const ext of [".wasm",".js"])assert.equal(asset("history",ext),asset("changed",ext))
  assert.notEqual(asset("history",".css"),asset("changed",".css"))
  assert.equal(asset("history",".wasm"),asset("inline",".wasm"))
  const sent=[]
  const server=require("node:http").createServer((req,res)=>{
    const [,group,...rest]=req.url.split("/")
    const version=group==="active"?deployed:group
    const path="/"+rest.join("/")
    const bytes=entries.get("/"+version+(path==="/"?"/index.html":path))
    if(!bytes){res.writeHead(204);res.end();return}
    const ext=path==="/"?"html":req.url.split(".").pop()
    sent.push(bytes.length)
    res.writeHead(200,{"Content-Type":types[ext],"Cache-Control":policies.get(version).get(path)})
    res.end(bytes)
  })
  await new Promise((resolve,reject)=>server.once("error",reject).listen(0,"127.0.0.1",resolve))
  try {
    for(const version of versions) {
      const page=await browser.newPage()
      page.setDefaultTimeout(5000)
      const url="http://127.0.0.1:"+server.address().port+"/"+version+"/index.html"
      for(const cold of [true,false]){
        sent.length=0
        await page.goto(url)
        await page.waitForFunction(()=>document.getElementById("selected").textContent==="ready")
        const left=await page.evaluate(()=>parseFloat(getComputedStyle(document.querySelector("#selected")).left))
        assert.equal(left>0,version==="changed")
        assert.equal(sent.length,cold?(version==="inline"?2:4):1)
        console.log(version,cold?"cold":"warm",sent.length,sent.reduce((a,b)=>a+b,0))
        await page.goto("about:blank")
      }
      await page.close()
    }
    const client=await browser.newPage()
    const root="http://127.0.0.1:"+server.address().port+"/active/"
    for(deployed of ["history","changed"]) {
      sent.length=0
      const response=await client.goto(root)
      assert.equal(response.headers()["cache-control"],"no-store")
      await client.waitForFunction(()=>document.getElementById("selected").textContent==="ready")
      assert.equal(await client.evaluate(()=>parseFloat(getComputedStyle(document.querySelector("#selected")).left)>0),deployed==="changed")
      assert.equal(sent.length,deployed==="history"?4:2)
      await client.goto("about:blank")
    }
    await client.close()
  }finally{server.close()}
}
const types = {html:"text/html", css:"text/css", js:"text/javascript", wasm:"application/wasm"}
async function run() {
  const browser = await chromium.launch(process.env.CHROME ? {executablePath:process.env.CHROME} : {channel:"chrome"})
  try {
    await cacheTest(browser)
    for(const variant of ["console","shared","history"]) {
      const app=variant==="shared"?"console":variant
      const page = await browser.newPage()
      const errors = [], requests = []
      const files = fs.readdirSync(dir+"/"+app)
      const read = file => fs.readFileSync(dir+"/"+app+"/"+file)
      const js = read(files.find(f=>f.endsWith(".js"))).toString()
      assert.equal(js.includes("XMLHttpRequest"),app==="console")
      assert.equal(js.includes("localStorage"),app==="history")
      assert(!js.includes("EventSource"))
      page.on("pageerror",e=>{console.error(e);errors.push(e)})
      page.setDefaultTimeout(5000)
      await page.route("**/*",async route=>{
        const req = route.request(), url = new URL(req.url()), path=url.pathname
        requests.push(path)
        if(path==="/echo")return route.fulfill({body:req.postDataBuffer()})
        if(path==="/oversize")return route.fulfill({body:Buffer.alloc(2)})
        if(variant==="shared"&&path.endsWith(".js"))return route.fulfill({contentType:types.js,body:fs.readFileSync(dir+(path==="/shared.js"?path:"/entry.js"))})
        if(path==="/events")return route.fulfill({contentType:"text/event-stream",body:"data: 网络\n\n"})
        if(path==="/apply")return route.fulfill({headers:{"x-id":"op-"},body:req.postData()})
        if(path==="/upload")return route.fulfill({body:"received "+req.postDataBuffer().length})
        if(path==="/history"){
          const q=url.searchParams.get("q")
          if(q==="slow")await new Promise(r=>setTimeout(r,200))
          return route.fulfill({body:q}).catch(()=>{})
        }
        const file=path.slice(1)||"index.html"
        if(!files.includes(file))return route.abort()
        return route.fulfill({contentType:types[file.split(".").pop()],body:read(file)})
      })
      await page.goto("http://localhost/")
      const wait=(id,value)=>page.waitForFunction(([id,v])=>document.getElementById(id)?.textContent===v,[id,value])
      if(app==="console"){
        await wait("wan-flow","data: 网络\n\n")
        assert.equal(requests.includes("/shared.js"),variant==="shared")
        assert.equal(requests.filter(p=>p.endsWith(".wasm")).length,1)
        await page.click("#add-reservation")
        await page.fill("#reservation-list input","draft")
        await page.locator("#dhcp-status").evaluate(node=>{
          node.replaceChildren("one", document.createElement("i"), "two")
          node.dataset.lTitle="مساعدة"
          node.title="Help"
          node.setAttribute("data-l-0","old")
          node.setAttribute("data-l-2","stale")
          node.setAttribute("aria-label","label")
          node.setAttribute("data-l-aria-label","old label")
          node.setAttribute("aria-valuetext","42")
          node.setAttribute("data-l-aria-valuetext","old value")
        })
        await page.click("#language")
        assert.equal(await page.getAttribute("#dhcp-status","title"),"مساعدة")
        assert.equal(await page.getAttribute("#dhcp-status","aria-valuetext"),"42")
        assert.equal(await page.getAttribute("#dhcp-status","aria-label"),null)
        await wait("dhcp-status","مرحبا")
        assert.equal(await page.locator("html").getAttribute("dir"),"rtl")
        assert.equal(await page.inputValue("#reservation-list input"),"draft")
        await page.press("#reservation-list input","Home")
        await wait("dhcp-status","Home")
        await page.fill("#reservation-list input","<b>text</b>")
        await page.click("#apply")
        await wait("dhcp-status","op-<b>text</b>")
        assert.equal(await page.locator("#dhcp-status b").count(),0)
        await page.fill("#reservation-list input","draft")
        await page.click("#apply")
        await wait("dhcp-status","op-draft")
        await page.setInputFiles("#file",{name:"test.bin",mimeType:"application/octet-stream",buffer:Buffer.alloc(128)})
        await page.click("#send")
        await wait("dhcp-status","received 128")
        await page.click("#start")
        await wait("dhcp-status","ar")
        assert.equal(requests.filter(p=>p.endsWith(".wasm")).length,2)
        const removed = await page.locator("#reservation-list button").elementHandle()
        await page.click("#reservation-list button")
        await removed.evaluate(el=>el.click())
        await removed.dispose()
        // Warm up first. Heap measurements are diagnostic, never CI thresholds.
        const session=await page.context().newCDPSession(page)
        const heap=async()=>{
          await session.send("HeapProfiler.collectGarbage")
          return (await session.send("Runtime.getHeapUsage")).usedSize
        }
        const exercise=rounds=>page.evaluate(n=>{
          const add=document.getElementById("add-reservation")
          const list=document.getElementById("reservation-list")
          const times=[]
          for(let batch=0;batch<n;batch++){
            const start=performance.now()
            for(let i=0;i<50;i++){
              add.click()
              list.querySelector("button").click()
            }
            times.push(performance.now()-start)
          }
          if(list.childElementCount)throw Error("Rows retained")
          return times.sort((a,b)=>a-b)
        },rounds)
        await exercise(10)
        const before=await heap()
        const samples=await exercise(100)
        const after=await heap()
        console.log({cycles:5000,batch:50,p50:samples[49],p95:samples[94],before,after})
        await session.detach()
        await page.click("#dispose")
        await page.dispatchEvent("#reservation-list","keydown",{key:"End"})
        assert.equal(await page.textContent("#dhcp-status"),"ar")
        await page.click("#add-reservation")
        assert.equal(await page.locator("#reservation-list input").count(),0)
      }else{
        await wait("selected","ready")
        assert.equal(await page.locator("html").getAttribute("dir"),"rtl")
        for(const [attr,result] of [[null,0],["25",0.25],["bad",0]]){
          const ratio=await page.evaluate(v=>{
            const el=document.querySelector("#selected")
            if(v!==null)el.setAttribute("data-x",v)
            return parseFloat(getComputedStyle(el).left)/document.body.clientWidth
          },attr)
          assert(Math.abs(ratio-result)<0.001)
        }
        await page.click("#graph",{position:{x:35,y:10}})
        assert.equal(Number(await page.locator("circle").getAttribute("cx")),35)
        for(const q of ["slow","实时","x".repeat(65),"latest"]){
          await page.fill("#range",q)
          await page.click("#query")
          if(q!=="slow")await wait("selected",q.length>64?"failed":q)
        }
        await page.waitForTimeout(250)
        assert.equal(await page.textContent("#selected"),"latest")
        await page.route("http://localhost/",route=>route.fulfill({contentType:"text/html",body:read("index.html").toString().replace(/<circle.*?<\/circle>/,"")}))
        await page.reload()
        await wait("selected","latest")
        await page.click("#graph",{position:{x:24,y:10}})
        assert.equal(await page.locator("#graph").getAttribute("data-x"),"24")
        await page.click("#dispose")
        await page.click("#graph",{position:{x:65,y:10}})
        assert.equal(await page.locator("#graph").getAttribute("data-x"),"24")
      }
      assert.deepEqual(errors,[])
      console.log(app,files.map(file=>[file,read(file).length]))
      await page.close()
    }
  } finally {await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1})
