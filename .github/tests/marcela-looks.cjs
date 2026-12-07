const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const {JSDOM}=require('jsdom');
const fixture=require('./marcela-harness.cjs');
function context(){return fixture.context({amount:3,looks:1,founder:0});}
function lookDOM(data){return new JSDOM(fixture.render(data));}
test('an enabled uploaded look stays visible without separately selected products',()=>{
 const data=context();delete data.sections.marcela_look_1;
 const dom=lookDOM(data),d=dom.window.document;
 assert.ok(d.querySelector('[data-mf-look="1"]'));
 assert.ok(d.querySelector('[data-mf-look-content="1"]').content.querySelector('img'));
 dom.window.close();
});
test('two direct product links work in the look and take priority over the old selection',()=>{
 const data=context();Object.assign(data.settings,{marcela_look_1_product_1_url:' https://www.eoraeyewear.com/produtos/luar/ ',marcela_look_1_product_1_title:'Óculos Luar',marcela_look_1_product_2_url:'/produtos/vertice-alcaparra-prata/'});
 const dom=lookDOM(data),content=dom.window.document.querySelector('[data-mf-look-content="1"]').content;
 assert.deepEqual([...content.querySelectorAll('[data-mf-product-link]')].map(a=>a.getAttribute('href')),['https://www.eoraeyewear.com/produtos/luar/','/produtos/vertice-alcaparra-prata/']);
 assert.equal(content.querySelector('.mf-look-product-name').textContent.trim(),'Óculos Luar');
 assert.equal(content.querySelector('.mf-look-product-label').textContent.trim(),'Comprar');
 assert.equal(content.querySelectorAll('[data-be-product]').length,0);
 dom.window.close();
});
test('existing selected product cards remain available, limited to two',()=>{
 const dom=lookDOM(context());assert.equal(dom.window.document.querySelector('[data-mf-look-content="1"]').content.querySelectorAll('[data-be-product]').length,2);dom.window.close();
});
test('disabled looks and looks without a photo stay hidden',()=>{
 for(const property of ['enabled','image']){const data=context();data.settings['marcela_look_1_'+property]=property==='enabled'?false:[];const dom=lookDOM(data);assert.equal(dom.window.document.querySelector('[data-mf-look="1"]'),null);dom.window.close();}
});
test('editor offers links in each look and does not offer obsolete catalog switches',()=>{
 const settings=fs.readFileSync('config/settings.txt','utf8');
 assert.doesNotMatch(settings,/name = marcela_custom_catalog|name = marcela_catalog_\d+_enabled/);
 for(let i=1;i<=10;i++)for(let j=1;j<=2;j++)assert.ok(settings.includes('name = marcela_look_'+i+'_product_'+j+'_url'));
});

async function openLinkedLook(fail=false, productName='Elipse'){
 const data=context();delete data.sections.marcela_look_1;
 data.settings.marcela_look_1_product_1_url='https://www.eora.test/produtos/elipse/';data.settings.marcela_look_1_product_1_title='Elipse';
 const dom=new JSDOM(fixture.render(data),{url:'https://eora.test/favoritosdamarcela/',runScripts:'outside-only',pretendToBeVisual:true});
 const w=dom.window,d=w.document,calls=[];
 w.matchMedia=()=>({matches:false});w.HTMLElement.prototype.scrollTo=function(){};
 w.HTMLDialogElement.prototype.showModal=function(){this.setAttribute('open','');};
 w.HTMLDialogElement.prototype.close=function(){this.removeAttribute('open');this.dispatchEvent(new w.Event('close'));};
 w.fetch=async url=>{calls.push(String(url));if(fail)throw Error('offline');return {ok:true,url:String(url),text:async()=>'<meta property="og:title" content="'+productName+'"><meta property="og:image" content="https://cdn.example.com/elipse.jpg"><template data-eora-product-image-sources>{"tags":["bolsa","variacao: Camurça pink / Prata"]}</template><script>window.untrustedScriptRan=true</script>'};};
 w.eval(fs.readFileSync('static/js/marcela.js','utf8'));d.dispatchEvent(new w.Event('DOMContentLoaded'));
 d.querySelector('[data-mf-look="1"]').click();
 for(let i=0;i<30&&!d.querySelector('[data-mf-dialog-body] [data-mf-product-link] img');i++)await new Promise(r=>setTimeout(r,5));
 return {dom,w,d,calls};
}
test('linked products automatically show their actual photo and keep their label and destination',async()=>{
 const b=await openLinkedLook();try{
 const a=b.d.querySelector('[data-mf-dialog-body] [data-mf-product-link]');
 assert.equal(a.querySelector('img')?.getAttribute('src'),'https://cdn.example.com/elipse.jpg');
 assert.ok(a.textContent.includes('Elipse'));assert.equal(a.getAttribute('href'),'https://www.eora.test/produtos/elipse/');
 assert.deepEqual(b.calls,['https://eora.test/produtos/elipse/']);assert.equal(b.w.untrustedScriptRan,undefined);
 b.d.querySelector('[data-mf-close-look]').click();b.d.querySelector('[data-mf-look="1"]').click();
 await new Promise(r=>setTimeout(r,10));assert.equal(b.calls.length,1,'Reuse cached product metadata');
 }finally{b.w.close();}
});
test('photo fetch failure preserves a working product link',async()=>{
 const b=await openLinkedLook(true);try{const a=b.d.querySelector('[data-mf-dialog-body] [data-mf-product-link]');assert.ok(a.textContent.includes('Elipse'));assert.equal(a.querySelector('img'),null);}finally{b.w.close();}
});

test('look name and variation come from the linked product instead of the manual label',async()=>{
 const b=await openLinkedLook(false,'BAGUETTE VÉRTICE');try{
 const a=b.d.querySelector('[data-mf-dialog-body] [data-mf-product-link]');
 assert.equal(a.querySelector('.mf-look-product-name').textContent.trim(),'BAGUETTE VÉRTICE');
 assert.equal(a.querySelector('.mf-look-product-variation').textContent.trim(),'Camurça pink / Prata');
 assert.equal(a.querySelector('.mf-look-product-variation').hidden,false);
 assert.equal(a.querySelector('img').alt,'BAGUETTE VÉRTICE — Camurça pink / Prata');
 assert.equal(a.querySelector('.mf-look-product-label').textContent,'Comprar');
 }finally{b.w.close();}
});
