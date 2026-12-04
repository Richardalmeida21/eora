const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const {JSDOM, VirtualConsole} = require('jsdom');
const fixture = require('./marcela-harness.cjs');
const Twig = require('twig');
const feed = Twig.twig({data: fs.readFileSync('snipplets/best-sellers/category-feed.tpl', 'utf8'), allowInlineIncludes: true, rethrow: true});
function render() {
    const data = fixture.context({amount: 4, looks: 0, founder: 0});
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
    const dom = new JSDOM(html, {url: 'https://eora.test/favoritosdamarcela/?bs_category=3', runScripts: 'outside-only', pretendToBeVisual: true, virtualConsole: vc});
    const w = dom.window, d = w.document;
    w.matchMedia = () => ({matches: false, addEventListener() {}});
    w.scrollTo = () => {}; w.HTMLElement.prototype.scrollTo = function () {};
    const first = {...data.productsFixture[0], id: 71001, tags: [{tag: 'luar'}]};
    const target = {...data.productsFixture[2], id: 374880742, tags: [{tag: 'bolsa'}, {tag: 'bolsasdamarcela'}]};
    const untagged = {...data.productsFixture[1], id: 71002, tags: []};
    w.fetch = async value => {
        const url = new URL(value); calls.push(url);
        assert.equal(url.searchParams.get('bs_category_feed'), '1');
        assert.equal(url.searchParams.has('q'), false);
        assert.ok(['/favoritos-da-marcela/', '/favoritos-da-marcela/page/2/'].includes(url.pathname));
        if (fail) return {ok: false, status: 404};
        const second = url.pathname.includes('/page/2/');
        return {ok: true, url: url.href, text: async () => '<article data-be-product="99999"></article>' + feed.render({...data, params: {bs_category_feed: '1'}, products: empty ? [] : second ? [first, target, untagged] : [first], pages: {current: second ? 2 : 1, is_last: empty || second, next: '/favoritos-da-marcela/page/2/?bs_category_feed=1'}})};
    };
    w.eval(fs.readFileSync('static/js/best-sellers-eora.js', 'utf8'));
    d.dispatchEvent(new w.Event('DOMContentLoaded'));
    return {d, calls, errors, close: () => w.close()};
}
test('Marcela uses only the Nuvemshop category, ignoring old manual selections', () => {
    const dom = new JSDOM(render().html), d = dom.window.document;
    assert.equal(d.querySelector('[data-bs-page]').dataset.bsCategoryUrl, '/favoritos-da-marcela/');
    assert.equal(d.querySelector('[data-bs-inline-catalog]'), null);
    assert.equal(d.querySelector('[data-bs-initial-products]'), null);
    assert.equal(d.querySelectorAll('[data-bs-grid] article').length, 0);
    assert.equal(d.querySelector('noscript a').getAttribute('href'), '/favoritos-da-marcela/');
    dom.window.close();
});
test('tag finds a product on the second category page; Todos includes untagged products without duplicates', async () => {
    const b = await setup();
    try {
        await until(() => b.d.querySelector('[data-bs-catalog-ready="1"]'));
        const ids = () => [...b.d.querySelectorAll('[data-bs-grid] article')].map(card => card.dataset.beProduct);
        assert.deepEqual(b.calls.map(url => url.pathname), ['/favoritos-da-marcela/', '/favoritos-da-marcela/page/2/']);
        assert.deepEqual(ids(), ['374880742']);
        b.d.querySelector('[data-bs-reset]').click();
        assert.deepEqual(ids(), ['71001', '374880742', '71002']);
        b.d.querySelector('[data-bs-category="3"]').click();
        assert.deepEqual(ids(), ['374880742']);
        assert.deepEqual(b.errors, []);
    } finally { b.close(); }
});
test('empty category stays empty without importing old curated products', async () => {
    const b = await setup({empty: true});
    try {
        await until(() => b.d.querySelector('[data-bs-catalog-ready="1"]'));
        assert.equal(b.d.querySelectorAll('[data-bs-grid] article').length, 0);
        assert.match(b.d.querySelector('[data-bs-status]').textContent, /Nenhum produto encontrado/);
        assert.equal(b.calls.length, 1);
    } finally { b.close(); }
});
test('category failure offers retry and uses a Marcela-specific message', async () => {
    const b = await setup({fail: true});
    try {
        await until(() => !b.d.querySelector('[data-bs-retry]').hidden);
        assert.match(b.d.querySelector('[data-bs-status]').textContent, /favoritos da Marcela/);
        assert.equal(b.d.querySelectorAll('[data-bs-grid] article').length, 0);
    } finally { b.close(); }
});
