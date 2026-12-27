const {chromium}=require('playwright-core'), assert=require('node:assert/strict')
const pages=require('node:child_process').execFileSync('moon',['run','examples/showcase'],{encoding:'utf8'}).trim().split('\n')
async function main(){
const browser=await chromium.launch(process.env.CHROME ? {executablePath:process.env.CHROME} : {channel:'chrome'})
try {
assert.equal(pages.length,6)
for (const width of [320,1024]) for(const colorScheme of ['light','dark']){
const page=await browser.newPage({viewport:{width,height:920},colorScheme,javaScriptEnabled:false,reducedMotion:'reduce'})
for(const [index,lang] of ['en','zh-CN','ar'].entries()){
await page.goto('about:blank')
let baseline;for(const source of [pages[index+3],pages[index]]) {
await page.setContent(source)
const computed=await page.evaluate(()=>Array.from(document.body.querySelectorAll("*"), e=>{const s=getComputedStyle(e);return [e.tagName,e.id,e.dataset.bind,e.dir,e.textContent,s.color,s.backgroundColor,s.padding,s.fontSize,s.display,e.offsetWidth,e.offsetHeight]}))
if(baseline)assert.deepEqual(computed,baseline);baseline=computed
const result=await page.evaluate(()=>{
const root=document.documentElement, style=getComputedStyle(document.body)
return [root.lang,style.direction,root.scrollWidth<=innerWidth,document.querySelectorAll('bdi[dir=ltr]').length,
[...document.querySelectorAll('input')].every(x=>x.labels.length===1),style.backgroundColor]
})
assert.deepEqual(result,[lang,index===2?'rtl':'ltr',true,4,true,colorScheme==='light'?'rgb(242, 246, 251)':'rgb(25, 38, 56)'])
await page.keyboard.press('Tab')
assert.equal(await page.evaluate(()=>document.activeElement.id),'stack')
const columns=()=>page.locator('#samples').evaluate(n=>getComputedStyle(n).gridTemplateColumns.split(' ').length)
assert.equal(await columns(),width===320?1:2)
await page.keyboard.press('Space')
assert.equal(await columns(),1)
await page.keyboard.press('Space')
assert.equal(await columns(),width===320?1:2)
assert.ok(await page.locator('#swatches > span').count() > 10)
for(const id of ['regular-2','regular-3','dense-2','dense-3']){
await page.keyboard.press('Tab')
assert.equal(await page.evaluate(()=>document.activeElement.id),id)
assert.equal(await page.evaluate(()=>getComputedStyle(document.activeElement).outlineWidth),'3px')
}
await page.keyboard.press('Tab')
await page.keyboard.press('Enter')
assert.equal(await page.locator('#controls[open] button:disabled').count(),1)
await page.keyboard.press('Enter')
}
}
await page.close()
}
} finally {await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1})
