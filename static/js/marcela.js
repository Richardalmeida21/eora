(function () {
    'use strict';
    function init() {
        var root = document.querySelector('[data-mf-page]');
        if (!root || root.dataset.mfReady) return;
        root.dataset.mfReady = '1';
        var reduced = window.matchMedia('(prefers-reduced-motion: reduce)');
        root.querySelectorAll('[data-mf-carousel]').forEach(function (section) {
            var track = section.querySelector('[data-mf-track]');
            Array.from(track.children).sort(function (a, b) { return Number(a.dataset.mfOrder) - Number(b.dataset.mfOrder); }).forEach(function (item) { track.appendChild(item); });
            var controls = section.querySelector('[data-be-controls]');
            var previous = controls.querySelector('[data-be-prev]');
            var next = controls.querySelector('[data-be-next]');
            var dots = controls.querySelector('[data-be-dots]');
            var offsets = [0];
            var current = 0;
            function update() {
                current = offsets.reduce(function (closest, left, i) { return Math.abs(left - track.scrollLeft) < Math.abs(offsets[closest] - track.scrollLeft) ? i : closest; }, 0);
                previous.disabled = current === 0;
                next.disabled = current === offsets.length - 1;
                Array.from(dots.children).forEach(function (dot, i) { if (i === current) dot.setAttribute('aria-current', 'true'); else dot.removeAttribute('aria-current'); });
            }
            function go(i) { track.scrollTo({left: offsets[Math.max(0, Math.min(offsets.length - 1, i))], behavior: reduced.matches ? 'auto' : 'smooth'}); }
            function layout() {
                var visible = Number(getComputedStyle(section).getPropertyValue('--mf-visible')) || 1;
                section.classList.toggle('mf-carousel--overflow', track.children.length > visible);
                var max = Math.max(0, track.scrollWidth - track.clientWidth);
                var first = track.firstElementChild;
                offsets = [0];
                Array.from(track.children).slice(1).forEach(function (item) {
                    var left = item.offsetLeft - first.offsetLeft;
                    if (left < max - 2) offsets.push(left);
                });
                if (max > 2) offsets.push(max);
                dots.replaceChildren();
                offsets.forEach(function (_, i) {
                    var dot = document.createElement('button');
                    dot.type = 'button'; dot.className = 'be-dot';
                    dot.setAttribute('aria-label', 'Ir para posição ' + (i + 1));
                    dot.addEventListener('click', function () { go(i); }); dots.appendChild(dot);
                });
                controls.hidden = offsets.length < 2;
                update();
            }
            previous.addEventListener('click', function () { go(current - 1); });
            next.addEventListener('click', function () { go(current + 1); });
            var scrollFrame = 0;
            track.addEventListener('scroll', function () {
                if (scrollFrame) return;
                scrollFrame = requestAnimationFrame(function () { scrollFrame = 0; update(); });
            }, {passive: true});
            track.addEventListener('keydown', function (event) {
                if (event.target !== track || !['ArrowLeft', 'ArrowRight'].includes(event.key)) return;
                event.preventDefault(); go(current + (event.key === 'ArrowRight' ? 1 : -1));
            });
            if (window.ResizeObserver) new ResizeObserver(layout).observe(track);
            else window.addEventListener('resize', layout);
            layout();
        });

        var productPhotos = new Map();
        function productUrl(value) {
            var url = new URL(value, window.location.href);
            if (url.hostname.replace(/^www\./, '') === window.location.hostname.replace(/^www\./, '') && url.protocol === window.location.protocol && url.port === window.location.port) url.hostname = window.location.hostname;
            if (url.origin !== window.location.origin || url.pathname.indexOf('/produtos/') !== 0) throw new Error('Invalid look product URL');
            url.hash = '';
            return url;
        }
        function loadProductPhoto(href) {
            var url;
            try { url = productUrl(href); } catch (_) { return Promise.resolve(null); }
            if (productPhotos.has(url.href)) return productPhotos.get(url.href);
            var promise = (async function () {
                var controller = new AbortController();
                var timer = setTimeout(function () { controller.abort(); }, 12000);
                try {
                    var response = await fetch(url.href, {credentials: 'same-origin', signal: controller.signal});
                    if (!response.ok) throw new Error('Product photo unavailable');
                    productUrl(response.url || url.href);
                    var doc = new DOMParser().parseFromString(await response.text(), 'text/html');
                    var meta = doc.querySelector('meta[property="og:image:secure_url"], meta[property="og:image"]');
                    if (!meta || !meta.content) throw new Error('Missing product photo');
                    var photo = new URL(meta.content, url.href);
                    if (!/^https?:$/.test(photo.protocol)) throw new Error('Invalid product photo');
                    return photo.href;
                } catch (_) {
                    productPhotos.delete(url.href);
                    return null;
                } finally { clearTimeout(timer); }
            }());
            productPhotos.set(url.href, promise);
            return promise;
        }
        function fillProductPhotos(container) {
            container.querySelectorAll('[data-mf-product-link]').forEach(function (link) {
                loadProductPhoto(link.href).then(function (src) {
                    if (!src || !link.isConnected) return;
                    var photo = link.querySelector('[data-mf-product-photo]');
                    if (!photo) return;
                    var img = document.createElement('img');
                    img.alt = (link.querySelector('.mf-look-product-name') || link).textContent.trim(); img.decoding = 'async';
                    img.width = 640; img.height = 800;
                    img.addEventListener('error', function () { photo.hidden = true; photo.replaceChildren(); });
                    img.src = src; photo.replaceChildren(img); photo.hidden = false;
                });
            });
        }

        var dialog = root.querySelector('#mf-look-dialog');
        if (dialog) {
            var opener;
            root.querySelectorAll('[data-mf-look]').forEach(function (button) {
                button.addEventListener('click', function () {
                    var template = root.querySelector('template[data-mf-look-content="' + button.dataset.mfLook + '"]');
                    if (!template) return;
                    opener = button;
                    dialog.querySelector('[data-mf-dialog-body]').replaceChildren(template.content.cloneNode(true));
                    fillProductPhotos(dialog.querySelector('[data-mf-dialog-body]'));
                    dialog.showModal();
                    dialog.querySelector('[data-mf-close-look]').focus();
                });
            });
            dialog.querySelector('[data-mf-close-look]').addEventListener('click', function () { dialog.close(); });
            dialog.addEventListener('click', function (event) {
                if (event.target !== dialog) return;
                var rect = dialog.getBoundingClientRect();
                if (event.clientX < rect.left || event.clientX > rect.right || event.clientY < rect.top || event.clientY > rect.bottom) dialog.close();
            });
            dialog.addEventListener('close', function () {
                dialog.querySelector('[data-mf-dialog-body]').replaceChildren();
                if (opener) opener.focus({preventScroll: true});
            });
        }


    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init, {once: true}); else init();
}());
