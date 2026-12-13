// -------------------------------------------------------------------------
// Intro workflow cards: open the matching module tab ----------------------
// -------------------------------------------------------------------------
(function (document) {
  "use strict";

  document.addEventListener("click", function (event) {
    var card = event.target.closest("[data-tarpuy-goto]");
    if (!card) {
      return;
    }

    var tab = card.getAttribute("data-tarpuy-goto");
    var link = document.querySelector(
      ".navbar a[data-value='" + tab + "']"
    );

    if (link) {
      event.preventDefault();
      link.click();
      window.scrollTo({ top: 0, behavior: "smooth" });
    }
  }, true);
})(document);
