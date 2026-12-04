const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const {JSDOM, VirtualConsole} = require('jsdom');
const fixture = require('./marcela-harness.cjs');
const Twig = require('twig');
const feed = Twig.twig({data: fs.readFileSync('snipplets/best-sellers/category-feed.tpl', 'utf8'), allowInlineIncludes: true, rethrow: true});
function render() {
    const data = fixture.context({amount: 4, looks: 0, founder: 0, categories: 3});
    data.settings.marcela_category_3_tag = 'bolsasdamarcela';
    return {data, html: fixture.render(data)};
}
async function until(fn) {
    for (let i = 0; i < 200; i++) {
        if (fn()) return;
        await new Promise(resolve => setTimeout(resolve, 10));
    }
    throw Error('Catalog did not finish');
}
async function setup({empty = false, fail = false} = {}) {
    const {data, html} = render();
    const errors = [], calls = [];
    const vc = new VirtualConsole(); vc.on('jsdomError', error => errors.push(error.message));
    const dom = new JSDOM(html, {url: 'https://eora.test/favoritosdamarcela/', runScripts: 'outside-only', pretendToBeVisual: true, virtualConsole: vc});
    const w = dom.window, d = w.document;
    w.matchMedia = () => ({matches: false, addEventListener() {}});
    w.scrollTo = () => {}; w.HTMLElement.prototype.scrollTo = function () {};
    const shared = {...data.productsFixture[0], id: 71001, tags: [{tag: 'luar'}, {tag: 'prism'}]};
    const target = {...data.productsFixture[2], id: 374880742, tags: [{tag: 'bolsa'}, {tag: 'bolsasdamarcela'}]};
    const unrelated = {...data.productsFixture[1], id: 71002, tags: []};
    w.fetch = async value => {
        const url = new URL(value); calls.push(url);
        assert.ok(url.pathname === '/search/' || url.pathname === '/search/page/2/', 'Only tag search may supply Todos');
        assert.equal(url.searchParams.get('marcela_feed'), '1');
        const tag = url.searchParams.get('q').replace(/^"|"$/g, '');
        assert.ok(['luar', 'prism', 'bolsasdamarcela'].includes(tag));
        if (fail) return {ok: false, status: 404};
        const second = url.pathname.includes('/page/2/');
        const products = empty ? [] : tag === 'bolsasdamarcela' ? [target, shared, unrelated] : tag === 'prism' ? [shared] : second ? [shared, target] : [shared];
        return {ok: true, url: url.href, text: async () => '<article data-be-product="99999"></article>' + feed.render({...data, params: {bs_category_feed: '1'}, products, pages: {is_last: empty || tag !== 'luar' || second, next: '/search/page/2/?q=%22luar%22&marcela_feed=1'}})};
    };
    w.eval(fs.readFileSync('static/js/best-sellers-eora.js', 'utf8'));
    d.dispatchEvent(new w.Event('DOMContentLoaded'));
    return {d, calls, errors, close: () => w.close()};
}
test('Todos merges all filter tags, including later pages, without duplicates or unrelated products', async () => {
    const b = await setup();
    try {
        await until(() => b.d.querySelector('[data-bs-catalog-ready="1"]'));
        const ids = () => [...b.d.querySelectorAll('[data-bs-grid] article')].map(card => card.dataset.beProduct);
        assert.deepEqual(ids(), ['71001', '374880742']);
        assert.equal(b.calls.length, 4);
        b.d.querySelector('[data-bs-category="3"]').click();
        assert.deepEqual(ids(), ['374880742']);
        b.d.querySelector('[data-bs-reset]').click();
        assert.deepEqual(ids(), ['71001', '374880742']);
        assert.deepEqual(b.errors, []);
    } finally { b.close(); }
});
test('empty filter tags leave Todos empty without importing manual products', async () => {
    const b = await setup({empty: true});
    try {
        await until(() => b.d.querySelector('[data-bs-catalog-ready="1"]'));
        assert.equal(b.d.querySelectorAll('[data-bs-grid] article').length, 0);
        assert.equal(b.calls.length, 3);
        assert.match(b.d.querySelector('[data-bs-status]').textContent, /Nenhum produto encontrado/);
    } finally { b.close(); }
});
test('tag search failure offers retry and a Marcela-specific message', async () => {
    const b = await setup({fail: true});
    try {
        await until(() => !b.d.querySelector('[data-bs-retry]').hidden);
        assert.match(b.d.querySelector('[data-bs-status]').textContent, /favoritos da Marcela/);
    } finally { b.close(); }
});
test('Marcela tag endpoint renders the product feed only for enabled configured tags', () => {
    const {data} = render();
    Twig.twig({id: 'snipplets/best-sellers/category-feed.tpl', data: fs.readFileSync('snipplets/best-sellers/category-feed.tpl', 'utf8'), allowInlineIncludes: true, rethrow: true});
    const search = Twig.twig({data: fs.readFileSync('templates/search.tpl', 'utf8').replace(/{% paginate by \d+ %}/g, ''), allowInlineIncludes: true, rethrow: true});
    const context = {...data, params: {marcela_feed: '1'}, query: '"bolsasdamarcela"', products: [data.productsFixture[2]], pages: {is_last: true}};
    const html = search.render(context);
    assert.match(html, /data-bs-category-feed/);
    assert.match(html, /data-be-product=/);
    assert.doesNotMatch(html, /js-product-table/);
    assert.doesNotMatch(search.render({...context, query: '"tag-nao-configurada"'}), /data-bs-category-feed/);
    assert.doesNotMatch(search.render({...context, settings: {...data.settings, marcela_category_3_enabled: false}}), /data-bs-category-feed/);
    const condition = fs.readFileSync('layouts/layout.tpl', 'utf8').match(/{% if [^\n]+%}/)[0];
    const layout = Twig.twig({data: condition + 'feed{% else %}loja{% endif %}', rethrow: true});
    assert.equal(layout.render({template: 'search', params: {marcela_feed: '1'}}), 'feed');
});
