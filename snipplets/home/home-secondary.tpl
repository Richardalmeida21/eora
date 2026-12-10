{# Three separate full-screen campaigns, not a rotating slideshow. #}
{% set secondary_count = 0 %}
<section class="secondary-home" id="secondary-home" aria-label="Destaques Eora" data-secondary-home>
    {% for n in 1..3 %}
        {% set prefix = 'home_secondary_' ~ n %}
        {% set desktop = attribute(settings, prefix ~ '_desktop') | first %}
        {% set mobile = attribute(settings, prefix ~ '_mobile') | first %}
        {% if desktop.image or mobile.image %}
            {% set secondary_count = secondary_count + 1 %}
            {% set title = attribute(settings, prefix ~ '_title') | default(settings.slider_overlay_show ? settings.slider_overlay_text : '') %}
            {% set eyebrow = attribute(settings, prefix ~ '_eyebrow') %}
            {% set button = attribute(settings, prefix ~ '_button') | default(settings.slider_overlay_show ? settings.slider_overlay_button : '') | default('Descubra mais') %}
            {% set link = attribute(settings, prefix ~ '_link') | default(settings.slider_overlay_show ? settings.slider_overlay_link : '') | trim %}
            {% set alt = attribute(settings, prefix ~ '_alt') | default(title) | default('Destaque Eora ' ~ n) %}
            {% set position = attribute(settings, prefix ~ '_position') | default('center') %}
            {% set contrast = attribute(settings, prefix ~ '_contrast') == 'dark' ? 'dark' : 'light' %}
            {% set image = desktop.image | default(mobile.image) %}
            <section id="secondary-banner-{{ n }}" class="secondary-home__banner{% if secondary_count == 1 %} is-in-view{% endif %} secondary-home__banner--{{ contrast }} secondary-home__banner--{% if position in ['left', 'right'] %}{{ position }}{% else %}center{% endif %}" aria-label="{{ title | default(alt) | escape }}" data-secondary-banner data-secondary-contrast="{{ contrast }}">
                <picture class="secondary-home__picture">
                    {% if mobile.image %}<source media="(max-width: 767px)" srcset="{{ mobile.image | static_url }}">{% endif %}
                    <img class="secondary-home__image" src="{{ image | static_url }}" alt="{{ alt | escape }}" width="3840" height="2160" {% if secondary_count == 1 %}loading="eager" fetchpriority="high"{% else %}loading="lazy"{% endif %} decoding="async">
                </picture>
                {% if link %}<a class="secondary-home__link" href="{{ link | setting_url | escape }}" aria-label="{{ title | default(alt) | escape }}"></a>{% endif %}
                {% if eyebrow or title or link %}
                    <div class="secondary-home__content">
                        {% if eyebrow %}<p class="secondary-home__eyebrow">{{ eyebrow | escape }}</p>{% endif %}
                        {% if title %}{% if secondary_count == 1 %}<h1 class="secondary-home__title">{{ title | escape }}</h1>{% else %}<h2 class="secondary-home__title">{{ title | escape }}</h2>{% endif %}{% endif %}
                        {% if link %}<a class="secondary-home__button" href="{{ link | setting_url | escape }}">{{ button | escape }}</a>{% endif %}
                    </div>
                {% endif %}
            </section>
        {% endif %}
    {% endfor %}
    {% if secondary_count > 1 %}
        <nav class="secondary-home__nav" aria-label="Navegar pelos banners">
            {% for n in 1..3 %}
                {% set desktop = attribute(settings, 'home_secondary_' ~ n ~ '_desktop') | first %}
                {% set mobile = attribute(settings, 'home_secondary_' ~ n ~ '_mobile') | first %}
                {% if desktop.image or mobile.image %}<a class="secondary-home__dot" href="#secondary-banner-{{ n }}" aria-label="Ir para {{ attribute(settings, 'home_secondary_' ~ n ~ '_title') | default('banner ' ~ n) | escape }}" data-secondary-dot><span></span></a>{% endif %}
            {% endfor %}
        </nav>
    {% endif %}
</section>
{% if not secondary_defer_script %}<script>{% include 'static/js/home-secondary.js' %}</script>{% endif %}
