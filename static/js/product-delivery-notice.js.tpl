/* Seasonal delivery announcement shared by native and custom product layouts. */
(function () {
    'use strict';
    var noticeClass = 'eora-holiday-delivery-notice';
    var paragraphs = [
        'Recomendamos realizar seu pedido até 15/12 para recebê-lo a tempo das festas. Após essa data, devido à alta demanda logística do período, os prazos de entrega poderão sofrer alterações. Para a Grande São Paulo, continuaremos disponibilizando a opção de entrega expressa.',
        'Consulte as opções e os prazos de entrega para o seu CEP.'
    ];

    function update() {
        // Custom descriptions replace the native information column after page load.
        var custom = document.querySelector('.eora-product-info');
        var info = custom || document.querySelector('#single-product .product-infos');
        if (!info) return;
        var form = info.querySelector('.eora-cloned-product-form, form.js-product-form, form#product_form');
        if (!form) return;
        var notices = Array.from(document.querySelectorAll('.' + noticeClass));
        var notice = notices.find(function (node) { return info.contains(node); });
        notices.forEach(function (node) { if (node !== notice) node.remove(); });
        if (!notice) {
            notice = document.createElement('aside');
            notice.className = noticeClass;
            notice.setAttribute('aria-label', 'Prazos de entrega de fim de ano');
            paragraphs.forEach(function (text) {
                var paragraph = document.createElement('p');
                paragraph.textContent = text;
                notice.appendChild(paragraph);
            });
        }
        // Keep the full message below the purchase/contact and shipping controls.
        if (form.nextElementSibling !== notice) form.insertAdjacentElement('afterend', notice);
    }

    function start() {
        update();
        var pending = false;
        new MutationObserver(function (records) {
            if (pending || !records.some(function (record) {
                var target = record.target.nodeType === 1 ? record.target : record.target.parentElement;
                return (target && target.closest('#single-product, .eora-product-info')) ||
                    Array.from(record.addedNodes).some(function (node) {
                        return node.nodeType === 1 && (node.matches('.eora-product-info, .product-infos') || node.querySelector('.eora-product-info, .product-infos'));
                    });
            })) return;
            pending = true;
            requestAnimationFrame(function () { pending = false; update(); });
        }).observe(document.body, {childList: true, subtree: true});
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start, {once: true});
    else start();
})();
