'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const Twig = require('twig');
const {JSDOM} = require('jsdom');
const root = path.resolve(__dirname, '../..');
const read = file => fs.readFileSync(path.join(root, file), 'utf8');
Twig.extendFilter('static_url', value => '/static/' + value);
Twig.extendFilter('setting_url', value => value);
Twig.extendFilter('has_custom_image', () => false);
for (const file of ['static/js/home-secondary.js', 'static/css/home-secondary.css', 'snipplets/home/home-secondary.tpl', 'snipplets/home/home-secondary-preview.tpl']) {
    Twig.twig({id: file, data: read(file), allowInlineIncludes: true, rethrow: true});
}
Twig.twig({id: 'snipplets/home/home-section-switch.tpl', data: '<div data-original-home {% if section_select == "slider" %}data-store="home-slider"{% endif %}>{{ section_select }}</div>'});
Twig.twig({id: 'snipplets/svg/empty-placeholders.tpl', data: ''});
const homes = ['templates/home.tpl', 'snipplets/templates/home.tpl'].map(file => Twig.twig({data: read(file), allowInlineIncludes: true, rethrow: true}));
const render = (settings, index = 0, template = 'home', params = {}) => homes[index].render({settings, template, params, store: {}});
function settings() {
    const data = {home_secondary_enabled: true, home_order_position_1: 'slider', home_order_position_2: 'CARROSSEL_TEXT', home_order_position_3: 'products', home_order_position_4: 'institutional', home_order_position_5: 'LOOKS', home_order_position_6: 'products', slider: [{image: 'old.jpg'}]};
    for (let n = 1; n <= 3; n++) Object.assign(data, {
        ['home_secondary_' + n + '_desktop']: [{image: 'desktop-' + n + '.jpg'}],
        ['home_secondary_' + n + '_mobile']: [{image: 'mobile-' + n + '.jpg'}],
        ['home_secondary_' + n + '_title']: 'Coleção ' + n,
        ['home_secondary_' + n + '_link']: '/colecao-' + n + '/',
    });
    return data;
}
const parse = html => new JSDOM(html).window.document;
test('both home entry points replace only the slider, preserve the remaining sections and restore it', () => {
    for (let index = 0; index < homes.length; index++) {
        const data = settings(), before = JSON.stringify(data);
        let d = parse(render(data, index));
        assert.equal(d.querySelectorAll('[data-secondary-banner]').length, 3);
        assert.deepEqual([...d.querySelectorAll('[data-original-home]')].map(n => n.textContent).filter(Boolean), ['CARROSSEL_TEXT', 'products', 'institutional', 'LOOKS']);
        const hero = d.querySelector('[data-secondary-home]');
        const following = d.querySelector('[data-original-home]');
        assert.ok(hero.compareDocumentPosition(following) & 4, 'The existing sections follow the third banner');
        assert.equal(JSON.stringify(data), before);
        data.home_secondary_enabled = false;
        d = parse(render(data, index));
        assert.ok(d.querySelector('[data-original-home]'));
        assert.equal(d.querySelector('[data-secondary-home]'), null);
        assert.equal(d.querySelector('[data-original-home]').textContent, 'slider');
    }
});
test('an empty alternate home falls back; incomplete and mobile-only banners never output broken images', () => {
    assert.ok(parse(render({home_secondary_enabled: true})).querySelector('[data-original-home]'));
    const d = parse(render({home_secondary_enabled: true, home_secondary_2_mobile: [{image: 'mobile-only.jpg'}]}));
    assert.equal(d.querySelectorAll('[data-secondary-banner]').length, 1);
    assert.equal(d.querySelector('img').getAttribute('src'), '/static/mobile-only.jpg');
    assert.equal(d.querySelector('img').getAttribute('fetchpriority'), 'high');
    assert.equal(d.querySelector('.secondary-home__nav'), null);
});
test('full-resolution pictures select mobile artwork, prioritize only the first banner and link to the configured campaign', () => {
    const data = settings();
    data.home_secondary_1_desktop.push({image: 'unused.jpg'});
    const d = parse(render(data));
    assert.equal(d.querySelectorAll('img[loading="eager"]').length, 1);
    assert.equal(d.querySelectorAll('img[loading="lazy"]').length, 2);
    for (let n = 1; n <= 3; n++) {
        const banner = d.querySelector('#secondary-banner-' + n);
        assert.equal(banner.querySelector('img').getAttribute('src'), '/static/desktop-' + n + '.jpg');
        assert.equal(banner.querySelector('source').getAttribute('srcset'), '/static/mobile-' + n + '.jpg');
        assert.equal(banner.querySelector('source').getAttribute('media'), '(max-width: 767px)');
        assert.equal(banner.querySelector('.secondary-home__button').getAttribute('href'), '/colecao-' + n + '/');
    }
    assert.equal(d.querySelectorAll('[data-secondary-dot]').length, 3);
    assert.equal(d.querySelectorAll('h1').length, 1);
});
test('user text is escaped; invalid position falls back; non-home routes do not switch', () => {
    const data = settings();
    data.home_secondary_1_title = '<script>alert(1)</script>';
    data.home_secondary_1_position = 'invalid" onclick="alert(1)';
    const d = parse(render(data));
    assert.equal(d.querySelector('h1').textContent, data.home_secondary_1_title);
    assert.equal(d.querySelector('#secondary-banner-1').getAttribute('onclick'), null);
    assert.ok(d.querySelector('#secondary-banner-1').classList.contains('secondary-home__banner--center'));
    assert.equal(parse(render(data, 0, 'category')).querySelector('[data-secondary-home]'), null);
});
test('banner dots reflect scroll position, respect reduced motion and hide at the footer', () => {
    const data = settings();
    data.home_secondary_2_contrast = 'dark';
    const dom = new JSDOM('<header class="js-head-main"></header>' + render(data), {runScripts: 'outside-only', pretendToBeVisual: true});
    const w = dom.window, d = w.document;
    let scroll = 0, motion;
    w.matchMedia = () => ({matches: true});
    w.requestAnimationFrame = callback => {callback(); return 1;};
    d.querySelector('.js-head-main').getBoundingClientRect = () => ({bottom: 90});
    d.querySelector('[data-secondary-home]').getBoundingClientRect = () => ({bottom: 2400 - scroll});
    [...d.querySelectorAll('[data-secondary-banner]')].forEach((banner, i) => {
        banner.getBoundingClientRect = () => ({top: i * 800 - scroll, bottom: (i + 1) * 800 - scroll});
        banner.scrollIntoView = options => {motion = options.behavior;};
    });
    w.eval(read('static/js/home-secondary.js'));
    const dots = d.querySelectorAll('[data-secondary-dot]');
    assert.equal(dots[0].getAttribute('aria-current'), 'true');
    scroll = 500; w.dispatchEvent(new w.Event('scroll'));
    assert.equal(dots[1].getAttribute('aria-current'), 'true');
    assert.equal(d.querySelector('.js-head-main').classList.contains('secondary-home__header--dark'), false, 'Header contrast follows the image behind the header, independently of the active dot');
    scroll = 800; w.dispatchEvent(new w.Event('scroll'));
    assert.ok(d.querySelector('.js-head-main').classList.contains('secondary-home__header--dark'));
    assert.equal(dots[1].getAttribute('aria-current'), 'true');
    assert.equal(dots[0].hasAttribute('aria-current'), false);
    dots[2].click(); assert.equal(motion, 'auto');
    scroll = 2350; w.dispatchEvent(new w.Event('scroll'));
    assert.equal(d.querySelector('.secondary-home__nav').hidden, true);
    assert.ok(d.querySelector('.js-head-main').classList.contains('secondary-home__header--solid'));
    dom.window.close();
});
test('editor provides the activation switch, six upload fields and accurate dimensions', () => {
    const schema = read('config/settings.txt');
    assert.match(schema, /description = Ativar Home secundária/);
    assert.match(schema, /3840 × 2160 px/);
    assert.match(schema, /1600 × 2844 px/);
    for (let n = 1; n <= 3; n++) for (const device of ['desktop', 'mobile']) assert.ok(schema.includes('name = home_secondary_' + n + '_' + device));
    const layout = read('layouts/layout.tpl');
    assert.ok(layout.includes("template == 'home' and not is_secondary_home"), 'Do not preload old home imagery while alternate home is active');
    assert.ok(read('static/css/home-secondary.css').includes('object-fit: cover'));
});

test('empty secondary copy reuses the existing home overlay while configured copy takes priority', () => {
    const data = settings();
    Object.assign(data, {slider_overlay_show: true, slider_overlay_text: 'COLEÇÃO VERÃO 27', slider_overlay_button: 'SHOP NOW', slider_overlay_link: '/verao/'});
    delete data.home_secondary_1_title;
    delete data.home_secondary_1_link;
    const d = parse(render(data));
    assert.equal(d.querySelector('#secondary-banner-1 h1').textContent, 'COLEÇÃO VERÃO 27');
    assert.equal(d.querySelector('#secondary-banner-1 .secondary-home__button').textContent, 'SHOP NOW');
    assert.equal(d.querySelector('#secondary-banner-1 .secondary-home__button').getAttribute('href'), '/verao/');
    assert.equal(d.querySelector('#secondary-banner-2 h2').textContent, 'Coleção 2');
    assert.equal(d.querySelector('#secondary-banner-2 .secondary-home__button').getAttribute('href'), '/colecao-2/');
});

test('scroll reveals each banner progressively and respects reduced motion', () => {
    for (const reduced of [false, true]) {
        const dom = new JSDOM(render(settings()), {runScripts: 'outside-only', pretendToBeVisual: true});
        const w = dom.window, d = w.document, observed = [];
        let reveal;
        w.matchMedia = () => ({matches: reduced});
        w.IntersectionObserver = class {
            constructor(callback) {reveal = callback;}
            observe(banner) {observed.push(banner);}
        };
        try {
            w.eval(read('static/js/home-secondary.js'));
            const root = d.querySelector('[data-secondary-home]');
            assert.equal(root.classList.contains('secondary-home--animated'), !reduced);
            if (!reduced) {
                assert.equal(observed.length, 3);
                reveal([{target: observed[1], isIntersecting: true, intersectionRatio: .5}]);
                assert.ok(observed[1].classList.contains('is-in-view'));
                reveal([{target: observed[1], isIntersecting: false, intersectionRatio: 0}]);
                assert.equal(observed[1].classList.contains('is-in-view'), false);
            } else assert.equal(observed.length, 0);
        } finally {w.close();}
    }
});

test('banner height leaves a bounded glimpse of the following content without trapping scroll', () => {
    const css = read('static/css/home-secondary.css');
    assert.ok(css.includes('height: calc(100svh - clamp(24px, 4svh, 48px))'));
    assert.ok(css.includes('height: calc(100vh - clamp(24px, 4vh, 48px))'));
    assert.doesNotMatch(css, /scroll-snap-type|overflow-y:\s*hidden/);
});

function openPreview(html, search = '?eora_home_preview=1') {
    const dom = new JSDOM('<html><head><title>EORA</title></head><body>' + html + '</body></html>', {url: 'https://eora.test/' + search, runScripts: 'outside-only', pretendToBeVisual: true});
    dom.window.matchMedia = () => ({matches: true});
    for (const script of dom.window.document.querySelectorAll('script[data-secondary-preview-bootstrap]')) dom.window.eval(script.textContent);
    dom.window.document.dispatchEvent(new dom.window.Event('DOMContentLoaded'));
    return dom;
}
test('the same cached HTML opens saved banners only in the preview tab, never the public home', () => {
    for (let index = 0; index < homes.length; index++) {
        const data = {...settings(), home_secondary_enabled: false};
        const before = JSON.stringify(data);
        const html = render(data, index, 'home', {eora_home_preview: '1'});
        assert.equal(html, render(data, index), 'Server HTML must not vary with preview query');
        for (const search of ['?eora_home_preview=1', '', '?eora_home_preview=0', '?eora_home_preview=true']) {
            const dom = openPreview(html, search), d = dom.window.document;
            try {
                const expected = search === '?eora_home_preview=1';
                assert.equal(!!d.querySelector('[data-secondary-home]'), expected);
                assert.equal(!!d.querySelector('[data-store="home-slider"]'), !expected);
                assert.equal(d.body.classList.contains('eora-secondary-home'), expected);
                assert.equal(d.title.startsWith('Prévia'), expected);
                assert.equal(!!d.querySelector('meta[name="robots"]'), expected);
                if (expected) {
                    assert.equal(d.querySelectorAll('[data-secondary-banner]').length, 3);
                    assert.deepEqual([...d.querySelectorAll('[data-original-home]')].map(e => e.textContent).filter(Boolean), ['CARROSSEL_TEXT', 'products', 'institutional', 'LOOKS']);
                    const live = parse(render({...data, home_secondary_enabled: true}, index));
                    const fields = doc => [...doc.querySelectorAll('[data-secondary-banner]')].map(e => ({title: e.querySelector('h1,h2').textContent, src: e.querySelector('img').getAttribute('src'), link: e.querySelector('a').getAttribute('href')}));
                    assert.deepEqual(fields(d), fields(live));
                }
            } finally {dom.window.close();}
        }
        assert.equal(JSON.stringify(data), before);
    }
});
test('empty preview gives guidance and never removes the public slider', () => {
    for (let index = 0; index < homes.length; index++) {
        const html = render({home_secondary_enabled: false, home_order_position_1: 'slider'}, index);
        for (const query of ['?eora_home_preview=1', '']) {
            const dom = openPreview(html, query), d = dom.window.document;
            try {
                assert.equal(!!d.querySelector('[data-secondary-preview-empty]'), !!query);
                assert.ok(d.querySelector('[data-store="home-slider"]'));
                assert.equal(d.querySelector('[data-secondary-home]'), null);
            } finally {dom.window.close();}
        }
    }
});
test('panel opens saved preview in a new tab while server layout only follows the activation setting', () => {
    const schema = read('config/settings.txt');
    assert.match(schema, /href='https:\/\/www\.eoraeyewear\.com\/\?exit_preview_theme_installation=1&amp;eora_home_preview=1' target='_blank' rel='noopener noreferrer'/);
    assert.match(schema, /Mudanças ainda não salvas não aparecem/);
    for (const file of ['layouts/layout.tpl', 'templates/home.tpl', 'snipplets/templates/home.tpl']) {
        assert.ok(read(file).includes("{% set is_secondary_home = template == 'home' and settings.home_secondary_enabled and secondary_home_has_images %}"));
        assert.ok(!read(file).includes('params.eora_home_preview'));
    }
});

test('preview link explicitly exits stale platform draft sessions and keeps the secondary preview parameter', () => {
    const schema = read('config/settings.txt');
    const href = schema.match(/href='([^']+)'[^\n]*Preview da Home secundária/)[1].replaceAll('&amp;', '&');
    const url = new URL(href);
    assert.equal(url.searchParams.get('exit_preview_theme_installation'), '1');
    assert.equal(url.searchParams.get('eora_home_preview'), '1');
    assert.equal(url.searchParams.has('preview_theme_installation_id'), false);
});

test('a wheel gesture advances one panel in 600ms and releases document scrolling after the last banner', () => {
    const dom = new JSDOM(render(settings()), {runScripts: 'outside-only', pretendToBeVisual: true});
    const w = dom.window, d = w.document, root = d.querySelector('[data-secondary-home]');
    let y = 0, now = 1000, queue = [], frameId = 0;
    Object.defineProperty(w, 'scrollY', {get: () => y});
    w.Date.now = () => now;
    w.matchMedia = () => ({matches: false});
    w.requestAnimationFrame = callback => {queue.push(callback); return ++frameId;};
    w.cancelAnimationFrame = () => {};
    w.scrollTo = options => {y = options.top;};
    root.getBoundingClientRect = () => ({bottom: 2700 - y});
    [...root.querySelectorAll('[data-secondary-banner]')].forEach((e, i) => {e.getBoundingClientRect = () => ({top: i * 900 - y, bottom: (i + 1) * 900 - y});});
    w.eval(read('static/js/home-secondary.js'));
    const wheel = delta => {const e = new w.WheelEvent('wheel', {deltaY: delta, bubbles: true, cancelable: true}); root.dispatchEvent(e); return e;};
    const frame = time => {const callbacks = queue; queue = []; callbacks.forEach(fn => fn(time));};
    try {
        assert.equal(wheel(-120).defaultPrevented, false, 'Above the first panel is native');
        now += 300;
        assert.equal(wheel(120).defaultPrevented, true);
        frame(0); frame(300);
        assert.ok(y > 0 && y < 900, 'Passage has an intermediate position');
        assert.equal(wheel(120).defaultPrevented, true, 'Trackpad momentum cannot skip a banner');
        frame(600); assert.equal(y, 900);
        now += 300; wheel(120); frame(700); frame(1300); assert.equal(y, 1800);
        now += 300; assert.equal(wheel(120).defaultPrevented, false, 'Continue to the existing store sections');
        wheel(-120); frame(1400); frame(2000); assert.equal(y, 900, 'Upward passage also works');
    } finally {w.close();}
});
test('reduced motion never intercepts wheel or touch scrolling', () => {
    const dom = new JSDOM(render(settings()), {runScripts: 'outside-only', pretendToBeVisual: true});
    const w = dom.window, root = w.document.querySelector('[data-secondary-home]');
    w.matchMedia = () => ({matches: true});
    try {
        w.eval(read('static/js/home-secondary.js'));
        const e = new w.WheelEvent('wheel', {deltaY: 120, bubbles: true, cancelable: true}); root.dispatchEvent(e);
        assert.equal(e.defaultPrevented, false);
    } finally {w.close();}
});

test('vertical touch swipes move within the hero and release below the last banner', () => {
    const dom = new JSDOM(render(settings()), {runScripts: 'outside-only', pretendToBeVisual: true});
    const w = dom.window, root = w.document.querySelector('[data-secondary-home]');
    let y = 0, queue = [];
    Object.defineProperty(w, 'scrollY', {get: () => y});
    w.matchMedia = () => ({matches: false});
    w.requestAnimationFrame = callback => {queue.push(callback); return 1;};
    w.cancelAnimationFrame = () => {};
    w.scrollTo = options => {y = options.top;};
    root.getBoundingClientRect = () => ({bottom: 2700 - y});
    [...root.querySelectorAll('[data-secondary-banner]')].forEach((e, i) => {e.getBoundingClientRect = () => ({top: i * 900 - y, bottom: (i + 1) * 900 - y});});
    const touch = (name, clientY) => {const e = new w.Event(name, {bubbles: true, cancelable: true}); Object.defineProperty(e, 'touches', {value: name === 'touchend' ? [] : [{clientX: 100, clientY}]}); root.dispatchEvent(e); return e;};
    try {
        w.eval(read('static/js/home-secondary.js'));
        touch('touchstart', 600); assert.equal(touch('touchmove', 450).defaultPrevented, true); touch('touchend');
        let q = queue; queue = []; q.forEach(fn => fn(0)); q = queue; queue = []; q.forEach(fn => fn(600)); assert.equal(y, 900);
        y = 1800; touch('touchstart', 600); assert.equal(touch('touchmove', 450).defaultPrevented, false); touch('touchend');
        assert.equal(queue.length, 0);
    } finally {w.close();}
});

test('Safari toolbar changes lift banner CTAs without resizing panels or reacting to pinch zoom', () => {
    const dom = new JSDOM(render(settings()), {runScripts: 'outside-only', pretendToBeVisual: true});
    const w = dom.window, root = w.document.querySelector('[data-secondary-home]');
    const viewport = new w.EventTarget();
    Object.assign(viewport, {height: 660, offsetTop: 0, scale: 1});
    Object.defineProperty(w, 'visualViewport', {value: viewport});
    Object.defineProperty(w, 'innerWidth', {value: 390, configurable: true});
    Object.defineProperty(w, 'innerHeight', {value: 800});
    w.matchMedia = () => ({matches: true});
    try {
        w.eval(read('static/js/home-secondary.js'));
        assert.equal(root.style.getPropertyValue('--secondary-browser-overlap'), '140px');
        viewport.height = 760; viewport.dispatchEvent(new w.Event('resize'));
        assert.equal(root.style.getPropertyValue('--secondary-browser-overlap'), '40px');
        viewport.height = 700; viewport.offsetTop = 20; viewport.dispatchEvent(new w.Event('scroll'));
        assert.equal(root.style.getPropertyValue('--secondary-browser-overlap'), '80px');
        viewport.scale = 2; viewport.height = 350; viewport.dispatchEvent(new w.Event('resize'));
        assert.equal(root.style.getPropertyValue('--secondary-browser-overlap'), '80px', 'Pinch zoom must not move the content');
        viewport.scale = 1; Object.defineProperty(w, 'innerWidth', {value: 1440}); w.dispatchEvent(new w.Event('resize'));
        assert.equal(root.style.getPropertyValue('--secondary-browser-overlap'), '0px', 'Desktop keeps its original placement');
        assert.equal(root.style.height, '', 'Scroll panel dimensions stay stable');
        const css = read('static/css/home-secondary.css');
        assert.ok(css.includes('bottom: calc(132px + env(safe-area-inset-bottom, 0px) + var(--secondary-browser-overlap, 0px))'));
        assert.ok(css.includes('min-height: 44px'));
    } finally {w.close();}
});
