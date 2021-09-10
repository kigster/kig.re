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
})(jQuery);

