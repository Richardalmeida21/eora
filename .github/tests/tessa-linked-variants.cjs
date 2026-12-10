'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {JSDOM} = require('jsdom');
const Twig = require('twig');
const root = path.resolve(__dirname, '../..');
const read = file => fs.readFileSync(path.join(root, file), 'utf8');
const source = read('static/js/tessa-linked-variants.js.tpl');
const family = [
    [382916813, 'tessa-bag-ponyhair-prata'],
    [386752981, 'tessa-bag-preto-croco-prata'],
    [386752720, 'tessa-bag-off-white-croco-prata'],
    [386368229, 'tessa-bag-offwhite-croco-dourado'],
    [386367728, 'tessa-bag-lizard-turquesa-prata'],
    [386367084, 'tessa-bag-marrom-croco-dourado'],
    [386366087, 'tessa-bag-piton-malagueta-dourado'],
    [386365036, 'tessa-bag-preta-croco-dourado'],
];
const productPath = slug => '/produtos/' + slug + '/';
function fixture(index = 0, options = {}) {
    const [id, slug] = family[index];
    const original = '<div class="eora-bolsa-vars"><div class="eora-bolsa-var-item">partial result</div></div>';
    const form = '<form class="js-product-form" action="/comprar/"><input name="variant_id" value="12345"><button type="submit">Comprar</button></form>';
    const native = '<div class="js-color-variants-container" data-eora-model-tag="modelo:tessabag"><a href="/produtos/other/">Native current product</a></div>';
    const custom = '<div class="eora-product-wrap"><div class="eora-product-info"><h2>TESSA BAG</h2>' + original + form + '</div></div>';
    const dom = new JSDOM('<!doctype html><head><meta name="robots" content="noindex,nofollow"></head><body><main><div id="single-product">' + (options.native ? native + form : '') + '</div>' + (options.late || options.native ? '' : custom) + '</main><template data-eora-product-image-sources>' + JSON.stringify({product_id: id, tags: ['tessabag'], images: [{resized_url: '//cdn.test/current-' + id + '.webp'}]}) + '</template></body>', {
        url: 'https://eora.test' + (options.path || productPath(slug)) + '?preview=launch', runScripts: 'outside-only', pretendToBeVisual: true,
    });
    const w = dom.window, d = w.document;
    let requests = 0, submits = 0;
    w.fetch = async () => { requests++; throw new Error('Search must not be used for this family'); };
    w.matchMedia = () => ({matches: true});
    const originalForm = d.querySelector('form');
    if (originalForm) originalForm.addEventListener('submit', e => {e.preventDefault(); submits++;});
    w.eval(source);
    return {dom, w, d, originalForm, custom, requests: () => requests, submits: () => submits};
}
const flush = async b => {await new Promise(resolve => b.w.setTimeout(resolve, 45));};
function checkFamily(b, currentIndex, native = false) {
    const grid = b.d.querySelector('[data-eora-linked-family="tessabag"]');
    assert.ok(grid);
    const links = [...grid.querySelectorAll('a[data-eora-tessa-color]')];
    assert.deepEqual(links.map(a => a.getAttribute('href')), family.map(([, slug]) => productPath(slug)));
    assert.equal(grid.querySelectorAll('[aria-current="page"]').length, 1);
    assert.equal(links[currentIndex].getAttribute('aria-current'), 'page');
    assert.ok(links[currentIndex].classList.contains(native ? 'selected' : 'eora-active'));
    for (const link of links) {
        assert.ok(link.getAttribute('aria-label').includes('Tessa Bag'));
        assert.ok(link.querySelector('img').getAttribute('src').startsWith('https://'));
        assert.equal(link.querySelector('img').getAttribute('loading'), 'lazy');
    }
    assert.ok(links[currentIndex].querySelector('img').src.endsWith('current-' + family[currentIndex][0] + '.webp'), 'Use current page metadata when its photo was updated');
    assert.equal(b.requests(), 0);
    assert.equal(b.d.querySelector('meta[name="robots"]').content, 'noindex,nofollow');
    return links;
}
test('all eight unlisted product pages show the full same family, the selected color and direct accessible links', () => {
    family.forEach((_, index) => {
        const b = fixture(index);
        try {
            const links = checkFamily(b, index);
            assert.equal(b.d.querySelector('form'), b.originalForm, 'Do not recreate the purchase form');
            assert.equal(b.d.querySelector('[name="variant_id"]').value, '12345');
            b.originalForm.dispatchEvent(new b.w.Event('submit', {cancelable: true}));
            assert.equal(b.submits(), 1, 'Retain existing purchase listeners');
            const click = new b.w.MouseEvent('click', {bubbles: true, cancelable: true, ctrlKey: true});
            links[(index + 1) % family.length].addEventListener('click', event => {
                assert.equal(event.defaultPrevented, false, 'Native link/open-in-new-tab gestures remain available');
                event.preventDefault();
            });
            links[(index + 1) % family.length].dispatchEvent(click);
        } finally {b.w.close();}
    });
});
test('late custom layouts replace the initial native selector and keep the correct active color', async () => {
    const b = fixture(3, {native: true});
    try {
        checkFamily(b, 3, true);
        b.d.querySelector('main').insertAdjacentHTML('beforeend', b.custom);
        await flush(b);
        const customGrid = b.d.querySelector('.eora-product-info [data-eora-linked-family]');
        assert.equal(customGrid.querySelectorAll('a').length, family.length);
        assert.equal(customGrid.querySelector('[aria-current]').getAttribute('href'), productPath(family[3][1]));
    } finally {b.w.close();}
});
test('a delayed legacy search cannot overwrite or duplicate the complete family; the observer settles', async () => {
    const b = fixture();
    try {
        const grid = b.d.querySelector('.eora-bolsa-vars');
        grid.replaceChildren(b.d.createElement('div'));
        b.d.querySelector('.eora-product-info').insertAdjacentHTML('beforeend', '<div class="eora-bolsa-vars"><div>Legacy result</div></div>');
        await flush(b);
        checkFamily(b, 0);
        assert.equal(b.d.querySelectorAll('.eora-product-info .eora-bolsa-vars').length, 1);
        const first = grid.firstChild;
        await flush(b);
        assert.equal(grid.firstChild, first, 'No repeated rebuilding or MutationObserver loop');
        b.w.eval(source);
        assert.equal(grid.firstChild, first, 'Repeated initialization is harmless');
    } finally {b.w.close();}
});
test('a missing thumbnail keeps its named link and does not retry forever', async () => {
    const b = fixture();
    try {
        const link = b.d.querySelector('[data-eora-tessa-color]'), image = link.querySelector('img');
        image.dispatchEvent(new b.w.Event('error'));
        await flush(b);
        assert.equal(link.querySelector('img'), image);
        assert.ok(link.textContent.includes('Ponyhair / Prata'));
        assert.equal(link.getAttribute('href'), productPath(family[0][1]));
    } finally {b.w.close();}
});
test('other products are unchanged and do not receive the Tessa launch data', () => {
    const b = fixture(0, {path: '/produtos/vertice/'});
    try {
        assert.equal(b.w.__eoraTessaLinkedVariants, undefined);
        assert.equal(b.d.querySelector('[data-eora-linked-family]'), null);
        assert.equal(b.d.querySelector('.eora-bolsa-var-item').textContent, 'partial result');
        const layout = read('layouts/layout.tpl');
        const condition = layout.match(/{% if template == 'product' and product.id in \[382916813[^\n]+%}/)[0];
        const selector = Twig.twig({data: condition + 'registered{% else %}other{% endif %}', rethrow: true});
        for (const [id] of family) assert.equal(selector.render({template: 'product', product: {id}}), 'registered');
        assert.equal(selector.render({template: 'product', product: {id: 1}}), 'other');
        assert.equal(selector.render({template: 'home', product: {id: family[0][0]}}), 'other');
    } finally {b.w.close();}
});
test('the native model/prefetch script leaves the registered family alone and makes no searches', async () => {
    const b = fixture(1, {native: true});
    try {
        b.w.eval(read('static/js/eora-variations.js.tpl'));
        await flush(b);
        checkFamily(b, 1, true);
        assert.equal(b.requests(), 0);
    } finally {b.w.close();}
});
