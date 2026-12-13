// -------------------------------------------------------------------------
// TARPUY workbook link box ------------------------------------------------
// -------------------------------------------------------------------------
// Presentation only: shows a clear button when the link box has text, flags
// text that is not a Google Sheets link, and marks "New sheet" as locked
// and disabled while a link is present (the server also refuses to create
// one).
(function (window, document, $) {
  "use strict";

  var INPUT_ID = "fieldbook_url";
  // Full Google Sheets URL, or a bare spreadsheet id.
  var SHEET_URL = /^https?:\/\/docs\.google\.com\/spreadsheets\/(u\/\d+\/)?d\/[A-Za-z0-9_-]{20,}/i;
  var SHEET_ID = /^[A-Za-z0-9_-]{30,}$/;

  function isSheetLink(value) {
    return SHEET_URL.test(value) || SHEET_ID.test(value);
  }

  function refresh() {
    var input = document.getElementById(INPUT_ID);
    if (!input) return;

    var value = (input.value || "").trim();
    var field = input.closest(".tarpuy-workbook-bar__field");
    var clear = field && field.querySelector(".tarpuy-workbook-bar__clear");
    var error = field && field.querySelector(".tarpuy-workbook-bar__error");
    var newSheet = document.querySelector(".tarpuy-workbook-bar__new");
    var invalid = value !== "" && !isSheetLink(value);

    if (field) {
      field.classList.toggle("has-value", value !== "");
      field.classList.toggle("is-invalid", invalid);
    }
    if (clear) clear.hidden = value === "";
    if (error) error.hidden = !invalid;
    input.setAttribute("aria-invalid", invalid ? "true" : "false");
    if (newSheet) {
      newSheet.classList.toggle("is-locked", value !== "");
      var button = newSheet.querySelector(".btn");
      if (button) button.disabled = value !== "";
    }
  }

  function clearLink() {
    var input = document.getElementById(INPUT_ID);
    if (!input) return;
    $(input).val("").trigger("input").trigger("change");
    refresh();
    input.focus();
  }

  function init() {
    document.addEventListener("input", function (event) {
      if (event.target && event.target.id === INPUT_ID) refresh();
    });

    document.addEventListener("click", function (event) {
      if (event.target.closest && event.target.closest(".tarpuy-workbook-bar__clear")) {
        clearLink();
      }
    });

    // Values set by the server (e.g. after "New sheet").
    $(document).on("shiny:inputchanged", function (event) {
      if (event.name === INPUT_ID) window.setTimeout(refresh, 0);
    });
    $(document).on("change", "#" + INPUT_ID, refresh);

    refresh();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})(window, document, window.jQuery);
