{% if settings.pagination == 'infinite' %}
	{% paginate by 12 %}
{% else %}
	{% paginate by 48 %}
{% endif %}

{% if params.eora_model_feed == '1' %}
    {% include 'snipplets/product/product-variant-feed.tpl' %}
{% elseif params.eora_preorder == '1' and params.be_feed != '4' and params.oe_feed != '4' and params.campaign10_feed != '1' and params.marcela_feed != '1' %}
    {% include 'snipplets/pre-venda.tpl' %}
{% elseif params.be_feed != '4' and params.oe_feed != '4' and params.campaign10_feed != '1' and params.marcela_feed != '1' %}
{% embed "snipplets/page-header.tpl" with { breadcrumbs: false, container_fluid: true } %}
	{% block page_header_text %}
		{% if products %}
			{{ 'Resultados de búsqueda' | translate }}
		{% else %}
			{{ "No encontramos nada para" | translate }}<span class="ml-2">"{{ query }}"</span>
		{% endif %}
	{% endblock page_header_text %}
{% endembed %}

<section class="category-body overflow-none">
	<div class="container-fluid mb-5">
		{% if products %}
			<h2 class="font-body font-family-body mb-4 pb-2 font-weight-normal">
				{{ "Mostrando los resultados para" | translate }}<span class="ml-2 font-weight-bold">"{{ query }}"</span>
			</h2>
			<div class="js-product-table row row-grid">
				{% include 'snipplets/product_grid.tpl' %}
			</div>

			{% if settings.pagination == 'infinite' %}
				{% set pagination_type_val = true %}
			{% else %}
				{% set pagination_type_val = false %}
			{% endif %}
			{% include "snipplets/grid/pagination.tpl" with {infinite_scroll: pagination_type_val} %}
		{% else %}
			<div class="my-4">
				{{ "Escribilo de otra forma y volvé a intentar." | translate }}
			</div>
		{% endif %}
	</div>
</section>
{% endif %}

{% include 'snipplets/bolsas-eora/search-feed.tpl' %}
{% include 'snipplets/oculos-eora/search-feed.tpl' %}

{% if params.campaign10_feed == '1' %}
    {% set campaign10_match = false %}
    {% for model in settings.campaign_page_10_models | default(settings.campaign_page_10_catalog_models) | slice(0, 2) %}
        {% if query == '"' ~ (model.link | trim) ~ '"' %}{% set campaign10_match = true %}{% endif %}
    {% endfor %}
    {% if campaign10_match %}
    <template data-bs-category-feed data-last="{{ not products or pages.is_last ? '1' : '0' }}" data-next="{{ pages.next | escape }}">
        {% for product in products %}
            {% include 'snipplets/bolsas-eora/product-card.tpl' with {be_product_image_limit: 3, be_product_variants_enabled: true, be_product_high_quality: true} %}
        {% endfor %}
    </template>
    {% endif %}
{% endif %}

{# Filtros visuais da Marcela usam as tags configuradas, independentemente da categoria de Todos. #}
{% if params.marcela_feed == '1' %}
    {% set marcela_tag_match = false %}
    {% for i in 1..15 %}
        {% set mf_prefix = 'marcela_category_' ~ i %}
        {% set mf_tag = attribute(settings, mf_prefix ~ '_tag') | default('') | trim %}
        {% if attribute(settings, mf_prefix ~ '_enabled') and mf_tag and query == '"' ~ mf_tag ~ '"' %}{% set marcela_tag_match = true %}{% endif %}
    {% endfor %}
    {% if marcela_tag_match %}
        {% include 'snipplets/best-sellers/category-feed.tpl' with {params: {bs_category_feed: '1'}} %}
    {% endif %}
{% endif %}
