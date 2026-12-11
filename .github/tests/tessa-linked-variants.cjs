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

test('Tessa mobile rail keeps every large photo, adds accessible navigation and preserves desktop gallery', async () => {
    const b = fixture(1);
    try {
        const gallery = b.d.createElement('div'); gallery.className = 'eora-product-gallery';
        gallery.innerHTML = '<div class="eora-blg-wrap"><div class="eora-blg-strip"><button>Thumbs</button></div><div class="eora-blg-main-wrap"><div class="eora-blg-track">' + ['front', 'side', 'back'].map(name => '<div class="eora-blg-slide"><img src="https://cdn.test/' + name + '.webp" alt="EORA"></div>').join('') + '</div></div></div>';
        b.d.querySelector('.eora-product-wrap').prepend(gallery);
        const original = gallery.querySelector('.eora-blg-wrap');
        await flush(b);
        const rail = gallery.querySelector('.eora-tessa-mobile-track');
        assert.ok(rail);
        assert.equal(rail.tabIndex, 0);
        assert.equal(rail.getAttribute('role'), 'region');
        assert.deepEqual([...rail.querySelectorAll('img')].map(e => e.src), ['front', 'side', 'back'].map(name => 'https://cdn.test/' + name + '.webp'));
        assert.equal(gallery.querySelector('.eora-blg-wrap'), original);
        assert.equal(original.querySelectorAll('.eora-blg-slide').length, 3);
        const dots = gallery.querySelectorAll('.eora-tessa-mobile-dot');
        assert.equal(dots.length, 3);
        Object.defineProperty(rail, 'clientWidth', {value: 390});
        let destination;
        rail.scrollTo = options => {destination = options;};
        dots[2].click(); assert.equal(destination.left, 780); assert.equal(destination.behavior, 'auto');
        rail.scrollLeft = 390; rail.dispatchEvent(new b.w.Event('scroll')); await flush(b);
        assert.equal(dots[1].getAttribute('aria-current'), 'true');
        assert.equal(dots[0].hasAttribute('aria-current'), false);
        await flush(b); assert.equal(gallery.querySelectorAll('[data-eora-tessa-gallery]').length, 1);
        const styles = b.d.querySelector('style').textContent;
        assert.ok(styles.includes('@media(max-width:768px)'));
        assert.ok(styles.includes('.eora-product-wrap .eora-product-gallery>.eora-blg-wrap{display:none!important}'));
        assert.ok(styles.includes('scroll-snap-type:x mandatory'));
        assert.ok(styles.includes('.eora-tessa-mobile-slide{flex:0 0 100%!important'));
    } finally {b.dom.window.close();}
});
test('experience photos join with no gap and only the adjacent video-to-photos spacing changes', async () => {
    const b = fixture(1);
    try {
        const block = b.d.createElement('div');
        block.innerHTML = '<div class="eora-section-bloco" id="unrelated"><p>Other section</p></div><div class="eora-section-bloco" id="video"><section class="eora-banner-produto"></section></div><div class="eora-section-bloco" id="models"><section class="eora-banners-3-videos"><div class="eora-b3v-track"><div class="eora-b3v-card"></div><div class="eora-b3v-card"></div><div class="eora-b3v-card"></div></div></section></div>';
        b.d.querySelector('main').appendChild(block); await flush(b);
        assert.ok(b.d.getElementById('video').classList.contains('eora-tessa-video-block'));
        assert.ok(b.d.getElementById('models').classList.contains('eora-tessa-model-block'));
        assert.equal(b.d.getElementById('unrelated').classList.contains('eora-tessa-video-block'), false);
        assert.equal(b.d.querySelectorAll('.eora-b3v-card').length, 3);
        const styles = b.d.querySelector('style').textContent;
        assert.ok(styles.includes('.eora-tessa-product .eora-b3v-track{gap:0!important;padding:0!important}'));
        assert.ok(styles.includes('.eora-tessa-product .eora-tessa-model-block{margin-top:16px!important}'));
        assert.ok(styles.includes('.eora-tessa-product .eora-tessa-video-block>.eora-banner-produto{margin-bottom:0!important}'));
    } finally {b.dom.window.close();}
});

test('Tessa videos autoplay silently in a loop without visible controls', async () => {
    const b = fixture(1);
    try {
        const holder = b.d.createElement('div');
        holder.innerHTML = '<div class="eora-banner-prod-video"><iframe src="https://player.vimeo.com/video/1254028608?autoplay=1&muted=1&background=0&controls=1&loop=1" style="pointer-events:none!important"></iframe></div><div class="eora-b3v-frame"><iframe src="https://player.vimeo.com/video/1254316166?h=secret123&autoplay=1&background=1"></iframe></div><iframe id="unrelated" src="https://player.vimeo.com/video/999?background=1"></iframe>';
        b.d.querySelector('main').appendChild(holder); await flush(b);
        const frames = holder.querySelectorAll('.eora-banner-prod-video iframe,.eora-b3v-frame iframe');
        for (const [index, frame] of [...frames].entries()) {
            const url = new URL(frame.src);
            assert.equal(url.pathname, '/video/' + ['1254028608', '1254316166'][index]);
            assert.equal(url.searchParams.get('background'), '1');
            assert.equal(url.searchParams.get('controls'), '0');
            assert.equal(url.searchParams.get('loop'), '1');
            assert.equal(url.searchParams.get('title'), '0');
            assert.equal(url.searchParams.get('byline'), '0');
            assert.equal(url.searchParams.get('portrait'), '0');
            assert.equal(url.searchParams.get('muted'), '1');
            assert.equal(url.searchParams.get('playsinline'), '1');
            assert.equal(url.searchParams.get('autopause'), '0');
            assert.equal(url.searchParams.get('autoplay'), '1');
            assert.equal(frame.style.getPropertyValue('pointer-events'), 'none');
            assert.ok(frame.hasAttribute('data-eora-tessa-background-video'));
        }
        assert.equal(new URL(frames[1].src).searchParams.get('h'), 'secret123');
        assert.equal(b.d.getElementById('unrelated').getAttribute('src'), 'https://player.vimeo.com/video/999?background=1');
        const first = frames[0];
        first.src = 'https://player.vimeo.com/video/1254316166?background=1&controls=0&autoplay=1';
        await flush(b);
        assert.equal(new URL(first.src).pathname, '/video/1254316166');
        assert.equal(new URL(first.src).searchParams.get('controls'), '0', 'Legacy mobile-switch updates preserve the clean background mode');
        const settled = first.src; await flush(b); assert.equal(first.src, settled);
    } finally {b.dom.window.close();}
});
