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
 assert.equal(content.querySelector('[data-mf-product-link]').textContent.trim(),'Óculos Luar');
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
