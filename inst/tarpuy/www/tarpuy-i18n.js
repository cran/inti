// -------------------------------------------------------------------------
// TARPUY interface language (es / pt / en) --------------------------------
// -------------------------------------------------------------------------
// Translates the interface in the browser, including labels and messages
// rendered later by the server. Sheet names, data values and table contents
// are never touched. The choice is remembered on this device.
(function (window, document) {
  "use strict";

  var LANGS = ["es", "pt", "en"];
  var STORAGE_KEY = "tarpuy-lang";

  // Rich blocks marked with data-i18n="key" (HTML allowed) ----------------
  var BLOCKS = {
    "hero.lead": {
      es: "Planifica experimentos (PLEX), genera libros de campo y croquis, y llévalos al móvil. Todo queda en tu propia hoja de cálculo de Google.",
      pt: "Planeje experimentos (PLEX), gere cadernos de campo e croquis e leve-os ao celular. Tudo fica na sua própria planilha do Google.",
      en: "Plan experiments (PLEX), build fieldbooks and field sketches, and take them to your phone. Everything stays in your own Google Sheet."
    },
    "hero.note": {
      es: "Basada en el paquete <strong><em>inti</em></strong>: la app y R trabajan sobre los mismos datos.",
      pt: "Baseada no pacote <strong><em>inti</em></strong>: o app e o R trabalham sobre os mesmos dados.",
      en: "Built on the <strong><em>inti</em></strong> package: the app and R work on the same data."
    },
    "flow.plex": {
      es: "Datos del proyecto, factores y diseño experimental.",
      pt: "Dados do projeto, fatores e delineamento experimental.",
      en: "Project details, factors and experimental design."
    },
    "flow.fieldbook": {
      es: "Genera y valida el libro de campo desde la hoja de diseño.",
      pt: "Gera e valida o caderno de campo a partir da planilha de delineamento.",
      en: "Builds and validates the fieldbook from the design sheet."
    },
    "flow.sketch": {
      es: "Croquis del campo listo para exportar en PNG, SVG o PDF.",
      pt: "Croqui do campo pronto para exportar em PNG, SVG ou PDF.",
      en: "Field sketch ready to export as PNG, SVG or PDF."
    },
    "flow.mobile": {
      es: "Archivos para colectar datos con Field Book.",
      pt: "Arquivos para coletar dados com o Field Book.",
      en: "Files to collect data with Field Book."
    },
    "start.title": { es: "¿Cómo empezar?", pt: "Como começar?", en: "Getting started" },
    "start.1": {
      es: "Inicia sesión con Google (<strong>LOG IN</strong>) para dar permiso de lectura y escritura.",
      pt: "Entre com o Google (<strong>LOG IN</strong>) para autorizar a leitura e a escrita.",
      en: "Sign in with Google (<strong>LOG IN</strong>) to grant read and write access."
    },
    "start.2": {
      es: "Pega el enlace de una hoja de cálculo en la barra superior o crea una con <strong>Nueva hoja</strong>.",
      pt: "Cole o link de uma planilha na barra superior ou crie uma com <strong>Nova planilha</strong>.",
      en: "Paste a spreadsheet link in the top bar or create one with <strong>New sheet</strong>."
    },
    "start.3": {
      es: "Sigue los pasos 1 → 4. Los nombres de las hojas se cambian en <strong>Hojas</strong>.",
      pt: "Siga os passos 1 → 4. Os nomes das abas são alterados em <strong>Abas</strong>.",
      en: "Follow steps 1 → 4. Sheet names can be changed under <strong>Sheets</strong>."
    },
    "start.foot": {
      es: 'Privacidad: <a href="https://inkaverse.com/articles/policy.html" target="_blank">inkaverse.com/articles/policy</a> · Problemas o ideas: <a href="https://github.com/flozanoisla/inti/issues" target="_blank">GitHub issues</a>',
      pt: 'Privacidade: <a href="https://inkaverse.com/articles/policy.html" target="_blank">inkaverse.com/articles/policy</a> · Problemas ou ideias: <a href="https://github.com/flozanoisla/inti/issues" target="_blank">GitHub issues</a>',
      en: 'Privacy: <a href="https://inkaverse.com/articles/policy.html" target="_blank">inkaverse.com/articles/policy</a> · Problems or ideas: <a href="https://github.com/flozanoisla/inti/issues" target="_blank">GitHub issues</a>'
    },
    "rec.title": { es: "Recomendaciones", pt: "Recomendações", en: "Recommendations" },
    "rec.1": {
      es: "Si tu hoja ya tiene datos, guarda una versión antes: <em>Archivo › Historial de versiones › Asignar nombre a la versión actual</em>.",
      pt: "Se a planilha já tem dados, salve uma versão antes: <em>Arquivo › Histórico de versões › Nomear versão atual</em>.",
      en: "If your sheet already has data, save a version first: <em>File › Version history › Name current version</em>."
    },
    "rec.2": {
      es: "Usa un libro de campo por experimento. Oculta las pestañas que no uses (clic derecho › Ocultar hoja).",
      pt: "Use um caderno de campo por experimento. Oculte as abas que não usar (clique direito › Ocultar página).",
      en: "Use one fieldbook per experiment. Hide the tabs you don't use (right click › Hide sheet)."
    },
    "rec.3": {
      es: 'Para analizar los datos usa <a href="https://inkaverse.shinyapps.io/yupana/" target="_blank">Yupana</a>.',
      pt: 'Para analisar os dados use o <a href="https://inkaverse.shinyapps.io/yupana/" target="_blank">Yupana</a>.',
      en: 'To analyse the data use <a href="https://inkaverse.shinyapps.io/yupana/" target="_blank">Yupana</a>.'
    }
  };

  // Plain interface strings (source text -> translations) ---------------
  // Sheet and field names are kept as they are: they match the names
  // written in the workbook.
  var T = {
    // Page names
    "Intro": { es: "Inicio", pt: "Início" },
    "Plex": { es: "Plan", pt: "Plano" },
    "Fieldbook": { es: "Libro de campo", pt: "Caderno" },
    "Sketch": { es: "Croquis", pt: "Croqui" },
    "Mobile": { es: "Móvil", pt: "Celular" },
    "Support": { es: "Apoyar", pt: "Apoiar" },
    "Local": { es: "Local", pt: "Local" },
    "New sheet": { es: "Nueva hoja", pt: "Nova planilha" },
    "Open": { es: "Abrir", pt: "Abrir" },
    "Sheets": { es: "Hojas", pt: "Abas" },
    "Sheet names used by TARPUY": { es: "Nombres de hojas que usa TARPUY", pt: "Nomes das abas usadas pelo TARPUY" },
    "Information": { es: "Información", pt: "Informação" },
    "Design": { es: "Diseño", pt: "Delineamento" },
    "Traits": { es: "Variables", pt: "Variáveis" },
    "Experimental plan": { es: "Plan experimental", pt: "Plano experimental" },
    "Configure the project and the design, then create the sheets in your workbook.": {
      es: "Configura el proyecto y el diseño, y crea las hojas en tu libro de cálculo.",
      pt: "Configure o projeto e o delineamento e crie as abas na sua planilha."
    },
    "Generate sheets": { es: "Generar hojas", pt: "Gerar abas" },
    "Field Book": { es: "Libro de campo", pt: "Caderno de campo" },
    "Extra Sheets": { es: "Hojas extra", pt: "Abas extras" },
    "General Information": { es: "Información general", pt: "Informações gerais" },
    "Project manager": { es: "Responsable del proyecto", pt: "Responsável pelo projeto" },
    "Location": { es: "Localidad", pt: "Local" },
    "Experiment dates (start/end)": { es: "Fechas del experimento (inicio/fin)", pt: "Datas do experimento (início/fim)" },
    "to": { es: "a", pt: "a" },
    "Environment": { es: "Ambiente", pt: "Ambiente" },
    "Repository": { es: "Repositorio", pt: "Repositório" },
    "Manuscript": { es: "Manuscrito", pt: "Manuscrito" },
    "Title": { es: "Título", pt: "Título" },
    "Short title (max. 4 words)": { es: "Título corto (máx. 4 palabras)", pt: "Título curto (máx. 4 palavras)" },
    "Objective": { es: "Objetivo", pt: "Objetivo" },
    "References": { es: "Referencias", pt: "Referências" },
    "Advanced Information (optional)": { es: "Información avanzada (opcional)", pt: "Informações avançadas (opcional)" },
    "Institutions": { es: "Instituciones", pt: "Instituições" },
    "Researchers": { es: "Investigadores", pt: "Pesquisadores" },
    "Altitude (m.a.s.l)": { es: "Altitud (m s. n. m.)", pt: "Altitude (m)" },
    "Georeferencing": { es: "Georreferenciación", pt: "Georreferenciamento" },
    "Project": { es: "Proyecto", pt: "Projeto" },
    "Album": { es: "Álbum", pt: "Álbum" },
    "Experimental Design": { es: "Diseño experimental", pt: "Delineamento experimental" },
    "Factors number": { es: "Número de factores", pt: "Número de fatores" },
    "Design type": { es: "Tipo de diseño", pt: "Tipo de delineamento" },
    "Replications": { es: "Repeticiones", pt: "Repetições" },
    "Experimental units by block": { es: "Unidades experimentales por bloque", pt: "Unidades experimentais por bloco" },
    "Randomization": { es: "Aleatorización", pt: "Casualização" },
    "Zigzag": { es: "Zigzag", pt: "Zigue-zague" },
    "Plots serie": { es: "Serie de parcelas", pt: "Série de parcelas" },
    "Seed": { es: "Semilla", pt: "Semente" },
    "Fieldbook generator": { es: "Generador del libro de campo", pt: "Gerador do caderno de campo" },
    "Builds the fieldbook from the Design and Traits sheets.": {
      es: "Crea el libro de campo a partir de las hojas de diseño y variables.",
      pt: "Cria o caderno de campo a partir das abas de delineamento e variáveis."
    },
    "Sheet export": { es: "Hoja de salida", pt: "Aba de saída" },
    "Overwrite": { es: "Sobrescribir", pt: "Sobrescrever" },
    "no": { es: "no", pt: "não" },
    "yes": { es: "sí", pt: "sim" },
    "GENERATE": { es: "GENERAR", pt: "GERAR" },
    "Status": { es: "Estado", pt: "Status" },
    "No fieldbook generated yet.": { es: "Aún no se generó un libro de campo.", pt: "Nenhum caderno de campo gerado ainda." },
    "Layout Summary": { es: "Resumen del diseño", pt: "Resumo do delineamento" },
    "Generate the fieldbook to view layout summary.": {
      es: "Genera el libro de campo para ver el resumen.",
      pt: "Gere o caderno de campo para ver o resumo."
    },
    "Design Preview": { es: "Vista de la hoja de diseño", pt: "Prévia da aba de delineamento" },
    "LogIn and create or insert a url": { es: "Inicia sesión y crea o pega un enlace", pt: "Entre e crie ou cole um link" },
    "LogIn and insert a url": { es: "Inicia sesión y pega un enlace", pt: "Entre e cole um link" },
    "Refresh": { es: "Actualizar", pt: "Atualizar" },
    "Sketch Design": { es: "Croquis", pt: "Croqui" },
    "Preview": { es: "Vista", pt: "Prévia" },
    "Gsheet": { es: "Hoja", pt: "Planilha" },
    "Select a valid fieldbook sheet to generate the Sketch.": {
      es: "Elige una hoja de libro de campo válida para generar el croquis.",
      pt: "Escolha uma aba de caderno de campo válida para gerar o croqui."
    },
    "Select a valid fieldbook sheet.": { es: "Elige una hoja de libro de campo válida.", pt: "Escolha uma aba de caderno de campo válida." },
    "Select a sheet to preview": { es: "Elige una hoja para ver", pt: "Escolha uma aba para ver" },
    "Select a color factor.": { es: "Elige un factor para el color.", pt: "Escolha um fator para a cor." },
    "Select at least one label.": { es: "Elige al menos una etiqueta.", pt: "Escolha pelo menos um rótulo." },
    "Select at least one sheet to create.": { es: "Elige al menos una hoja para crear.", pt: "Escolha pelo menos uma aba para criar." },
    "No valid columns are available for Sketch.": { es: "No hay columnas válidas para el croquis.", pt: "Não há colunas válidas para o croqui." },
    "No valid Mobile columns were detected.": { es: "No se detectaron columnas válidas para Mobile.", pt: "Nenhuma coluna válida para Mobile foi detectada." },
    "The selected Traits sheet is invalid.": { es: "La hoja de variables elegida no es válida.", pt: "A aba de variáveis escolhida não é válida." },
    "Color by": { es: "Color según", pt: "Cor por" },
    "Label": { es: "Etiqueta", pt: "Rótulo" },
    "Additional columns (optional)": { es: "Columnas adicionales (opcional)", pt: "Colunas adicionais (opcional)" },
    "Font size (pt)": { es: "Tamaño de letra (pt)", pt: "Tamanho da fonte (pt)" },
    "Width (cm)": { es: "Ancho (cm)", pt: "Largura (cm)" },
    "Height (cm)": { es: "Alto (cm)", pt: "Altura (cm)" },
    "Resolution (dpi)": { es: "Resolución (dpi)", pt: "Resolução (dpi)" },
    "Style": { es: "Estilo", pt: "Estilo" },
    "Palette": { es: "Paleta", pt: "Paleta" },
    "Plots": { es: "Parcelas", pt: "Parcelas" },
    "Simple": { es: "Simple", pt: "Simples" },
    "Parcels": { es: "Parcelitas", pt: "Parcelinhas" },
    "Pots": { es: "Macetas", pt: "Vasos" },
    "Background": { es: "Fondo", pt: "Fundo" },
    "White": { es: "Blanco", pt: "Branco" },
    "Soil": { es: "Suelo", pt: "Solo" },
    "Lab": { es: "Laboratorio", pt: "Laboratório" },
    "Petri dishes": { es: "Placas Petri", pt: "Placas de Petri" },
    "Gris": { en: "Grey", pt: "Cinza" },
    "Andina": { en: "Andean", pt: "Andina" },
    "Campo": { en: "Field", pt: "Campo" },
    "Field Book app": { es: "App Field Book", pt: "App Field Book" },
    "Download files": { es: "Descargar archivos", pt: "Baixar arquivos" },
    "choose": { es: "elegir", pt: "escolher" },
    "This is not a Google Sheets link.": {
      es: "Esto no es un enlace de Google Sheets.",
      pt: "Isto não é um link do Google Planilhas."
    },
    "There is already a link. Clear it to create a new sheet.": {
      es: "Ya hay un enlace. Bórralo para crear una hoja nueva.",
      pt: "Já existe um link. Apague-o para criar uma nova planilha."
    },
    "There is already a workbook link. Clear the box to create a new sheet.": {
      es: "Ya hay un enlace de hoja. Limpia la casilla para crear una hoja nueva.",
      pt: "Já existe um link de planilha. Limpe a caixa para criar uma nova planilha."
    },
    "Paste your Google Sheets link": { es: "Pega el enlace de tu hoja de Google", pt: "Cole o link da sua planilha do Google" },
    "Sheet name": { es: "Nombre de la hoja", pt: "Nome da aba" },
    "sheet name": { es: "nombre de la hoja", pt: "nome da aba" },
    "url or link": { es: "url o enlace", pt: "url ou link" },
    "Project title": { es: "Título del proyecto", pt: "Título do projeto" },
    "Short title": { es: "Título corto", pt: "Título curto" },
    "Objectives of the project.": { es: "Objetivos del proyecto.", pt: "Objetivos do projeto." },
    "References for the project.": { es: "Referencias del proyecto.", pt: "Referências do projeto." },
    "Name or ID for the fieldbook/project": { es: "Nombre o ID del libro de campo/proyecto", pt: "Nome ou ID do caderno de campo/projeto" },
    "Exporta los archivos para": { en: "Export the files for", pt: "Exporte os arquivos para" }
  };

  var SKIP = [
    "script", "style", "table", "pre", "code", "textarea", "select", "option",
    ".selectize-control", ".dataTables_wrapper", ".shiny-text-output",
    "[data-i18n]", ".tarpuy-lang", ".tarpuy-brand", ".tarpuy-nav-version",
    "[contenteditable]"
  ].join(",");

  var originals = new WeakMap();
  var placeholderAttr = "data-i18n-ph";
  var current = "es";
  var scheduled = false;

  function translate(source) {
    var entry = T[source];
    if (!entry) return null;
    if (Object.prototype.hasOwnProperty.call(entry, current)) return entry[current];
    // Entries without a translation for this language fall back to the
    // source text (English for most strings).
    return source;
  }

  function translateTextNode(node) {
    var parent = node.parentElement;
    if (!parent || parent.closest(SKIP)) return;

    var original = originals.has(node) ? originals.get(node) : node.nodeValue;
    var key = original.replace(/\s+/g, " ").trim();
    if (!key || !T[key]) return;

    if (!originals.has(node)) originals.set(node, original);

    var value = translate(key);
    var next = original.replace(key, value);
    if (node.nodeValue !== next) node.nodeValue = next;
  }

  function translatePlaceholder(element) {
    if (element.closest(".tarpuy-lang")) return;
    var original = element.getAttribute(placeholderAttr);
    if (original === null) {
      original = element.getAttribute("placeholder");
      if (!original || !T[original.trim()]) return;
      element.setAttribute(placeholderAttr, original);
    }
    var value = translate(original.trim());
    if (value !== null && element.getAttribute("placeholder") !== value) {
      element.setAttribute("placeholder", value);
    }
  }

  function translateBlocks(root) {
    var scope = root.querySelectorAll ? root : document;
    var nodes = Array.prototype.slice.call(scope.querySelectorAll("[data-i18n]"));
    if (scope.matches && scope.matches("[data-i18n]")) nodes.push(scope);

    nodes.forEach(function (element) {
      var block = BLOCKS[element.getAttribute("data-i18n")];
      if (!block || !block[current]) return;
      if (element.getAttribute("data-i18n-lang") === current) return;
      element.innerHTML = block[current];
      element.setAttribute("data-i18n-lang", current);
    });
  }

  function apply(root) {
    root = root || document.body;
    if (!root) return;

    translateBlocks(root);

    if (root.nodeType === 3) {
      translateTextNode(root);
      return;
    }

    var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
    var node;
    while ((node = walker.nextNode())) translateTextNode(node);

    var scope = root.querySelectorAll ? root : document;
    scope.querySelectorAll("[placeholder]").forEach(translatePlaceholder);

    // selectize keeps its own placeholder copy
    scope.querySelectorAll(".selectize-input input[placeholder]").forEach(translatePlaceholder);
  }

  function scheduleApply() {
    if (scheduled) return;
    scheduled = true;
    window.requestAnimationFrame(function () {
      scheduled = false;
      apply(document.body);
    });
  }

  function setLanguage(lang, persist) {
    if (LANGS.indexOf(lang) === -1) lang = "es";
    current = lang;
    document.documentElement.setAttribute("lang", lang);

    if (persist) {
      try { window.localStorage.setItem(STORAGE_KEY, lang); } catch (e) { /* private mode */ }
    }

    document.querySelectorAll(".tarpuy-lang__btn").forEach(function (button) {
      var active = button.getAttribute("data-lang") === lang;
      button.classList.toggle("is-active", active);
      button.setAttribute("aria-pressed", active ? "true" : "false");
    });

    document.querySelectorAll("[data-i18n-lang]").forEach(function (element) {
      element.removeAttribute("data-i18n-lang");
    });

    apply(document.body);

    if (window.Shiny && typeof window.Shiny.setInputValue === "function") {
      window.Shiny.setInputValue("tarpuy_lang", lang);
    }
  }

  function initialLanguage() {
    var stored = null;
    try { stored = window.localStorage.getItem(STORAGE_KEY); } catch (e) { stored = null; }
    if (LANGS.indexOf(stored) !== -1) return stored;

    var browser = (navigator.language || "es").slice(0, 2).toLowerCase();
    return LANGS.indexOf(browser) !== -1 ? browser : "en";
  }

  function init() {
    document.addEventListener("click", function (event) {
      var button = event.target.closest && event.target.closest(".tarpuy-lang__btn");
      if (!button) return;
      event.preventDefault();
      setLanguage(button.getAttribute("data-lang"), true);
    });

    // Server-rendered UI arrives later: translate new nodes as they appear.
    if (typeof window.MutationObserver === "function") {
      new MutationObserver(function (mutations) {
        for (var i = 0; i < mutations.length; i++) {
          if (mutations[i].addedNodes && mutations[i].addedNodes.length) {
            scheduleApply();
            return;
          }
        }
      }).observe(document.body, { childList: true, subtree: true });
    }

    if (window.jQuery) {
      window.jQuery(document).on("shiny:connected", function () {
        window.Shiny.setInputValue("tarpuy_lang", current);
      });
    }

    setLanguage(initialLanguage(), false);
  }

  window.TarpuyI18n = { set: setLanguage, apply: scheduleApply };

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init, { once: true });
  } else {
    init();
  }
})(window, document);
