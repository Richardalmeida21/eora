/* Tessa's launch family: direct links also work while products are unlisted.
   This file is included only on the eight registered product pages. */
(function () {
    'use strict';
    if (window.__eoraTessaLinkedVariants) return;
    var family = [
        {id: 382916813, slug: 'tessa-bag-ponyhair-prata', name: 'Ponyhair / Prata', image: 'still-tessa-prata-frente-bb89354fb978f77b1317966772376548-1024-1024.webp'},
        {id: 386752981, slug: 'tessa-bag-preto-croco-prata', name: 'Preto croco / Prata', image: 'still-tessa-preta-prata-frente-f039db524ae4869ecb17968430343847-1024-1024.webp'},
        {id: 386752720, slug: 'tessa-bag-off-white-croco-prata', name: 'Off-white croco / Prata', image: 'still-tessa-off-white-prata-frente-d459350da7cdeb4dbc17968430569311-1024-1024.webp'},
        {id: 386368229, slug: 'tessa-bag-offwhite-croco-dourado', name: 'Off-white croco / Dourado', image: 'still-tessa-off-white-frente-1808e1ca217359781817966784732533-1024-1024.webp'},
        {id: 386367728, slug: 'tessa-bag-lizard-turquesa-prata', name: 'Lizard turquesa / Prata', image: 'still-tessa-azul-frente-44ab72f80090c2cc6f17966783675456-1024-1024.webp'},
        {id: 386367084, slug: 'tessa-bag-marrom-croco-dourado', name: 'Marrom croco / Dourado', image: 'still-tessa-marrom-frente-e84f0403bb7807bd3f17966782438904-1024-1024.webp'},
        {id: 386366087, slug: 'tessa-bag-piton-malagueta-dourado', name: 'Píton malagueta / Dourado', image: 'still-tessa-vermelha-frente-a62132c05c3091095817966780387428-1024-1024.webp'},
        {id: 386365036, slug: 'tessa-bag-preta-croco-dourado', name: 'Preto croco / Dourado', image: 'still-tessa-preta-frente-69682c3da8cb74ead017966778241647-1024-1024.webp'}
    ];
    var imageBase = 'https://acdn-us.mitiendanube.com/stores/006/201/247/products/';
    function pathFor(item) { return '/produtos/' + item.slug + '/'; }
    function currentProduct() {
        var path = window.location.pathname.replace(/\/?$/, '/');
        return family.find(function (item) { return pathFor(item) === path; });
    }
    if (!currentProduct()) return;
    window.__eoraTessaLinkedVariants = true;
    var scheduled = false;
    var style = document.createElement('style');
    style.textContent = '[data-eora-linked-family="tessabag"] a.eora-bolsa-var-item{display:block;text-decoration:none;color:inherit}' +
        '[data-eora-linked-family="tessabag"] a:focus-visible{outline:2px solid #111;outline-offset:3px}' +
        // The legacy mobile sizer writes the thumbnail HEIGHT into tvp.flexBasis.
        // Keep its parent vertical so that flexBasis controls height, not width.
        '@media(max-width:768px){' +
            '.eora-product-wrap .eora-blg-strip{flex-direction:column!important;align-items:stretch!important}' +
            '.eora-product-wrap .eora-blg-strip .eora-blg-tvp{justify-content:flex-start!important}' +
            '.eora-product-wrap .eora-blg-strip .eora-blg-ttrack{flex:0 0 auto!important}' +
        '}';
    document.head.appendChild(style);

    function imageFor(item) {
        // Prefer the live image when the shopper is on this color's own page.
        var source = document.querySelector('template[data-eora-product-image-sources]');
        try {
            var data = source && JSON.parse(source.innerHTML);
            if (data && Number(data.product_id) === item.id && data.images && data.images[0] && data.images[0].resized_url) {
                return new URL(data.images[0].resized_url, window.location.origin).href;
            }
        } catch (e) {}
        return imageBase + item.image;
    }

    function render() {
        scheduled = false;
        if (!document || !document.documentElement) return;
        var current = currentProduct();
        if (!current) return;
        var info = document.querySelector('.eora-product-wrap .eora-product-info');
        var container;
        var custom = !!info;
        if (custom) {
            container = info.querySelector('[data-eora-linked-family="tessabag"]') || info.querySelector('.eora-bolsa-vars');
            if (!container) {
                container = document.createElement('div');
                container.className = 'eora-bolsa-vars';
                var form = info.querySelector('form.js-product-form');
                if (form && form.parentNode === info) info.insertBefore(container, form);
                else info.appendChild(container);
            }
            // The description's delayed search may recreate a partial selector.
            info.querySelectorAll('.eora-bolsa-vars').forEach(function (other) {
                if (other !== container) other.remove();
            });
        } else {
            container = document.querySelector('#single-product .js-color-variants-container');
            if (!container) return;
        }
        container.setAttribute('data-eora-linked-family', 'tessabag');
        container.setAttribute('role', 'group');
        container.setAttribute('aria-label', 'Cores da Tessa Bag');
        var links = container.querySelectorAll('a[data-eora-tessa-color]');
        var complete = links.length === family.length && container.children.length === family.length && family.every(function (item, index) {
            var link = links[index];
            return link.getAttribute('href') === pathFor(item) &&
                link.getAttribute('data-href-path') === pathFor(item) &&
                link.hasAttribute('aria-current') === (item.id === current.id) &&
                link.classList.contains(custom ? 'eora-bolsa-var-item' : 'btn-variant-thumb') &&
                link.querySelector('img') && link.querySelector('img').getAttribute('src') === imageFor(item);
        });
        if (complete) return;
        var fragment = document.createDocumentFragment();
        family.forEach(function (item) {
            var selected = item.id === current.id;
            var link = document.createElement('a');
            link.href = pathFor(item);
            link.className = custom ? 'eora-bolsa-var-item' + (selected ? ' eora-active' : '') : 'btn btn-variant btn-variant-color btn-variant-thumb' + (selected ? ' selected' : '');
            link.setAttribute('data-eora-tessa-color', String(item.id));
            link.setAttribute('data-eora-variant-product-id', String(item.id));
            link.setAttribute('data-href-path', pathFor(item));
            link.setAttribute('data-name', item.name);
            link.setAttribute('title', item.name);
            link.setAttribute('aria-label', 'Tessa Bag — ' + item.name);
            if (selected) link.setAttribute('aria-current', 'page');
            var image = document.createElement('img');
            image.src = imageFor(item);
            image.alt = item.name;
            image.width = 52;
            image.height = 52;
            image.setAttribute('loading', 'lazy');
            image.setAttribute('decoding', 'async');
            // Keep the color identifiable if its thumbnail fails to load.
            image.addEventListener('error', function () {
                var label = document.createElement('span');
                label.textContent = item.name;
                label.style.cssText = 'display:block;font-size:9px;line-height:1.2;overflow-wrap:anywhere;text-align:center';
                image.style.setProperty('display', 'none', 'important');
                image.parentNode.appendChild(label);
            }, {once: true});
            if (custom) link.appendChild(image);
            else {
                var content = document.createElement('span');
                content.className = 'btn-variant-content btn-variant-content-thumb';
                content.setAttribute('data-name', item.name);
                content.appendChild(image);
                link.appendChild(content);
            }
            fragment.appendChild(link);
        });
        container.replaceChildren(fragment);
    }
    function schedule() {
        if (scheduled) return;
        scheduled = true;
        window.requestAnimationFrame(render);
    }
    var product = document.querySelector('#single-product');
    var root = product && product.parentNode || document.body;
    new MutationObserver(function (records) {
        var relevant = records.some(function (record) {
            if (record.target.closest && record.target.closest('.eora-product-info,.eora-bolsa-vars,.js-color-variants-container')) return true;
            return Array.prototype.some.call(record.addedNodes, function (node) {
                return node.nodeType === 1 && (node.matches('.eora-product-wrap,.eora-product-info,.eora-bolsa-vars,.js-color-variants-container') || node.querySelector('.eora-product-info,.eora-bolsa-vars,.js-color-variants-container'));
            });
        });
        if (relevant) schedule();
    }).observe(root, {childList: true, subtree: true});
    window.addEventListener('pageshow', schedule);
    window.addEventListener('popstate', schedule);
    render();
})();
