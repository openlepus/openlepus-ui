const {chromium}=require('playwright-core')
const fs=require('node:fs'), z=require('node:zlib'), assert=require('node:assert/strict')
const root='examples/consumer/'
const style=fs.readFileSync(root+'styles/style.css','utf8')
const control=`
.panel{display:flex;padding:12px;padding-left:16px}
.panel:hover{padding:8px}
.system{display:grid}
.card{display:flex;flex-direction:column;gap:12px;width:100%;box-sizing:border-box;padding:12px 16px;background:#fff}
.address{overflow-wrap:anywhere}
.card>.address{color:#3543e9}
.card:focus{padding-left:20px}
@media(max-width:800px){.card{gap:8px}}
@media(prefers-color-scheme:dark){.card{background:#101925}.card>.address{color:#95adff}}`
function html([panel,system,address,card]){
  return `<div id="sample" class="${panel}">Sample</div><main class="${system}"><section tabindex="0" class="${card}"><strong>WAN</strong><span class="${address}">192.0.2.1</span></section></main>`
}
const output=html(['a','b','c','d'])
const baseline=html(['panel','system','address','card'])
for(const [name,data] of Object.entries({control,baseline,style,output,
  js:fs.readFileSync(root+'_build/js/release/build/consumer.js'),
  wasm:fs.readFileSync(root+'_build/wasm-gc/release/build/consumer.wasm')})){
  console.log(name,Buffer.byteLength(data),z.gzipSync(data,{level:9}).length)
}
async function main(){
 const browser=await chromium.launch(process.env.CHROME ? {executablePath:process.env.CHROME} : {channel:'chrome'})
 try{
  console.log(browser.version())
  const page=await browser.newPage()
  const composite=fs.readFileSync('.local/browser-composite/style.css','utf8')
  const variableRefs=fs.readFileSync('.local/browser-composite/composite/generated.mbt','utf8')
  assert.match(variableRefs,/pub let offset .*"--v1"/)
  assert.match(variableRefs,/pub let delay .*"--delay"/)
  await page.setContent('<style>'+composite+'</style><div style="height:200px;position:relative"><i class="b" style="position:absolute;--v1:25%"></i></div>')
  assert.deepEqual(await page.locator('i').evaluate(el=>{
    const s=getComputedStyle(el)
    return [s.top,s.anchorName,s.transitionProperty,s.transitionDuration,s.webkitFontSmoothing]
  }),['54px','--a0','background-color, transform','0.15s, 0.2s','antialiased'])
  const stripes=await page.locator("i").evaluate(el=>{
    const actual=getComputedStyle(el).backgroundImage
    el.style.backgroundImage="repeating-linear-gradient(to right,currentColor 0 4px,transparent 4px 8px)"
    return [actual,getComputedStyle(el).backgroundImage]
  })
  assert.notEqual(stripes[0],"none")
  assert.equal(stripes[0],stripes[1])
  const nativeCSS=`.a{display:grid;width:200px;grid-template-columns:repeat(2,minmax(0,1fr));
    transform:translateY(-50%) rotate(180deg);
    background:linear-gradient(to right,#123 1px,transparent 1px) 0 0 / 12.5% 100%,#ff000080;
    border:1px solid currentColor;border-top:0;
    font:14px/1.5 "Example Sans",system-ui,sans-serif;
    padding-bottom:max(32px,env(safe-area-inset-bottom));filter:brightness(0) invert(1);
    box-shadow:0 0 0 4px color-mix(in srgb,currentColor 14%,transparent)}`
  async function inspect(css){
    await page.setContent('<style>'+css+'</style><section class="a"></section>')
    return page.locator('section').evaluate(el=>{
      const s=getComputedStyle(el)
      return [s.gridTemplateColumns,s.transform,s.background,s.borderTop,s.borderLeft,
        s.font,s.paddingBottom,s.filter,s.boxShadow]
    })
  }
  const expectedPanel=await inspect(nativeCSS+'.a::before{content:"123"}')
  assert.deepEqual(await inspect(composite),expectedPanel)
  assert.equal(await page.locator('section').evaluate(el=>getComputedStyle(el,'::before').content),'"</style>"')
  const sheet=fs.readFileSync('.local/browser-sheet/style.css','utf8')
  const refs=fs.readFileSync('.local/browser-sheet/sheet/generated.mbt','utf8')
  const id=name=>refs.match(new RegExp('pub let '+name+' : ClassName = [{] value: "([^"]+)"'))[1]
  const card=id('card'), icon=id('icon')
  await page.setContent('<style>'+sheet+'</style><details open><summary><i class="'+icon+'"></i></summary></details><button aria-expanded="false"><i class="'+icon+'"></i></button><div class="'+card+'"><i class="'+icon+'"></i></div>')
  const display=target=>page.locator(target).evaluate(el=>getComputedStyle(el).display)
  assert.equal(await display('summary i'),'none')
  assert.equal(await display('button i'),'block')
  await page.locator('button').evaluate(el=>el.setAttribute('aria-expanded','true'))
  assert.equal(await display('button i'),'none')
  for(const width of [800,801]){
    await page.setViewportSize({width,height:720})
    assert.equal(await page.locator('div').evaluate(el=>getComputedStyle(el).paddingLeft),width===800?'8px':'12px')
  }
  const read=()=>page.evaluate(()=>Array.from(document.querySelectorAll('#sample, main, section, span'),e=>{
    const s=getComputedStyle(e)
    return [s.padding,s.display,s.gap,s.backgroundColor,s.color,s.width,s.overflowWrap,s.flexDirection]
  }))
  async function capture(css,body){
   await page.mouse.move(0,0)
   await page.setContent('<style>'+css+'</style>'+body)
   const normal=await read()
   await page.locator('#sample').hover()
   const hover=await read()
   await page.keyboard.press('Tab')
   assert.equal(await page.evaluate(()=>document.activeElement.tagName),'SECTION')
   return [normal,hover,await read()]
  }
  for(const width of [375,800,801,1280])for(const colorScheme of ['light','dark']){
    await page.setViewportSize({width,height:720})
    await page.emulateMedia({colorScheme})
    const expected=await capture(control,baseline)
    assert.deepEqual(await capture(style,output),expected)
    console.log(width,colorScheme,'normal hover focus OK')
  }
 } finally {await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1})
