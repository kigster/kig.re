'use strict';

// ES6
(function ($) {
  "use strict";

  hotkeys("ctrl+option+l,ctrl+command+l,ctrl+l,?", function (event, handler) {
    event.preventDefault();
    $("#search-query").focus();
  });
  $(document).ready(function () {
    $("#search-icon").on("click", function (event) {
      $("#search-form").submit();
    });
    $("#search-form").on("submit", function (event) {
      var searchQuery;
      var searchTerms = $('#search-query')[0].value;
      window.open(
        "https://www.google.com/search?hl=en&as_epq=&as_oq=&as_eq=&as_nlo=&as_nhi=&lr=&cr=&as_qdr=all&as_sitesearch=kig.re&as_occt=title&safe=images&as_filetype=&tbs=&as_q=" +
        encodeURIComponent(searchTerms),
        "_blank",
        "width=800,height=1000,toolbar=0,resizable=1,margin=auto,left=1000"
      );
      return false;
    });
    $(document).on("keypress", function (e) {
      if (e.keyCode === 63) {
        // question mark
        $("#search-query").focus();
      }
    });
  });
  /* Mobile-menu	 */

  $("#nav-button").on("click", function () {
    $("body").toggleClass("nav-open");
    let button = $("#nav-button");
    if (button.hasClass("fa-bars"))
      button.removeClass("fa-bars").addClass("fa-times-circle");
    else button.removeClass("fa-times-circle").addClass("fa-bars");
  });
  /* Post-carousel */

  $(".related-post-carousel").owlCarousel({
    dots: false,
    nav: false,
    margin: 30,
    autoplay: true,
    responsive: {
      0: {
        items: 1
      },
      600: {
        items: 2
      },
      1000: {
        items: 3
      }
    }
  });
  new WOW().init();

  const buttonToggler = function buttonToggler(
    buttonName,
    divName,
    openLabel,
    closedLabel
  ) {
    $(buttonName).on("click", function (_event) {
      if ($(buttonName).html() === closedLabel) {
        $(divName).toggle("slow");
        setTimeout(function () {
          $(buttonName).html(openLabel);
        }, 200);
      } else {
        $(divName).toggle("slow");
        setTimeout(function () {
          $(buttonName).html(closedLabel);
        }, 200);
      }

      if (ga !== undefined) {
        ga("send", {
          hitType: "event",
          eventCategory: "self-test",
          eventAction: "show-answer",
          eventLabel: divName
        });
      }
    });
  };

  buttonToggler(
    "#problem-1-button",
    "#problem-1-solution",
    "Show me the answer!",
    "Hide the solution..."
  );
  buttonToggler(
    "#problem-2-button",
    "#problem-2-solution",
    "Show me the answer!",
    "Hide the solution..."
  );

  // Post Sidebar Functionality
  class PostSidebar {
    constructor() {
      this.sidebar = $('#post-sidebar');
      this.openBtn = $('#sidebar-open-btn');
      this.closeBtn = $('#sidebar-toggle');
      this.overlay = $('#sidebar-overlay');
      this.expandBtns = $('.expand-btn');
      
      this.init();
    }

    init() {
      this.bindEvents();
      this.handleResponsive();
      $(window).on('resize', () => this.handleResponsive());
    }

    bindEvents() {
      // Open sidebar
      this.openBtn.on('click', () => this.openSidebar());
      
      // Close sidebar
      this.closeBtn.on('click', () => this.closeSidebar());
      this.overlay.on('click', () => this.closeSidebar());
      
      // Toggle abstracts
      this.expandBtns.on('click', (e) => this.toggleAbstract(e));
      
      // Close on escape key
      $(document).on('keydown', (e) => {
        if (e.key === 'Escape' && this.sidebar.hasClass('open')) {
          this.closeSidebar();
        }
      });
    }

    openSidebar() {
      if (window.innerWidth >= 1000) {
        this.sidebar.addClass('open');
        this.overlay.addClass('active');
        $('body').addClass('sidebar-open');
      }
    }

    closeSidebar() {
      this.sidebar.removeClass('open');
      this.overlay.removeClass('active');
      $('body').removeClass('sidebar-open');
    }

    toggleAbstract(e) {
      e.preventDefault();
      const btn = $(e.target);
      const postId = btn.data('post-id');
      const abstract = $('#abstract-' + postId);
      const isExpanded = btn.attr('aria-expanded') === 'true';
      
      // Close all other abstracts first
      this.closeAllAbstracts();
      
      if (!isExpanded) {
        abstract.addClass('expanded');
        btn.text('−').attr('aria-expanded', 'true');
      }
    }

    closeAllAbstracts() {
      $('.post-abstract').removeClass('expanded');
      $('.expand-btn').text('+').attr('aria-expanded', 'false');
    }

    handleResponsive() {
      if (window.innerWidth < 1000) {
        this.closeSidebar();
        this.sidebar.hide();
        this.openBtn.hide();
      } else {
        this.sidebar.show();
        this.openBtn.show();
      }
    }
  }

  // Initialize post sidebar
  new PostSidebar();

})(jQuery);

