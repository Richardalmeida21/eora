'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {JSDOM} = require('jsdom');
const root = path.resolve(__dirname, '../..');
const source = fs.readFileSync(path.join(root, 'static/js/product-delivery-notice.js.tpl'), 'utf8');
const info = '<div class="product-infos"><h2>Produto</h2><div class="price-container">Preço<a href="#shipping">Frete e prazo pelo CEP</a></div><div class="product-description-short">Descrição</div><form class="js-product-form"><input name="variant_id" value="42"><button>Comprar</button><a class="js-product-whatsapp">Personal Shopper</a><button type="button">Calcule o seu frete</button></form></div>';
const flush = w => new Promise(resolve => w.setTimeout(resolve, 70));
function fixture() {
    const dom = new JSDOM('<body><div id="single-product">' + info + '</div><div id="related">' + info + '</div></body>', {runScripts: 'outside-only', pretendToBeVisual: true});
    dom.window.eval(source);
    return dom;
}
test('native product has one red notice below all product actions, without changing purchase data', async () => {
    const dom = fixture(), w = dom.window, d = w.document;
    await flush(w);
    const notices = d.querySelectorAll('.eora-holiday-delivery-notice');
    assert.equal(notices.length, 1);
    const notice = notices[0];
    assert.equal(notice.previousElementSibling.tagName, 'FORM');
    assert.ok(notice.previousElementSibling.querySelector('.js-product-whatsapp'));
    assert.equal(notice.nextElementSibling, null);
    assert.equal(d.querySelector('.price-container').nextElementSibling.className, 'product-description-short');
    assert.deepEqual([...notice.querySelectorAll('p')].map(p => p.textContent), [
        'Recomendamos realizar seu pedido até 15/12 para recebê-lo a tempo das festas. Após essa data, devido à alta demanda logística do período, os prazos de entrega poderão sofrer alterações. Para a Grande São Paulo, continuaremos disponibilizando a opção de entrega expressa.',
        'Consulte as opções e os prazos de entrega para o seu CEP.'
    ]);
    assert.equal(d.querySelector('input').value, '42');
    assert.equal(d.querySelector('#related .eora-holiday-delivery-notice'), null);
    const css = fs.readFileSync(path.join(root, 'static/css/product-delivery-notice.css'), 'utf8');
    assert.match(css, /color: #c0392b !important/);
    assert.match(css, /font-weight: 700 !important/);
    dom.window.close();
});
test('late custom layout replaces native notice and stays single through rebuilds and price changes', async () => {
    const dom = fixture(), w = dom.window, d = w.document;
    await flush(w);
    // Legacy descriptions clone native information, including an existing announcement.
    const custom = d.createElement('div'); custom.className = 'eora-product-info';
    custom.innerHTML = d.querySelector('#single-product').innerHTML;
    d.body.append(custom);
    await flush(w);
    assert.equal(d.querySelectorAll('.eora-holiday-delivery-notice').length, 1);
    assert.ok(custom.querySelector('.eora-holiday-delivery-notice'));
    custom.querySelector('.product-infos').append(custom.querySelector('form'));
    await flush(w);
    assert.equal(custom.querySelector('form').nextElementSibling.className, 'eora-holiday-delivery-notice');
    custom.innerHTML = info;
    await flush(w);
    assert.equal(d.querySelectorAll('.eora-holiday-delivery-notice').length, 1);
    dom.window.close();
});
test('missing product columns do not create notices or affect non-product pages', async () => {
    const dom = new JSDOM('<body><div class="product-infos">Related card</div></body>', {runScripts: 'outside-only', pretendToBeVisual: true});
    dom.window.eval(source); await flush(dom.window);
    assert.equal(dom.window.document.querySelector('aside'), null);
    dom.window.close();
});
