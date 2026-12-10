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
    Array.prototype.forEach.call(dots, function (dot) {
        dot.addEventListener('click', function (event) {
            // Preserve open-in-new-tab and other native link gestures.
            if (event.button || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
            var target = document.getElementById(dot.getAttribute('href').slice(1));
            if (!target) return;
            event.preventDefault();
            target.scrollIntoView({behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth', block: 'start'});
        });
    });
    window.addEventListener('scroll', schedule, {passive: true});
    window.addEventListener('resize', schedule);
    window.addEventListener('pageshow', schedule);
    // Keep the original page readable when observers or animations are unavailable.
    var reducedMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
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
