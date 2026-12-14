{#/*============================================================================
    #Specific store JS functions: product variants, cart, shipping, etc
==============================================================================*/#}

{#/*============================================================================

	Table of Contents

	#Lazy load
	#Notifications and tooltips
	#Modals
	#Cards
    #dropdown
	#Accordions
	#Transitions
	#Header and nav
		// Header
		// Nav
        // Mobile toggle search
	#Sliders
		// Home slider
		// Products slider
		// Main categories
		// Brands slider
		// Product related
		// Banner services slider
	#Social
		// Youtube video
	#Product grid
		// Secondary image on mouseover
		// Fixed category controls
		// Filters
		// Infinite scroll
		// Quickshop
	#Product detail functions
		// Installments
		// Change Variant
		// Submit to contact form
		// Product labels on variant change
		// Color and size variants change
		// Custom mobile variants change
		// Submit to contact
		// Product slider
        // banners_experiencia_eora
		// Pinterest sharing
		// Add to cart
		// Product quantity
        // product Youtube video
        // product description
        // product card description
	#Cart
		// Toggle cart 
		// Add to cart
		// Cart quantitiy changes
		// Empty cart alert
	#Shipping calculator
		// Select and save shipping function
		// Calculate shipping function
		// Calculate shipping by submit
		// Shipping and branch click
		// Select shipping first option on results
		// Toggle more shipping options
		// Calculate shipping on page load
		// Shipping provinces
		// Change store country
	#Forms
	#Footer
	#Empty placeholders

==============================================================================*/#}

// Move to our_content
window.urls = {
    "shippingUrl": "{{ store.shipping_calculator_url | escape('js') }}"
}

{#/*============================================================================
    #Lazy load
==============================================================================*/ #}

document.addEventListener('lazybeforeunveil', function(e){
    if ((e.target.parentElement) && (e.target.nextElementSibling)) {
        var parent = e.target.parentElement;
        var sibling = e.target.nextElementSibling;
        if (sibling.classList.contains('js-lazy-loading-preloader')) {
            sibling.style.display = 'none';
            parent.style.display = 'block';
        }
    }
});


window.lazySizesConfig = window.lazySizesConfig || {};
lazySizesConfig.hFac = 0.4;


DOMContentLoaded.addEventOrExecute(() => {

	{#/*============================================================================
	  #Notifications and tooltips
	==============================================================================*/ #}

    {# /* // Close notification and tooltip */ #}

    jQueryNuvem(".js-notification-close, .js-tooltip-close").on( "click", function(e) {
        e.preventDefault();
        jQueryNuvem(e.currentTarget).closest(".js-notification, .js-tooltip").hide();
    });

    {# /* // Open tooltip */ #}

    jQueryNuvem(document).on("click", ".js-tooltip-open", function(e) {
        e.preventDefault();
        jQueryNuvem(this).next(".js-tooltip").show();
    });

    {# Notifications variables #}

    var $notification_status_page = jQueryNuvem(".js-notification-status-page");
    var $fixed_bottom_button = jQueryNuvem(".js-btn-fixed-bottom");
    var head_height = jQueryNuvem(".js-head-main").height();
    
	{# /* // Follow order status notification */ #}
    
    if ($notification_status_page.length > 0){
        if (LS.shouldShowOrderStatusNotification($notification_status_page.data('url'))){

            $notification_status_page.css("top" , head_height + 15 + "px");
            $notification_status_page.show();
        };
        jQueryNuvem(".js-notification-status-page-close").on( "click", function(e) {
            e.preventDefault();
            LS.dontShowOrderStatusNotificationAgain($notification_status_page.data('url'));
        });
    }

    {# /* // Cart notification: Dismiss notification */ #}

    const totalEl = document.querySelector('.cart-total-price.subtotal-price');
    if (totalEl) {
        totalEl.textContent = totalEl.textContent.replace(/^Subtotal:\s*/i, '');
        const observerTotalCart = new MutationObserver(() => {
            if (totalEl.textContent.indexOf('Subtotal:') !== -1) {
                totalEl.textContent = totalEl.textContent.replace(/^Subtotal:\s*/i, '');
            }
        });
        observerTotalCart.observe(totalEl, { characterData: true, childList: true, subtree: true });
    }

    jQueryNuvem(".js-cart-notification-close").on("click", function(){
        jQueryNuvem(".js-alert-added-to-cart").removeClass("notification-visible").addClass("notification-hidden");
        setTimeout(function(){
            jQueryNuvem('.js-cart-notification-item-img').attr('src', '');
            jQueryNuvem(".js-alert-added-to-cart").hide();
        },2000);
    });

    {% if not settings.head_fix_desktop %}

        {# /* // Add to cart notification on non fixed header */ #}
        if (window.innerWidth > 768) {
            var adBarHeight = jQueryNuvem(".js-adbar").outerHeight();
            var logoBarHeight = jQueryNuvem(".js-nav-logo-bar").outerHeight();
            var fixedNotificationPosition = adBarHeight + logoBarHeight + 20; 
            var $addedToCartNotification = jQueryNuvem(".js-alert-added-to-cart");

            $addedToCartNotification.css("top", fixedNotificationPosition.toString() + 'px').css("marginTop", "-1px");

            !function () {
                window.addEventListener("scroll", function (e) {
                    if (window.pageYOffset == 0) {
                        $addedToCartNotification.css("top" , fixedNotificationPosition.toString() + 'px');
                    } else {
                        $addedToCartNotification.css("top" , "30px");
                    }
                });
            }();
        }

    {% endif %}

    {% if not params.preview %}

        {# /* // Cookie banner notification */ #}

        restoreNotifications = function(){

            // Whatsapp button position
            $fixed_bottom_button.css("marginBottom", "0");

        };

        if (!window.cookieNotificationService.isAcknowledged()) {
            jQueryNuvem(".js-notification-cookie-banner").show();

            const cookieBannerHeight = jQueryNuvem(".js-notification-cookie-banner").outerHeight();
            
            if (window.innerWidth < 768) {
                
                {# Whatsapp button position #}

                $fixed_bottom_button.css("marginBottom", cookieBannerHeight + 10 + "px");
            }

        }

        jQueryNuvem(".js-acknowledge-cookies").on( "click", function(e) {
            window.cookieNotificationService.acknowledge();
            restoreNotifications();
        });

    {% endif %}

    {#/*============================================================================
      #Modals
    ==============================================================================*/ #}

    {% if settings.quick_shop %}

        restoreQuickshopForm = function(){

            {# Restore form to item when quickshop closes #}

            {# Clean quickshop modal #}

            jQueryNuvem("#quickshop-modal .js-item-product").removeClass("js-swiper-slide-visible js-item-slide");
            jQueryNuvem("#quickshop-modal .js-quickshop-container").attr( { 'data-variants' : '' , 'data-quickshop-id': '' } );
            jQueryNuvem("#quickshop-modal .js-item-product").attr('data-product-id', '');

            {# Wait for modal to become invisible before removing form #}
            
            setTimeout(function(){
                var $quickshop_form = jQueryNuvem("#quickshop-form").find('.js-product-form');
                var $item_form_container = jQueryNuvem(".js-quickshop-opened").find(".js-item-variants");
                
                $quickshop_form.detach().appendTo($item_form_container);
                jQueryNuvem(".js-quickshop-opened").removeClass("js-quickshop-opened");
                jQueryNuvem("#quickshop-modal .js-quickshop-img").attr('srcset', '');
                jQueryNuvem("#quickshop-form").removeAttr("style");
            },350);

        };

    {% endif %}

    {# Reset al open searches when closing a modal #}

    resetSearchBox = function(){

        {# Reset al open searches when closing a modal #}
        
        jQueryNuvem(".js-search-input").val("");
        jQueryNuvem(".js-search-form-suggestions").hide();

        const empty_search = jQueryNuvem(".js-empty-search");
        const empty_submit = jQueryNuvem(".js-search-input-submit");

        empty_search.fadeOut(100);
        empty_submit.fadeIn(100);

    };

    {# Full screen mobile modals back events #}

    if (window.innerWidth < 768) {

        {# Clean url hash function #}

        cleanURLHash = function(){
            const uri = window.location.toString();
            const clean_uri = uri.substring(0, uri.indexOf("#"));
            window.history.replaceState({}, document.title, clean_uri);
        };

        {# Go back 1 step on browser history #}

        goBackBrowser = function(){
            cleanURLHash();
            history.back();
        };

        {# Clean url hash on page load: All modals should be closed on load #}

        if(window.location.href.indexOf("modal-fullscreen") > -1) {
            cleanURLHash();
        }

        {# Open full screen modal and url hash #}

        jQueryNuvem(document).on("click", ".js-fullscreen-modal-open", function(e) {
            e.preventDefault();
            var modal_url_hash = jQueryNuvem(this).data("modalUrl");
            window.location.hash = modal_url_hash;
        });

        {# Close full screen modal: Remove url hash #}

        jQueryNuvem(document).on("click", ".js-fullscreen-modal-close", function(e) {
            e.preventDefault();
            goBackBrowser();
        });

        {# Hide panels or modals on browser backbutton #}

        window.onhashchange = function() {
            if(window.location.href.indexOf("modal-fullscreen") <= -1) {

                {# Close opened modal #}

                if(jQueryNuvem(".js-fullscreen-modal").hasClass("modal-show")){

                    {# Remove body lock only if a single modal is visible on screen #}

                    if(jQueryNuvem(".js-modal.modal-show").length == 1){
                        jQueryNuvem("body").removeClass("overflow-none");
                    }
                    var $opened_modal = jQueryNuvem(".js-fullscreen-modal.modal-show");
                    var $opened_modal_overlay = $opened_modal.prev();

                    $opened_modal.removeClass("modal-show");
                    setTimeout(() => $opened_modal.hide(), 500);
                    $opened_modal_overlay.fadeOut(500);

                    {# Reset al open searches when closing a modal #}
        
                    resetSearchBox();

                    {% if settings.quick_shop %}
                        restoreQuickshopForm();
                    {% endif %}

                }
            }
        }

    }

    function scheduleModalHide($modal) {
        var node = $modal[0];
        if (!node) return;
        clearTimeout(node.eoraHideTimer);
        node.eoraHideTimer = setTimeout(function () {
            node.eoraHideTimer = null;
            if (!$modal.hasClass("modal-show")) $modal.hide();
        }, 500);
    }

    modalOpen = function(modal_id){
        var $overlay_id = jQueryNuvem('.js-modal-overlay[data-modal-id="' + modal_id + '"]');

        if (jQueryNuvem(modal_id).hasClass("modal-show")) {
            {# If modal is already opened, close it #}
            if(jQueryNuvem(".js-modal.modal-show").length == 1){
                jQueryNuvem("body").removeClass("overflow-none");
            }
            let modal = jQueryNuvem(modal_id).removeClass("modal-show");
            scheduleModalHide(modal);
        } else {

            {# Lock body scroll if there is no modal visible on screen #}
            
            if(!jQueryNuvem(".js-modal.modal-show").length){
                {# CLS fix: compensate scrollbar width before hiding overflow to prevent content jump #}
                var _scrollbarW = window.innerWidth - document.documentElement.clientWidth;
                if (_scrollbarW > 0) { document.body.style.paddingRight = _scrollbarW + 'px'; }
                jQueryNuvem("body").addClass("overflow-none move-right");
            }

            jQueryNuvem(modal_id).detach().appendTo("body");
            var $opening_modal = jQueryNuvem(modal_id).show();
            if ($opening_modal[0]) {
                clearTimeout($opening_modal[0].eoraHideTimer);
                // Establish the closed frame so the mobile reveal can reverse smoothly.
                if (modal_id === "#nav-hamburger") $opening_modal[0].getBoundingClientRect();
            }
            $opening_modal.addClass("modal-show");
            
            {# Show overlay for all modals or tab modals only in desktop #}
            if (((jQueryNuvem(modal_id).hasClass("js-modal-overlay-md")) && (window.innerWidth > 768)) || (!jQueryNuvem(modal_id).hasClass("js-modal-overlay-md"))) {
                $overlay_id.fadeIn(400);
                $overlay_id.detach().insertBefore(modal_id);
            }
        } 
    }

    jQueryNuvem(document).on("click", ".js-modal-open", function(e) {
        e.preventDefault(); 
        var modal_id = jQueryNuvem(this).data('toggle');
        modalOpen(modal_id);   
    });

    jQueryNuvem(document).on("click", ".js-modal-close", function(e) {
        e.preventDefault();

        {# Remove body lock only if a single modal is visible on screen #}

        if(jQueryNuvem(".js-modal.modal-show").length == 1){
            jQueryNuvem("body").removeClass("overflow-none");
            {# CLS fix: restore padding-right compensation after scrollbar returns #}
            document.body.style.paddingRight = '';
        }
        var $modal = jQueryNuvem(this).closest(".js-modal");
        var modal_id = $modal.attr('id');
        var $overlay_id = jQueryNuvem('.js-modal-overlay[data-modal-id="#' + modal_id + '"]');
        $modal.removeClass("modal-show");
        scheduleModalHide($modal);
        $overlay_id.fadeOut(500);
        
        {# Close full screen modal: Remove url hash #}

        if ((window.innerWidth < 768) && (jQueryNuvem(this).hasClass(".js-fullscreen-modal-close"))) {
            goBackBrowser();
        }

        {# Reset al open searches when closing a modal #}

        resetSearchBox();

        {% if settings.quick_shop %}
            restoreQuickshopForm();
        {% endif %}

    });

    jQueryNuvem(document).on("click", ".js-modal-overlay", function(e) {
        e.preventDefault();

        {# Remove body lock only if a single modal is visible on screen #}

        if(jQueryNuvem(".js-modal.modal-show").length == 1){
            jQueryNuvem("body").removeClass("overflow-none");
            {# CLS fix: restore padding-right compensation after scrollbar returns #}
            document.body.style.paddingRight = '';
        }

        var modal_id = jQueryNuvem(this).data('modalId');
        let modal = jQueryNuvem(modal_id).removeClass("modal-show");
        scheduleModalHide(modal);
        jQueryNuvem(this).fadeOut(500);

        {# Reset al open searches when closing a modal #}
        
        resetSearchBox();

        {% if settings.quick_shop %}
            restoreQuickshopForm();
        {% endif %}

    });

    {% if template == 'home' and settings.home_promotional_popup %}

        {# /* // Home popup and newsletter popup */ #}

        jQueryNuvem('#news-popup-form').on("submit", function () {
            jQueryNuvem(".js-news-spinner").show();
            jQueryNuvem(".js-news-popup-submit").prop("disabled", true);
        });

        LS.newsletter('#news-popup-form-container', '#home-modal', '{{ store.contact_url | escape('js') }}', function (response) {
            jQueryNuvem(".js-news-spinner").hide();
            jQueryNuvem(".js-news-popup-submit").show();
            var selector_to_use = response.success ? '.js-news-popup-success' : '.js-news-popup-failed';
            let newPopupAlert = jQueryNuvem(this).find(selector_to_use).fadeIn(100);
            setTimeout(() => newPopupAlert.fadeOut(500), 4000);
            if (response.success) { // Used response.success directly for reliability
                 // Unlock wishlist if success
                 if (typeof window.unlockWishlist === 'function') {
                     window.unlockWishlist();
                 }

                setTimeout(function () {
                    jQueryNuvem('[data-modal-id="#home-modal"]').fadeOut(500);
                    let homeModal = jQueryNuvem("#home-modal").removeClass("modal-show");
                    setTimeout(() => homeModal.hide(), 500);
                }, 2500);
            }
            jQueryNuvem(".js-news-popup-submit").prop("disabled", false);
        });

        var callback_show = function(){
            {% if store.whatsapp %}
                jQueryNuvem('.js-btn-fixed-bottom').fadeOut(500);
            {% endif %}
            jQueryNuvem("#home-modal").detach().appendTo("body").show().addClass("modal-show");
        }
        var callback_hide = function(){
            let homeModal = jQueryNuvem("#home-modal").removeClass("modal-show");
            setTimeout(() => homeModal.hide(), 500);
        }

        {% if store.whatsapp %}
            jQueryNuvem("#home-modal .js-modal-close").on("click", function (e) {
                e.preventDefault();
                jQueryNuvem('.js-btn-fixed-bottom').fadeIn(500);
            });
        {% endif %}

        LS.homePopup({
            selector: "#home-modal",
            mobile_max_pixels: 0,
            timeout: 10000
        }, callback_hide, callback_show);

    {% endif %}

    {#/*============================================================================
      #Cards
    ==============================================================================*/ #}
    jQueryNuvem(document).on("click", ".js-card-collapse-toggle", function(e) {
        e.preventDefault();
        var parent = jQueryNuvem(this).closest(".js-card-collapse");
        parent.find(".js-card-collapse-icon").toggle();
        parent.toggleClass('active');
    });
    {#/*============================================================================
     #dropdown
    ==============================================================================*/ #}
        document.addEventListener("click", function (e) {
            const toggle = e.target.closest(".dropdown-toggle");
            if (!toggle) return;

            const content = toggle.nextElementSibling;
            toggle.classList.toggle("active");
            content.classList.toggle("open");
        });
    {#/*============================================================================
      #Transitions
    ==============================================================================*/ #}

    const inViewport = (entries, observer) => {
      entries.forEach(entry => {
        if (entry.isIntersecting && !entry.target.observed) {
          entry.target.classList.add("is-inViewport");
          entry.target.observed = true;
        }
      });
    };

    // All transitions share the same viewport observer and callback.
    const ELs_inViewport = document.querySelectorAll('[data-transition]');
    const transitionObserver = ELs_inViewport.length ? new IntersectionObserver(inViewport) : null;
    ELs_inViewport.forEach(EL => {
      EL.observed = false; // Initialize the observed flag for each element
      transitionObserver.observe(EL);
    });

    applyMarqueeAnimation = function(marqueeSelector, textSelector, textDirection){

        {# Reference speed values #}

        var defaultDelay = 5;
        var defaultWidth = 300;

        {# New speed values based on dynamic content #}
        var animatedWidth = jQueryNuvem(textSelector).first(el => el.offsetWidth);
        var newDelay = defaultDelay*(animatedWidth/defaultWidth)*1.5;

        if((window.innerWidth > 768) && (newDelay < 60)){

            {# If content is too short, set a minimum speed #}
            var newDelay = newDelay + 20;
        }

        var animationDirection = textDirection === 'reverse' ? "reverse" : "normal";

        jQueryNuvem(marqueeSelector).css("animation", "marquee " + newDelay + "s linear infinite " + animationDirection);
    };

    {% if template == 'home' and (settings.welcome_animate or settings.announcement_animate or settings.institutional_animate or (settings.brands and settings.brands is not empty and settings.brands_format == 'animate') or (settings.main_categories and settings.slider_categories and settings.slider_categories is not empty and settings.main_categories_format == 'animate'))  %}

        {# /* // Animated welcome message */ #}

        jQueryNuvem('.js-home-message-animated').each(function(el) {
            var textContainer = jQueryNuvem(el).find(".js-home-message-text-container");
            applyMarqueeAnimation(el , textContainer);
        });

        jQueryNuvem('.js-home-message-animated-reverse').each(function(el) {
            var textReverseContainer = jQueryNuvem(el).find(".js-home-message-text-container-reverse");
            applyMarqueeAnimation(el, textReverseContainer, "reverse");
        });

    {% endif %}

	{#/*============================================================================
      #Header and nav
    ==============================================================================*/ #}

    {# /* // Adbar slider */ #}

    {% set adbarMessage01 = settings.ad_bar_01_text %}
    {% set adbarMessage02 = settings.ad_bar_02_text %}
    {% set adbarMessage03 = settings.ad_bar_03_text %}
    {% set adbarMultipleMessages = (adbarMessage01 and adbarMessage02) or (adbarMessage01 and adbarMessage03) or (adbarMessage02 and adbarMessage03) %}
    {% set adbarMessages = adbarMessage01 or adbarMessage02 or adbarMessage03 %}
    {% set hasAdbar = settings.ad_bar and adbarMessages %}

    {% if settings.ad_bar %}

        {% if settings.ad_bar_animate %}

            {# /* // Animated adbar */ #}

            applyMarqueeAnimation(".js-adbar-animated" , ".js-adbar-text-container");

        {% elseif adbarMultipleMessages %}

            createSwiper('.js-swiper-adbar', {
                loop: true,
                slidesPerView: 1,
                navigation: {
                    nextEl: '.js-swiper-adbar-next',
                    prevEl: '.js-swiper-adbar-prev',
                },
            });

        {% endif %}

    {% endif %}

    {# /* // Nav */ #}


    {# Transparent head #}

    var $category_controls = jQueryNuvem(".js-category-controls");

    {% if settings.head_transparent and ((template == 'home' and settings.head_transparent_type == 'slider_and_video') or settings.head_transparent_type == 'all') %}
        var fixedNavTransparent = jQueryNuvem(".js-head-mutator");

        {# Components validations #}

        {% set has_main_slider = settings.slider and settings.slider is not empty %}
        {% set has_mobile_slider = settings.toggle_slider_mobile and settings.slider_mobile and settings.slider_mobile is not empty %}
        {% set has_slider = has_main_slider or has_mobile_slider %}
        {% set has_slider_above_the_fold = settings.home_order_position_1 == 'slider' and has_slider %}

        {% set has_video = settings.video_embed %}
        {% set has_video_above_the_fold = settings.home_order_position_1 == 'video' and has_video %}

        {# Remove transparent header when stop swiping #}

        {% set remove_header_transparent_on_scroll_stop = settings.head_transparent and settings.head_transparent_type == 'all' %}

        {% if remove_header_transparent_on_scroll_stop %}

            function updateMobileHeaderTransparency() {
                var isMobile = window.innerWidth < 768;
                if (!isMobile) {
                    fixedNavTransparent.removeClass('eora-header-solid').addClass('head-transparent');
                    return;
                }
                var solid = window.scrollY > fixedNavTransparent.height();
                {% if template == 'home' and (has_video_above_the_fold or has_slider_above_the_fold) %}
                    var headerElement = document.querySelector('.js-head-mutator');
                    var heroSections = document.querySelectorAll('{% if has_slider_above_the_fold %}.js-home-main-slider-visibility, .js-home-mobile-slider-visibility{% else %}.js-section-video{% endif %}');
                    for (var i = 0; i < heroSections.length; i++) {
                        var heroBounds = heroSections[i].getBoundingClientRect();
                        if (heroBounds.height > 0 && heroBounds.width > 0 && headerElement) {
                            solid = heroBounds.bottom <= headerElement.getBoundingClientRect().bottom;
                            break;
                        }
                    }
                {% endif %}
                if (solid) {
                    fixedNavTransparent.addClass('eora-header-solid').removeClass('head-transparent');
                    $category_controls.removeClass('category-controls-transparent');
                } else {
                    fixedNavTransparent.removeClass('eora-header-solid').addClass('head-transparent');
                    $category_controls.addClass('category-controls-transparent');
                }
            }
            // Keep titles behind an opaque bar while moving in either direction.
            updateMobileHeaderTransparency();
            window.addEventListener('scroll', updateMobileHeaderTransparency, {passive: true});
            window.addEventListener('resize', updateMobileHeaderTransparency);
            window.addEventListener('pageshow', updateMobileHeaderTransparency);

        {% endif %}

        {% set toggle_header_transparent_on_hover = settings.head_fix_desktop and settings.head_transparent and settings.head_transparent_type == 'all' %}

        {% if toggle_header_transparent_on_hover %}

            {# Change header transparent for mouseover on not related elements #}

            if (window.innerWidth > 767) {
                jQueryNuvem(document).on("mouseover", ".js-head-mutator", function(e) {
                    jQueryNuvem(".js-category-controls-transparent-md.is-sticky").addClass("hover");
                }).on("mouseout", ".js-head-mutator", function(e) {
                    jQueryNuvem(".js-category-controls-transparent-md.is-sticky").removeClass("hover");
                });

                jQueryNuvem(document).on("mouseover", ".js-category-controls-transparent-md.is-sticky", function(e) {
                    jQueryNuvem(".js-head-mutator").addClass("hover");
                }).on("mouseout", ".js-category-controls-transparent-md.is-sticky", function(e) {
                    jQueryNuvem(".js-head-mutator").removeClass("hover");
                });
            }

        {% endif %}
    {% endif %}

    {# Nav subitems hamburger #}

    jQueryNuvem(".js-toggle-menu-panel").click(function (e) {
        e.preventDefault();
        jQueryNuvem(this).next(".js-menu-panel").show().addClass("nav-list-panel-show");
    });

    jQueryNuvem(".js-toggle-menu-back").click(function (e) {
        e.preventDefault();
        var $panel_to_change = jQueryNuvem(this).closest(".js-menu-panel");
        $panel_to_change.removeClass("nav-list-panel-show");
         setTimeout(function(){
            $panel_to_change.hide();
        },600);
    });

    closeHamburgerSubpanels = function() {
        jQueryNuvem("#nav-hamburger").addClass("modal-transition-fast");
        jQueryNuvem(".js-menu-panel").removeClass("nav-list-panel-show");
        
         setTimeout(function(){
            jQueryNuvem(".js-menu-panel").hide();
            jQueryNuvem("#nav-hamburger").removeClass("modal-transition-fast");
        },1000);
    };

    jQueryNuvem(".js-toggle-menu-close, .js-modal-overlay[data-modal-id='#nav-hamburger'").click(function () {
        closeHamburgerSubpanels();
    });

    {# Nav subitems desktop #}

    var win_height = window.innerHeight;
    const logoContainer = jQueryNuvem('.js-logo-container');

    jQueryNuvem(".js-desktop-dropdown").css('maxHeight', (win_height - head_height - 50).toString() + 'px');

    jQueryNuvem(".js-item-subitems-desktop").on("mouseenter", function (e) {
        jQueryNuvem(e.currentTarget).addClass("active");
    }).on("mouseleave", function(e) {
        jQueryNuvem(e.currentTarget).removeClass("active");
    });

    jQueryNuvem(".js-nav-main-item").on("mouseenter", function (e) {
        jQueryNuvem('.js-nav-desktop-list').children(".selected").removeClass("selected");
        jQueryNuvem(e.currentTarget).addClass("selected");
    }).on("mouseleave", function(e) {
        const self = jQueryNuvem(this);
        setTimeout(function(){
            self.removeClass("selected");
        },500);
    });

    jQueryNuvem(".js-nav-desktop-list-arrow").on("mouseenter", function (e) {
        jQueryNuvem('.js-desktop-nav-item').removeClass("selected");
    });

    function navDesktopScroll() {
        {% set logo_desktop_left = settings.logo_position_desktop == 'left' and not (settings.search_big_desktop and settings.hamburger_desktop) %}

        const menuContainer = jQueryNuvem('.js-nav-desktop-list').width();
        const logoColWidth = jQueryNuvem('.js-logo-container').width();
        let utilityColWidth = 0;
        
        jQueryNuvem('.js-utility-col').each(function() {
            utilityColWidth += jQueryNuvem(this).width();
        });

        const totalColsWidth = logoColWidth + utilityColWidth;

        {% if logo_desktop_left %}
            // const menuColWidth = menuContainer - totalColsWidth - 30; 
            // Previous variable reuse logic seemed flawed or specific context dependent.
            // Using logic as per original but safer.
            // Actually, keep original logic variable but use proper width methods.
        {% endif %}

        let menuItems = 0;

        jQueryNuvem('.js-nav-desktop-list > .js-desktop-nav-item').each(function() {
            menuItems += jQueryNuvem(this).outerWidth(true);
        });

        if (menuContainer < menuItems) {
            jQueryNuvem('.js-nav-desktop-list').addClass('nav-desktop-with-scroll');
            jQueryNuvem('.js-nav-desktop-list-arrow').show();
            {% if logo_desktop_left %}
                // jQueryNuvem(".js-desktop-nav-col").css("width" , menuColWidth.toString() + 'px');
            {% endif %}
        } else {
             jQueryNuvem('.js-nav-desktop-list').removeClass('nav-desktop-with-scroll');
             jQueryNuvem('.js-nav-desktop-list-arrow').hide();
             jQueryNuvem('.js-nav-desktop-list-arrow').addClass('disable'); // Ensure disable state reset
        }
    }

    navDesktopScroll();

    jQueryNuvem(window).on('resize', function(){
        navDesktopScroll();
    });

    setTimeout(function(){
        jQueryNuvem(".js-desktop-nav-col, .js-utility-col").css("visibility", "visible").css("height", "auto");
    },200);

    {# Show nav row once columns layout are ready #}

    jQueryNuvem(".js-menu-and-banners-row").css("visibility" , "visible").css("height" , "auto").css("overflow" , "initial");

    jQueryNuvem('.js-nav-desktop-list-arrow-right').on("click", function() {
        var posL = jQueryNuvem('.js-nav-desktop-list').prop("scrollLeft") + 400;
        jQueryNuvem('.js-nav-desktop-list').each((el) => el.scroll({ left: posL, behavior: 'smooth' }));
    });
    jQueryNuvem('.js-nav-desktop-list-arrow-left').on("click", function() {
        var posR = jQueryNuvem('.js-nav-desktop-list').prop("scrollLeft") - 400;
        jQueryNuvem('.js-nav-desktop-list').each((el) => el.scroll({ left: posR, behavior: 'smooth' }));
    });

    {# Expandable search #}

    {% if not settings.search_big_desktop %}
        jQueryNuvem(".js-search-button").on("click", function (e) {
            var searchBox = jQueryNuvem(".js-search-utility").find(".js-search-form");
            searchBox.addClass("expanded");
        });
    {% endif%}

    {# Mobile toggle search #}

    {# {% if settings.search_toggle_mobile %} #}
        jQueryNuvem(".js-toggle-search-button").on("click", function (e) {
            jQueryNuvem(".js-toggle-search-mobile").removeClass("d-none");
            jQueryNuvem(".js-toggle-search-button").addClass("d-none");
            jQueryNuvem(".js-close-search-mobile").removeClass("d-none");
        });

        jQueryNuvem(".js-close-search-mobile").on("click", function (e) {
            jQueryNuvem(".js-toggle-search-mobile").addClass("d-none");
            jQueryNuvem(".js-toggle-search-button").removeClass("d-none");
            jQueryNuvem(".js-close-search-mobile").addClass("d-none");
        });
    {# {% endif %} #}

    {# Avoid megamenu dropdown flickering when mouse leave #}

    jQueryNuvem(".js-desktop-dropdown").on("mouseleave", function (e) {
        const self = jQueryNuvem(this);
        self.css("pointer-events" , "none");
        setTimeout(function(){
            self.css("pointer-events" , "initial");
        },1000);
    });

    {# Focus search #}

    const search_input = jQueryNuvem(".js-search-input");

    jQueryNuvem(".js-search-button").on("click", function (e) {
        setTimeout(function(){
            search_input.val('').each(el => el.focus());
        },10);
    });

    {# /* // Header */ #}

        {# Fixed nav #}

        {# /* // Nav offset */ #}

        function applyOffset(selector){

            // Get nav height on load
            setTimeout(function(){
                var $head = jQueryNuvem(".js-head-main");
                var is_fixed_desktop = (window.innerWidth > 768) && ($head.hasClass("position-fixed-xl") || $head.css("position") === "fixed");
                var is_fixed_mobile = (window.innerWidth <= 768);

                if (is_fixed_desktop || is_fixed_mobile) {
                    var head_height = $head.outerHeight();
                    jQueryNuvem(selector).css("paddingTop", head_height.toString() - 1 + 'px');
                } else {
                    jQueryNuvem(selector).css("paddingTop", "0px");
                }
            }, 250);

            // Apply offset nav height on resize
            window.addEventListener("resize", function() {

                var $head = jQueryNuvem(".js-head-main");
                var is_fixed_desktop = (window.innerWidth > 768) && ($head.hasClass("position-fixed-xl") || $head.css("position") === "fixed");
                var is_fixed_mobile = (window.innerWidth <= 768);

                if (is_fixed_desktop || is_fixed_mobile) {
                    var head_height = $head.outerHeight();
                    jQueryNuvem(selector).css("paddingTop", head_height.toString() + 'px');
                } else {
                    jQueryNuvem(selector).css("paddingTop", "0px");
                }
            });
        }

    {% set has_only_mobile_with_fixed_nav =  not settings.head_fix_desktop %}

    {% if has_only_mobile_with_fixed_nav %}
        if (window.innerWidth < 768) {
    {% endif %}

        {% set show_transparent_header_above_the_fold = settings.head_transparent and template == 'home' and (has_slider_above_the_fold or has_video_above_the_fold) %}
        {# {% if not show_transparent_header_above_the_fold %}
            applyOffset(".js-head-offset");
        {% endif %} #}

        {# Show and hide mobile nav on scroll #}

        var headerScrollTimer = null;
        var lastScrollTop = 0;
        var delta = 30;
        var navbarHeight = jQueryNuvem(".js-head-main").outerHeight();
        var topbarHeight = jQueryNuvem(".js-adbar").outerHeight();

        window.addEventListener("scroll", function(){
            if (headerScrollTimer !== null) return;
            headerScrollTimer = window.setTimeout(function() {
                headerScrollTimer = null;
                hasScrolled();
            }, 250);
        }, {passive: true});

        function hasScrolled() {
            var st = window.pageYOffset;
            
            // Make sure they scroll more than delta
            if(Math.abs(lastScrollTop - st) <= delta)
                return;
            
            // If they scrolled down and are past the navbar, add class .compress.
            if (st > lastScrollTop && st > navbarHeight){
                jQueryNuvem(".js-head-main").addClass('compress').css('top', (- topbarHeight).toString() + 'px' );
                {% if template == 'category' %}
                    if (window.innerWidth < 768) {
                        setTimeout(function(){
                            if (typeof offsetCategories === 'function') offsetCategories();
                        },300);
                    }
                {% endif %}
            } else {
                // Scroll Up
                let documentHeight = Math.max(
                    document.body.scrollHeight,
                    document.body.offsetHeight,
                    document.documentElement.clientHeight,
                    document.documentElement.scrollHeight,
                    document.documentElement.offsetHeight
                );

                if(st + window.innerHeight < documentHeight) {
                    jQueryNuvem(".js-head-main").removeClass('compress').css('top', "0px" );
                    {% if template == 'category' %}
                        if (window.innerWidth < 768) {
                            setTimeout(function(){
                                if (typeof offsetCategories === 'function') offsetCategories();
                            },300);
                        }
                    {% endif %}
                }
            }

            lastScrollTop = st;
        }
        
    {% if has_only_mobile_with_fixed_nav %}
        }
    {% endif %} 


    {# /* // Lang select */ #}


    changeLang = function(element) {
        var selected_country_url = element.find("option").filter((el) => el.selected).attr("data-country-url");
        location.href = selected_country_url;
    };

    jQueryNuvem('.js-lang-select').on("change", function (e) {
        lang_select_option = jQueryNuvem(this);

        changeLang(lang_select_option);
    });

	{#/*============================================================================
	  #Sliders
	==============================================================================*/ #}

    {% set columns_desktop = settings.grid_columns_desktop %}
    {% set columns_mobile = settings.grid_columns_mobile %}
    var slidesPerViewDesktopVal = {% if columns_desktop == 4 %}4{% elseif columns_desktop == 3 %}3{% else %}2{% endif %};
    var slidesPerViewMobileVal = {% if columns_mobile == 1 %}1{% else %}2{% endif %};
    var itemSwiperSpaceBetween = 4;

    {# Hide arrow controls when swiper is not swipable #}

    hideSwiperControls = function(elemPrev, elemNext) {
        if((jQueryNuvem(elemPrev).hasClass("swiper-button-disabled") && jQueryNuvem(elemNext).hasClass("swiper-button-disabled"))){
            jQueryNuvem(elemPrev).remove();
            jQueryNuvem(elemNext).remove();
        }
    };

	{% if template == 'home' %}

		{# /* // Home slider */ #}


        var width = window.innerWidth;
        if (width > 767) {
            var slider_autoplay = {delay: 6000,};
        } else {
            var slider_autoplay = false;
        }

        window.homeSlider = {
            getAutoRotation: function() {
                return slider_autoplay;
            },
            updateSlides: function(slides) {
                homeSwiper.removeAllSlides();
                slides.forEach(function(aSlide, index){
                    homeSwiper.appendSlide(
                        '<div class="swiper-slide slide-container ' + aSlide.color + '">' +
                            (aSlide.link ? '<a href="' + aSlide.link + '">' : '' ) +
                                '<img src="' + aSlide.src + '" class="slider-image"/>' +
                                '<div class="swiper-text{% if settings.slider_align == 'center' %} swiper-text-centered{% elseif settings.slider_align == 'right' %} swiper-text-right{% endif %} swiper-text-' + aSlide.color + '">' +
                                    (aSlide.description || aSlide.title ? '<div class="mb-1 mb-md-2">' + (index + 1) + '/' + slides.length + '</div>' : '' ) +
                                    (aSlide.title ? '<div class="h1{% if settings.toggle_slider_mobile and settings.slider_mobile and settings.slider_mobile is not empty %}-huge{% endif %} h1-huge-md mb-2 mb-md-3">' + aSlide.title + '</div>' : '' ) +
                                    (aSlide.description ? '<p class="mb-2 mb-md-3">' + aSlide.description + '</p>' : '' ) +
                                    (aSlide.button && aSlide.link ? '<div class="btn btn-link d-inline-block mb-2 mb-md-3">' + aSlide.button + '</div>' : '' ) +
                                '</div>' +
                            (aSlide.link ? '</a>' : '' ) +
                        '</div>'
                    );
                });

                {% set has_mobile_slider = settings.toggle_slider_mobile and settings.slider_mobile and settings.slider_mobile is not empty %}

                if(!slides.length){
                    jQueryNuvem(".js-home-main-slider-container").addClass("hidden");
                    jQueryNuvem(".js-home-empty-slider-container").removeClass("hidden");
                    jQueryNuvem(".js-home-mobile-slider-visibility").removeClass("d-md-none");
                    {% if has_mobile_slider %}
                        jQueryNuvem(".js-home-main-slider-visibility").removeClass("d-none d-md-block");
                        homeMobileSwiper.update();
                    {% endif %}
                }else{
                    jQueryNuvem(".js-home-main-slider-container").removeClass("hidden");
                    jQueryNuvem(".js-home-empty-slider-container").addClass("hidden");
                    jQueryNuvem(".js-home-mobile-slider-visibility").addClass("d-md-none");
                    {% if has_mobile_slider %}
                        jQueryNuvem(".js-home-main-slider-visibility").addClass("d-none d-md-block");
                    {% endif %}
                }
            },
            changeAutoRotation: function(){

            },
        };

        var preloadImagesValue = false;
        var lazyValue = true;
        var loopValue = true;
        var paginationClickableValue = true;

        function arrowsColor() {
            if(jQueryNuvem(".js-home-slider").find('.swiper-slide-active').hasClass("swiper-light")){
                jQueryNuvem(".js-home-slider").addClass("swiper-arrows-light");
            } else {
                jQueryNuvem(".js-home-slider").removeClass("swiper-arrows-light");
            }
        }

        var homeSwiper = null;
        createSwiper(
            '.js-home-slider', {
                preloadImages: preloadImagesValue,
                lazy: lazyValue,
                {% if settings.slider | length > 1 %}
                    loop: loopValue,
                {% endif %}
                autoplay: {
                    delay: 6000,
                },
                navigation: {
                    nextEl: '.js-swiper-home-next',
                    prevEl: '.js-swiper-home-prev',
                },
                pagination: {
                    el: '.js-swiper-home-pagination',
                    clickable: true,
                },
                on: {
                  init: arrowsColor,
                  slideChangeTransitionEnd: arrowsColor,
                },
            },
            function(swiperInstance) {
                homeSwiper = swiperInstance;
            }
        );

        function arrowsMobileColor() {
            if(jQueryNuvem(".js-home-slider-mobile").find('.swiper-slide-active').hasClass("swiper-light")){
                jQueryNuvem(".js-home-slider-mobile").addClass("swiper-arrows-light");
            } else {
                jQueryNuvem(".js-home-slider-mobile").removeClass("swiper-arrows-light");
            }
        }

        var homeMobileSwiper = null;
        createSwiper(
            '.js-home-slider-mobile', {
                preloadImages: preloadImagesValue,
                lazy: lazyValue,
                {% if settings.slider_mobile | length > 1 %}
                    loop: loopValue,
                {% endif %}
                autoplay: slider_autoplay,
                navigation: {
                    nextEl: '.js-swiper-home-next-mobile',
                    prevEl: '.js-swiper-home-prev-mobile',
                },
                pagination: {
                    el: '.js-swiper-home-pagination-mobile',
                    clickable: true,
                },
                on: {
                  init: arrowsMobileColor,
                  slideChangeTransitionEnd: arrowsMobileColor,
                },
            },
            function(swiperInstance) {
                homeMobileSwiper = swiperInstance;
            }
        );

        {% if settings.slider | length == 1 %}
            jQueryNuvem('.js-swiper-home .swiper-wrapper').addClass( "disabled" );
            jQueryNuvem('.js-swiper-home-pagination, .js-swiper-home-prev, .js-swiper-home-next').remove();
        {% endif %}

        {% if settings.slider_mobile | length == 1 %}
            jQueryNuvem('.js-swiper-home-pagination-mobile, .js-swiper-home-prev-mobile, .js-swiper-home-next-mobile').remove();
        {% endif %}

        {# /* // Products slider */ #}

        {% set has_featured_products_slider = sections.best_sellers.products and (settings.featured_products_format_mobile == 'slider' or settings.featured_products_format_desktop == 'slider') and settings.best_sellers_style == false %}
        {% set has_new_products_slider = sections.favorites.products and (settings.new_products_format_mobile == 'slider' or settings.new_products_format_desktop == 'slider') %}

        {% set has_product_showcase = sections.showcase.products and (settings.showcase_products_format_mobile == 'slider' or settings.showcase_products_format_desktop == 'slider') %}
        {% set has_product_showcase_02 = sections.showcase_02.products and (settings.showcase_02_products_format_mobile == 'slider' or settings.showcase_02_products_format_desktop == 'slider') %}
        {% set has_product_showcase_03 = sections.showcase_03.products and (settings.showcase_03_products_format_mobile == 'slider' or settings.showcase_03_products_format_desktop == 'slider') %}

        {% set has_sale_products_slider = sections.picks_kings.products and (settings.sale_products_format_mobile == 'slider' or settings.sale_products_format_desktop == 'slider') %}

        {% if has_featured_products_slider or has_new_products_slider or has_sale_products_slider or has_product_showcase or has_product_showcase_02 or has_product_showcase_03 %}

            var lazyVal = true;
            var watchOverflowVal = true;
            var centerInsufficientSlidesVal = true;

            {% if has_featured_products_slider %}

                {% set featured_desktop_slider = settings.featured_products_format_desktop == 'slider' %}
                {% set featured_only_mobile_slider = settings.featured_products_format_mobile == 'slider' and settings.featured_products_format_desktop != 'slider' %}
                {% set featured_only_desktop_slider = settings.featured_products_format_desktop == 'slider' and settings.featured_products_format_mobile != 'slider' %}
                {% set featured_columns_desktop = settings.featured_products_desktop %}
                {% set featured_columns_mobile = settings.featured_products_mobile %}
                var slidesPerViewFeaturedDesktopVal = {% if featured_columns_desktop == 2 %}2{% elseif featured_columns_desktop == 3 %}3{% else %}4.2{% endif %};
                var slidesPerViewFeaturedMobileVal = {% if featured_columns_mobile == 1 %}1{% else %}2{% endif %};

                {% if featured_only_mobile_slider %}
                    if (window.innerWidth < 768) {
                {% elseif featured_only_desktop_slider %}
                    if (window.innerWidth > 768) {
                {% endif %}
                    window.swiperLoader('.js-swiper-featured', {
                        lazy: lazyVal,
                        watchOverflow: watchOverflowVal,
                        centerInsufficientSlides: centerInsufficientSlidesVal,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: itemSwiperSpaceBetween,
                    {% if sections.primary.products | length > 4 %}
                        loop: true,
                    {% endif %}
                        navigation: {
                            nextEl: '.js-swiper-featured-next',
                            prevEl: '.js-swiper-featured-prev',
                        },
                        pagination: {
                            el: '.js-swiper-featured-pagination',
                            clickable: true,
                        },
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-featured-prev", ".js-swiper-featured-next");
                            },
                        },
                        slidesPerView: 1.5,
                    {% if featured_desktop_slider %}
                        breakpoints: {
                            768: {
                                slidesPerView: slidesPerViewFeaturedDesktopVal,
                            }
                        }
                    {% endif %}
                    });
                {% if featured_only_mobile_slider or featured_only_desktop_slider %}
                    }
                {% endif %}

            {% endif %}

            {% if has_new_products_slider %}

                {% set new_desktop_slider = settings.new_products_format_desktop == 'slider' %}
                {% set new_only_mobile_slider = settings.new_products_format_mobile == 'slider' and settings.new_products_format_desktop != 'slider' %}
                {% set new_only_desktop_slider = settings.new_products_format_desktop == 'slider' and settings.new_products_format_mobile != 'slider' %}
                {% set new_columns_desktop = settings.new_products_desktop %}
                {% set new_columns_mobile = settings.new_products_mobile %}
                var slidesPerViewNewDesktopVal = {% if new_columns_desktop == 2 %}2{% elseif new_columns_desktop == 3 %}3{% else %}4.2{% endif %};
                var slidesPerViewNewMobileVal = {% if new_columns_mobile == 1 %}1{% else %}2{% endif %};

                {% if new_only_mobile_slider %}
                    if (window.innerWidth < 768) {
                {% elseif new_only_desktop_slider %}
                    if (window.innerWidth > 768) {
                {% endif %}
                    window.swiperLoader('.js-swiper-new', {
                        lazy: lazyVal,
                        watchOverflow: watchOverflowVal,
                        centerInsufficientSlides: centerInsufficientSlidesVal,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: itemSwiperSpaceBetween,
                    {% if sections.favorites.products | length > 4 %}
                        loop: true,
                    {% endif %}
                        navigation: {
                            nextEl: '.js-swiper-new-next',
                            prevEl: '.js-swiper-new-prev',
                        },
                        pagination: {
                            el: '.js-swiper-new-pagination',
                            clickable: true,
                        },
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-new-prev", ".js-swiper-new-next");
                            },
                        },
                        slidesPerView: 1.5,
                    {% if new_desktop_slider %}
                        breakpoints: {
                            768: {
                                slidesPerView: slidesPerViewNewDesktopVal,
                            }
                        }
                    {% endif %}
                    });
                {% if new_only_mobile_slider or new_only_desktop_slider %}
                    }
                {% endif %}

            {% endif %}

            {% if has_sale_products_slider %}

                {% set sale_desktop_slider = settings.sale_products_format_desktop == 'slider' %}
                {% set sale_only_mobile_slider = settings.sale_products_format_mobile == 'slider' and settings.sale_products_format_desktop != 'slider' %}
                {% set sale_only_desktop_slider = settings.sale_products_format_desktop == 'slider' and settings.sale_products_format_mobile != 'slider' %}
                {% set sale_columns_desktop = settings.sale_products_desktop %}
                {% set sale_columns_mobile = settings.sale_products_mobile %}
                var slidesPerViewSaleDesktopVal = {% if sale_columns_desktop == 2 %}2{% elseif sale_columns_desktop == 3 %}3{% else %}4.2{% endif %};
                var slidesPerViewSaleMobileVal = {% if sale_columns_mobile == 1 %}1{% else %}2{% endif %};

                {% if sale_only_mobile_slider %}
                    if (window.innerWidth < 768) {
                {% elseif sale_only_desktop_slider %}
                    if (window.innerWidth > 768) {
                {% endif %}
                    window.swiperLoader('.js-swiper-sale', {
                        lazy: lazyVal,
                        watchOverflow: watchOverflowVal,
                        centerInsufficientSlides: centerInsufficientSlidesVal,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: itemSwiperSpaceBetween,
                    {% if sections.favorites.products | length > 4 %}
                        loop: true,
                    {% endif %}
                        navigation: {
                            nextEl: '.js-swiper-sale-next',
                            prevEl: '.js-swiper-sale-prev',
                        },
                        pagination: {
                            el: '.js-swiper-sale-pagination',
                            clickable: true,
                        },
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-sale-prev", ".js-swiper-sale-next");
                            },
                        },
                        slidesPerView: 1.5,
                    {% if sale_desktop_slider %}
                        breakpoints: {
                            768: {
                                slidesPerView: slidesPerViewSaleDesktopVal,
                            }
                        }
                    {% endif %}
                    });
                {% if sale_only_mobile_slider or sale_only_desktop_slider %}
                    }
                {% endif %}

            {% endif %}

            {% if has_product_showcase %}

                {% set showcase_desktop_slider = settings.showcase_products_format_desktop == 'slider' %}
                {% set showcase_only_mobile_slider = settings.showcase_products_format_mobile == 'slider' and settings.showcase_products_format_desktop != 'slider' %}
                {% set showcase_only_desktop_slider = settings.showcase_products_format_desktop == 'slider' and settings.showcase_products_format_mobile != 'slider' %}
                {% set showcase_columns_desktop = settings.showcase_products_desktop %}
                {% set showcase_columns_mobile = settings.showcase_products_mobile %}
                var slidesPerViewNewDesktopVal = {% if showcase_columns_desktop == 2 %}2{% elseif showcase_columns_desktop == 3 %}3{% else %}4.2{% endif %};
                var slidesPerViewNewMobileVal = {% if showcase_columns_mobile == 1 %}1{% else %}2{% endif %};

                {% if showcase_only_mobile_slider %}
                    if (window.innerWidth < 768) {
                {% elseif showcase_only_desktop_slider %}
                    if (window.innerWidth > 768) {
                {% endif %}
                    window.swiperLoader('.js-swiper-showcase', {
                        lazy: lazyVal,
                        watchOverflow: watchOverflowVal,
                        centerInsufficientSlides: centerInsufficientSlidesVal,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: itemSwiperSpaceBetween,
                    {% if sections.showcase.products | length > 4 %}
                        loop: true,
                    {% endif %}
                        navigation: {
                            nextEl: '.js-swiper-showcase-next',
                            prevEl: '.js-swiper-showcase-prev',
                        },
                        pagination: {
                            el: '.js-swiper-showcase-pagination',
                            clickable: true,
                        },
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-showcase-prev", ".js-swiper-showcase-next");
                            },
                        },
                        slidesPerView: 1.5,
                    {% if showcase_desktop_slider %}
                        breakpoints: {
                            768: {
                                slidesPerView: slidesPerViewNewDesktopVal,
                            }
                        }
                    {% endif %}
                    });
                {% if showcase_only_mobile_slider or showcase_only_desktop_slider %}
                    }
                {% endif %}

            {% endif %}

            {% if has_product_showcase_02 %}

                {% set showcase_02_desktop_slider = settings.showcase_02_products_format_desktop == 'slider' %}
                {% set showcase_02_only_mobile_slider = settings.showcase_02_products_format_mobile == 'slider' and settings.showcase_02_products_format_desktop != 'slider' %}
                {% set showcase_02_only_desktop_slider = settings.showcase_02_products_format_desktop == 'slider' and settings.showcase_02_products_format_mobile != 'slider' %}
                {% set showcase_02_columns_desktop = settings.showcase_02_products_desktop %}
                {% set showcase_02_columns_mobile = settings.showcase_02_products_mobile %}
                var slidesPerViewNewDesktopVal = {% if showcase_02_columns_desktop == 2 %}2{% elseif showcase_02_columns_desktop == 3 %}3{% else %}4.2{% endif %};
                var slidesPerViewNewMobileVal = {% if showcase_02_columns_mobile == 1 %}1{% else %}2{% endif %};

                {% if showcase_02_only_mobile_slider %}
                    if (window.innerWidth < 768) {
                {% elseif showcase_02_only_desktop_slider %}
                    if (window.innerWidth > 768) {
                {% endif %}
                    window.swiperLoader('.js-swiper-showcase_02', {
                        lazy: lazyVal,
                        watchOverflow: watchOverflowVal,
                        centerInsufficientSlides: centerInsufficientSlidesVal,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: itemSwiperSpaceBetween,
                    {% if sections.showcase_02.products | length > 4 %}
                        loop: true,
                    {% endif %}
                        navigation: {
                            nextEl: '.js-swiper-showcase_02-next',
                            prevEl: '.js-swiper-showcase_02-prev',
                        },
                        pagination: {
                            el: '.js-swiper-showcase_02-pagination',
                            clickable: true,
                        },
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-showcase_02-prev", ".js-swiper-showcase_02-next");
                            },
                        },
                        slidesPerView: 1.5,
                    {% if showcase_02_desktop_slider %}
                        breakpoints: {
                            768: {
                                slidesPerView: slidesPerViewNewDesktopVal,
                            }
                        }
                    {% endif %}
                    });
                {% if showcase_02_only_mobile_slider or showcase_02_only_desktop_slider %}
                    }
                {% endif %}

            {% endif %}

            {% if has_product_showcase_03 %}

                {% set showcase_03_desktop_slider = settings.showcase_03_products_format_desktop == 'slider' %}
                {% set showcase_03_only_mobile_slider = settings.showcase_03_products_format_mobile == 'slider' and settings.showcase_03_products_format_desktop != 'slider' %}
                {% set showcase_03_only_desktop_slider = settings.showcase_03_products_format_desktop == 'slider' and settings.showcase_03_products_format_mobile != 'slider' %}
                {% set showcase_03_columns_desktop = settings.showcase_03_products_desktop %}
                {% set showcase_03_columns_mobile = settings.showcase_03_products_mobile %}
                var slidesPerViewNewDesktopVal = {% if showcase_03_columns_desktop == 2 %}2{% elseif showcase_03_columns_desktop == 3 %}3{% else %}4.2{% endif %};
                var slidesPerViewNewMobileVal = {% if showcase_03_columns_mobile == 1 %}1{% else %}2{% endif %};

                {% if showcase_03_only_mobile_slider %}
                    if (window.innerWidth < 768) {
                {% elseif showcase_03_only_desktop_slider %}
                    if (window.innerWidth > 768) {
                {% endif %}
                    window.swiperLoader('.js-swiper-showcase_03', {
                        lazy: lazyVal,
                        watchOverflow: watchOverflowVal,
                        centerInsufficientSlides: centerInsufficientSlidesVal,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: itemSwiperSpaceBetween,
                    {% if sections.showcase_03.products | length > 4 %}
                        loop: true,
                    {% endif %}
                        navigation: {
                            nextEl: '.js-swiper-showcase_03-next',
                            prevEl: '.js-swiper-showcase_03-prev',
                        },
                        pagination: {
                            el: '.js-swiper-showcase_03-pagination',
                            clickable: true,
                        },
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-showcase_03-prev", ".js-swiper-showcase_03-next");
                            },
                        },
                        slidesPerView: 1.5,
                    {% if showcase_03_desktop_slider %}
                        breakpoints: {
                            768: {
                                slidesPerView: slidesPerViewNewDesktopVal,
                            }
                        }
                    {% endif %}
                    });
                {% if showcase_03_only_mobile_slider or showcase_03_only_desktop_slider %}
                    }
                {% endif %}

            {% endif %}
        {% endif %}

        {% if settings.best_sellers_style %}

            var lazyVal = true;
            var watchOverflowVal = true;
            var centerInsufficientSlidesVal = true;

            {% set featured_desktop_slider = settings.featured_products_format_desktop == 'slider' %}
            {% set featured_only_mobile_slider = settings.featured_products_format_mobile == 'slider' and settings.featured_products_format_desktop != 'slider' %}
            {% set featured_only_desktop_slider = settings.featured_products_format_desktop == 'slider' and settings.featured_products_format_mobile != 'slider' %}
            {% set featured_columns_desktop = settings.featured_products_desktop %}
            {% set featured_columns_mobile = settings.featured_products_mobile %}
            var slidesPerViewFeaturedDesktopVal = {% if featured_columns_desktop == 2 %}2{% elseif featured_columns_desktop == 3 %}3{% elseif featured_columns_desktop == 4 %}4 {% elseif featured_columns_desktop == 5 %}5{% else %}5.8{% endif %};
            var slidesPerViewFeaturedMobileVal = {% if featured_columns_mobile == 1 %}1{% else %}2{% endif %};

            {% if featured_only_mobile_slider %}
                if (window.innerWidth < 768) {
            {% elseif featured_only_desktop_slider %}
                if (window.innerWidth > 768) {
            {% endif %}
                window.swiperLoader('.js-swiper-featured-best-sellers', {
                    lazy: lazyVal,
                    watchOverflow: watchOverflowVal,
                    centerInsufficientSlides: centerInsufficientSlidesVal,
                    watchSlideProgress: true,
                    autoplay: {
                        delay: 0000,
                        disableOnInteraction: false,
                    },
                    freeMode: true,
                    freeModeMomentum: false,
                    speed: 60000,
                    disableOnInteraction: false,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: itemSwiperSpaceBetween,
                    slidesPerGroup: 5,
                {% if sections.primary.products | length > 4 %}
                    loop: true,
                    loopAdditionalSlides: 40,
                {% endif %}
                    navigation: {
                        nextEl: '.js-swiper-featured-best-sellers-next',
                        prevEl: '.js-swiper-featured-best-sellers-prev',
                    },
                    pagination: {
                        el: '.js-swiper-featured-best-sellers-pagination',
                        clickable: true,
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-featured-best-sellers-prev", ".js-swiper-featured-best-sellers-next");
                        },
                    },
                    slidesPerView: 1.5,
                {% if featured_desktop_slider %}
                    breakpoints: {
                        768: {
                            slidesPerView: slidesPerViewFeaturedDesktopVal,
                        }
                    }
                {% endif %}
                });
            {% if featured_only_mobile_slider or featured_only_desktop_slider %}
                }
            {% endif %}
        {% endif %}
        {# /* // Home demo products slider */ #}

        window.swiperLoader('.js-swiper-featured-demo', {
            lazy: true,
            loop: true,
            watchOverflow: true,
            spaceBetween: itemSwiperSpaceBetween,
            slidesPerView: slidesPerViewMobileVal,
            navigation: {
                nextEl: '.js-swiper-featured-demo-next',
                prevEl: '.js-swiper-featured-demo-prev',
            },
            pagination: {
                el: '.js-swiper-featured-demo-pagination',
                clickable: true,
            },
            breakpoints: {
                768: {
                    slidesPerView: 3,
                }
            }
        });

        {# /* // Home demo main categories slider */ #}

        createSwiper('.js-swiper-categories-demo', {
            watchOverflow: true,
            watchSlidesVisibility : true,
            slidesPerView: 'auto',
            spaceBetween: 20,
            navigation: {
                nextEl: '.js-swiper-categories-next-demo',
                prevEl: '.js-swiper-categories-prev-demo',
            },
            
            breakpoints: {
                768: {
                    loop: false,
                }
            }
        });

        {# /* // Home demo testimonial slider */ #}

        createSwiper('.js-swiper-testimonials-demo', {
            lazy: true,
            slidesPerView: 1,
            watchOverflow: true,
            threshold: 5,
            spaceBetween: 25,
            navigation: {
                nextEl: '.js-swiper-testimonials-next-demo',
                prevEl: '.js-swiper-testimonials-prev-demo',
            },
            breakpoints: {
                768: {
                    slidesPerView: 2,
                }
            }
        });

        {# /* // Home demo banner services slider */ #}

        createSwiper('.js-informative-banners-demo', {
            slidesPerView: 1.35,
            watchOverflow: true,
            threshold: 5,
            spaceBetween: 25,
            breakpoints: {
                768: {
                    slidesPerView: 'auto',
                    loop: false,
                }
            }
        });

        {# /* // Product demo slider */ #}

        createSwiper('.js-swiper-product-demo', {
            lazy: true,
            slidesPerView: 1,
            watchOverflow: true,
            spaceBetween: 25,
            navigation: {
                nextEl: '.js-swiper-product-next-demo',
                prevEl: '.js-swiper-product-prev-demo',
            },
            pagination: {
                el: '.js-swiper-product-pagination-demo',
                clickable: true,
            },
            breakpoints: {
                768: {
                    slidesPerView: 'auto',
                }
            },
        });

        {# /* // Brands slider */ #}

        {% if settings.brands and settings.brands is not empty %}

            createSwiper('.js-swiper-brands', {
                lazy: true,
                watchOverflow: true,
                centerInsufficientSlides: true,
                threshold: 5,
                slidesPerView: 3,
                navigation: {
                    nextEl: '.js-swiper-brands-next',
                    prevEl: '.js-swiper-brands-prev',
                },
                on: {
                    afterInit: function () {
                        hideSwiperControls(".js-swiper-brands-prev", ".js-swiper-brands-next");
                    },
                    {% if settings.brands | length > 3 and settings.brands | length < 6  %}
                        beforeInit: function () {
                            if (window.innerWidth > 768) {
                                jQueryNuvem(".js-swiper-brands-wrapper").addClass("justify-content-center");
                            }
                        },
                    {% endif %}
                },
                breakpoints: {
                    768: {
                        slidesPerView: 10,
                    }
                }
            });

        {% endif %}

        {# /* // Messages slider */ #}
        
        createSwiper('.js-swiper-messages .swiper', {
            slidesPerView: 1,
            autoplay: {
                delay: 5000,
                disableOnInteraction: false
            },
            breakpoints: {
                0: {
                    slidesPerView: 1,
                },
                768: {
                    slidesPerView: 2,
                },
                1024: {
                    slidesPerView: 3,
                }
            }
        });

        {# /* // Testimonials slider */ #}

        {% set has_testimonial_01 = settings.testimonial_01_description or settings.testimonial_01_name or "testimonial_01.jpg" | has_custom_image %}
        {% set has_testimonial_02 = settings.testimonial_02_description or settings.testimonial_02_name or "testimonial_02.jpg" | has_custom_image %}
        {% set has_testimonial_03 = settings.testimonial_03_description or settings.testimonial_03_name or "testimonial_03.jpg" | has_custom_image %}
        {% set has_testimonial_04 = settings.testimonial_04_description or settings.testimonial_04_name or "testimonial_04.jpg" | has_custom_image %}
        {% set has_testimonials = (has_testimonial_01 and has_testimonial_02) or (has_testimonial_01 and has_testimonial_03) or (has_testimonial_01 and has_testimonial_04) or (has_testimonial_02 and has_testimonial_03) or (has_testimonial_02 and has_testimonial_04) or (has_testimonial_03 and has_testimonial_04)  %}

        {% if has_testimonial_01 or has_testimonial_02 or has_testimonial_03 or has_testimonial_04 %}

            createSwiper('.js-swiper-testimonials', {
                lazy: true,
                slidesPerView: 1,
                watchOverflow: true,
                threshold: 5,
                spaceBetween: 25,
                navigation: {
                    nextEl: '.js-swiper-testimonials-next',
                    prevEl: '.js-swiper-testimonials-prev',
                },
                breakpoints: {
                    768: {
                        slidesPerView: 2,
                    }
                }
            });

        {% endif %}

        {# /* // Banner services slider */ #}

        {% set has_banner_services_01 = settings.banner_services_01_title or settings.banner_services_01_description %}
        {% set has_banner_services_02 = settings.banner_services_02_title or settings.banner_services_02_description %}
        {% set has_banner_services_03 = settings.banner_services_03_title or settings.banner_services_03_description %}
        {% set has_banner_services = settings.banner_services and (has_banner_services_01 or has_banner_services_02 or has_banner_services_03) %}
        {% set has_multiple_banners_services = (has_banner_services_01 and has_banner_services_02) or (has_banner_services_01 and has_banner_services_03) or (has_banner_services_02 and has_banner_services_03) %}

        {% if has_banner_services %}

            createSwiper('.js-informative-banners', {
                {% if has_multiple_banners_services %}
                    loop: true,
                    slidesPerView: 1.35,
                {% endif %}
                watchOverflow: true,
                threshold: 5,
                spaceBetween: 25,
                breakpoints: {
                    768: {
                        slidesPerView: 'auto',
                        loop: false,
                    }
                }
            });
        {% endif %}

        {# /* // Banners slider */ #}

        {# Category banners #}

        {% if settings.banner_format_mobile == 'slider' or settings.banner_format_desktop == 'slider' %}

            {% set banner_desktop_slider = settings.banner_format_desktop == 'slider' %}
            {% set banner_only_mobile_slider = settings.banner_format_mobile == 'slider' and settings.banner_format_desktop != 'slider' %}
            {% set banner_only_desktop_slider = settings.banner_format_desktop == 'slider' and settings.banner_format_mobile != 'slider' %}
            {% set banner_columns_desktop = settings.banner_columns_desktop %}

            var bannersPerViewDesktopVal = {% if banner_columns_desktop == 4 %}4{% elseif banner_columns_desktop == 3 %}3{% elseif banner_columns_desktop == 2 %}2{% else %}1{% endif %};
            var bannersSpaceBetween = {% if settings.banner_without_margins %}0{% else %}itemSwiperSpaceBetween{% endif %};

            {% if banner_only_mobile_slider %}
                if (window.innerWidth < 768) {
            {% elseif banner_only_desktop_slider %}
                if (window.innerWidth > 768) {
            {% endif %}

                {# General banners #}

                {% if settings.banner and settings.banner is not empty %}

                    createSwiper('.js-swiper-banners', {
                        lazy: true,
                        watchOverflow: true,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: bannersSpaceBetween,
                        navigation: {
                            nextEl: '.js-swiper-banners-next',
                            prevEl: '.js-swiper-banners-prev',
                        },
                        slidesPerView: 1.12,
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-banners-prev", ".js-swiper-banners-next");
                            },
                        },
                        breakpoints: {
                            0: { slidesPerView: 1.12, spaceBetween: 4 },
                            768: { slidesPerView: bannersPerViewDesktopVal, spaceBetween: bannersSpaceBetween },
                        }
                    });

                {% endif %}

                {# Mobile banners #}

                {% if settings.toggle_banner_mobile and settings.banner_mobile and settings.banner_mobile is not empty %}

                     createSwiper('.js-swiper-banners-mobile', {
                        lazy: true,
                        watchOverflow: true,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: bannersSpaceBetween,
                        navigation: {
                            nextEl: '.js-swiper-banners-mobile-next',
                            prevEl: '.js-swiper-banners-mobile-prev',
                        },
                        slidesPerView: 1.12,
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-banners-mobile-prev", ".js-swiper-banners-mobile-next");
                            },
                        },
                        breakpoints: {
                            0: { slidesPerView: 1.12, spaceBetween: 4 },
                            768: { slidesPerView: bannersPerViewDesktopVal, spaceBetween: bannersSpaceBetween },
                        }
                    });

                {% endif %}

            {% if banner_only_mobile_slider or banner_only_desktop_slider %}
                }
            {% endif %}

        {% endif %}

        {# Promotional banners #}

        {% if settings.banner_promotional_format_mobile == 'slider' or settings.banner_promotional_format_desktop == 'slider' %}

            {% set banner_promotional_desktop_slider = settings.banner_promotional_format_desktop == 'slider' %}
            {% set banner_promotional_only_mobile_slider = settings.banner_promotional_format_mobile == 'slider' and settings.banner_promotional_format_desktop != 'slider' %}
            {% set banner_promotional_only_desktop_slider = settings.banner_promotional_format_desktop == 'slider' and settings.banner_promotional_format_mobile != 'slider' %}
            {% set banner_promotional_columns_desktop = settings.banner_promotional_columns_desktop %}

            var bannersPromotionalPerViewDesktopVal = {% if banner_promotional_columns_desktop == 4 %}4{% elseif banner_promotional_columns_desktop == 3 %}3{% elseif banner_promotional_columns_desktop == 2 %}2{% else %}1{% endif %};
            var bannersPromotionalSpaceBetween = {% if settings.banner_promotional_without_margins %}0{% else %}itemSwiperSpaceBetween{% endif %};

            {% if banner_promotional_only_mobile_slider %}
                if (window.innerWidth < 768) {
            {% elseif banner_promotional_only_desktop_slider %}
                if (window.innerWidth > 768) {
            {% endif %}

                {# General banners #}

                {% if settings.banner_promotional and settings.banner_promotional is not empty %}

                    createSwiper('.js-swiper-banners-promotional', {
                        lazy: true,
                        watchOverflow: true,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: bannersPromotionalSpaceBetween,
                        navigation: {
                            nextEl: '.js-swiper-banners-promotional-next',
                            prevEl: '.js-swiper-banners-promotional-prev',
                        },
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-banners-promotional-prev", ".js-swiper-banners-promotional-next");
                            },
                        },
                        slidesPerView: 1,
                    {% if banner_promotional_desktop_slider %}
                        breakpoints: {
                            768: {
                                slidesPerView: bannersPromotionalPerViewDesktopVal,
                            }
                        }
                    {% endif %}
                    });

                {% endif %}

                {# Mobile banners #}

                {% if settings.toggle_banner_promotional_mobile and settings.banner_promotional_mobile and settings.banner_promotional_mobile is not empty %}

                    createSwiper('.js-swiper-banners-promotional-mobile', {
                        lazy: true,
                        watchOverflow: true,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: bannersPromotionalSpaceBetween,
                        navigation: {
                            nextEl: '.js-swiper-banners-promotional-mobile-next',
                            prevEl: '.js-swiper-banners-promotional-mobile-prev',
                        },
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-banners-promotional-mobile-prev", ".js-swiper-banners-promotional-mobile-next");
                            },
                        },
                        slidesPerView: 1,
                    {% if banner_promotional_desktop_slider %}
                        breakpoints: {
                            768: {
                                slidesPerView: bannersPromotionalPerViewDesktopVal,
                            }
                        }
                    {% endif %}
                    });

                {% endif %}

            {% if banner_promotional_only_mobile_slider or banner_promotional_only_desktop_slider %}
                }
            {% endif %}

        {% endif %}

        {# News banners #}

        {% if settings.banner_news_format_mobile == 'slider' or settings.banner_news_format_desktop == 'slider' %}

            {% set banner_news_desktop_slider = settings.banner_news_format_desktop == 'slider' %}
            {% set banner_news_only_mobile_slider = settings.banner_news_format_mobile == 'slider' and settings.banner_news_format_desktop != 'slider' %}
            {% set banner_news_only_desktop_slider = settings.banner_news_format_desktop == 'slider' and settings.banner_news_format_mobile != 'slider' %}
            {% set banner_news_columns_desktop = settings.banner_news_columns_desktop %}

            var bannersNewsPerViewDesktopVal = {% if banner_news_columns_desktop == 4 %}4{% elseif banner_news_columns_desktop == 3 %}3{% elseif banner_news_columns_desktop == 2 %}2{% else %}1{% endif %};
            var bannersNewsSpaceBetween = {% if settings.banner_news_without_margins %}0{% else %}itemSwiperSpaceBetween{% endif %};

            {% if banner_news_only_mobile_slider %}
                if (window.innerWidth < 768) {
            {% elseif banner_news_only_desktop_slider %}
                if (window.innerWidth > 768) {
            {% endif %}

                {# General banners #}

                {% if settings.banner_news and settings.banner_news is not empty %}

                    createSwiper('.js-swiper-banners-news', {
                        lazy: true,
                        watchOverflow: true,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: bannersNewsSpaceBetween,
                        navigation: {
                            nextEl: '.js-swiper-banners-news-next',
                            prevEl: '.js-swiper-banners-news-prev',
                        },
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-banners-news-prev", ".js-swiper-banners-news-next");
                            },
                        },
                        slidesPerView: 1,
                    {% if banner_news_desktop_slider %}
                        breakpoints: {
                            768: {
                                slidesPerView: bannersNewsPerViewDesktopVal,
                            }
                        }
                    {% endif %}
                    });

                {% endif %}

                {# Mobile banners #}

                {% if settings.toggle_banner_news_mobile and settings.banner_news_mobile and settings.banner_news_mobile is not empty %}

                    createSwiper('.js-swiper-banners-news-mobile', {
                        lazy: true,
                        watchOverflow: true,
                        threshold: 5,
                        watchSlideProgress: true,
                        watchSlidesVisibility: true,
                        slideVisibleClass: 'js-swiper-slide-visible',
                        spaceBetween: bannersNewsSpaceBetween,
                        navigation: {
                            nextEl: '.js-swiper-banners-news-mobile-next',
                            prevEl: '.js-swiper-banners-news-mobile-prev',
                        },
                        on: {
                            afterInit: function () {
                                hideSwiperControls(".js-swiper-banners-news-mobile-prev", ".js-swiper-banners-news-mobile-next");
                            },
                        },
                        slidesPerView: 1,
                    {% if banner_news_desktop_slider %}
                        breakpoints: {
                            768: {
                                slidesPerView: bannersNewsPerViewDesktopVal,
                            }
                        }
                    {% endif %}
                    });

                {% endif %}

            {% if banner_news_only_mobile_slider or banner_news_only_desktop_slider %}
                }
            {% endif %}

        {% endif %}

        {# COLEÇÕESLoja  SWIPER #}
        {% if settings.colecoes_kings_show %}
            createSwiper('.js-swiper-colecoes-kings', {
                lazy: true,
                watchOverflow: true,
                threshold: 5,
                watchSlideProgress: true,
                watchSlidesVisibility: true,
                spaceBetween: itemSwiperSpaceBetween,
                navigation: {
                    nextEl: '.swiper-button-next-colecoes-kings',
                    prevEl: '.swiper-button-prev-colecoes-kings',
                },
                slidesPerView: 1.3,
                breakpoints: {
                    480: {
                        slidesPerView: 1.5,
                    },
                    768: {
                        slidesPerView: 3.1,
                    },
                    1024: {
                        slidesPerView: 3.8,
                    },
                    1280: {
                        slidesPerView: 4.2,
                    }
                }
            })
        {% endif %}

        {# BANNER_LINKS  SWIPER #}
        {% if settings.banner_links_show %}
            createSwiper('.js-swiper-banner-links', {
                lazy: true,
                watchOverflow: true,
                threshold: 5,
                watchSlideProgress: true,
                watchSlidesVisibility: true,
                spaceBetween: itemSwiperSpaceBetween,
                navigation: {
                    nextEl: '.swiper-button-next-banner-links',
                    prevEl: '.swiper-button-prev-banner-links',
                },
                slidesPerView: 1.2,
                breakpoints: {
                    480: {
                        slidesPerView: 1.5,
                    },
                    768: {
                        slidesPerView: 3.1,
                    },
                    1024: {
                        slidesPerView: 3.8,
                    },
                    1280: {
                        slidesPerView: 4,
                    }
                }
            })
        {% endif %}

        {% if settings.loja_media_show %}    
            document.querySelectorAll('.kings-na-midia__content__item__text').forEach(container => {
                const desc = container.querySelector('.kings-na-midia__content__item__text__description');
                if (!desc) return;
        
                const btn = document.createElement('button');
                btn.className = 'read-more';
                btn.textContent = 'LEIA MAIS';
                container.appendChild(btn);
            
                btn.addEventListener('click', () => {
                    const isClamped = desc.classList.toggle('line-clamp-3');
                    btn.textContent = isClamped ? 'LEIA MAIS' : 'LEIA MENOS';
                    btn.classList.toggle('-less', !isClamped);
                });
            });
        {% endif %}

        {# SWIPER LOOKS #}

        {% if settings.looks_show  %}
            
            const swipers = {};
            document.querySelectorAll('[data-slider-look]').forEach(slider => {
                const key = slider.dataset.sliderLook;
                createSwiper(slider, {
                slidesPerView: 1.5,
                spaceBetween: 16,
                breakpoints: {
                    768:  { slidesPerView: 2.2 },
                    1200: { slidesPerView: 2.4 }
                },
                navigation: {
                    nextEl: `.swiper-button-next-${key}`,
                    prevEl: `.swiper-button-prev-${key}`,
                }
                }, function(instance) {
                    swipers[key] = instance;
                });
            });


            function activateLook(key) {
                document.querySelectorAll('[data-image-look]').forEach(img => {
                    const active = img.dataset.imageLook === key;
                    img.classList.toggle('d-none', !active);
                    img.classList.toggle('d-flex', active);
                });
                
                document.querySelectorAll('[data-slider-look]').forEach(slider => {
                    const active = slider.dataset.sliderLook === key;
                    slider.classList.toggle('d-none', !active);
                    slider.classList.toggle('d-flex', active);
                
                    if (active && swipers[key]) {
                        swipers[key].update();        // recalcula largura
                    }
                });
            }

            const buttons = document.querySelectorAll('.buttons-looks .looks-tab-button');

            buttons.forEach(btn => {
                btn.addEventListener('click', e => {
                    e.preventDefault();
                    const key = e.target.dataset.buttonLook;
                    activateLook(key);

                    buttons.forEach(b => b.classList.remove('active'));
                    btn.classList.add('active');
                });
            });
            
        {% endif %}

        {# Image and text modules #}

        {% if settings.module_slider and settings.module and settings.module is not empty %}

            createSwiper('.js-swiper-modules', {
                lazy: true,
                watchOverflow: true,
                threshold: 5,
                watchSlideProgress: true,
                watchSlidesVisibility: true,
                slideVisibleClass: 'js-swiper-slide-visible',
                spaceBetween: itemSwiperSpaceBetween,
                centerInsufficientSlides: true,
                navigation: {
                    nextEl: '.js-swiper-modules-next',
                    prevEl: '.js-swiper-modules-prev',
                },
                slidesPerView: 1,
                on: {
                    afterInit: function () {
                        hideSwiperControls(".js-swiper-modules-prev", ".js-swiper-modules-next");
                    },
                },
            });

        {% endif %}


        {# /* // Main categories */ #}

        {% if settings.main_categories %}

            createSwiper('.js-swiper-categories', {
                lazy: true,
                {% if settings.slider_categories | length > 3 %}
                    loop: true,
                {% endif %}
                preloadImages : false,
                watchOverflow: true,
                watchSlidesVisibility : true,
                spaceBetween: 4,
                slidesPerView: 'auto',
                navigation: {
                    nextEl: '.js-swiper-categories-next',
                    prevEl: '.js-swiper-categories-prev',
                },
                on: {
                    afterInit: function () {
                        hideSwiperControls(".js-swiper-categories-prev", ".js-swiper-categories-next");
                    },
                },
                breakpoints: {
                    768: {
                        loop: false,
                    }
                }
            });

        {% endif %}

        {# /* // Product description toggle */ #}

        {% if sections.best_sellers.products %}
            if (jQueryNuvem('.js-product-description').height() < jQueryNuvem('.js-product-description').prop("scrollHeight")){
                jQueryNuvem(".js-view-description").show();
            }

            jQueryNuvem(document).on("click", ".js-view-description", function(e) {
                e.preventDefault();
                jQueryNuvem(this).prev(".js-product-description").toggleClass("product-description-full");
                jQueryNuvem(".js-view-more, .js-view-less").toggle();
            });
        {% endif %}

	{% endif %}

    {% if template == 'product' %}
        {# /* // Product Description */ #}

        document.querySelectorAll('[data-structured="true"]').forEach(block => {
            const userContent = block.querySelector('.user-content');
            if (!userContent) return;

            const wrapper = document.createElement('div');
            wrapper.className = 'product-details';

            const introCol = document.createElement('div');
            introCol.className = 'product-intro';

            const accCol = document.createElement('div');
            accCol.className = 'product-accordions';

            let draftItem = null;
            let addToIntro = true;

            const attachDraft = () => {
                if (!draftItem) return;
                const body = draftItem.querySelector('.accordion-content');
                if (body && body.textContent.trim() !== '') accCol.appendChild(draftItem);
                draftItem = null;
            };

            Array.from(userContent.childNodes).forEach(node => {
                if (node.nodeType === 1 && node.tagName === 'HR') {
                    addToIntro = false;
                    return;
                }

                if (addToIntro) {
                    introCol.appendChild(node.cloneNode(true));
                    return;
                }

                if (node.nodeType === 1 && node.tagName === 'H2') {
                    attachDraft();
                    const title = node.textContent.replace(/\u00A0/g, '').trim();
                    if (!title) return;

                    draftItem = document.createElement('div');
                    draftItem.className = 'accordion-item active';

                    const btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'accordion-header';
                    btn.textContent = title;

                    const body = document.createElement('div');
                    body.className = 'accordion-content';

                    btn.addEventListener('click', function () {
                        this.parentElement.classList.toggle('active');
                    });

                    draftItem.append(btn, body);
                    return;
                }

                if (draftItem) {
                    draftItem.querySelector('.accordion-content').appendChild(node.cloneNode(true));
                }
            });

            attachDraft();
            wrapper.append(introCol, accCol);
            userContent.replaceWith(wrapper);
        });

        {# /* // Product SHIPPING */ #}

        document.querySelectorAll('.shipping-dropdown').forEach(drop => {
            const toggle   = drop.querySelector('.dropdown-toggle');
            const content  = drop.querySelector('.dropdown-content');

            content.style.maxHeight = 0;

            toggle.addEventListener('click', () => {
                const isOpen = drop.classList.toggle('open');

                if (isOpen) {
                    content.style.maxHeight = 'fit-content';
                } else {
                    content.style.maxHeight = 0;
                }
            });
        });

        {# /* // Product Related */ #}

        // Set loop for related products products sliders

        function calculateRelatedLoopVal(sectionSelector) {
            let productsAmount = jQueryNuvem(sectionSelector).attr("data-related-amount");
            let loopVal = false;
            const applyLoop = (window.innerWidth < 768 && productsAmount > slidesPerViewMobileVal) || (window.innerWidth > 768 && productsAmount > slidesPerViewDesktopVal);
            
            if (applyLoop) {
                loopVal = true;
            }

            return loopVal;
        }

        let alternativeLoopVal = calculateRelatedLoopVal(".js-related-products");
        let complementaryLoopVal = calculateRelatedLoopVal(".js-complementary-products");

        {# Alternative products #}

        createSwiper('.js-swiper-related', {
            lazy: true,
            loop: alternativeLoopVal,
            watchOverflow: true,
            threshold: 5,
            watchSlideProgress: true,
            watchSlidesVisibility: true,
            spaceBetween: itemSwiperSpaceBetween,
            slideVisibleClass: 'js-swiper-slide-visible',
            slidesPerView: 1.4,
            navigation: {
                nextEl: '.js-swiper-related-next',
                prevEl: '.js-swiper-related-prev',
            },
            on: {
                afterInit: function () {
                    hideSwiperControls(".js-swiper-related-prev", ".js-swiper-related-next");
                },
            },
            breakpoints: {
                768: {
                    slidesPerView: slidesPerViewDesktopVal,
                }
            }
        });

        {# Complementary products #}

        createSwiper('.js-swiper-complementary', {
            lazy: true,
            loop: complementaryLoopVal,
            watchOverflow: true,
            threshold: 5,
            watchSlideProgress: true,
            watchSlidesVisibility: true,
            spaceBetween: itemSwiperSpaceBetween,
            slideVisibleClass: 'js-swiper-slide-visible',
            slidesPerView: slidesPerViewMobileVal,
            navigation: {
                nextEl: '.js-swiper-complementary-next',
                prevEl: '.js-swiper-complementary-prev',
            },
            on: {
                afterInit: function () {
                    hideSwiperControls(".js-swiper-complementary-prev", ".js-swiper-complementary-next");
                },
            },
            breakpoints: {
                768: {
                    slidesPerView: slidesPerViewDesktopVal,
                }
            }
        });


    {% endif %}

                {% if settings.show_instafeed and store.instagram and store.hasInstagramToken() %}
            createSwiper('.js-swiper-instafeed', {
                lazy: true,
                watchOverflow: true,
                spaceBetween: itemSwiperSpaceBetween,
                slidesPerView: 1.15,
                observer: true,
                breakpoints: {
                    768: {
                        slidesPerView: 5,
                    }
                }
            });
        {% endif %}

	{#/*============================================================================
	  #Social
	==============================================================================*/ #}

    {% if template == 'home' and settings.video_embed %}
        {% set video_url = settings.video_embed %}
        {% if '/watch?v=' in settings.video_embed %}
            {% set video_format = '/watch?v=' %}
        {% elseif '/youtu.be/' in settings.video_embed %}
            {% set video_format = '/youtu.be/' %}
        {% elseif '/shorts/' in settings.video_embed %}
            {% set video_format = '/shorts/' %}
        {% endif %}
        {% set video_id = video_url|split(video_format)|last %}

        {# /* // Youtube video with autoplay */ #}

        function loadVideoFrame() {
            window.youtubeIframeService.executeOnReady(() => { 
                new YT.Player('player', {
                        width: '100%',
                        videoId: '{{video_id}}',
                        playerVars: { 'autoplay': 1, 'playsinline': 1, 'rel': 0, 'loop': 1, 'autopause': 0, 'controls': 0, 'showinfo': 0, 'modestbranding': 1, 'branding': 0, 'fs': 0, 'iv_load_policy': 3 },
                        events: {
                            'onReady': onPlayerReady,
                            'onStateChange':onPlayerStateChange
                        }
                    }
                );
            });
        };

        {% if settings.home_order_position_1 == 'video' and settings.video_type == 'autoplay' %}
            if (window.innerWidth < 768) {
                window.addEventListener("pointerdown", () => {
                    loadVideoFrame();
                }, { once: true });
            } else {
                loadVideoFrame();
            }
        {% else %}
            {% if settings.video_type == 'autoplay' %}
                jQueryNuvem('.js-home-video-container').on('lazyloaded', function(e){
                    loadVideoFrame();
                });
            {% else %}
                jQueryNuvem('.js-play-button').on("click", function(e){
                    e.preventDefault();
                    jQueryNuvem(this).hide();
                    jQueryNuvem(".js-home-video-image").hide();
                    loadVideoFrame();
                });
            {% endif %}
        {% endif %}
        

        function onPlayerReady(event) {
            {% if settings.video_type == 'autoplay' %}
                event.target.mute();
            {% endif %}
            event.target.playVideo();
        }

        function onPlayerStateChange(event) {
            {% if settings.home_order_position_1 == 'video' %}
                if (event.data == YT.PlayerState.PLAYING) {
                    jQueryNuvem(".js-home-video-image").addClass("fade-in");
                }
            {% endif %}
            if (event.data == YT.PlayerState.ENDED) {
                event.target.seekTo(0);
                event.target.playVideo();
            }
        }

    {% endif %}

    {# /* // product Youtube video */ #}

    {% if template == 'product' and settings.product_video_embed %}
        {% set video_url = settings.product_video_embed %}
        {% set video_format = 
            '/watch?v=' in video_url ? '/watch?v=' :
            '/youtu.be/' in video_url ? '/youtu.be/' :
            '/shorts/' in video_url ? '/shorts/'
        %}
        {% set video_id = video_url|split(video_format)|last %}

        function loadVideoFrame() {
            window.youtubeIframeService.executeOnReady(() => { 
                new YT.Player('player', {
                        width: '100%',
                        videoId: '{{video_id}}',
                        playerVars: { 'autoplay': 1, 'playsinline': 1, 'rel': 0, 'loop': 1, 'autopause': 0, 'controls': 0, 'showinfo': 0, 'modestbranding': 1, 'branding': 0, 'fs': 0, 'iv_load_policy': 3 },
                        events: {
                            'onReady': onPlayerReady,
                            'onStateChange':onPlayerStateChange
                        }
                    }
                );
            });
        };

        {% if settings.product_video_type == 'autoplay' %}
            jQueryNuvem('.js-product-video').on('lazyloaded', function(e){
                loadVideoFrame();
            });
            if (window.innerWidth < 768) {
                window.addEventListener("pointerdown", () => {
                    loadVideoFrame();
                }, { once: true });
            } else {
                loadVideoFrame();
            }
        {% else %}
            jQueryNuvem('.js-product-play-button').on("click", function(e){
                e.preventDefault();
                jQueryNuvem(this).hide();
                jQueryNuvem(".js-product-video-image").hide();
                loadVideoFrame();
            });
        {% endif %}

        function onPlayerReady(event) {
            {% if settings.product_video_type == 'autoplay' %}
                event.target.mute();
            {% endif %}
            event.target.playVideo();
        }

        function onPlayerStateChange(event) {
            {# {% if settings.home_order_position_1 == 'video' %} #}
                if (event.data == YT.PlayerState.PLAYING) {
                    jQueryNuvem(".js-product-video-image").addClass("fade-in");
                }
            {# {% endif %} #}
            if (event.data == YT.PlayerState.ENDED) {
                event.target.seekTo(0);
                event.target.playVideo();
            }
        }

    {% endif %}


    {% if template == 'product' and product.video_url %}
        {% set video_url = product.video_url %}
        {# /* // Youtube or Vimeo video for home or each product */ #}
        LS.loadVideo('{{ video_url }}');
    {% endif %}

    {# /* // product description */ #}
    function normalizeProductDescriptionFont(root) {
        if (!root) return;
        [root, ...root.querySelectorAll("*")].forEach((element) => {
            element.style.removeProperty("font-size");
            element.style.removeProperty("line-height");
        });
    }

    const extractors = {
        video_link: (tabela) => {
            const tds = tabela.querySelectorAll("tr"); // Ajustando para pegar linhas (tr) corretamente
            if (tds.length < 2) return;

            const videoUrl = tds[0].querySelector("td:nth-child(2)").textContent.trim(); // Pegando a URL do vídeo corretamente
            if (!videoUrl) return;

            let videoId = "";
            let videoPlatform = "";
            let embedUrl = "";
            let descricaoVideo = ""; // Nova variável para a descrição do vídeo

            // Detecta plataforma
            if (videoUrl.includes("youtu.be/")) {
                videoId = videoUrl.split("youtu.be/")[1].split("?")[0];
                videoPlatform = "youtube";
            } else if (videoUrl.includes("watch?v=")) {
                videoId = videoUrl.split("watch?v=")[1].split("&")[0];
                videoPlatform = "youtube";
            } else if (videoUrl.includes("vimeo.com/")) {
                videoId = videoUrl.split("vimeo.com/")[1].split("?")[0].split("/")[0];
                videoPlatform = "vimeo";
            }

            // Gera embed URL limpo (sem controles)
            if (videoPlatform === "youtube") {
                embedUrl = `https://www.youtube.com/embed/${videoId}?autoplay=1&mute=1&controls=0&showinfo=0&rel=0&loop=1&playlist=${videoId}&modestbranding=1&playsinline=1`;
            } else if (videoPlatform === "vimeo") {
                embedUrl = `https://player.vimeo.com/video/${videoId}?autoplay=1&muted=1&background=1&loop=1&controls=0&title=0&byline=0&portrait=0&dnt=1`;
            }

            // Extraindo descrição do vídeo da tabela
            if (tds.length > 1) {
                descricaoVideo = tds[1].querySelector("td:nth-child(2)").textContent.trim(); // Pegando a descrição corretamente
            }

            // Injeta o vídeo e a descrição
            const destino = document.querySelector(".js-product-video");
            if (destino && embedUrl) {
                destino.innerHTML = `
                    <div class="product-video-container">
                        <iframe loading="lazy"
                            data-eora-video-src="${embedUrl}"
                            frameborder="0" 
                            allow="autoplay; fullscreen; picture-in-picture" 
                            allowfullscreen>
                        </iframe>
                        ${descricaoVideo ? `<div class="product-video-description">${descricaoVideo}</div>` : ""}
                    </div>
                `;
            }
        },
        descricao_curta: (tabela) => {
            const destino = document.querySelector(".js-product-description-short");
            if (!destino) return;

            const tds = tabela.querySelectorAll("td");
            destino.innerHTML = tds[1].innerHTML;
            normalizeProductDescriptionFont(destino);
        },
        video_url: (tabela) => {
            const valor = tabela.textContent.trim();
            const destinoDesktop = document.querySelector(".js-product-video-desktop");
            const destinoMobile = document.querySelector(".js-product-video-mobile");

            {# /* // separa em partes: desktop:... mobile:... */ #}
            const partes = valor.split(/\s+/);
            partes.forEach((parte) => {
            if (parte.startsWith("desktop:") && destinoDesktop) {
                destinoDesktop.innerHTML =
                `<iframe src="${parte.replace("desktop:", "")}" frameborder="0"></iframe>`;
            }
            if (parte.startsWith("mobile:") && destinoMobile) {
                destinoMobile.innerHTML =
                `<iframe src="${parte.replace("mobile:", "")}" frameborder="0"></iframe>`;
            }
            });
        },
        medidas_do_oculos: (tabela) => {
            const destino = document.querySelector(".js-glasses-measurements");
            if (!destino) return;

            const tds = tabela.querySelectorAll("tr:first-child td");
            if (tds[1]) {
                destino.innerHTML = tds[1].innerHTML;
            }
            const trs = tabela.querySelectorAll("tr");
            if (trs.length > 1) {
                const secondTr = trs[1];
                const firstTd = secondTr.querySelector("td:first-child");
                const secondTd = secondTr.querySelector("td:nth-child(2)");
                
                if (firstTd && secondTd &&
                    firstTd.textContent.trim().toLowerCase() === "titulo"
                ) {
                    const destinationTitle = document.querySelector(".js-glasses-measurements-wrapper .js-title-dropdown");
                    if (destinationTitle) {
                        destinationTitle.innerHTML = secondTd.innerHTML;
                    }
                }
            }
        },
        medidas_acessorios: (tabela) => {
            const destino = document.querySelector(".js-accessories-information");
            if (!destino) return;

            {# /* pegar o tds do primeiro tr */ #}
            const tds = tabela.querySelectorAll("tr:first-child td");
            if (tds[1]) {
                destino.innerHTML = tds[1].innerHTML;
            }

            {# /* checa se existe um segundo tr com "titulo" */ #}
            const trs = tabela.querySelectorAll("tbody > tr");
            if (trs.length > 1) {
                const secondTr = trs[1];
                const firstTd = secondTr.querySelector("td:first-child");
                const secondTd = secondTr.querySelector("td:nth-child(2)");
                if (firstTd && secondTd &&
                    firstTd.textContent.trim().toLowerCase() === "titulo"
                ) {
                    const destinationTitle = document.querySelector(".js-accessories-information-wrapper .js-title-dropdown");
                    if (destinationTitle) {
                        destinationTitle.innerHTML = secondTd.innerHTML;
                    }
                }
            }
        },
        experiencia_sem_banner: (tabela) => {
            const trs = tabela.querySelectorAll("tbody > tr");
                console.log(trs.innerHTML);
                if (trs.length === 0) return;

                // Primeiro TR: experiencia_sem_banner
                const firstTr = trs[0];
                const tdsFirst = firstTr.querySelectorAll("td");
                if (tdsFirst.length < 2) return;

                const firstKey = tdsFirst[0].textContent.trim().toLowerCase();
                if (firstKey !== "experiencia_sem_banner") return;

                const conteudo = tdsFirst[1].innerHTML.trim();

                // Cria (ou acha) o destino
                let destino = document.querySelector(".js-experiencia-sem-banner");
                if (!destino) return;

                // Checa se existe segundo TR com "titulo"
                let tituloHtml = "";
                if (trs.length > 1) {
                const secondTr = trs[1];
                const tdsSecond = secondTr.querySelectorAll("td");
                if (tdsSecond.length >= 2) {
                    const secondKey = tdsSecond[0].textContent.trim().toLowerCase();
                    if (secondKey === "titulo") {
                    tituloHtml = tdsSecond[1].innerHTML.trim();
                    }
                }
                }

                // Monta o HTML final: título acima se existir
                destino.innerHTML = `
                    ${tituloHtml ? `<div class="experiencia-sem-banner-titulo col-12">${tituloHtml}</div>` : ""}
                    <div class="experiencia-sem-banner-conteudo col-12">${conteudo}</div>
                `;
        },
        banners_experiencia_eora: (tabela) => {
            const destino = document.querySelector(".js-banners-experiencia-eora");
            const swiperEl = document.querySelector(".js-swiper-banners-experiencia");
            if (!destino || !swiperEl) return;

            const trs = tabela.querySelectorAll("tr");
            if (trs.length < 2) {
                swiperEl.classList.add('d-none');
                return;
            }

            const trImagens = trs[0];
            const trTextos = trs[1];

            {# /* Substitui o texto do título existente se houver conteúdo na primeira célula do segundo tr  */ #}
            const tituloTd = trTextos.querySelector("td:first-child");
            const tituloEl = document.querySelector(".js-banners-experiencia-title");
            if (tituloTd && tituloEl) {
                const textoTitulo = tituloTd.textContent.trim();
                if (textoTitulo) {
                    tituloEl.textContent = textoTitulo;
                }
            }

            const tdsImagens = trImagens.querySelectorAll("td");
            const tdsTextos = trTextos.querySelectorAll("td");

            let html = "";
            let temConteudo = false;

            for (let j = 1; j < tdsImagens.length; j++) {
                const imgEl = tdsImagens[j].querySelector("img");
                const imgHtml = imgEl ? `<img src="${imgEl.src}" alt="${imgEl.alt || ""}">` : "";

                let textHtml = tdsTextos[j] ? tdsTextos[j].innerHTML.trim() : "";

                {# /* Remove espaços e &nbsp; para verificar se é vazio */ #}
                const textLimpo = textHtml.replace(/(&nbsp;|\s)+/g, '');
                
                {# /* Só considera preenchido se tiver imagem ou conteúdo real de HTML */ #}
                if (imgEl || textLimpo.length > 0) temConteudo = true;

                html += `
                <div class="banner-experiencia-eora-item swiper-slide col-md-4">
                    <div class="banner-experiencia-eora-img image mb-3">${imgHtml}</div>
                    <div class="banner-experiencia-eora-text">${textHtml}</div>
                </div>
                `;
            }

            destino.innerHTML = html;

            if (!temConteudo) {
                swiperEl.classList.add('d-none');
            } else {
                swiperEl.classList.remove('d-none');
            }
        },
        banners_alternados: (tabela) => {
            const destino = document.querySelector(".js-banners-alternados-product");
            if (!destino) return;

            const trs = tabela.querySelectorAll("tr");
            if (trs.length < 2) return;

            const trImagens = trs[0]; // linha das imagens
            const trTextos = trs[1];  // linha dos textos

            const tdsImagens = trImagens.querySelectorAll("td");
            const tdsTextos = trTextos.querySelectorAll("td");

            let html = "";
            {# /* // começa do índice 1 para pular a célula da chave */ #}
            for (let j = 1; j < tdsImagens.length; j++) {
            const imgEl = tdsImagens[j].querySelector("img");
            const imgHtml = imgEl ? `<img src="${imgEl.src}" alt="${imgEl.alt || ""}">` : "";
            const textHtml = tdsTextos[j] ? tdsTextos[j].innerHTML.trim() : "";

            html += `
                <div class="banner-alternado-item">
                <div class="banner-img image">${imgHtml}</div>
                <div class="banner-text">${textHtml}</div>
                </div>
            `;
            }
            destino.innerHTML = html;
        }
        {# /* // adicionar outros */ #}
        {# /* // outra_chave: (tabela) => { ... } */ #}
    };

    function extrairPorPalavra(palavra) {
        const tabelas = document.querySelectorAll(".js-product-description-base table");

        tabelas.forEach((tabela) => {
            const firstTr = tabela.querySelector("tbody > tr:first-child");
            const firstTd = firstTr ? firstTr.querySelector("td:first-child") : null;

            if (firstTd) {
            const texto = firstTd.textContent.trim().toLowerCase();
            if (texto === palavra.toLowerCase()) {
                if (extractors[palavra]) {
                extractors[palavra](tabela);
                }
            }
            }
        });
    }

    function clearEmptyDropdowns() {
        document.querySelectorAll('.js-dropdown-wrapper-content').forEach(wrapper => {
            const content = wrapper.querySelector('.dropdown-content');
            if (!content) {
                wrapper.remove();
                return;
            }

            {# remove tags vazias, espaços, quebras e &nbsp; do texto #}
            const text = content.textContent.replace(/\u00A0/g, '').trim();
            const temTexto = text.length > 0;
            const temElementos = content.children.length > 0;

            {# só mantém se houver algum elemento OU texto visível real #}
            if (!temTexto && !temElementos) {
                wrapper.remove();
            }
        });
    }


    {# /* // uso: */ #}
    {% if template == 'product' and product.description is not empty and '<table' in product.description %}
        extrairPorPalavra("video_link");
        extrairPorPalavra("descricao_curta");
        extrairPorPalavra("medidas_do_oculos");
        extrairPorPalavra("medidas_acessorios");
        {# extrairPorPalavra("video_url"); #}
        extrairPorPalavra("banners_experiencia_eora");
        extrairPorPalavra("experiencia_sem_banner");
        extrairPorPalavra("banners_alternados");
        clearEmptyDropdowns();
    {% endif %}

    {% if template == 'product' %}
        {# banners_experiencia_eora #}
        if (window.innerWidth < 768) {
            const wrapper = document.querySelector('.js-banners-experiencia-eora');
            wrapper.classList.remove('row');

            createSwiper('.js-swiper-banners-experiencia', {
                lazy: true,
                watchOverflow: true,
                threshold: 5,
                watchSlideProgress: true,
                watchSlidesVisibility: true,
                spaceBetween: 16,
                slidesPerView: 1.15,
            })
        }
    {% endif %}


    {# /* // product card description */ #}

    {% if template != 'page' and template != 'home' %}
        {# /* // percorre todos os produtos da página */ #}
        const allProductsCards = document.querySelectorAll('.js-item-product');
        allProductsCards.forEach((card) => {
            const baseElement = card.querySelector('.js-product-card-description-base');
            if (!baseElement) return;

            const base = baseElement.content ? baseElement.content : baseElement;
            {# /* // pega todas as tabelas dentro da base */ #}
            const tabelas = base.querySelectorAll('table');

            tabelas.forEach((tabela) => {
                const firstTd = tabela.querySelector('tbody > tr:first-child > td:first-child');
                if (!firstTd) return;

                {# /* // verifica se é a tabela descricao_curta */ #}
                if (firstTd.textContent.trim().toLowerCase() === 'descricao_curta') {
                    {# /* // pega o texto da segunda célula */ #}
                    const tds = tabela.querySelectorAll('td');
                    const texto = tds[1] ? tds[1].innerHTML : '';

                    {# /* // injeta no próprio card */ #}
                    const destino = card.querySelector('.js-product-card-description-text');
                    if (destino) destino.innerHTML = texto;
                }
            });
        });
    {% endif %}

	{#/*============================================================================
	  #Product grid
	==============================================================================*/ #}

    {# /* // Secondary image on mouseover */ #}
    
    {% if settings.product_hover %}
        if (window.innerWidth > 767) {
            jQueryNuvem(document).on("mouseover", ".js-item-with-secondary-image:not(.item-with-two-images)", function(e) {
                var secondary_image_to_show = jQueryNuvem(this).find(".js-item-image-secondary");
                secondary_image_to_show.show();
                secondary_image_to_show.on('lazyloaded', function(e){
                    jQueryNuvem(e.currentTarget).closest(".js-item-with-secondary-image").addClass("item-with-two-images");
                });
            });
        }
    {% endif %}

    var nav_height = jQueryNuvem(".js-head-main").innerHeight();

	{% if template == 'category' %}
        
        {% if settings.best_sellers_style %}

            var lazyVal = true;
            var watchOverflowVal = true;
            var centerInsufficientSlidesVal = true;

            {% set featured_desktop_slider = settings.featured_products_format_desktop == 'slider' %}
            {% set featured_only_mobile_slider = settings.featured_products_format_mobile == 'slider' and settings.featured_products_format_desktop != 'slider' %}
            {% set featured_only_desktop_slider = settings.featured_products_format_desktop == 'slider' and settings.featured_products_format_mobile != 'slider' %}
            {% set featured_columns_desktop = settings.featured_products_desktop %}
            {% set featured_columns_mobile = settings.featured_products_mobile %}
            var slidesPerViewFeaturedDesktopVal = {% if featured_columns_desktop == 2 %}2{% elseif featured_columns_desktop == 3 %}3{% elseif featured_columns_desktop == 4 %}4 {% elseif featured_columns_desktop == 5 %}5{% else %}5.8{% endif %};
            var slidesPerViewFeaturedMobileVal = {% if featured_columns_mobile == 1 %}1{% else %}2{% endif %};

            {% if featured_only_mobile_slider %}
                if (window.innerWidth < 768) {
            {% elseif featured_only_desktop_slider %}
                if (window.innerWidth > 768) {
            {% endif %}
                window.swiperLoader('.js-swiper-featured-best-sellers', {
                    lazy: lazyVal,
                    watchOverflow: watchOverflowVal,
                    centerInsufficientSlides: centerInsufficientSlidesVal,
                    autoplay: {
                        delay: 0,
                        disableOnInteraction: false,
                    },
                    freeMode: true,
                    freeModeMomentum: false,
                    speed: 60000,
                    disableOnInteraction: false,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: itemSwiperSpaceBetween,
                    slidesPerGroup: 5,
                {% if sections.primary.products | length > 4 %}
                    loop: true,
                    loopAdditionalSlides: 40,
                {% endif %}
                    navigation: {
                        nextEl: '.js-swiper-featured-best-sellers-next',
                        prevEl: '.js-swiper-featured-best-sellers-prev',
                    },
                    pagination: {
                        el: '.js-swiper-featured-best-sellers-pagination',
                            clickable: true,
                    },
                    on: {
                        beforeInit(swiper) {
                            swiper.$wrapperEl[0].style.transitionTimingFunction = 'linear';
                        },
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-featured-best-sellers-prev", ".js-swiper-featured-best-sellers-next");
                        },
                    },
                    allowTouchMove: false,
                    slidesPerView: slidesPerViewFeaturedMobileVal,
                    watchSlidesProgress: true,
                    watchSlidesVisibility: true,
                {% if featured_desktop_slider %}
                    breakpoints: {
                        768: {
                            slidesPerView: slidesPerViewFeaturedDesktopVal,
                        }
                    }
                {% endif %}
                });
            {% if featured_only_mobile_slider or featured_only_desktop_slider %}
                }
            {% endif %}
        {% endif %}

        document.querySelectorAll('.block-text-content').forEach(container => {
            const desc = container.querySelector('.block-text-content-description');
            if (!desc) return;

            desc.classList.add('line-clamp-3');

            const btn = document.createElement('button');
            btn.className = 'read-more';      
            btn.textContent = 'SAIBA MAIS';
            container.appendChild(btn);

            btn.addEventListener('click', () => {
                const isClamped = desc.classList.toggle('line-clamp-3');
                btn.textContent = isClamped ? 'SAIBA MAIS' : 'SAIBA MENOS';
                btn.classList.toggle('-less', !isClamped); 
            });
        });

        document.querySelectorAll('.js-sort').forEach(drop => {
            const toggle   = drop.querySelector('.sort-dropdown__toggle');
            const menu     = drop.querySelector('.js-menu');
            const arrow    = drop.querySelector('.js-arrow');

            toggle.addEventListener('click', () => {
                drop.classList.toggle('is-open');
                toggle.setAttribute('aria-expanded', drop.classList.contains('is-open'));
            });

            menu.addEventListener('click', e => {
                const btn = e.target.closest('button[data-sort]');
                if (!btn) return;

                const sort = btn.dataset.sort;
                const url  = new URL(window.location.href);
                url.searchParams.set('sort_by', sort);
                window.location = url.toString();
            });

            document.addEventListener('click', e => {
                if (!drop.contains(e.target)) {
                drop.classList.remove('is-open');
                toggle.setAttribute('aria-expanded', false);
                }
            });
        });
        {# /* // Fixed category controls */ #}

            if (window.innerWidth < 768) {

                $category_controls.css("top" , nav_height.toString() + 'px');

                {# Detect if category controls are sticky and add css #}

                var categoryControlsDetector = document.querySelector(".js-category-controls-prev");
                if (categoryControlsDetector) {
                    var observer = new IntersectionObserver(function(entries) {
                        if(entries[0].intersectionRatio === 0)
                            $category_controls.addClass("is-sticky");
                        else if(entries[0].intersectionRatio === 1)
                            $category_controls.removeClass("is-sticky");
                        }, { threshold: [0,1]
                    });
                    observer.observe(categoryControlsDetector);
                }

                offsetCategories = function() {
                    var $sticky_category_controls = jQueryNuvem(".js-category-controls");

                    var categoriesOffset = jQueryNuvem(".js-head-main").outerHeight();

                    if(jQueryNuvem(".js-head-main").hasClass("compress")){
                        var categoriesOffset = categoriesOffset - topbarHeight - 1;
                    }

                    $sticky_category_controls.css('top', (categoriesOffset).toString() + 'px' );
                };

                offsetCategories();

                document.addEventListener("scroll", function(){
                    offsetCategories();
                });

            }

        {# /* // Filters */ #}

        {% if has_applied_filters %}
            jQueryNuvem('.js-filter-container').each(function(el) {
                const filterActive = jQueryNuvem(el).find(".js-filter-checkbox [type=checkbox]:checked");
                filterActive.closest(".js-filter-container").find(".js-filters-badge").text(filterActive.length).show();
            });
            const applied_filters = jQueryNuvem("#nav-filters .js-remove-filter-chip").length;
            jQueryNuvem(".js-filters-total-badge").text(applied_filters);
        {% endif %}        

	{% endif %}

{% set is_gift_guide = 'gift-guide' in category.url or 'presenteaveis-eora' in category.url %}
{% for gift_banner in settings.gift_guide_banners %}
    {% if gift_banner.link and (gift_banner.link | split('?') | first | trim('/') | split('/') | last) == (category.url | trim('/') | split('/') | last) %}{% set is_gift_guide = true %}{% endif %}
{% endfor %}

    {% if settings.pagination == 'infinite' and (template == 'category' or template == 'search') and not is_gift_guide %}

        !function() {

        	{# /* // Infinite scroll */ #}

            {% if pages.current == 1 and not pages.is_last %}
                LS.hybridScroll({
                    productGridSelector: '.js-product-table',
                    spinnerSelector: '#js-infinite-scroll-spinner',
                    loadMoreButtonSelector: '.js-load-more',
                    hideWhileScrollingSelector: ".js-hide-footer-while-scrolling",
                    productsBeforeLoadMoreButton: 50,
                    productsPerPage: 12,
                    afterLoaded: function(){
                        jQueryNuvem('.js-item-product').addClass('is-inViewport');
                    },
                });
            {% endif %}
        }();

	{% endif %}

	{#/*============================================================================
	  #Cart
	==============================================================================*/ #}

    {% if cart.free_shipping.min_price_free_shipping.min_price %}

        {# Updates free progress on page load #}

        LS.freeShippingProgress(true);

    {% endif %}

    {# /* // Position of cart page summary */ #}

    var head_height = jQueryNuvem(".js-head-main").outerHeight();

    if (window.innerWidth > 768) {
        {% if settings.head_fix_desktop %}
            jQueryNuvem("#cart-sticky-summary").css("top" , (head_height + 10).toString() + 'px');
        {% else %}
            jQueryNuvem("#cart-sticky-summary").css("top" , "10px");
        {% endif %}
    }


    {# /* // Add to cart */ #}

    function getCartImageSource($container, selector) {
        var container = $container.get()[0];
        if (!container) return '';
        var groups = [container.querySelectorAll(selector + '.js-active-variant'), container.querySelectorAll(selector)];
        for (var group = 0; group < groups.length; group++) {
            var images = groups[group];
            var index;
            for (index = 0; index < images.length; index++) {
                var srcset = images[index].getAttribute('data-srcset') || images[index].getAttribute('srcset');
                if (srcset && srcset.trim()) return srcset.trim().split(/\s+/)[0].replace(/,$/, '');
            }
            for (index = 0; index < images.length; index++) {
                var source = images[index].getAttribute('data-src') || images[index].currentSrc || images[index].getAttribute('src');
                if (source) return source;
            }
        }
        return '';
    }

    function getQuickShopImgSrc(element){
        return getCartImageSource(jQueryNuvem(element).closest('.js-quickshop-container'), 'img');
    }

    function getCartAlternatives(form) {
        var productInput = form.querySelector('[name="add_to_cart"]');
        var productId = productInput && productInput.value;
        if (!productId) return Promise.resolve(null);
        function readAlternatives(root) {
            var templates = root.querySelectorAll('template[data-eora-cart-alternatives]');
            for (var i = 0; i < templates.length; i++) {
                if (templates[i].getAttribute('data-eora-cart-alternatives') === productId) {
                    return templates[i].content.querySelector('.js-related-products-notification') ? templates[i].innerHTML : null;
                }
            }
            return null;
        }
        var localTemplate = document.querySelector('template[data-eora-cart-alternatives="' + productId + '"]');
        if (localTemplate) return Promise.resolve(readAlternatives(document));
        var href = form.getAttribute('data-eora-product-url');
        if (!href) return Promise.resolve(null);
        var url = new URL(href, window.location.origin);
        if (url.origin !== window.location.origin) return Promise.resolve(null);
        var preview = new URL(window.location.href).searchParams.get('preview');
        if (preview) url.searchParams.set('preview', preview);
        var controller = new AbortController();
        var timeout = setTimeout(function () { controller.abort(); }, 8000);
        return fetch(url.href, {credentials: 'same-origin', signal: controller.signal}).then(function (response) {
            if (!response.ok) throw new Error('cart-alternatives-failed');
            return response.text();
        }).then(function (html) {
            return readAlternatives(new DOMParser().parseFromString(html, 'text/html'));
        }).catch(function () {
            return null;
        }).finally(function () { clearTimeout(timeout); });
    }

    jQueryNuvem(document).on("click", ".js-addtocart:not(.js-addtocart-placeholder)", function (e) {

        {# INP fix: prevent default immediately before any DOM work to minimize input delay #}
        var _isContactBtn = jQueryNuvem(this).hasClass('contact') || jQueryNuvem(this).hasClass('catalog');
        {% if settings.ajax_cart %}
        if (!_isContactBtn) {
            e.preventDefault();
        }
        {% endif %}
        if (_isContactBtn || this.disabled || jQueryNuvem(this).hasClass('nostock')) return;

        {# Button variables for transitions on add to cart #}

        var $productContainer = jQueryNuvem(this).closest('.js-product-container');
        var $productVariants = $productContainer.find(".js-variation-option");
        var $productButton = $productContainer.find("input[type='submit'].js-addtocart");
        var productButton = $productButton.get()[0];
        var productButtonWidth = productButton ? productButton.offsetWidth : 0;

        {# Define if event comes from quickshop, product page or cross selling #}

        var isQuickShop = $productContainer.hasClass('js-quickshop-container');
        if (isQuickShop) {
            var $productButtonContainer = $productButton.closest(".js-item-submit-container");
        }
        var isCrossSelling = $productContainer.hasClass('js-cross-selling-container');
        var $productButtonPlaceholder = $productContainer.find(".js-addtocart-placeholder");
        var $productButtonText = $productButtonPlaceholder.find(".js-addtocart-text");
        var $productButtonAdding = $productButtonPlaceholder.find(".js-addtocart-adding");
        var $productButtonSuccess = $productButtonPlaceholder.find(".js-addtocart-success");

        {# Added item information for notification #}

        if (isCrossSelling) {
            var imageSrc = $productContainer.find('.js-cross-selling-product-image').attr('src');
            var quantity = $productContainer.data('quantity')
            var name = $productContainer.find('.js-cross-selling-product-name').text();
            var price = $productContainer.find('.js-cross-selling-promo-price').text();
            var addedToCartCopy = $productContainer.data('add-to-cart-translation');
        } else if (!isQuickShop) {
            var imageSrc = getCartImageSource($productContainer, '.js-product-slide-img');
            var quantity = $productContainer.find('.js-quantity-input').val();
            var name = $productContainer.find('.js-product-name').text();
            var price = $productContainer.find('.js-price-display').text();
            var addedToCartCopy = "{{ 'Agregar al carrito' | translate }}";
        } else {
            var imageSrc = getQuickShopImgSrc(this);
            var quantity = 1;
            var name = $productContainer.find('.js-item-name').text();
            var price = $productContainer.find('.js-price-display').text().trim();
            var addedToCartCopy = "{{ 'Comprar' | translate }}";
            if ($productContainer.hasClass("js-quickshop-has-variants")) {
                var addedToCartCopy = "{{ 'Agregar al carrito' | translate }}";
            }else{
                var addedToCartCopy = "{{ 'Comprar' | translate }}";
            }
        }

        if (!_isContactBtn) {
            var $prod_form = jQueryNuvem(this).closest("form");
            {% if settings.ajax_cart %}
                var productForm = $prod_form.get()[0];
                if (!productForm || productForm.eoraCartPending) return;
                var cartAlternativesPromise = {% if settings.add_to_cart_recommendations %}getCartAlternatives(productForm){% else %}Promise.resolve(null){% endif %};
                productForm.eoraCartPending = true;
            {% endif %}

            {# INP fix: defer visual DOM mutations to requestAnimationFrame to unblock the main thread #}

            requestAnimationFrame(function() {
            {% if settings.ajax_cart %}
                if (!productForm.eoraCartPending) return;
            {% endif %}
            $productButton.hide();
            if (isQuickShop) {
                $productButtonContainer.hide();
            }

            $productButtonPlaceholder.width(productButtonWidth).css('display' , 'block');
            $productButtonText.fadeOut();
            $productButtonAdding.addClass("active");
            }); {# end requestAnimationFrame #}

            {% if settings.ajax_cart %}

                var callback_add_to_cart = async function(html_notification_related_products, html_notification_cross_selling) {
                    productForm.eoraCartPending = false;

                    {# Fill notification info #}

                    jQueryNuvem('.js-cart-notification-item-img').attr('srcset', imageSrc);
                    jQueryNuvem('.js-cart-notification-item-name').text(name);
                    jQueryNuvem('.js-cart-notification-item-quantity').text(quantity);
                    jQueryNuvem('.js-cart-notification-item-price').text(price);

                    if($productVariants.length){
                        var output = [];

                        $productVariants.each( function(el){
                            var variants = jQueryNuvem(el);
                            output.push(variants.val());
                        });
                        jQueryNuvem(".js-cart-notification-item-variant-container").show();
                        jQueryNuvem(".js-cart-notification-item-variant").text(output.join(', '))
                    }else{
                        jQueryNuvem(".js-cart-notification-item-variant-container").hide();
                    }

                    {# Set products amount wording visibility #}

                    var cartItemsBadge = jQueryNuvem(".js-cart-widget-amount");
                    var cartItemsMoney = jQueryNuvem(".js-cart-widget-total");
                    var cartItemsAmount = cartItemsBadge.text();

                    cartItemsBadge.removeClass("d-none d-md-inline-block");
                    
                    if (window.innerWidth > 768) {
                        cartItemsMoney.removeClass("d-none d-md-inline-block");
                    }

                    if(cartItemsAmount > 1){
                        jQueryNuvem(".js-cart-counts-plural").show();
                        jQueryNuvem(".js-cart-counts-singular").hide();
                    }else{
                        jQueryNuvem(".js-cart-counts-singular").show();
                        jQueryNuvem(".js-cart-counts-plural").hide();
                    }

                    {# Show button placeholder with transitions #}

                    $productButtonAdding.removeClass("active");
                    $productButtonSuccess.addClass("active");
                    setTimeout(function(){
                        $productButtonSuccess.removeClass("active");
                        $productButtonText.fadeIn();
                    },2000);
                    setTimeout(function(){
                        $productButtonPlaceholder.removeAttr("style").hide();
                        $productButton.show();
                        if (isQuickShop) {
                            $productButtonContainer.show();
                        }
                    },3000);

                    $productContainer.find(".js-added-to-cart-product-message").addClass("eora-msg-visible");

                    if (isQuickShop) {
                        jQueryNuvem("#quickshop-modal").removeClass('modal-show');
                        jQueryNuvem(".js-modal-overlay[data-modal-id='#quickshop-modal']").hide();
                        jQueryNuvem("body").removeClass("overflow-none");
                        if (typeof restoreQuickshopForm === 'function') restoreQuickshopForm();
                        if (window.innerWidth < 768) {
                            cleanURLHash();
                        }
                    }

                    let notificationWithRelatedProducts = false;

                    {% if settings.add_to_cart_recommendations %}

                        // A resposta nativa usa complementares. O popup EORA usa alternativas.
                        html_notification_related_products = await cartAlternativesPromise;

                        {# Show added to cart product related products #}

                        function recommendProductsOnAddToCart(){

                            jQueryNuvem('.js-related-products-notification-container').html("");

                            modalOpen('#related-products-notification');

                            jQueryNuvem('.js-related-products-notification-container').html(html_notification_related_products).show();

                            {# Recommendations swiper #}

                            // Set loop for recommended products

                            function calculateRelatedNotificationLoopVal(sectionSelector) {
                                let productsAmount = jQueryNuvem(sectionSelector).attr("data-related-amount");
                                let loopVal = false;
                                const applyLoop = (window.innerWidth < 768 && productsAmount > 2) || (window.innerWidth > 768 && productsAmount > 4);
                                
                                if (applyLoop) {
                                    loopVal = true;
                                }
                                
                                return loopVal;
                            }

                            let cartRelatedLoopVal = calculateRelatedNotificationLoopVal(".js-related-products-notification");

                            // Create new swiper on add to cart

                            createSwiper('.js-swiper-related-products-notification', {
                                lazy: true,
                                loop: cartRelatedLoopVal,
                                watchOverflow: true,
                                threshold: 5,
                                watchSlideProgress: true,
                                watchSlidesVisibility: true,
                                spaceBetween: itemSwiperSpaceBetween,
                                slideVisibleClass: 'js-swiper-slide-visible',
                                slidesPerView: 2.5,
                                navigation: {
                                    nextEl: '.js-swiper-related-products-notification-next',
                                    prevEl: '.js-swiper-related-products-notification-prev',
                                },
                                on: {
                                    afterInit: function () {
                                        hideSwiperControls(".js-swiper-related-products-notification-prev", ".js-swiper-related-products-notification-next");
                                    },
                                },
                                breakpoints: {
                                    768: {
                                        slidesPerView: 4,
                                    }
                                }
                            });
                        }
                        
                        notificationWithRelatedProducts = html_notification_related_products != null;

                        if(notificationWithRelatedProducts){
                            if (isQuickShop) {
                                setTimeout(function(){
                                    recommendProductsOnAddToCart();
                                },300);
                            }else{
                                recommendProductsOnAddToCart();
                            }
                        }

                    {% endif %}

                    {# Show added to cart notification #}

                    if(!notificationWithRelatedProducts){
                        setTimeout(function(){
                            {# jQueryNuvem(".js-alert-added-to-cart").show().addClass("notification-visible").removeClass("notification-hidden"); #}
                            modalOpen('#modal-cart');   

                        },500);

                        if (!cookieService.get('first_product_added_successfully')) {
                            cookieService.set('first_product_added_successfully', 1, 7 );
                        } else{
                            setTimeout(function(){
                                jQueryNuvem(".js-alert-added-to-cart").removeClass("notification-visible").addClass("notification-hidden");
                                setTimeout(function(){
                                    jQueryNuvem('.js-cart-notification-item-img').attr('src', '');
                                    jQueryNuvem(".js-alert-added-to-cart").hide();
                                },2000);
                            },8000);
                        } 
                    }

                    {# Display cross-selling promotion modal #}

                    if (html_notification_cross_selling != null) {
                        jQueryNuvem('.js-cross-selling-modal-body').html("");
                        modalOpen('#js-cross-selling-modal');
                        jQueryNuvem('.js-cross-selling-modal-body').html(html_notification_cross_selling).show();
                    }

                    {# Change prices on cross-selling promotion modal #}

                    const crossSellingContainer = document.querySelector('.js-cross-selling-container');

                    if (crossSellingContainer) {
                        LS.fillCrossSelling(crossSellingContainer);
                    }

                    {# Update shipping input zipcode on add to cart #}

                    {# Use zipcode from input if user is in product page, or use zipcode cookie if is not #}

                    if (jQueryNuvem("#product-shipping-container .js-shipping-input").val()) {
                        zipcode_on_addtocart = jQueryNuvem("#product-shipping-container .js-shipping-input").val();
                        jQueryNuvem("#cart-shipping-container .js-shipping-input").val(zipcode_on_addtocart);
                        jQueryNuvem(".js-shipping-calculator-current-zip").text(zipcode_on_addtocart);
                    } else if (cookieService.get('calculator_zipcode')){
                        var zipcode_from_cookie = cookieService.get('calculator_zipcode');
                        jQueryNuvem('.js-shipping-input').val(zipcode_from_cookie);
                        jQueryNuvem(".js-shipping-calculator-current-zip").text(zipcode_from_cookie);
                    }


                    {# Update free shipping wording #}

                    jQueryNuvem(".js-fs-add-this-product").hide();
                    jQueryNuvem(".js-fs-add-one-more").show();

                    {# Automatically close the cross-selling modal by triggering its close button #}

                    if (isCrossSelling) {
                        jQueryNuvem('#js-cross-selling-modal .js-modal-close').trigger('click');
                    }
                }
                var callback_error = function(){
                    productForm.eoraCartPending = false;
                    {# Restore real button visibility in case of error #}

                    $productButtonAdding.removeClass("active");
                    $productButtonText.fadeIn();
                    $productButtonPlaceholder.removeAttr("style").hide();
                    $productButton.show();
                    if (isQuickShop) {
                        $productButtonContainer.show();
                    }
                }
                try {
                    LS.addToCartEnhanced(
                        $prod_form,
                        addedToCartCopy,
                        '{{ "Agregando..." | translate }}',
                        '{{ "No hay más stock de este producto." | translate }}',
                        {{ store.editable_ajax_cart_enabled ? 'true' : 'false' }},
                        callback_add_to_cart,
                        callback_error
                    );
                } catch (error) {
                    callback_error();
                    throw error;
                }

            {% endif %}
        }
    });


    {# /* // Cart quantitiy changes */ #}

    jQueryNuvem(document).on("keypress", ".js-cart-quantity-input", function (e) {
        if (e.which != 8 && e.which != 0 && (e.which < 48 || e.which > 57)) {
            return false;
        }
    });

    jQueryNuvem(document).on("focusout", ".js-cart-quantity-input", function (e) {
        var itemID = jQueryNuvem(this).attr("data-item-id");
        var itemVAL = jQueryNuvem(this).val();
        if (itemVAL == 0) {
            var r = confirm("{{ '¿Seguro que quieres borrar este artículo?' | translate }}");
            if (r == true) {
                LS.removeItem(itemID, true);
            } else {
                jQueryNuvem(this).val(1);
            }
        } else {
            LS.changeQuantity(itemID, itemVAL, true);
        }
    });

    {# /* // Empty cart alert */ #}

    jQueryNuvem(".js-trigger-empty-cart-alert").on("click", function (e) {
        e.preventDefault();
        let emptyCartAlert = jQueryNuvem(".js-mobile-nav-empty-cart-alert").fadeIn(100);
        setTimeout(() => emptyCartAlert.fadeOut(500), 1500);
    });

    {# /* // Update amount wording */ #}

    document.addEventListener( 'cart.released', () => {
        const cart_amount = jQueryNuvem(".js-cart-widget-amount").text();
        if(cart_amount == 1) {
            jQueryNuvem(".js-amount-one-item").show();
            jQueryNuvem(".js-amount-many-items").hide();
        }else{
            jQueryNuvem(".js-amount-one-item").hide();
            jQueryNuvem(".js-amount-many-items").show();
        }
    });

    {# /* // Go to checkout */ #}

    {# Clear cart notification cookie after consumers continues to checkout #}

    jQueryNuvem('form[action="{{ store.cart_url | escape('js') }}"]').on("submit", function() {
        cookieService.remove('first_product_added_successfully');
    });


	{#/*============================================================================
	  #Shipping calculator
	==============================================================================*/ #}

    {# /* // Update calculated cost wording */ #}

    {% if settings.shipping_calculator_cart_page %}
        if (jQueryNuvem('.js-selected-shipping-method').length) {
            var shipping_cost = jQueryNuvem('.js-selected-shipping-method').data("cost");
            var $shippingCost = jQueryNuvem("#shipping-cost");
            $shippingCost.text(shipping_cost);
            $shippingCost.removeClass('opacity-40');
        }
    {% endif %}

	{# /* // Select and save shipping function */ #}

    selectShippingOption = function(elem, save_option) {
        jQueryNuvem(".js-shipping-method, .js-branch-method").removeClass('js-selected-shipping-method');
        jQueryNuvem(elem).addClass('js-selected-shipping-method');

        {% if settings.shipping_calculator_cart_page %}

            var shipping_cost = jQueryNuvem(elem).data("cost");
            var shipping_price_clean = jQueryNuvem(elem).data("price");

            if(shipping_price_clean = 0.00){
                var shipping_cost = '{{ Gratis | translate }}'
            }

            // Updates shipping (ship and pickup) cost on cart
            var $shippingCost = jQueryNuvem("#shipping-cost");
            $shippingCost.text(shipping_cost);
            $shippingCost.removeClass('opacity-40');

        {% endif %}

        if (save_option) {
            LS.saveCalculatedShipping(true);
        }
        if (jQueryNuvem(elem).hasClass("js-shipping-method-hidden")) {
            {# Toggle other options visibility depending if they are pickup or delivery for cart and product at the same time #}
            if (jQueryNuvem(elem).hasClass("js-pickup-option")) {
                jQueryNuvem(".js-other-pickup-options, .js-show-other-pickup-options .js-shipping-see-less").show();
                jQueryNuvem(".js-show-other-pickup-options .js-shipping-see-more").hide();
            } else {
                jQueryNuvem(".js-other-shipping-options, .js-show-more-shipping-options .js-shipping-see-less").show();
                jQueryNuvem(".js-show-more-shipping-options .js-shipping-see-more").hide()
            }
        }
    };

    {# Apply zipcode saved by cookie if there is no zipcode saved on cart from backend #}

    if (cookieService.get('calculator_zipcode')) {

        {# If there is a cookie saved based on previous calcualtion, add it to the shipping input to triggert automatic calculation #}

        var zipcode_from_cookie = cookieService.get('calculator_zipcode');

        {% if settings.ajax_cart %}

            {# If ajax cart is active, target only product input to avoid extra calulation on empty cart #}

            jQueryNuvem('#product-shipping-container .js-shipping-input').val(zipcode_from_cookie);

        {% else %}

            {# If ajax cart is inactive, target the only input present on screen #}

            jQueryNuvem('.js-shipping-input').val(zipcode_from_cookie);

        {% endif %}

        jQueryNuvem(".js-shipping-calculator-current-zip").text(zipcode_from_cookie);

        {# Hide the shipping calculator and show spinner  #}

        jQueryNuvem(".js-shipping-calculator-head").addClass("with-zip").removeClass("with-form");
        jQueryNuvem(".js-shipping-calculator-with-zipcode").addClass("transition-up-active");
        jQueryNuvem(".js-shipping-calculator-spinner").show();
    } else {

        {# If there is no cookie saved, show calcualtor #}

        jQueryNuvem(".js-shipping-calculator-form").addClass("transition-up-active");
    }

    {# Remove shipping suboptions from DOM to avoid duplicated modals #}

    removeShippingSuboptions = function(){
        var shipping_suboptions_id = jQueryNuvem(".js-modal-shipping-suboptions").attr("id");
        jQueryNuvem("#" + shipping_suboptions_id).remove();
        jQueryNuvem('.js-modal-overlay[data-modal-id="#' + shipping_suboptions_id + '"').remove();
    };

    {# /* // Calculate shipping function */ #}


    jQueryNuvem(".js-calculate-shipping").on("click", function (e) {
	    e.preventDefault();

        {# A manually requested calculation must reveal the returned options #}

        var $shippingCalculator = jQueryNuvem(e.currentTarget).closest('[data-store="shipping-calculator"]');
        $shippingCalculator.removeClass("shipping-options-hidden");
        $shippingCalculator.find(".js-toggle-shipping-options").attr("aria-expanded", "true");
        $shippingCalculator.find(".js-shipping-chevron").css("transform", "rotate(0deg)");

        {# Take the Zip code to all shipping calculators on screen #}
        let shipping_input_val = jQueryNuvem(e.currentTarget).closest(".js-shipping-calculator-form").find(".js-shipping-input").val();

        jQueryNuvem(".js-shipping-input").val(shipping_input_val);

        {# Calculate on page load for both calculators: Product and Cart #}

        if (jQueryNuvem(".js-cart-item").length) {
            LS.calculateShippingAjax(
            jQueryNuvem('#cart-shipping-container').find(".js-shipping-input").val(),
            '{{store.shipping_calculator_url | escape('js')}}',
            jQueryNuvem("#cart-shipping-container").closest(".js-shipping-calculator-container") );
        }

        jQueryNuvem(".js-shipping-calculator-current-zip").html(shipping_input_val);
        removeShippingSuboptions();
	});

	{# /* // Calculate shipping by submit */ #}

    jQueryNuvem(".js-shipping-input").on('keydown', function (e) {
	    var key = e.which ? e.which : e.keyCode;
	    var enterKey = 13;
	    if (key === enterKey) {
	        e.preventDefault();
            jQueryNuvem(e.currentTarget).closest(".js-shipping-calculator-form").find(".js-calculate-shipping").trigger('click');
	        if (window.innerWidth < 768) {
                jQueryNuvem(e.currentTarget).trigger('blur');
	        }
	    }
	});

    {# /* // Shipping and branch click */ #}

    jQueryNuvem(document).on("change", ".js-shipping-method, .js-branch-method", function (e) {
        selectShippingOption(this, true);
        jQueryNuvem(".js-shipping-method-unavailable").hide();
    });

    {# /* // Select shipping first option on results */ #}

    jQueryNuvem(document).on('shipping.options.checked', '.js-shipping-method', function (e) {
        let shippingPrice = jQueryNuvem(this).attr("data-price");
        LS.addToTotal(shippingPrice);

        let total = (LS.data.cart.total / 100) + parseFloat(shippingPrice);
        jQueryNuvem(".js-cart-widget-total").html(LS.formatToCurrency(total));

        selectShippingOption(this, false);
    });

    {# /* // Toggle shipping options collapse */ #}

    jQueryNuvem(document).on("click", ".js-toggle-shipping-options", function(e) {
        e.preventDefault();
        var $container = jQueryNuvem(this).closest('[data-store="shipping-calculator"]');
        var $response = $container.find(".js-shipping-calculator-response");
        var $chevron = jQueryNuvem(this).find(".js-shipping-chevron");
        if ($container.hasClass("shipping-options-hidden")) {
            $container.removeClass("shipping-options-hidden");
            $response.slideDown(300);
            $chevron.css("transform", "rotate(0deg)");
            jQueryNuvem(this).attr("aria-expanded", "true");
        } else {
            $container.addClass("shipping-options-hidden");
            $response.slideUp(300);
            $chevron.css("transform", "rotate(180deg)");
            jQueryNuvem(this).attr("aria-expanded", "false");
        }
    });

    {# /* // Toggle more shipping options */ #}

    jQueryNuvem(document).on("click", ".js-toggle-more-shipping-options", function(e) {
	    e.preventDefault();

        {# Toggle other options depending if they are pickup or delivery for cart and product at the same time #}

        if(jQueryNuvem(this).hasClass("js-show-other-pickup-options")){
            jQueryNuvem(".js-other-pickup-options").slideToggle(600);
            jQueryNuvem(".js-show-other-pickup-options .js-shipping-see-less, .js-show-other-pickup-options .js-shipping-see-more").toggle();
        }else{
            jQueryNuvem(".js-other-shipping-options").slideToggle(600);
            jQueryNuvem(".js-show-more-shipping-options .js-shipping-see-less, .js-show-more-shipping-options .js-shipping-see-more").toggle();
        }
	});

    {# /* // Calculate shipping on page load */ #}

    {# Only shipping input has value, cart has saved shipping and there is no branch selected #}

    calculateCartShippingOnLoad = function() {
        {# Triggers function when a zipcode input is filled #}
        if (jQueryNuvem("#cart-shipping-container .js-shipping-input").val()) {
            // If user already had calculated shipping: recalculate shipping
            setTimeout(function() {
                LS.calculateShippingAjax(
                    jQueryNuvem('#cart-shipping-container').find(".js-shipping-input").val(),
                    '{{store.shipping_calculator_url | escape('js')}}',
                    jQueryNuvem("#cart-shipping-container").closest(".js-shipping-calculator-container") );
                removeShippingSuboptions();
                window.toggleAccordionPrivate("#cart-shipping-container .js-toggle-shipping");
            }, 100);
        }

        if (jQueryNuvem(".js-branch-method").hasClass('js-selected-shipping-method')) {
            {% if store.branches|length > 1 %}
                window.toggleAccordionPrivate("#cart-shipping-container .js-toggle-branches");
            {% endif %}
        }
    };

    {% if cart.has_shippable_products %}
        calculateCartShippingOnLoad();
    {% endif %}

    {# /* // Change CP */ #}

    jQueryNuvem(document).on("click", ".js-shipping-calculator-change-zipcode", function(e) {
        e.preventDefault();
        jQueryNuvem(".js-shipping-calculator-response").fadeOut(100);
        jQueryNuvem(".js-shipping-calculator-head").addClass("with-form").removeClass("with-zip");
        jQueryNuvem(".js-shipping-calculator-with-zipcode").removeClass("transition-up-active");
        jQueryNuvem(".js-shipping-calculator-form").addClass("transition-up-active");
    });

	{# /* // Shipping provinces */ #}

	{% if provinces_json %}
        jQueryNuvem('select[name="country"]').on("change", function (e) {
		    var provinces = {{ provinces_json | default('{}') | raw }};
		    LS.swapProvinces(provinces[jQueryNuvem(e.currentTarget).val()]);
		}).trigger('change');
	{% endif %}


    {# /* // Change store country: From invalid zipcode message */ #}

    jQueryNuvem(document).on("click", ".js-save-shipping-country", function(e) {

        e.preventDefault();

        {# Change shipping country #}

        lang_select_option = jQueryNuvem(this).closest(".js-modal-shipping-country");
        changeLang(lang_select_option);

        jQueryNuvem(this).text('{{ "Aplicando..." | translate }}').addClass("disabled");
    });

    {#/*============================================================================
      #Forms
    ==============================================================================*/ #}

    {# IOS form CSS to avoid autozoom on focus #}

    var isIOS = /iPad|iPhone|iPod/.test(navigator.userAgent) && !window.MSStream;
    if (isIOS) {
        var ios_input_fields = jQueryNuvem("input[type='text'], input[type='number'], input[type='password'], input[type='tel'], textarea, input[type='search'], input[type='hidden'], input[type='email']");
        ios_input_fields.addClass("form-control-ios");
        jQueryNuvem(".js-quantity").addClass("form-group-quantity-ios");
        jQueryNuvem(".js-cart-quantity-container").addClass("cart-quantity-container-ios");
        jQueryNuvem(".js-search-form").toggleClass("search-form-ios");
        jQueryNuvem(".js-price-filter-btn").addClass("price-btn-ios");
        jQueryNuvem(".js-price-filter-empty").addClass("input-clear-content-ios");
    }

    {#/*============================================================================
      #Footer
    ==============================================================================*/ #}

    {% if settings.footer_menu and settings.footer_menu_show %}
        jQueryNuvem(".js-footer-col-sticky").css("top" , head_height + 40 + 'px');
    {% endif %}

    {% if store.afip %}

        {# Add alt attribute to external AFIP logo to improve SEO #}

        jQueryNuvem('img[src*="www.afip.gob.ar"]').attr('alt', '{{ "Logo de AFIP" | translate }}');

    {% endif %}


    {#/*============================================================================
      #Empty placeholders
    ==============================================================================*/ #}

    {% set show_help = not has_products %}

    {% if template == 'home' and show_help %}

        {# /* // Home slider */ #}

        var width = window.innerWidth;
        if (width > 767) {
            var slider_empty_autoplay = {delay: 6000,};
        } else {
            var slider_empty_autoplay = false;
        }

        window.homeEmptySlider = {
            getAutoRotation: function() {
                return slider_empty_autoplay;
            },
        };
        createSwiper('.js-home-empty-slider', {
            {% if not params.preview %}
            lazy: true,
            {% endif %}
            loop: true,
            autoplay: slider_empty_autoplay,
            navigation: {
                nextEl: '.js-swiper-empty-home-next',
                prevEl: '.js-swiper-empty-home-prev',
            },
            on: {
                init: function () {
                    jQueryNuvem(".js-home-empty-slider").css("visibility", "visible").css("height", "100%");
                },
            },
        });


        {# /* // Banner services slider */ #}
        var width = window.innerWidth;
        if (width < 767) {
            createSwiper('.js-informative-banners', {
                slidesPerView: 1,
                watchOverflow: true,
                centerInsufficientSlides: true,
                pagination: {
                    el: '.js-informative-banners-pagination',
                    clickable: true,
                },
                breakpoints: {
                    640: {
                        slidesPerView: 3,
                    }
                }
            });
        }

    {% endif %}

    {% if template == '404' and show_help %}

        {# /* // Product Related */ #}

        createSwiper('.js-swiper-related', {
            lazy: true,
            loop: true,
            watchOverflow: true,
            slidesPerView: slidesPerViewMobileVal,
            watchSlideProgress: true,
            watchSlidesVisibility: true,
            spaceBetween: itemSwiperSpaceBetween,
            slideVisibleClass: 'js-swiper-slide-visible',
            slidesPerView: 2,
            navigation: {
                nextEl: '.js-swiper-related-next',
                prevEl: '.js-swiper-related-prev',
            },
            pagination: {
                el: '.js-swiper-related-pagination',
                clickable: true,
            },
            breakpoints: {
                768: {
                    slidesPerView: 4,
                }
            }
        });

        {# /* // Product slider */ #}

        createSwiper('.js-swiper-product', {
            lazy: true,
            slidesPerView: 'auto',
            watchOverflow: true,
            navigation: {
                nextEl: '.js-swiper-product-next',
                prevEl: '.js-swiper-product-prev',
            },
            spaceBetween: 25,
            pagination: {
                el: '.js-swiper-product-pagination',
                clickable: true,
            },
            on: {
                init: function () {
                    jQueryNuvem(".js-product-slider-placeholder").hide();
                    jQueryNuvem(".js-swiper-product").css("visibility", "visible").css("height", "auto");
                },
            },
            breakpoints: {
                768: {
                    slidesPerView: 'auto',
                }
            },
        });

        {# /* 404 handling to show the example product */ #}

        if ( window.location.pathname === "/product/example/" || window.location.pathname === "/br/product/example/" ) {
            document.title = "{{ "Producto de ejemplo" | translate | escape('js') }}";
            jQueryNuvem("#page-error").hide();
            jQueryNuvem("#product-example").show();
        } else {
            jQueryNuvem("#product-example").hide();
        }

    {% endif %}

    {% if template == 'page' %}
        {# pagina de Por trás das lentes #}
        {% set behind_lens_page = settings.behind_lens_page_url %}
        {% set is_behind_lens_page = page.handle == behind_lens_page %}

        {# /* pagina de campanha */ #}
        {% set page_current_01 = settings.campaign_page_01_url %}
        {% set page_current_02 = settings.campaign_page_02_url %}
        {% set page_current_03 = settings.campaign_page_03_url %}
        {% set page_current_04 = settings.campaign_page_04_url %}
        {% set page_current_05 = settings.campaign_page_05_url %}
        {% set page_current_06 = settings.campaign_page_06_url %}
        {% set page_current_07 = settings.campaign_page_07_url %}
        {% set page_current_08 = settings.campaign_page_08_url %}
        {% set page_current_09 = settings.campaign_page_09_url %}
        {% set page_current_10 = settings.campaign_page_10_url | default('colecao-verao') | trim('/') %}

        {% set is_campaign_01 = page.handle == page_current_01 %}
        {% set is_campaign_02 = page.handle == page_current_02 %}
        {% set is_campaign_03 = page.handle == page_current_03 %}
        {% set is_campaign_04 = page.handle == page_current_04 %}
        {% set is_campaign_05 = page.handle == page_current_05 %}
        {% set is_campaign_06 = page.handle == page_current_06 %}
        {% set is_campaign_07 = page.handle == page_current_07 %}
        {% set is_campaign_08 = page.handle == page_current_08 %}
        {% set is_campaign_09 = page.handle == page_current_09 %}
        {% set is_campaign_10 = page.handle == page_current_10 %}

        {% set is_marcela_page = template == 'page' and (page.handle == 'favoritosdamarcela' or page.handle == (settings.marcela_page_url | default('favoritosdamarcela') | trim('/'))) %}
        {% set is_best_sellers_eora_page = template == 'page' and (page.handle == (settings.best_sellers_eora_page_url | default('best-sellers1') | trim('/')) or page.handle == 'best-sellers1') %}
        {% set is_on_campaign_page = not (is_best_sellers_eora_page or is_marcela_page or (template == 'page' and page.handle == page_current_10)) and (is_campaign_01 or is_campaign_02 or is_campaign_03 or is_campaign_04 or is_campaign_05 or is_campaign_06 or is_campaign_07 or is_campaign_08 or is_campaign_09 or is_campaign_10) %}

        {% if is_on_campaign_page %}

            {# settings sections #}
            {% set current_settings_name = '' %}
            {% set current_settings_name_02 = '' %}

            {% if is_campaign_01 %}
                {% set current_settings_name = 'campaign_page_01' %}
                let c_settings_name = 'campaign_page_01';

            {% elseif is_campaign_02 %}
                {% set current_settings_name = 'campaign_page_02' %}
                let c_settings_name = 'campaign_page_02';

            {% elseif is_campaign_03 %}
                {% set current_settings_name = 'campaign_page_03' %}
                let c_settings_name = 'campaign_page_03';

            {% elseif is_campaign_04 %}
                {% set current_settings_name = 'campaign_page_04' %}
                let c_settings_name = 'campaign_page_04';

            {% elseif is_campaign_05 %}
                {% set current_settings_name = 'campaign_page_05' %}
                let c_settings_name = 'campaign_page_05';

            {% elseif is_campaign_06 %}
                {% set current_settings_name = 'campaign_page_06' %}
                let c_settings_name = 'campaign_page_06';

            {% elseif is_campaign_07 %}
                {% set current_settings_name = 'campaign_page_07' %}
                let c_settings_name = 'campaign_page_07';

            {% elseif is_campaign_08 %}
                {% set current_settings_name = 'campaign_page_08' %}
                let c_settings_name = 'campaign_page_08';

            {% elseif is_campaign_09 %}
                {% set current_settings_name = 'campaign_page_09' %}
                let c_settings_name = 'campaign_page_09';

            {% elseif is_campaign_10 %}
                {% set current_settings_name = 'campaign_page_10' %}
                let c_settings_name = 'campaign_page_10';
            {% endif %}

            {% set current_settings_name_02 = current_settings_name ~ '_02' %}
            let c_settings_name_02 = c_settings_name + '_02';

            {% set section_products_active = attribute(settings,"#{current_settings_name}_products_active") %}
            {% set section_products_02_active = attribute(settings,"#{current_settings_name_02}_products_active") %}


            {# 01 primeiro carrossel de produtos #}
            {% if section_products_active %}


                {% set section_products_format_desktop = attribute(settings,"#{current_settings_name}_products_format_desktop") %}
                {% set section_products_format_mobile = attribute(settings,"#{current_settings_name}_products_format_mobile") %}
                {% set section_columns_desktop = attribute(settings,"#{current_settings_name}_products_desktop") %}
                {% set section_columns_mobile = attribute(settings,"#{current_settings_name}_products_mobile") %}

                {% set campaign_desktop_slider = section_products_format_desktop == 'slider' %}
                {% set campaign_only_mobile_slider = section_products_format_mobile == 'slider' and section_products_format_desktop != 'slider' %}
                {% set campaign_only_desktop_slider = section_products_format_desktop == 'slider' and section_products_format_mobile != 'slider' %}
                {% set campaign_columns_desktop = section_columns_desktop %}
                {% set campaign_columns_mobile = section_columns_mobile %}

                let swiper_name_products = '.js-swiper-' + c_settings_name;
                let swiper_name_products_pagination = '.js-swiper-' + c_settings_name + '-pagination';

                var slidesPerViewNewDesktopVal = {% if campaign_columns_desktop == 2 %}2{% elseif campaign_columns_desktop == 3 %}3{% else %}4.2{% endif %};
                var slidesPerViewNewMobileVal = {% if campaign_columns_mobile == 1 %}1.35{% else %}2.35{% endif %};

                var preloadImagesValue = false;
                var lazyValue = true;
                var loopValue = true;
                var paginationClickableValue = true;
                var watchOverflowVal = true;
                var centerInsufficientSlidesVal = true;

                {% if campaign_only_mobile_slider %}
                    if (window.innerWidth < 768) {
                {% elseif campaign_only_desktop_slider %}
                    if (window.innerWidth > 768) {
                {% endif %}
                    createSwiper(swiper_name_products, {
                        watchOverflow: true,
                        watchSlidesVisibility : true,
                        slidesPerView: slidesPerViewNewMobileVal,
                        spaceBetween: 16,
                        navigation: {
                            nextEl: `${swiper_name_products}-next`,
                            prevEl: `${swiper_name_products}-prev`,
                        },
                        pagination: {
                            el: swiper_name_products_pagination,
                            clickable: true,
                        },
                        breakpoints: {
                            768: {
                                loop: false,
                                slidesPerView: slidesPerViewNewDesktopVal,
                            }
                        }
                    });
                {% if campaign_only_mobile_slider or campaign_only_desktop_slider %}
                    }
                {% endif %}
            {% endif %}

            {# 02 segundo carrossel de produtos #}
            {% if section_products_02_active %}
                {# /* padrão para se adequar a todos os produtos de cada pagina */ #}
                let swiper_name_products_02 = '.js-swiper-' + c_settings_name_02 ;
                let swiper_name_products_02_pagination = '.js-swiper-' + c_settings_name_02 + '-pagination';

                {% set section_products_format_desktop = attribute(settings,"#{current_settings_name_02}_products_format_desktop") %}
                {% set section_products_format_mobile = attribute(settings,"#{current_settings_name_02}_products_format_mobile") %}
                {% set section_columns_desktop = attribute(settings,"#{current_settings_name_02}_products_desktop") %}
                {% set section_columns_mobile = attribute(settings,"#{current_settings_name_02}_products_mobile") %}


                {% set campaign_desktop_slider = section_products_format_desktop == 'slider' %}
                {% set campaign_only_mobile_slider = section_products_format_mobile == 'slider' and section_products_format_desktop != 'slider' %}
                {% set campaign_only_desktop_slider = section_products_format_desktop == 'slider' and section_products_format_mobile != 'slider' %}
                {% set campaign_columns_desktop = section_columns_desktop %}
                {% set campaign_columns_mobile = section_columns_mobile %}

                var slidesPerViewNewDesktopVal = {% if campaign_columns_desktop == 2 %}2{% elseif campaign_columns_desktop == 3 %}3{% else %}4.2{% endif %};
                var slidesPerViewNewMobileVal = {% if campaign_columns_mobile == 1 %}1.35{% else %}2.35{% endif %};


                var preloadImagesValue = false;
                var lazyValue = true;
                var loopValue = true;
                var paginationClickableValue = true;
                var watchOverflowVal = true;
                var centerInsufficientSlidesVal = true;

                {% if campaign_only_mobile_slider %}
                    if (window.innerWidth < 768) {
                {% elseif campaign_only_desktop_slider %}
                    if (window.innerWidth > 768) {
                {% endif %}
                    createSwiper(swiper_name_products_02, {
                        watchOverflow: true,
                        watchSlidesVisibility : true,
                        slidesPerView: slidesPerViewNewMobileVal,
                        spaceBetween: 16,
                        navigation: {
                            nextEl: `${swiper_name_products_02}-next`,
                            prevEl: `${swiper_name_products_02}-prev`,
                        },
                        pagination: {
                            el: swiper_name_products_02_pagination,
                            clickable: true,
                        },
                        breakpoints: {
                            768: {
                                loop: false,
                                slidesPerView: slidesPerViewNewDesktopVal,
                            }
                        }
                    });
                {% if campaign_only_mobile_slider or campaign_only_desktop_slider %}
                    }
                {% endif %}
            {% endif %}

{# 03 terceiro carrossel de produtos #}
{% set current_settings_name_03 = current_settings_name ~ '_03' %}
let c_settings_name_03 = c_settings_name + '_03';
{% set section_products_03_active = attribute(settings,"#{current_settings_name_03}_products_active") %}

{% if section_products_03_active %}

    {% set section_products_format_desktop = attribute(settings,"#{current_settings_name_03}_products_format_desktop") %}
    {% set section_products_format_mobile = attribute(settings,"#{current_settings_name_03}_products_format_mobile") %}
    {% set section_columns_desktop = attribute(settings,"#{current_settings_name_03}_products_desktop") %}
    {% set section_columns_mobile = attribute(settings,"#{current_settings_name_03}_products_mobile") %}

    {% set campaign_desktop_slider = section_products_format_desktop == 'slider' %}
    {% set campaign_only_mobile_slider = section_products_format_mobile == 'slider' and section_products_format_desktop != 'slider' %}
    {% set campaign_only_desktop_slider = section_products_format_desktop == 'slider' and section_products_format_mobile != 'slider' %}

    let swiper_name_products_03 = '.js-swiper-' + c_settings_name_03;
    let swiper_name_products_03_pagination = '.js-swiper-' + c_settings_name_03 + '-pagination';

    var slidesPerViewNewDesktopVal = {% if section_columns_desktop == 2 %}2{% elseif section_columns_desktop == 3 %}3{% else %}4.2{% endif %};
    var slidesPerViewNewMobileVal = {% if section_columns_mobile == 1 %}1.35{% else %}2.35{% endif %};

    {% if campaign_only_mobile_slider %}
        if (window.innerWidth < 768) {
    {% elseif campaign_only_desktop_slider %}
        if (window.innerWidth > 768) {
    {% endif %}
        createSwiper(swiper_name_products_03, {
            watchOverflow: true,
            watchSlidesVisibility : true,
            slidesPerView: slidesPerViewNewMobileVal,
            spaceBetween: 16,
            navigation: {
                nextEl: `${swiper_name_products_03}-next`,
                prevEl: `${swiper_name_products_03}-prev`,
            },
            pagination: {
                el: swiper_name_products_03_pagination,
                clickable: true,
            },
            breakpoints: {
                768: {
                    loop: false,
                    slidesPerView: slidesPerViewNewDesktopVal,
                }
            }
        });
    {% if campaign_only_mobile_slider or campaign_only_desktop_slider %}
        }
    {% endif %}
{% endif %}

{# 04 quarto carrossel de produtos #}
{% set current_settings_name_04 = current_settings_name ~ '_04' %}
let c_settings_name_04 = c_settings_name + '_04';
{% set section_products_04_active = attribute(settings,"#{current_settings_name_04}_products_active") %}

{% if section_products_04_active %}

    {% set section_products_format_desktop = attribute(settings,"#{current_settings_name_04}_products_format_desktop") %}
    {% set section_products_format_mobile = attribute(settings,"#{current_settings_name_04}_products_format_mobile") %}
    {% set section_columns_desktop = attribute(settings,"#{current_settings_name_04}_products_desktop") %}
    {% set section_columns_mobile = attribute(settings,"#{current_settings_name_04}_products_mobile") %}

    {% set campaign_desktop_slider = section_products_format_desktop == 'slider' %}
    {% set campaign_only_mobile_slider = section_products_format_mobile == 'slider' and section_products_format_desktop != 'slider' %}
    {% set campaign_only_desktop_slider = section_products_format_desktop == 'slider' and section_products_format_mobile != 'slider' %}

    let swiper_name_products_04 = '.js-swiper-' + c_settings_name_04;
    let swiper_name_products_04_pagination = '.js-swiper-' + c_settings_name_04 + '-pagination';

    var slidesPerViewNewDesktopVal = {% if section_columns_desktop == 2 %}2{% elseif section_columns_desktop == 3 %}3{% else %}4.2{% endif %};
    var slidesPerViewNewMobileVal = {% if section_columns_mobile == 1 %}1.35{% else %}2.35{% endif %};

    {% if campaign_only_mobile_slider %}
        if (window.innerWidth < 768) {
    {% elseif campaign_only_desktop_slider %}
        if (window.innerWidth > 768) {
    {% endif %}
        createSwiper(swiper_name_products_04, {
            watchOverflow: true,
            watchSlidesVisibility : true,
            slidesPerView: slidesPerViewNewMobileVal,
            spaceBetween: 16,
            navigation: {
                nextEl: `${swiper_name_products_04}-next`,
                prevEl: `${swiper_name_products_04}-prev`,
            },
            pagination: {
                el: swiper_name_products_04_pagination,
                clickable: true,
            },
            breakpoints: {
                768: {
                    loop: false,
                    slidesPerView: slidesPerViewNewDesktopVal,
                }
            }
        });
    {% if campaign_only_mobile_slider or campaign_only_desktop_slider %}
        }
    {% endif %}
{% endif %}


            {# {% if section_products_02_active %} #}

            {# /* padrão para se adequar a todos os produtos de cada pagina */ #}
            {# let swiper_name_products_02 = '.js-swiper-' + c_settings_name_02 ;
            let swiper_name_products_02_pagination = '.js-swiper-' + c_settings_name_02 + '-pagination';
            {% set section_products_format_desktop = attribute(settings,"#{current_settings_name_02}_products_format_desktop") %}
            {% set section_products_format_mobile = attribute(settings,"#{current_settings_name_02}_products_format_mobile") %}
            {% set section_columns_desktop = attribute(settings,"#{current_settings_name_02}_products_desktop") %}
            {% set section_columns_mobile = attribute(settings,"#{current_settings_name_02}_products_mobile") %} #}


            {# {% set campaign_desktop_slider = section_products_format_desktop == 'slider' %}
            {% set campaign_only_mobile_slider = section_products_format_mobile == 'slider' and section_products_format_desktop != 'slider' %}
            {% set campaign_only_desktop_slider = section_products_format_desktop == 'slider' and section_products_format_mobile != 'slider' %}
            {% set campaign_columns_desktop = section_columns_desktop %}
            {% set campaign_columns_mobile = section_columns_mobile %}
            var slidesPerViewNewDesktopVal = {% if campaign_columns_desktop == 2 %}2{% elseif campaign_columns_desktop == 3 %}3{% else %}4.2{% endif %};
            var slidesPerViewNewMobileVal = {% if campaign_columns_mobile == 1 %}1{% else %}2{% endif %}; #}


            {# var preloadImagesValue = false;
            var lazyValue = true;
            var loopValue = true;
            var paginationClickableValue = true;
            var watchOverflowVal = true;
            var centerInsufficientSlidesVal = true; #}

            {# {% if campaign_only_mobile_slider %}
                if (window.innerWidth < 768) {
            {% elseif campaign_only_desktop_slider %}
                if (window.innerWidth > 768) {
            {% endif %} #}
                {# createSwiper(swiper_name_products_02, {
                    lazy: lazyVal,
                    watchOverflow: watchOverflowVal,
                    centerInsufficientSlides: centerInsufficientSlidesVal,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: itemSwiperSpaceBetween,
                {% if sections.favorites.products | length > 4 %}
                    loop: true,
                {% endif %}
                    navigation: {
                        nextEl: '.js-swiper-campaign_page_03_02-next',
                        prevEl: '.js-swiper-campaign_page_03_02-prev',
                    },
                    pagination: {
                        el: '.js-swiper-campaign_page_03_02-pagination',
                        clickable: true,
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-campaign_page_03_02-prev", ".js-swiper-campaign_page_03_02-next");
                        },
                    },
                    slidesPerView: 1.5,
                {% if campaign_desktop_slider %}
                    breakpoints: {
                        768: {
                            slidesPerView: slidesPerViewNewDesktopVal,
                        }
                    }
                {% endif %}
                }); #}
            {# {% if campaign_only_mobile_slider or campaign_only_desktop_slider %}
                }
            {% endif %} #}

            {# {% endif %} #}

        {% endif %}

        {% if is_on_campaign_page %}

            {% set current_settings_name = '' %}
            {% if page.handle == page_current_01 %} {% set current_settings_name = 'campaign_page_01' %}
            {% elseif page.handle == page_current_02 %} {% set current_settings_name = 'campaign_page_02' %}
            {% elseif page.handle == page_current_03 %} {% set current_settings_name = 'campaign_page_03' %}
            {% elseif page.handle == page_current_04 %} {% set current_settings_name = 'campaign_page_04' %}
            {% elseif page.handle == page_current_05 %} {% set current_settings_name = 'campaign_page_05' %}
            {% elseif page.handle == page_current_06 %} {% set current_settings_name = 'campaign_page_06' %}
            {% elseif page.handle == page_current_07 %} {% set current_settings_name = 'campaign_page_07' %}
            {% elseif page.handle == page_current_08 %} {% set current_settings_name = 'campaign_page_08' %}
            {% elseif page.handle == page_current_09 %} {% set current_settings_name = 'campaign_page_09' %}
            {% elseif page.handle == page_current_10 %} {% set current_settings_name = 'campaign_page_10' %}
            {% endif %}

            {% set campaign_banner_lado_url_video = attribute(settings,"#{current_settings_name}_banner_lado_url_video") %}
            {% set campaign_banner_lado_autoplay = attribute(settings,"#{current_settings_name}_banner_lado_autoplay") %}

            {# if (window.location.pathname.includes('seja-um-franqueado')) { #}

                {# SEJA UM FRANQUEADO VIDEO LADO  #}
                {# {% if campaign_banner_lado_url_video %}
                    const HOME_VIDEO_LADO_AUTOPLAY = {% if campaign_banner_lado_autoplay %}true{% else %}false{% endif %};

                    const HOME_VIDEO_LADO_CONTAINER =
                        document.querySelector('.js-home-video-lado-player') ||
                        document.getElementById('home-video-lado-player');

                    if (!HOME_VIDEO_LADO_CONTAINER ||
                        HOME_VIDEO_LADO_CONTAINER.hasAttribute('data-home-video-lado-loaded')) {
                        return;
                    }

                    const HOME_VIDEO_LADO_RAW_URL =
                        (HOME_VIDEO_LADO_CONTAINER.dataset.homeVideoLadoUrl ||
                        HOME_VIDEO_LADO_CONTAINER.dataset.videoLink ||
                        '').trim();

                    if (!HOME_VIDEO_LADO_RAW_URL) return;

                    const HOME_VIDEO_LADO_YT_REGEX =
                        /(?:https?:\/\/)?(?:www\.)?(?:youtu\.be\/|youtube\.com\/(?:watch\?(?:.*&)?v=|embed\/|shorts\/))([\w\-]{11})/i;
                    const HOME_VIDEO_LADO_VM_REGEX =
                        /(?:https?:\/\/)?(?:www\.)?vimeo\.com\/(?:video\/)?(\d{6,})/i;

                    let HOME_VIDEO_LADO_EMBED_URL = '';
                    let HOME_VIDEO_LADO_MATCH;

                    if ((HOME_VIDEO_LADO_MATCH = HOME_VIDEO_LADO_RAW_URL.match(HOME_VIDEO_LADO_YT_REGEX))) {
                        const HOME_VIDEO_LADO_YT_ID = HOME_VIDEO_LADO_MATCH[1];
                        const HOME_VIDEO_LADO_YT_QS = HOME_VIDEO_LADO_AUTOPLAY
                            ? `autoplay=1&mute=1&loop=1&playlist=${HOME_VIDEO_LADO_YT_ID}`
                            : `autoplay=0`;
                        HOME_VIDEO_LADO_EMBED_URL =
                            `https://www.youtube.com/embed/${HOME_VIDEO_LADO_YT_ID}?${HOME_VIDEO_LADO_YT_QS}` +
                            `&controls=1&rel=0&modestbranding=1&playsinline=1&enablejsapi=1`;
                    } else if ((HOME_VIDEO_LADO_MATCH = HOME_VIDEO_LADO_RAW_URL.match(HOME_VIDEO_LADO_VM_REGEX))) {
                        const HOME_VIDEO_LADO_VM_ID = HOME_VIDEO_LADO_MATCH[1];
                        const HOME_VIDEO_LADO_VM_QS = HOME_VIDEO_LADO_AUTOPLAY
                            ? 'autoplay=1&loop=1&muted=1'
                            : 'autoplay=0&loop=0';
                        HOME_VIDEO_LADO_EMBED_URL =
                            `https://player.vimeo.com/video/${HOME_VIDEO_LADO_VM_ID}?${HOME_VIDEO_LADO_VM_QS}` +
                            `&title=0&portrait=0`;
                    } else {
                        return;
                    }

                    HOME_VIDEO_LADO_CONTAINER.innerHTML =
                        `<iframe src="${HOME_VIDEO_LADO_EMBED_URL}" frameborder="0"
                            allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                            allowfullscreen loading="lazy"></iframe>`;

                    HOME_VIDEO_LADO_CONTAINER.setAttribute('data-home-video-lado-loaded', '1');
                {% endif %} #}

                {# SEJA UM FRANQUEADO VIDEO investmento  #}
                {# {% if settings.franqueados_investimento_url_video %}
                    const FRANQUEADO_INVESTIMENTO_AUTOPLAY = {% if settings.franqueados_investimento_autoplay %}true{% else %}false{% endif %};

                    const FRANQUEADO_INVESTIMENTO_CONTAINER =
                        document.querySelector('.js-home-video-investimento-player') ||
                        document.getElementById('home-investimento-player');

                    if (!FRANQUEADO_INVESTIMENTO_CONTAINER ||
                        FRANQUEADO_INVESTIMENTO_CONTAINER.hasAttribute('data-home-investimento-loaded')) {
                        return;
                    }

                    const FRANQUEADO_INVESTIMENTO_RAW_URL =
                        (FRANQUEADO_INVESTIMENTO_CONTAINER.dataset.homeInvestimentoUrl ||
                        FRANQUEADO_INVESTIMENTO_CONTAINER.dataset.videoLink ||
                        '').trim();

                    if (!FRANQUEADO_INVESTIMENTO_RAW_URL) return;

                    const FRANQUEADO_INVESTIMENTO_YT_REGEX =
                        /(?:https?:\/\/)?(?:www\.)?(?:youtu\.be\/|youtube\.com\/(?:watch\?(?:.*&)?v=|embed\/|shorts\/))([\w\-]{11})/i;
                    const FRANQUEADO_INVESTIMENTO_VM_REGEX =
                        /(?:https?:\/\/)?(?:www\.)?vimeo\.com\/(?:video\/)?(\d{6,})/i;

                    let FRANQUEADO_INVESTIMENTO_EMBED_URL = '';
                    let FRANQUEADO_INVESTIMENTO_MATCH;

                    if ((FRANQUEADO_INVESTIMENTO_MATCH = FRANQUEADO_INVESTIMENTO_RAW_URL.match(FRANQUEADO_INVESTIMENTO_YT_REGEX))) {
                        const FRANQUEADO_INVESTIMENTO_YT_ID = FRANQUEADO_INVESTIMENTO_MATCH[1];
                        const FRANQUEADO_INVESTIMENTO_YT_QS = FRANQUEADO_INVESTIMENTO_AUTOPLAY
                            ? `autoplay=1&mute=1&loop=1&playlist=${FRANQUEADO_INVESTIMENTO_YT_ID}`
                            : `autoplay=0`;
                        FRANQUEADO_INVESTIMENTO_EMBED_URL =
                            `https://www.youtube.com/embed/${FRANQUEADO_INVESTIMENTO_YT_ID}?${FRANQUEADO_INVESTIMENTO_YT_QS}` +
                            `&controls=1&rel=0&modestbranding=1&playsinline=1&enablejsapi=1`;
                    } else if ((FRANQUEADO_INVESTIMENTO_MATCH = FRANQUEADO_INVESTIMENTO_RAW_URL.match(FRANQUEADO_INVESTIMENTO_VM_REGEX))) {
                        const FRANQUEADO_INVESTIMENTO_VM_ID = FRANQUEADO_INVESTIMENTO_MATCH[1];
                        const FRANQUEADO_INVESTIMENTO_VM_QS = FRANQUEADO_INVESTIMENTO_AUTOPLAY
                            ? 'autoplay=1&loop=1&muted=1'
                            : 'autoplay=0&loop=0';
                        FRANQUEADO_INVESTIMENTO_EMBED_URL =
                            `https://player.vimeo.com/video/${FRANQUEADO_INVESTIMENTO_VM_ID}?${FRANQUEADO_INVESTIMENTO_VM_QS}` +
                            `&title=0&portrait=0`;
                    } else {
                        return;
                    }

                    FRANQUEADO_INVESTIMENTO_CONTAINER.innerHTML =
                        `<iframe src="${FRANQUEADO_INVESTIMENTO_EMBED_URL}" frameborder="0"
                            allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                            allowfullscreen loading="lazy"></iframe>`;

                    FRANQUEADO_INVESTIMENTO_CONTAINER.setAttribute('data-home-video-lado-loaded', '1');
                {% endif %} #}


                if (document.querySelector('.vantagens-swiper')) {
                    createSwiper('.vantagens-swiper', {
                        slidesPerView: 1.1,       
                        spaceBetween: 6,         
                        pagination: {
                            el: '.vantagens-swiper .swiper-pagination',
                            clickable: true
                        }
                    });
                }
                
                if (document.querySelector('.vertical-swiper')) {
                    createSwiper('.vertical-swiper', {
                        direction: 'vertical',
                        loop: true,           
                        slidesPerView: 2.2,
                        spaceBetween: 20,     
                        freeMode: {           
                            enabled: true,
                            momentum: false,    
                        },
                        autoplay: {
                            delay: 0,           
                            disableOnInteraction: false,
                        },
                        speed: 4000,          
                        allowTouchMove: false,
                        on: {
                            afterInit: function () {
                                const vertical_array = document.querySelectorAll('.vertical-swiper .swiper-slide');
                                let heightSlideVertical = vertical_array[0].offsetHeight * 2;
                                document.querySelector('.vertical-swiper').style.height = heightSlideVertical + 'px';
                                document.querySelector('.vertical-swiper').style.maxHeight = heightSlideVertical + 'px';
                            }
                        }
                    });
                }

                if (document.querySelector('.marcas-swiper')) {
                    createSwiper('.marcas-swiper', {
                        slidesPerView: 3,
                        spaceBetween: 2,
                        loop: true,
                        loopAdditionalSlides: 20,
                        autoplay: {
                            delay: 3000,
                            disableOnInteraction: false
                        },
                        speed: 2000,
                        breakpoints: {
                            768: {
                                slidesPerView: 4
                            },
                            1024: {
                                slidesPerView: 5
                            },
                            1280: {
                                slidesPerView: 6
                            },
                            1440: {
                                slidesPerView: 7
                            }
                        }
                    })
                }
            {# }
            else { #}
        {% elseif is_behind_lens_page %}
            {# /* // sliders_imgs */ #}
            {% set settings_name = 'behind_lens_page' %}
            {% set sliders_imgs = attribute(settings,"#{settings_name}_sliders_imgs") %}
            {% set sliders_imgs_format = attribute(settings,"#{settings_name}_sliders_imgs_format") %}

            {% if template == 'page' and (sliders_imgs and sliders_imgs is not empty and sliders_imgs_format == 'animate') %}

                {# /* // Animated sliders_imgs */ #}

                jQueryNuvem('.js-home-message-animated').each(function(el) {
                    var textContainer = jQueryNuvem(el).find(".js-home-message-text-container");
                    applyMarqueeAnimation(el , textContainer);
                });

                jQueryNuvem('.js-home-message-animated-reverse').each(function(el) {
                    var textReverseContainer = jQueryNuvem(el).find(".js-home-message-text-container-reverse");
                    applyMarqueeAnimation(el, textReverseContainer, "reverse");
                });

            {% endif %}



            {% if sliders_imgs and sliders_imgs is not empty %}

                createSwiper('.js-swiper-sliders-imgs', {
                    lazy: true,
                    watchOverflow: true,
                    centerInsufficientSlides: true,
                    threshold: 5,
                    slidesPerView: 3,
                    navigation: {
                        nextEl: '.js-swiper-sliders-imgs-next',
                        prevEl: '.js-swiper-sliders-imgs-prev',
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-sliders-imgs-prev", ".js-swiper-sliders-imgs-next");
                        },
                        {% if sliders_imgs | length > 3 and sliders_imgs | length < 6  %}
                            beforeInit: function () {
                                if (window.innerWidth > 768) {
                                    jQueryNuvem(".js-swiper-sliders-imgs-wrapper").addClass("justify-content-center");
                                }
                            },
                        {% endif %}
                    },
                    breakpoints: {
                        768: {
                            slidesPerView: 10,
                        }
                    }
                });

            {% endif %}
        {# {% else %}
                const btnOpen   = document.getElementById('btn-menu-inst');
                const drawer    = document.getElementById('drawer-menu-inst');
                const backdrop  = document.getElementById('drawer-backdrop');
                const btnClose  = document.querySelector('.drawer-close');

                function openDrawer () {
                    drawer.classList.add('is-open');
                    backdrop.classList.add('is-active');
                    document.body.style.overflow = 'hidden';
                }
                function closeDrawer () {
                    drawer.classList.remove('is-open');
                    backdrop.classList.remove('is-active');
                    document.body.style.overflow = '';
                } 

                btnOpen.addEventListener('click', openDrawer);
                btnClose.addEventListener('click', closeDrawer);
                backdrop.addEventListener('click', closeDrawer);
                
                const allMenuLinks = document.querySelectorAll('.menu-institucional .menu-link');

                allMenuLinks.forEach((link) => {
                    if (link.href === window.location.href) {
                        link.classList.add('active');
                    }
                }); #}
            {# } #}
        {% endif %}
    {% endif %}
    function moveWishlistWidget() {
        // Function to process the widget once found
        function processWidget(widget) {
            var targetContainer = jQueryNuvem('.eora-header-wishlist');
            if (!targetContainer.length) targetContainer = jQueryNuvem('.block-actions-links');

            if (widget.length && targetContainer.length && !widget.hasClass('wishlist-header-moved')) {
                // Mark as processed to verify logic ran
                widget.addClass('wishlist-header-moved wishlist-header-icon utilities-container mr-2');
                
                // Remove inline styles persistently
                widget.attr('style', ''); 
                
                // Keep the reserved header slot stable while Selly loads asynchronously.
                targetContainer.prepend(widget);
            }
        }

        // 1. Check if already exists
        var existingWidget = jQueryNuvem('#selly-wishlist-widget');
        if (existingWidget.length) {
            processWidget(existingWidget);
        }

        // Also handles a widget inserted inside another element or before the header.
        var widgetCheckPending = false;
        var observer = new MutationObserver(function() {
            if (widgetCheckPending) return;
            widgetCheckPending = true;
            window.requestAnimationFrame(function() {
                widgetCheckPending = false;
                var widget = document.querySelector('#selly-wishlist-widget:not(.wishlist-header-moved)');
                if (widget) processWidget(jQueryNuvem(widget));
            });
        });

        observer.observe(document.body, { childList: true, subtree: true, attributes: true, attributeFilter: ['id'] });
    }
    
    // Nested Mega Menu Toggle (Desktop)
    // Nested Mega Menu Toggle (Desktop)
    // Nested Mega Menu Toggle (Desktop)
    jQueryNuvem(document).on('click', '.js-desktop-submenu-toggle', function(e) {
        e.preventDefault();
        var $this = jQueryNuvem(this);
        var $li = $this.closest('li');
        var $submenu = $li.find('.desktop-submenu-list');
        var $icon = $this.find('.transition-toggle svg');
        
        // Use CSS class toggle instead of JS animation to avoid 'stop is not a function' error
        $submenu.toggleClass('is-open');
        
        // Rotate icon
        if ($this.hasClass('open')) {
             $this.removeClass('open');
             $icon.css('transform', 'rotate(0deg)');
        } else {
             $this.addClass('open');
             $icon.css('transform', 'rotate(180deg)');
        }
    });

    moveWishlistWidget();

    /* 
       FORCE SELLY WISHLIST FULLSCREEN via JS (ID + Manual)
       Targets #main-modal parent and overrides its inner card.
    */
    function forceSellyFullscreen() {
        function updateWishlistModal() {
            var found = false;
            
            // Priority Check: Does #main-modal exist?
            var mainModal = document.getElementById('main-modal');
            if (mainModal) {
                // If it contains our target text
                if (mainModal.innerText.includes('Lista de desejos')) {
                     // Find the inner card (white bg, max width)
                     // Based on snippet: absolute z-10 top-1/2 left-1/2 ... max-w-[900px]
                     // We just grab the first child div that looks like a container
                     var children = mainModal.querySelectorAll('div');
                     for (var k = 0; k < children.length; k++) {
                         var c = children[k];
                         if (c.className && typeof c.className === 'string' && (c.className.includes('max-w-[900px]') || c.className.includes('absolute'))) {
                             applyFullscreen(c);
                             found = true;
                             break;
                         }
                     }
                }
            }
            
            if (found) return;

            // Fallback: Strategy 1 (Text + Parent Walking)
            var allH3 = document.getElementsByTagName('h3');
            for (var i = 0; i < allH3.length; i++) {
                if (allH3[i].innerText === 'Lista de desejos') {
                     var p = allH3[i].parentElement;
                     while(p && p !== document.body) {
                         var s = window.getComputedStyle(p);
                         if ( (p.className.includes('z-10') && p.className.includes('absolute')) || 
                              (p.className.includes('max-w-[900px]')) || 
                              (s.position === 'fixed' || s.position === 'absolute') && s.zIndex > 100 ) {
                             applyFullscreen(p);
                             found = true;
                             break;
                         }
                         p = p.parentElement;
                     }
                }
                if (found) break;
            }
            
        }

        var checkPending = false;
        var observerOptions = {childList: true, subtree: true, characterData: true, attributes: true, attributeFilter: ['class', 'style', 'id']};
        function containsWishlistHeading(node) {
            if (node.nodeType !== 1) return false;
            if (node.matches('h3') && node.textContent.trim() === 'Lista de desejos') return true;
            return Array.from(node.querySelectorAll('h3')).some(function(heading) {
                return heading.textContent.trim() === 'Lista de desejos';
            });
        }
        var observer = new MutationObserver(function(mutations) {
            if (checkPending) return;
            var relevant = mutations.some(function(mutation) {
                var target = mutation.target.nodeType === 1 ? mutation.target : mutation.target.parentElement;
                if (target && target.closest('#main-modal')) return true;
                if (mutation.type === 'childList') {
                    return Array.from(mutation.addedNodes).some(function(node) {
                        return node.nodeType === 1 && (node.id === 'main-modal' || node.querySelector('#main-modal') || containsWishlistHeading(node));
                    });
                }
                if (target && target !== document.body && target !== document.documentElement) return containsWishlistHeading(target);
                return false;
            });
            if (!relevant) return;
            checkPending = true;
            window.requestAnimationFrame(function() {
                checkPending = false;
                // Ignore our own style writes so they cannot schedule another scan.
                observer.disconnect();
                try { updateWishlistModal(); }
                finally { observer.observe(document.body, observerOptions); }
            });
        });
        updateWishlistModal();
        observer.observe(document.body, observerOptions);
    }

    function applyFullscreen(el) {
        if (!el) return;
        if (el.style.width === '100vw' && el.style.position === 'fixed') return;

        el.style.cssText = 'position: fixed !important; inset: 0 !important; top: 0 !important; left: 0 !important; width: 100vw !important; height: 100vh !important; max-width: none !important; max-height: none !important; transform: none !important; margin: 0 !important; border-radius: 0 !important; z-index: 2147483647 !important; display: flex !important; flex-direction: column !important; background: white !important; padding: 0 !important;';
        
        if (el.children.length > 0) {
             var child = el.children[0];
             child.style.cssText += 'height: 100% !important; max-height: none !important; width: 100% !important; border-radius: 0 !important; box-shadow: none !important; max-width: none !important; display: flex !important; flex-direction: column !important;';
             
             var scrollables = child.querySelectorAll('[class*="overflow"]');
             scrollables.forEach(function(sc) {
                  sc.style.cssText += 'overflow-y: auto !important; height: 100% !important; max-height: none !important; padding-bottom: 50px !important;';
             });
        }
        
        document.body.style.overflow = 'hidden';
    }
    
    forceSellyFullscreen();

    function interceptWishlistToNewsletter() {
        var pendingWishlistClick = null;
        var isResumingClick = false;

        // Function exposed to global scope so native modal callback can use it
        window.unlockWishlist = function() {
             console.log('Unlock wishlist triggered.');
             localStorage.setItem('eora_wishlist_unlocked', 'true');
             if (pendingWishlistClick) {
                 isResumingClick = true;
                 pendingWishlistClick.click(); // Perform the action
                 isResumingClick = false;
                 pendingWishlistClick = null;
             }
        };

        // Listen for Perfit form submission
        // Since we don't have a reliable success callback for external script, we assume submission = success intent
        // We use capture to catch it early or bubbling.
        // Or we check for DOM changes indicating success.
        
        // Let's use a MutationObserver on the body to detect Perfit success messages if possible,
        // but a simple Submit listener is often enough for "when user clicks subscribe".
        document.addEventListener('submit', function(e) {
            if (e.target && (e.target.matches('form[action*="myperfit"]') || e.target.matches('.p-optin'))) {
                 console.log('Perfit form submission detected.');
                 // Give it a tiny delay to allow validation to theoretically cancel it (though harder to detect)
                 // But typically, if submit event fires, we consider it "subscribed" for this UX flow.
                 setTimeout(function() {
                     window.unlockWishlist();
                 }, 500); 
            }
        }, true);

        function openPerfitPopup() {
            if (typeof window.eoraAllowPerfitPopupOpen === 'function') {
                window.eoraAllowPerfitPopupOpen();
            }

            var perfitApi = window.PerfitOptIn && window.PerfitOptIn.IIw6HlBv;
            if (perfitApi && typeof perfitApi.open === 'function') {
                perfitApi.open();
                return true;
            }

            var nativeOpenButton = document.getElementById('p-open');
            if (nativeOpenButton) {
                nativeOpenButton.click();
                return true;
            }

            var perfitWrapper = document.querySelector('.p-layer');
            if (!perfitWrapper) {
                var perfitForm = document.querySelector('form[action*="myperfit"], .p-optin');
                if (perfitForm) {
                    perfitWrapper = perfitForm.closest('.p-layer') || perfitForm;
                }
            }

            if (!perfitWrapper) return false;

            perfitWrapper.style.display = 'flex';
            perfitWrapper.classList.remove('p-closed');
            perfitWrapper.classList.add('p-opened');
            document.body.classList.add('p-popup-open');
            return true;
        }

        function openThemeNewsletterFallback() {
            if (typeof jQueryNuvem !== 'undefined' && jQueryNuvem('#home-modal').length) {
                if (typeof modalOpen === 'function') {
                    modalOpen('#home-modal');
                } else if (typeof jQueryNuvem('#home-modal').modal === 'function') {
                    jQueryNuvem('#home-modal').modal('show');
                } else {
                    jQueryNuvem("#home-modal").show().addClass("modal-show");
                }
            } else if (window.jQuery && window.jQuery('#home-modal').length) {
                window.jQuery('#home-modal').modal('show');
            } else {
                console.warn('No newsletter popup found. Unlocking automatically as fallback.');
                window.unlockWishlist();
            }
        }

        // Use Capture Phase (true) to intercept before Selly's listeners
        window.addEventListener('click', function(e) {
            // If already unlocked or resuming, let it pass!
            if (isResumingClick || localStorage.getItem('eora_wishlist_unlocked') === 'true') {
                return;
            }

            // Check if the clicked element or its parents match our wishlist selectors
            var target = e.target;
            
            // Expanded selectors to catch product grid buttons based on USER snippet
            // The key is catching IDs starting with "wishlistselly-" or data-selly-product-id
            var wishlistBtn = target.closest('#selly-wishlist-widget, [id^="wishlistselly-"], [data-selly-product-id], .selly-wishlist-button, [class*="selly-wishlist"]');

            // If still not found, check the specific SVG path structure
            if (!wishlistBtn) {
                 var parentKeyElement = target.closest('[id^="wishlistselly-list-"]');
                 if (parentKeyElement) {
                     wishlistBtn = parentKeyElement;
                 }
            }

            if (wishlistBtn) {
                // Double check if it's not the "move to wishlist" in cart (optional, but good safety)
                // if (wishlistBtn.closest('.cart-item')) return; // adjust if needed

                // Stop everything
                e.preventDefault();
                e.stopPropagation();
                e.stopImmediatePropagation();

                console.log('Wishlist click intercepted (Locked). Opening newsletter popup...');
                
                // Store the button to click later
                pendingWishlistClick = wishlistBtn;

                if (openPerfitPopup()) {
                    console.log('Perfit popup found. Opening...');
                } else {
                    openThemeNewsletterFallback();
                }
                
                return false;
            }
        }, true); // <--- TRUE is crucial for Capture Phase
    }
    interceptWishlistToNewsletter();

});
