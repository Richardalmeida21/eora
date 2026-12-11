(function () {
    'use strict';
    var root = document.querySelector('[data-secondary-home]');
    if (!root || root.dataset.initialized) return;
    root.dataset.initialized = 'true';
    var banners = Array.prototype.slice.call(root.querySelectorAll('[data-secondary-banner]'));
    var nav = root.querySelector('.secondary-home__nav');
    var dots = root.querySelectorAll('[data-secondary-dot]');
    var header = document.querySelector('.js-head-main');
    var pending = false;
    // Safari's visual viewport can be shorter than the layout viewport when its
    // toolbars are visible. Lift only the copy; never resize the scroll panels.
    function syncCtaViewport() {
        var viewport = window.visualViewport;
        if (viewport && viewport.scale && Math.abs(viewport.scale - 1) > .01) return;
        var overlap = 0;
        if (window.innerWidth <= 991 && viewport && viewport.height > 0) {
            overlap = Math.max(0, window.innerHeight - viewport.height - (viewport.offsetTop || 0));
        }
        root.style.setProperty('--secondary-browser-overlap', Math.ceil(overlap) + 'px');
    }
    syncCtaViewport();
    window.addEventListener('resize', syncCtaViewport, {passive: true});
    window.addEventListener('pageshow', syncCtaViewport, {passive: true});
    if (window.visualViewport) {
        window.visualViewport.addEventListener('resize', syncCtaViewport, {passive: true});
        window.visualViewport.addEventListener('scroll', syncCtaViewport, {passive: true});
    }
    function update() {
        pending = false;
        var middle = window.innerHeight / 2;
        var active = banners[0];
        var headerBanner = banners[0];
        var headerBottom = header ? header.getBoundingClientRect().bottom : 0;
        banners.forEach(function (banner) {
            var bounds = banner.getBoundingClientRect();
            if (bounds.top <= middle && bounds.bottom > middle) active = banner;
            if (bounds.top <= headerBottom && bounds.bottom > headerBottom) headerBanner = banner;
        });
        var outside = root.getBoundingClientRect().bottom <= headerBottom;
        var dark = active && active.dataset.secondaryContrast === 'dark';
        if (header) {
            header.classList.toggle('secondary-home__header--solid', outside);
            header.classList.toggle('secondary-home__header--dark', !!headerBanner && headerBanner.dataset.secondaryContrast === 'dark');
        }
        if (nav) {
            nav.hidden = root.getBoundingClientRect().bottom <= middle;
            nav.classList.toggle('secondary-home__nav--dark', !!dark);
        }
        Array.prototype.forEach.call(dots, function (dot) {
            if (active && dot.getAttribute('href') === '#' + active.id) dot.setAttribute('aria-current', 'true');
            else dot.removeAttribute('aria-current');
        });
    }
    function schedule() {
        if (!pending) { pending = true; window.requestAnimationFrame(update); }
    }
    // Match the reference's 600ms panel passage, scoped to the hero only.
    var motionFrame = 0, moving = false, wheelTime = -Infinity, wheelAmount = 0;
    var reducedMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    function moveTo(target) {
        if (motionFrame) window.cancelAnimationFrame(motionFrame);
        if (reducedMotion) { target.scrollIntoView({behavior: 'auto', block: 'start'}); return; }
        var startY = window.scrollY || window.pageYOffset || 0;
        var finishY = Math.max(0, startY + target.getBoundingClientRect().top);
        var started;
        moving = true;
        function frame(now) {
            if (started === undefined) started = now;
            var t = Math.min(1, (now - started) / 600);
            var ease = t * t * (3 - 2 * t);
            window.scrollTo({top: startY + (finishY - startY) * ease, behavior: 'instant'});
            if (t < 1) motionFrame = window.requestAnimationFrame(frame);
            else { motionFrame = 0; moving = false; }
        }
        motionFrame = window.requestAnimationFrame(frame);
    }
    function neighbor(direction) {
        // Let a visitor arriving from the content below reach the last banner first.
        var last = banners[banners.length - 1];
        if (!last || (direction < 0 && last.getBoundingClientRect().top < -8)) return null;
        var current = 0, distance = Infinity;
        banners.forEach(function (banner, index) {
            var delta = Math.abs(banner.getBoundingClientRect().top);
            if (delta < distance) { distance = delta; current = index; }
        });
        return banners[current + direction] || null;
    }
    if (!reducedMotion && banners.length > 1) {
        root.addEventListener('wheel', function (event) {
            if (event.ctrlKey || Math.abs(event.deltaX) > Math.abs(event.deltaY) || !event.deltaY) return;
            var now = Date.now(), continuing = now - wheelTime < 180;
            wheelTime = now;
            if (moving || (continuing && root.dataset.wheelGesture === 'used')) {
                if (event.cancelable) event.preventDefault();
                return;
            }
            if (!continuing) { wheelAmount = 0; delete root.dataset.wheelGesture; }
            var next = neighbor(event.deltaY > 0 ? 1 : -1);
            if (!next) return; // First/up and last/down remain ordinary document scrolling.
            if (event.cancelable) event.preventDefault();
            wheelAmount += event.deltaY * (event.deltaMode === 1 ? 16 : event.deltaMode === 2 ? window.innerHeight : 1);
            if (Math.abs(wheelAmount) >= 24) {
                root.dataset.wheelGesture = 'used'; wheelAmount = 0; moveTo(next);
            }
        }, {passive: false});
        var touch = null;
        root.addEventListener('touchstart', function (event) {
            touch = event.touches.length === 1 ? {x: event.touches[0].clientX, y: event.touches[0].clientY, delta: 0, next: null} : null;
        }, {passive: true});
        root.addEventListener('touchmove', function (event) {
            if (!touch || event.touches.length !== 1) { touch = null; return; }
            var dx = touch.x - event.touches[0].clientX;
            touch.delta = touch.y - event.touches[0].clientY;
            if (Math.abs(dx) > Math.abs(touch.delta)) { touch.next = null; return; }
            touch.next = neighbor(touch.delta > 0 ? 1 : -1);
            if ((touch.next || moving) && event.cancelable) event.preventDefault();
        }, {passive: false});
        root.addEventListener('touchend', function () {
            if (touch && touch.next && Math.abs(touch.delta) >= 40 && !moving) moveTo(touch.next);
            touch = null;
        }, {passive: true});
        root.addEventListener('touchcancel', function () { touch = null; }, {passive: true});
    }
    Array.prototype.forEach.call(dots, function (dot) {
        dot.addEventListener('click', function (event) {
            // Preserve open-in-new-tab and other native link gestures.
            if (event.button || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
            var target = document.getElementById(dot.getAttribute('href').slice(1));
            if (!target) return;
            event.preventDefault();
            moveTo(target);
        });
    });
    window.addEventListener('scroll', schedule, {passive: true});
    window.addEventListener('resize', schedule);
    window.addEventListener('pageshow', schedule);
    // Keep the original page readable when observers or animations are unavailable.
    if ('IntersectionObserver' in window && !reducedMotion) {
        var revealObserver = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                entry.target.classList.toggle('is-in-view', entry.isIntersecting && entry.intersectionRatio >= .18);
            });
        }, {threshold: [0, .18], rootMargin: '0px'});
        banners.forEach(function (banner) { revealObserver.observe(banner); });
        root.classList.add('secondary-home--animated');
    }
    update();
})();
