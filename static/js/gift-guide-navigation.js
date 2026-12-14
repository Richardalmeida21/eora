/* Gift selections use fresh, server-rendered Nuvemshop category cards. */
(function () {
    'use strict';
    var guide = document.querySelector('.gift-guide-section');
    if (!guide || !window.fetch || !window.history.pushState) return;
    var linkSelector = '[data-gift-select]', cache = new Map(), inFlight = new Map();
    var sequence = 0, current = location.href, desired = current, pointer = null;
    var status = guide.querySelector('[data-gift-status]');
    var initialIntro = guide.querySelector('.gift-guide-intro');
    var rootPath = location.pathname.indexOf('/gift-guide') === 0 ? '/gift-guide' : '/presenteaveis-eora';
    function urlOf(value) { var u = new URL(value, location.href); u.searchParams.delete('eora_gift_fragment'); return u; }
    function pathOf(value) { return urlOf(value).pathname.replace(/\/+$/, '').replace(/\/page\/[1-9]\d*$/, ''); }
    function links() { return Array.from(guide.querySelectorAll(linkSelector)); }
    // Resolve merchant relative links once: pushState must never change their destination.
    links().forEach(function (a) { a.href = new URL(a.getAttribute('href'), location.origin + rootPath + '/').href; });
    function allowed(value) {
        var u = urlOf(value), p = pathOf(value);
        return u.origin === location.origin && (p === rootPath || links().some(function (a) { return pathOf(a.href) === p; }));
    }
    function selected(value) {
        var label = '';
        links().forEach(function (a) {
            var active = pathOf(a.href) === pathOf(value);
            a.classList.toggle('is-selected', active);
            a.querySelector('.gift-card').classList.toggle('is-selected', active);
            if (active) { a.setAttribute('aria-current', 'true'); label = a.querySelector('h3').textContent.trim(); }
            else a.removeAttribute('aria-current');
        });
        return label;
    }
    function busy(value, label) {
        var result = document.querySelector('[data-gift-results]');
        if (result) result.setAttribute('aria-busy', String(value));
        if (status) status.textContent = value ? 'Seleção: ' + label + ' — atualizando produtos…' : (label ? 'Seleção: ' + label : 'Escolha uma seleção de presentes');
    }
    function parse(markup) {
        var shell = document.createElement('template');
        shell.innerHTML = markup;
        var result = shell.content.querySelector('[data-gift-results]');
        if (!result) throw new Error('Missing gift category');
        // Never replay header, app, tracking or product-description scripts.
        result.querySelectorAll('script').forEach(function (s) { s.remove(); });
        return {html: result.outerHTML, title: shell.content.querySelector('title')?.textContent || document.title};
    }
    function request(value, force) {
        var u = urlOf(value), key = u.href, item = cache.get(key);
        if (!allowed(key)) return Promise.reject(new Error('Invalid gift destination'));
        if (!force && item && Date.now() - item.time < 15000) return Promise.resolve(item.data);
        if (inFlight.has(key)) return inFlight.get(key);
        var controller = new AbortController(), timeout = setTimeout(function () { controller.abort(); }, 20000);
        var fetchUrl = new URL(key); fetchUrl.searchParams.set('eora_gift_fragment', '1');
        var pending = fetch(fetchUrl.href, {credentials: 'same-origin', signal: controller.signal, headers: {'Accept': 'text/html'}, cache: 'no-cache'})
            .then(function (response) {
                if (!response.ok || (response.url && !allowed(response.url))) throw new Error('Category unavailable');
                return response.text();
            }).then(function (markup) {
                var data = parse(markup);
                cache.set(key, {data: data, time: Date.now()});
                while (cache.size > 10) cache.delete(cache.keys().next().value);
                return data;
            }).finally(function () { clearTimeout(timeout); inFlight.delete(key); });
        inFlight.set(key, pending);
        return pending;
    }
    function hydrate(result) {
        result.querySelectorAll('.js-item-product').forEach(function (card) {
            card.classList.add('is-inViewport');
            var base = card.querySelector('.js-product-card-description-base');
            if (!base) return;
            (base.content || base).querySelectorAll('table').forEach(function (table) {
                var cells = table.querySelectorAll('td');
                if (cells[0]?.textContent.trim().toLowerCase() !== 'descricao_curta') return;
                var target = card.querySelector('.js-product-card-description-text');
                if (target && cells[1]) target.innerHTML = cells[1].innerHTML;
            });
        });
        if (window.EoraProductPayments) window.EoraProductPayments.update(result);
        document.dispatchEvent(new CustomEvent('eora:gift-products-updated', {detail: {url: location.href}}));
    }
    function render(data, append) {
        var shell = document.createElement('template'); shell.innerHTML = data.html;
        var next = shell.content.querySelector('[data-gift-results]');
        var old = document.querySelector('[data-gift-results]');
        if (!old || !next) throw new Error('Missing gift results');
        if (append) {
            var grid = old.querySelector('.js-product-table'), incoming = next.querySelector('.js-product-table');
            if (!grid || !incoming) throw new Error('Missing product grid');
            grid.append.apply(grid, Array.from(incoming.children));
            var more = old.querySelector('[data-gift-more]'), nextMore = next.querySelector('[data-gift-more]');
            if (more) { if (nextMore) more.replaceWith(nextMore); else more.remove(); }
            hydrate(old);
        } else {
            old.replaceWith(next);
            document.title = data.title;
            hydrate(next);
        }
    }
    async function navigate(value, options) {
        options = options || {};
        var u = urlOf(value), id = ++sequence;
        desired = u.href;
        var label = selected(u.href);
        busy(true, label);
        try {
            var data = await request(u.href, !!options.append);
            if (id !== sequence) return;
            render(data, options.append);
            if (!options.append) {
                current = u.href;
                if (!options.pop) history.pushState({eoraGift: true}, '', u.href);
                if (initialIntro) initialIntro.hidden = pathOf(u.href) !== rootPath;
            }
            busy(false, label);
        } catch (error) {
            if (id !== sequence) return;
            desired = current;
            selected(current); busy(false, selected(current));
            if (status) {
                status.textContent = 'Não foi possível atualizar os produtos. ';
                var retry = document.createElement('button'); retry.type = 'button'; retry.textContent = 'Tentar novamente';
                retry.addEventListener('click', function () { navigate(u.href, options); }, {once: true}); status.append(retry);
            }
        }
    }
    // Capture the deliberate click before Swiper can consume it. A real swipe stays a swipe.
    guide.addEventListener('pointerdown', function (e) { pointer = {x: e.clientX, y: e.clientY, moved: false}; }, {passive: true});
    guide.addEventListener('pointermove', function (e) {
        if (pointer && Math.hypot(e.clientX - pointer.x, e.clientY - pointer.y) > 12) pointer.moved = true;
    }, {passive: true});
    document.addEventListener('click', function (e) {
        if (e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
        var a = e.target.closest(linkSelector), more = e.target.closest('[data-gift-more]');
        if (a && guide.contains(a) && allowed(a.href)) {
            e.preventDefault(); e.stopImmediatePropagation();
            var moved = pointer?.moved; pointer = null;
            if (moved && e.detail !== 0) return;
            if (a.href === desired) return;
            navigate(a.href); return;
        }
        if (more && allowed(more.href)) {
            e.preventDefault(); e.stopImmediatePropagation();
            if (document.querySelector('[data-gift-results]')?.getAttribute('aria-busy') === 'true') return;
            navigate(more.href, {append: true}); return;
        }
        // Newly fetched ordering controls keep working without replaying store.js.
        var results = e.target.closest('[data-gift-results]'), toggle = e.target.closest('.sort-dropdown__toggle');
        if (results && toggle) {
            e.preventDefault(); e.stopImmediatePropagation();
            var drop = toggle.closest('.js-sort'); drop.classList.toggle('is-open');
            toggle.setAttribute('aria-expanded', String(drop.classList.contains('is-open'))); return;
        }
        var sort = results && e.target.closest('button[data-sort]');
        if (sort) {
            e.preventDefault(); e.stopImmediatePropagation();
            var u = urlOf(current); u.searchParams.delete('page'); u.searchParams.set('sort_by', sort.dataset.sort); navigate(u.href);
        }
    }, true);
    guide.addEventListener('pointerover', function (e) {
        var a = e.target.closest(linkSelector); if (a && allowed(a.href)) request(a.href).catch(function () {});
    }, {passive: true});
    guide.addEventListener('focusin', function (e) { var a = e.target.closest(linkSelector); if (a && allowed(a.href)) request(a.href).catch(function () {}); });
    window.addEventListener('popstate', function () { if (allowed(location.href)) navigate(location.href, {pop: true}); });
    busy(false, selected(current));
    // Warm two choices at a time, once; no stock data is kept beyond a short session window.
    var queue = Array.from(new Set(links().map(function (a) { return a.href; }))).filter(allowed);
    async function warm() { while (queue.length) { var u = queue.shift(); try { await request(u); } catch (_) {} } }
    if (!navigator.connection?.saveData) {
        var prefetch = function () { warm(); warm(); };
        if (window.requestIdleCallback) requestIdleCallback(prefetch, {timeout: 1500}); else setTimeout(prefetch, 250);
    }
})();
