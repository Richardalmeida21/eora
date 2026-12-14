const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {JSDOM} = require('jsdom');
const {context} = require('./menu-harness.cjs');
const Twig = require('twig');
const root = path.resolve(__dirname,'../..');
const source = fs.readFileSync(path.join(root,'static/js/gift-guide-navigation.js'),'utf8');
const base = 'https://eora.test';
function result(name, stock='2', more='') { return `<div data-gift-results data-gift-title="${name}"><div class="js-sort"><button class="sort-dropdown__toggle">Ordenar</button><button data-sort="price-ascending">Preço</button></div><div class="js-product-table"><article class="js-item-product" data-name="${name}"><div class="js-product-container" data-variants='[{"stock":${stock}}]'><a href="/produtos/${name}/">${name}</a><form action="/comprar/"><input name="variant_id" value="${name}"><button>Comprar</button></form></div></article></div>${more ? `<a data-gift-more href="${more}">Mais</a>`:''}</div>`; }
function fixture() {
 const banner = name => `<a data-gift-select href="/presenteaveis-eora/${name}"><div class="gift-card"><h3>${name}</h3></div></a>`;
 const dom = new JSDOM(`<title>Root</title><header id="stable-header"></header><section class="gift-guide-section">${['a','b','c'].map(banner).join('')}<div class="gift-guide-intro">Intro</div><div data-gift-status></div></section>${result('initial')}<script id="stable-script"></script>`,{url:base+'/presenteaveis-eora/',runScripts:'outside-only',pretendToBeVisual:true});
 const w = dom.window, calls=[], pending={}; w.navigator.connection={saveData:true};
 w.fetch = (url,opts) => {assert.equal(new URL(url).searchParams.get('eora_gift_fragment'),'1'); var normalized = new URL(url); normalized.searchParams.delete('eora_gift_fragment'); url=normalized.href; calls.push({url,opts});return new Promise((resolve,reject)=>{pending[url]={resolve: markup=>resolve({ok:true,url,text:async()=>markup}),reject};});};
 w.eval(source);return {dom,w,d:w.document,calls,pending};
}
const click=(f,selector,opts={})=>{const event=new f.w.MouseEvent('click',{bubbles:true,cancelable:true,button:0,...opts});f.d.querySelector(selector).dispatchEvent(event);return event;};
const flush=()=>new Promise(r=>setTimeout(r,5));
test('first click responds synchronously, preserves page while fetching, uses native stock/form metadata and never replays scripts',async()=>{
 const f=fixture(), header=f.d.querySelector('header'), form=f.d.querySelector('form');
 assert.equal(click(f,'[data-gift-select]').defaultPrevented,true);
 assert.equal(f.d.querySelector('[data-gift-select]').getAttribute('aria-current'),'true');
 assert.equal(f.d.querySelector('form'),form); assert.equal(f.d.querySelector('[data-gift-results]').getAttribute('aria-busy'),'true');
 f.pending[base+'/presenteaveis-eora/a'].resolve('<title>A</title>'+result('a','0')+'<script>window.replayed=true</script>');await flush();
 assert.equal(f.d.querySelector('header'),header);assert.equal(f.w.replayed,undefined);
 assert.equal(f.d.querySelector('input').value,'a');assert.match(f.d.querySelector('[data-variants]').getAttribute('data-variants'),/"stock":0/);
 assert.equal(f.w.location.pathname,'/presenteaveis-eora/a');assert.equal(f.d.title,'A');assert.equal(f.d.querySelectorAll('#stable-script').length,1);
 f.dom.window.close();
});
test('rapid choices cannot show an older response and repeated clicks do not duplicate requests',async()=>{
 const f=fixture();click(f,'a[href$="/a"]');click(f,'a[href$="/a"]');click(f,'a[href$="/b"]');
 assert.equal(f.calls.length,2);assert.equal(f.d.querySelector('a[href$="/b"]').getAttribute('aria-current'),'true');
 f.pending[base+'/presenteaveis-eora/b'].resolve(result('b'));await flush();f.pending[base+'/presenteaveis-eora/a'].resolve(result('a'));await flush();
 assert.equal(f.d.querySelector('[data-name]').dataset.name,'b');assert.equal(f.w.location.pathname,'/presenteaveis-eora/b');f.dom.window.close();
});
test('fresh cached choices render without another request; expired choices request current server data',async()=>{
 const f=fixture();click(f,'a[href$="/a"]');f.pending[base+'/presenteaveis-eora/a'].resolve(result('a'));await flush();
 click(f,'a[href$="/b"]');f.pending[base+'/presenteaveis-eora/b'].resolve(result('b'));await flush();click(f,'a[href$="/a"]');await flush();assert.equal(f.calls.length,2);
 const now=f.w.Date.now;f.w.Date.now=()=>now()+16000;click(f,'a[href$="/b"]');assert.equal(f.calls.length,3);f.pending[base+'/presenteaveis-eora/b'].resolve(result('fresh-b','1'));await flush();assert.equal(f.d.querySelector('[data-name]').dataset.name,'fresh-b');f.dom.window.close();
});
test('failed requests retain current products, restore selection and allow one-click retry',async()=>{
 const f=fixture();click(f,'a[href$="/a"]');f.pending[base+'/presenteaveis-eora/a'].reject(new Error('offline'));await flush();
 assert.equal(f.d.querySelector('[data-name]').dataset.name,'initial');assert.equal(f.w.location.pathname,'/presenteaveis-eora/');click(f,'[data-gift-status] button');assert.equal(f.calls.length,2);f.pending[base+'/presenteaveis-eora/a'].resolve(result('a'));await flush();assert.equal(f.d.querySelector('[data-name]').dataset.name,'a');f.dom.window.close();
});
test('pagination appends native cards, sorting replaces grid, and popstate restores a selection',async()=>{
 const f=fixture();click(f,'a[href$="/a"]');f.pending[base+'/presenteaveis-eora/a'].resolve(result('a','2','/presenteaveis-eora/a/page/2/'));await flush();
 click(f,'[data-gift-more]');f.pending[base+'/presenteaveis-eora/a/page/2/'].resolve(result('page2'));await flush();assert.equal(f.d.querySelectorAll('[data-name]').length,2);assert.equal(f.d.querySelector('[data-gift-more]'),null);
 click(f,'.sort-dropdown__toggle');assert.ok(f.d.querySelector('.js-sort').classList.contains('is-open'));click(f,'[data-sort]');f.pending[base+'/presenteaveis-eora/a?sort_by=price-ascending'].resolve(result('sorted'));await flush();assert.equal(f.d.querySelectorAll('[data-name]').length,1);
 f.w.history.replaceState({},'','/presenteaveis-eora/a');f.w.dispatchEvent(new f.w.PopStateEvent('popstate'));await flush();assert.equal(f.d.querySelector('[data-name]').dataset.name,'a');f.dom.window.close();
});
test('modifier clicks and deliberate swipe keep expected behavior',()=>{
 const f=fixture();assert.equal(click(f,'[data-gift-select]',{ctrlKey:true}).defaultPrevented,false);assert.equal(f.calls.length,0);
 const e=(name,x)=>f.d.querySelector('[data-gift-select]').dispatchEvent(new f.w.MouseEvent(name,{bubbles:true,clientX:x,clientY:0}));e('pointerdown',100);e('pointermove',60);click(f,'[data-gift-select]',{detail:1});assert.equal(f.calls.length,0);f.dom.window.close();
});
test('banners render in merchant order with one selected destination including the category outside the gift root',()=>{
 const banners=['a','ate-1800','b'].map((name,i)=>({title:name,link:i===1?'/ate-1800':'/presenteaveis-eora/'+name,image:'test.webp'}));
 const html=Twig.twig({data:fs.readFileSync(path.join(root,'snipplets/gift-guide-banners.tpl'),'utf8'),rethrow:true}).render({...context({settings:{gift_guide_banners:banners}}),category:{url:'/ate-1800'}});
 const dom=new JSDOM(html), links=[...dom.window.document.querySelectorAll('[data-gift-select]')];assert.deepEqual(links.map(a=>a.textContent.trim()),['a','ate-1800','b']);assert.equal(links[1].getAttribute('aria-current'),'true');dom.window.close();
});

test('relative merchant links keep their original category destination after pushState',async()=>{
 const f=fixture();
 // A fresh page starts with one relative destination, as in the live settings.
 f.dom.window.close();
 const html='<section class="gift-guide-section"><a data-gift-select href="https://eora.test/ate-1800"><div class="gift-card"><h3>1800</h3></div></a><a data-gift-select href="classica"><div class="gift-card"><h3>Clássica</h3></div></a><div data-gift-status></div></section>'+result('initial');
 const dom=new JSDOM(html,{url:base+'/presenteaveis-eora/',runScripts:'outside-only'}), w=dom.window;
 w.navigator.connection={saveData:true};const urls=[];w.fetch=async url=>{urls.push(new URL(url).pathname);return {ok:true,url,text:async()=>result('loaded')}};
 w.eval(source);const fire=selector=>w.document.querySelector(selector).dispatchEvent(new w.MouseEvent('click',{button:0,bubbles:true,cancelable:true}));
 fire('[href="https://eora.test/ate-1800"]');await flush();fire('[href="https://eora.test/presenteaveis-eora/classica"]');await flush();
 assert.deepEqual(urls,['/ate-1800','/presenteaveis-eora/classica']);assert.equal(w.location.pathname,'/presenteaveis-eora/classica');w.close();
});
