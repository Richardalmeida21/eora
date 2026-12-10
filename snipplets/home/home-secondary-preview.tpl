{# Request flags are read in this tab, never used to cache a different public home. #}
{% if not is_secondary_home %}
<template id="secondary-home-preview-content">
    {% if secondary_home_has_images %}
        <style>{% include 'static/css/home-secondary.css' %}</style>
        {% include 'snipplets/home/home-secondary.tpl' with {secondary_defer_script: true} %}
    {% else %}
        <div class="container py-5" role="status" data-secondary-preview-empty>
            <h1>Prévia da Home secundária</h1>
            <p>Nenhum banner salvo ainda. Cadastre e salve pelo menos uma imagem em Home secundária, mantendo a ativação desmarcada. Depois, abra o Preview novamente.</p>
            <p>Abaixo está a home atual da loja.</p>
        </div>
    {% endif %}
</template>
{% endif %}
<script data-secondary-preview-bootstrap>
(function () {
    'use strict';
    // No cookies/localStorage: even cached markup must follow THIS tab's address.
    if (new URLSearchParams(window.location.search).get('eora_home_preview') !== '1') return;
    function showPreview() {
        var container = document.querySelector('.js-home-sections-container');
        var saved = document.getElementById('secondary-home-preview-content');
        if (!container) return;
        document.title = 'Prévia da Home secundária | ' + {{ store.name | default('EORA') | json_encode | raw }};
        var robots = document.createElement('meta');
        robots.name = 'robots'; robots.content = 'noindex, nofollow, noarchive';
        document.head.appendChild(robots);
        if (saved) {
            var fragment = saved.content.cloneNode(true);
            if (fragment.querySelector('[data-secondary-home]')) {
                Array.prototype.forEach.call(container.querySelectorAll('[data-store="home-slider"]'), function (slider) { slider.remove(); });
                document.body.classList.add('eora-secondary-home');
            }
            container.insertBefore(fragment, container.firstChild);
            saved.remove();
            {% include 'static/js/home-secondary.js' %}
        }
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', showPreview, {once: true});
    else showPreview();
})();
</script>
