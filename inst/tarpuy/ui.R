# -------------------------------------------------------------------------
# Tarpuy ------------------------------------------------------------------
# -------------------------------------------------------------------------
#> open https://inkaverse.com/
#> open https://inkaverse.shinyapps.io/tarpuy/
#> author .: Flavio Lozano-Isla (lozanoisla.com)
#> date .: 2026-08-05
# -------------------------------------------------------------------------

# -------------------------------------------------------------------------
# packages ----------------------------------------------------------------
# -------------------------------------------------------------------------

#> devtools::install_github("flozanoisla/inti")

suppressPackageStartupMessages({
  source("pkgs.R")
})
source("www/msgs.R")

helper_candidates <- c(
  file.path(getwd(), "helpers.R"),
  system.file("tarpuy", "helpers.R", package = "inti")
)

helper_path <- helper_candidates[
  nzchar(helper_candidates) & file.exists(helper_candidates)
][1L]

if(is.na(helper_path) || !nzchar(helper_path)) {
  stop("TARPUY could not find inst/tarpuy/helpers.R.", call. = FALSE)
}

source(helper_path, local = TRUE)

options("googleAuthR.scopes.selected" = c("https://www.googleapis.com/auth/spreadsheets"
                                          , "https://www.googleapis.com/auth/userinfo.email"
))

options(gargle_oob_default = TRUE)
options(shiny.port = 1221)

if (file.exists("www/cloud.json")) gar_set_client(web_json = "www/cloud.json", activate = "web")
# -------------------------------------------------------------------------
# UI building blocks ------------------------------------------------------
# -------------------------------------------------------------------------

# Static asset URL with a version stamp, so browsers never keep an old copy.
tarpuy_asset <- function(file) {
  stamp <- file.mtime(file.path("www", file))
  if(is.na(stamp)) return(file)
  paste0(file, "?v=", as.integer(stamp))
}

# Page label in the navigation bar: icon badge (with its workflow step) + name.
tarpuy_nav_label <- function(step, label, icon_name) {
  tagList(
    tags$span(
      class = "tarpuy-step",
      `data-step` = step,
      title = if(!is.null(step)) paste("Paso", step),
      icon(icon_name)
    ),
    tags$span(class = "tarpuy-step-label", label)
  )
}

# Palette option with its colour swatches (Sketch style).
tarpuy_swatch <- function(label, colors) {
  tags$span(
    class = "sketch-swatch",
    tags$span(
      class = "sketch-swatch__colors",
      lapply(colors, function(color) tags$i(style = paste0("background:", color, ";")))
    ),
    tags$span(class = "sketch-swatch__label", label)
  )
}

# Card that opens one module from the Intro page.
tarpuy_flow_card <- function(step, tab, icon_name, title, text, i18n = NULL) {
  tags$button(
    type = "button",
    class = "tarpuy-flow-card",
    `data-tarpuy-goto` = tab,
    tags$span(class = "tarpuy-flow-card__step", step),
    tags$span(class = "tarpuy-flow-card__icon", icon(icon_name)),
    tags$span(class = "tarpuy-flow-card__title", title),
    tags$span(class = "tarpuy-flow-card__text", `data-i18n` = i18n, text)
  )
}

# Small logo link for the related inkaverse tools.
tarpuy_tool_link <- function(href, src, label, height = 56) {
  tags$a(
    class = "tarpuy-tool-link",
    href = href,
    target = "_blank",
    rel = "noopener noreferrer",
    tags$img(src = src, alt = label, height = height, loading = "lazy"),
    tags$span(label)
  )
}

# Workbook connection bar shared by every module.
tarpuy_workbook_bar <- div(
  class = "tarpuy-workbook-bar",
  div(
    class = "tarpuy-workbook-bar__login",
    uiOutput("login")
  ),
  div(
    class = "tarpuy-workbook-bar__url",
    tags$span(class = "tarpuy-workbook-bar__icon", icon("google")),
    div(
      class = "tarpuy-workbook-bar__field",
      textInput(
        inputId = "fieldbook_url",
        label = NULL,
        width = "100%",
        value = "",
        placeholder = "Paste your Google Sheets link"
      ),
      tags$button(
        type = "button",
        class = "tarpuy-workbook-bar__clear",
        `aria-label` = "Clear link",
        hidden = NA,
        icon("xmark")
      ),
      div(
        class = "tarpuy-workbook-bar__error",
        role = "alert",
        hidden = NA,
        "This is not a Google Sheets link."
      )
    )
  ),
  div(
    class = "tarpuy-workbook-bar__actions",
    tags$span(
      class = "tarpuy-workbook-bar__new",
      actionButton(
        inputId = "create_sheet",
        label = "New sheet",
        icon = icon("plus"),
        class = "btn btn-warning btn-sm"
      ),
      tags$span(
        class = "tarpuy-workbook-bar__tip",
        role = "tooltip",
        "There is already a link. Clear it to create a new sheet."
      )
    ),
    uiOutput("open_url", inline = TRUE),
    tags$details(
      class = "tarpuy-sheet-names",
      tags$summary(icon("sliders"), " Sheets"),
      div(
        class = "tarpuy-sheet-names__panel",
        tags$small("Sheet names used by TARPUY"),
        textInput("gsheet_info", "Information", value = "info", placeholder = "Sheet name"),
        textInput("gsheet_design", "Design", value = "design", placeholder = "Sheet name"),
        textInput("gsheet_varlist", "Traits", value = "traits", placeholder = "Sheet name")
      )
    )
  )
)

# -------------------------------------------------------------------------
# app ---------------------------------------------------------------------
# -------------------------------------------------------------------------

navbarPage(
  title = tags$a(
    class = "tarpuy-brand",
    href = "https://inkaverse.com/articles/tarpuy.html",
    target = "_blank",
    rel = "noopener noreferrer",
    tags$img(src = "https://inkaverse.com/img/tarpuy.png", alt = "", height = 34),
    tags$span("TARPUY")
  ),
  windowTitle = "Tarpuy • app",
  id = "tarpuy_nav",
  selected = "Intro",
  theme = bslib::bs_theme(version = 5, bootswatch = "sandstone"),
  position = "fixed-top",
  collapsible = TRUE,
  
  header = tagList(
    tags$head(
      tags$meta(
        name = "viewport",
        content = "width=device-width, initial-scale=1, viewport-fit=cover"
      ),
      tags$link(rel = "shortcut icon", href = "https://inkaverse.com/img/tarpuy.png"),
      tags$link(rel = "stylesheet", type = "text/css", href = tarpuy_asset("tarpuy.css")),
      tags$script(src = tarpuy_asset("tarpuy.js"), defer = NA),
      tags$script(src = tarpuy_asset("tarpuy-nav.js"), defer = NA),
      tags$script(src = tarpuy_asset("tarpuy-i18n.js"), defer = NA),
      tags$script(src = tarpuy_asset("tarpuy-workbook.js"), defer = NA),
      includeHTML("www/analytics.html")
    ),
    meta() %>%
      meta_social(
        title = "Tarpuy",
        description = "Tarpuy: Easy way to create fieldbook experimental designs.",
        url = "https://inkaverse.shinyapps.io/tarpuy/",
        image = "https://inkaverse.com/img/tarpuy.png",
        image_alt = "inkaverse.com"
      ),
    tarpuy_workbook_bar
  ),
  
  # -------------------------------------------------------------------------
  # Panel intro
  # -------------------------------------------------------------------------
  tabPanel(
    title = tarpuy_nav_label(NULL, "Intro", "house"),
    value = "Intro",
    
    div(
      class = "tarpuy-intro",
      
      div(
        class = "tarpuy-card tarpuy-hero",
        tags$img(
          class = "tarpuy-hero__logo",
          src = "https://inkaverse.com/img/tarpuy.png",
          alt = "Tarpuy"
        ),
        div(
          class = "tarpuy-hero__body",
          tags$h1("Tarpuy"),
          tags$p(
            class = "tarpuy-hero__lead",
            `data-i18n` = "hero.lead",
            "Planifica experimentos (PLEX), genera libros de campo y croquis, y llévalos al móvil. Todo queda en tu propia hoja de cálculo de Google."
          ),
          tags$p(
            class = "tarpuy-hero__note",
            `data-i18n` = "hero.note",
            HTML("Basada en el paquete <strong><em>inti</em></strong>: la app y R trabajan sobre los mismos datos.")
          )
        )
      ),
      
      div(
        class = "tarpuy-flow",
        tarpuy_flow_card("1", "Plex", "seedling", "Plex",
                         "Datos del proyecto, factores y diseño experimental.", "flow.plex"),
        tarpuy_flow_card("2", "Fieldbook", "book", "Fieldbook",
                         "Genera y valida el libro de campo desde la hoja de diseño.", "flow.fieldbook"),
        tarpuy_flow_card("3", "Sketch", "pen-ruler", "Sketch",
                         "Croquis del campo listo para exportar en PNG, SVG o PDF.", "flow.sketch"),
        tarpuy_flow_card("4", "Mobile", "mobile-screen-button", "Mobile",
                         "Archivos para colectar datos con Field Book.", "flow.mobile")
      ),
      
      div(
        class = "tarpuy-intro__grid",
        
        div(
          class = "tarpuy-card",
          div(class = "tarpuy-card-title", icon("circle-play"),
              tags$span(`data-i18n` = "start.title", "¿Cómo empezar?")),
          tags$ol(
            class = "tarpuy-steps-list",
            tags$li(`data-i18n` = "start.1", HTML("Inicia sesión con Google (<strong>LOG IN</strong>) para dar permiso de lectura y escritura.")),
            tags$li(`data-i18n` = "start.2", HTML("Pega el enlace de una hoja de cálculo en la barra superior o crea una con <strong>New sheet</strong>.")),
            tags$li(`data-i18n` = "start.3", HTML("Sigue los pasos 1 → 4. Los nombres de las hojas se cambian en <strong>Sheets</strong>."))
          ),
          tags$small(
            class = "tarpuy-help-text",
            `data-i18n` = "start.foot",
            HTML(paste0(
              'Privacidad: <a href="https://inkaverse.com/articles/policy.html" target="_blank">inkaverse.com/articles/policy</a>',
              ' · Problemas o ideas: <a href="https://github.com/flozanoisla/inti/issues" target="_blank">GitHub issues</a>'
            ))
          )
        ),
        
        div(
          class = "tarpuy-card",
          div(class = "tarpuy-card-title", icon("lightbulb"),
              tags$span(`data-i18n` = "rec.title", "Recomendaciones")),
          tags$ul(
            class = "tarpuy-steps-list",
            tags$li(`data-i18n` = "rec.1", HTML("Si tu hoja ya tiene datos, guarda una versión antes: <em>Archivo › Historial de versiones › Asignar nombre a la versión actual</em>.")),
            tags$li(`data-i18n` = "rec.2", HTML("Usa un libro de campo por experimento. Oculta las pestañas que no uses (clic derecho › Ocultar hoja).")),
            tags$li(`data-i18n` = "rec.3", HTML('Para analizar los datos usa <a href="https://inkaverse.shinyapps.io/yupana/" target="_blank">Yupana</a>.'))
          )
        )
      ),
      
      div(
        class = "tarpuy-tools",
        tarpuy_tool_link("https://www.youtube.com/playlist?list=PLSQMdOu57lj8XTyH5KUN9h-VL5TAEsaBC",
                         "https://inkaverse.com/img/youtube.png", "Demo", height = 40),
        tarpuy_tool_link("https://inkaverse.shinyapps.io/yupana/",
                         "https://inkaverse.com/img/yupana.png", "Yupana"),
        tarpuy_tool_link("https://huito.inkaverse.com/",
                         "https://huito.inkaverse.com/logo.png", "Huito"),
        tarpuy_tool_link("https://inkaverse.com/",
                         "https://inkaverse.com/logo.png", "Inti")
      )
    )
  ),
  
  # module plex
  
  tabPanel(
    title = tarpuy_nav_label("1", "Plex", "seedling"),
    value = "Plex",
    
    div(
      class = "tarpuy-card tarpuy-page-head",
      div(
        class = "tarpuy-page-head__text",
        div(class = "tarpuy-page-head__title", icon("seedling"), " Experimental plan"),
        tags$small("Configure the project and the design, then create the sheets in your workbook.")
      ),
      div(
        class = "tarpuy-page-head__actions",
        uiOutput("plex_sheets2create"),
        actionButton(
          inputId = "plex_generate",
          label = "Generate sheets",
          icon = icon("wand-magic-sparkles"),
          class = "btn btn-success tarpuy-generate",
          `data-tarpuy-loading-target` = "#plex_sheets2create"
        )
      )
    ),
    
    # card Field Book de modulo plex
    
    fluidRow(
      column(
        width = 2,
        
        div(
          class = "tarpuy-card",
          div(class = "tarpuy-card-title", icon("file-signature"), " Field Book"),
          checkboxGroupInput(
            inputId = "plex_fields",
            label = NULL,
            choices = c(
              "manager",
              "location",
              "dates",
              "environment",
              "institutions",
              "researchers",
              "altitude",
              "georeferencing",
              "repository",
              "project",
              "manuscript",
              "album"
            ),
            selected = c(
              "manager",
              "location",
              "dates",
              "environment",
              "institutions",
              "researchers",
              "altitude",
              "georeferencing",
              "repository",
              "project",
              "manuscript",
              "album"
            )
          )
        ),
        
        div(
          class = "tarpuy-card",
          div(class = "tarpuy-card-title", icon("file-circle-plus"), " Extra Sheets"),
          checkboxGroupInput(
            inputId = "plex_sheets",
            label = NULL,
            choices = c("logbook", "timetable", "budget", "matrix", "credit"),
            selected = c("logbook", "matrix", "credit")
          )
        )
      ),
      
      
      column(
        width = 7,
        
        # General Information
        div(
          class = "tarpuy-card",
          div(class = "tarpuy-section-title", icon("feather-alt"), " General Information"),
          
          div(
            class = "tarpuy-grid tarpuy-grid-auto",
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("manager") ',
              textInput(
                inputId = "plex_manager",
                label = "Project manager",
                width = "100%",
                value = NA
              )
            ),
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("location") ',
              textInput(
                inputId = "plex_location",
                label = "Location",
                width = "100%",
                value = NA
              )
            ),
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("dates") ',
              dateRangeInput(
                inputId = "plex_dates",
                label = "Experiment dates (start/end)",
                width = "100%",
                end = NA
              )
            ),
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("environment") ',
              selectInput(
                inputId = "plex_environment",
                label = "Environment",
                choices = c(
                  "",
                  "Field",
                  "Greenhouse",
                  "Laboratory",
                  "Others"
                ),
                width = "100%"
              )
            ),
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("repository") ',
              textInput(
                inputId = "plex_repository",
                label = "Repository",
                placeholder = "url or link",
                width = "100%",
                value = NA
              )
            ),
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("manuscript") ',
              textInput(
                inputId = "plex_manuscript",
                label = "Manuscript",
                placeholder = "url or link",
                width = "100%",
                value = NA
              )
            )
          ),
          
          div(
            class = "tarpuy-grid tarpuy-grid-2",
            
            textAreaInput(
              inputId = "plex_title",
              label = "Title",
              placeholder = "Project title",
              width = "100%"
            ),
            
            textAreaInput(
              inputId = "plex_short_title",
              label = "Short title (max. 4 words)",
              placeholder = "Short title",
              width = "100%"
            )
          ),
          
          textAreaInput(
            inputId = "plex_objective",
            label = "Objective",
            placeholder = "Objectives of the project.",
            width = "100%"
          ),
          
          textAreaInput(
            inputId = "plex_references",
            label = "References",
            placeholder = "References for the project.",
            width = "100%"
          )
        ),
        
        # Advanced Information (optional)
        
        div(
          class = "tarpuy-card",
          div(class = "tarpuy-section-title", icon("circle-plus"), " Advanced Information (optional)"),
          
          div(
            class = "tarpuy-grid tarpuy-grid-auto",
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("institutions") ',
              textInput("plex_institutions", "Institutions", value = NA)
            ),
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("researchers") ',
              textInput("plex_researchers", "Researchers", value = NA)
            ),
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("altitude") ',
              textInput("plex_altitude", "Altitude (m.a.s.l)", value = NA)
            ),
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("georeferencing") ',
              textInput("plex_georeferencing", "Georeferencing", value = NA)
            ),
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("project") ',
              textInput("plex_project", "Project", placeholder = "Name or ID for the fieldbook/project", value = NA)
            ),
            
            conditionalPanel(
              condition = ' input["plex_fields"].includes("album") ',
              textInput("plex_album", "Album", placeholder = "url or link", value = NA)
            )
          )
        )
      ),
      
      # Experimental Design
      column(
        width = 3,
        
        div(
          class = "tarpuy-card",
          div(class = "tarpuy-card-title", icon("pencil-ruler"), " Experimental Design"),
          
          uiOutput("plex_factor_selector"),
          uiOutput("plex_design_selector"),
          uiOutput("plex_design_parameters"),
          
          selectizeInput(
            inputId = "plex_zigzag",
            label = "Zigzag",
            choices = c("FALSE", "TRUE"),
            width = "100%"
          ),
          
          fluidRow(
            column(
              6,
              numericInput(
                "plex_serie",
                "Plots serie",
                value = 1000,
                min = 100
              )
            ),
            column(
              6,
              numericInput(
                "plex_seed",
                "Seed",
                value = 0,
                min = 0
              )
            )
          ),
        )
      )
    )
  ),
  
  # Module Fieldbook ----------------------------------------------------------
  
  tabPanel(
    title = tarpuy_nav_label("2", "Fieldbook", "table-list"),
    value = "Fieldbook",
    
    div(
      class = "tarpuy-fieldbook-layout",
      
      div(
        class = "tarpuy-fieldbook-sidebar-group",
        
        div(
          class = "tarpuy-card fieldbook-export-card",
          div(class = "tarpuy-card-title", icon("book"), " Fieldbook generator"),
          tags$small(
            class = "fieldbook-generator-help",
            "Builds the fieldbook from the Design and Traits sheets."
          ),
          
          textInput("fb2export", "Sheet export", placeholder = "sheet name", value = "fb"),
          
          radioButtons(
            "export_design_overwrite",
            "Overwrite",
            inline = TRUE,
            choices = c("no", "yes")
          ),
          
          actionButton(
            "export_design",
            "GENERATE",
            class = "btn btn-success tarpuy-generate",
            `data-tarpuy-loading-target` = "#fieldbook_status"
          )
        ),
        
        div(
          class = "tarpuy-card fieldbook-status-card",
          div(class = "tarpuy-card-title", icon("circle-check"), " Status"),
          uiOutput("fieldbook_status")
        ),
        
        div(
          class = "tarpuy-card tarpuy-card--top fieldbook-summary-card",
          div(class = "tarpuy-card-title", icon("chart-simple"), " Layout Summary"),
          uiOutput("fieldbook_summary")
        )
      ),
      
      div(
        class = "tarpuy-card tarpuy-card--top fieldbook-design-preview-card",
        div(class = "tarpuy-card-title", icon("table"), " Design Preview"),
        uiOutput("gsheet_preview_design")
      )
    )
  ),
  
  # module sketch -----------------------------------------------------------
  # -------------------------------------------------------------------------
  
  tabPanel(
    title = tarpuy_nav_label("3", "Sketch", "compass-drafting"),
    value = "Sketch",
    
    fluidRow(
      class = "tarpuy-responsive-row tarpuy-sketch-layout",
      
      column(
        3,
        
        div(
          class = "tarpuy-card sketch-sidebar",
          
          div(
            class = "tarpuy-card-title",
            icon("drafting-compass"),
            " Sketch Design"
          ),
          
          radioButtons(
            inputId = "sketch_preview_opt",
            label = "Preview",
            choices = c("Gsheet", "Sketch"),
            inline = TRUE,
            selected = "Sketch"
          ),
          
          uiOutput("sketch_sheets"),
          
          uiOutput("sketch_options"),
          
          uiOutput("sketch_text_options"),
          
          tags$details(
            class = "sketch-style",
            open = NA,
            tags$summary(icon("palette"), tags$span(" Style")),
            
            radioButtons(
              inputId = "sketch_palette",
              label = "Palette",
              choiceNames = list(
                tarpuy_swatch("Inti", c("#e41a1c", "#377eb8", "#4daf4a", "#ff7f00")),
                tarpuy_swatch("Campo", c("#e4efd2", "#93c26b", "#4c8442", "#b8975f")),
                tarpuy_swatch("Pastel", c("#f9dcd0", "#fcefc4", "#dcefd6", "#d3e7f3")),
                tarpuy_swatch("Andina", c("#d9776a", "#f0c05a", "#6aa892", "#5b86a8")),
                tarpuy_swatch("Gris", c("#f2f2f2", "#bfbfbf", "#8c8c8c", "#595959"))
              ),
              choiceValues = c("inti", "campo", "pastel", "andina", "gris"),
              selected = "inti"
            ),
            
            radioButtons(
              inputId = "sketch_look",
              label = "Plots",
              choiceNames = list(
                tags$span(icon("square"), " Simple"),
                tags$span(icon("table-cells-large"), " Parcels"),
                tags$span(icon("seedling"), " Pots"),
                tags$span(icon("circle"), " Petri dishes")
              ),
              choiceValues = c("plots", "parcels", "pots", "petri"),
              selected = "plots",
              inline = TRUE
            ),
            
            radioButtons(
              inputId = "sketch_field",
              label = "Background",
              choiceNames = list(
                tags$span(class = "sketch-chip sketch-chip--white", "White"),
                tags$span(class = "sketch-chip sketch-chip--soil", "Soil"),
                tags$span(class = "sketch-chip sketch-chip--lab", "Lab")
              ),
              choiceValues = c("white", "soil", "lab"),
              selected = "white",
              inline = TRUE
            )
          ),
          
          actionButton(
            inputId = "update_sketch",
            label = "Refresh",
            icon = icon("rotate"),
            class = "btn btn-success",
            width = "100%",
            `data-tarpuy-loading-target` = "#plot_sketch"
          )
          
        )
        
      ),
      
      column(
        9,
        uiOutput("sketch_modules"),
        br(),
        br()
      )
      
    )
    
  ),
  
  tabPanel(
    title = tarpuy_nav_label("4", "Mobile", "mobile-screen-button"),
    value = "Mobile",
    
    fluidRow(
      class = "tarpuy-responsive-row tarpuy-mobile-layout",
      column(
        3,
        
        div(
          class = "tarpuy-card",
          div(class = "tarpuy-card-title", icon("mobile-screen-button"), " Field Book app"),
          tags$small(
            class = "tarpuy-help-text",
            "Exporta los archivos para ",
            tags$a(
              target = "_blank",
              href = "https://play.google.com/store/apps/details?id=com.fieldbook.tracker&hl=en_US",
              "Field Book (PhenoApp)"
            ),
            "."
          ),
          
          div(class = "tarpuy-section-title", icon("wheat-awn"), " Traits"),
          uiOutput("connection_sheet_traits"),
          
          div(class = "tarpuy-section-title", icon("book"), " Field-Book"),
          uiOutput("connection_sheet_fieldbook"),
          uiOutput("connection_fieldbook_lastfactor"),
          
          radioButtons(
            inputId = "connection_sheet_preview",
            label = "Preview",
            choices = c("Traits", "Field-Book"),
            inline = TRUE,
            selected = "Traits"
          )
        ),
        
        div(
          class = "tarpuy-card",
          div(class = "tarpuy-card-title", icon("cloud-arrow-down"), " Download files"),
          div(
            class = "tarpuy-btn-row tarpuy-btn-row--stretch",
            uiOutput("connection_traits_download"),
            uiOutput("connection_fieldbook_download")
          )
        )
      ),
      
      column(
        9,
        div(
          class = "tarpuy-card",
          uiOutput("connection_sheet_preview_ui")
        )
      )
    )
  ),
  
  bslib::nav_spacer(),
  bslib::nav_item(
    div(
      class = "tarpuy-lang",
      role = "group",
      `aria-label` = "Language",
      tags$button(type = "button", class = "tarpuy-lang__btn", `data-lang` = "es", title = "Español", "ES"),
      tags$button(type = "button", class = "tarpuy-lang__btn", `data-lang` = "pt", title = "Português", "PT"),
      tags$button(type = "button", class = "tarpuy-lang__btn", `data-lang` = "en", title = "English", "EN")
    )
  ),
  bslib::nav_item(
    tags$a(
      class = "nav-link tarpuy-nav-extra",
      shiny::icon("heart"),
      tags$span("Support"),
      href = "https://github.com/sponsors/flozanoisla",
      target = "_blank"
    )
  ),
  bslib::nav_item(
    tags$a(
      class = "nav-link tarpuy-nav-extra tarpuy-nav-version",
      title = "Novedades de inti",
      shiny::icon("github"),
      tags$span(paste0("inti ", packageVersion("inti"))),
      href = "https://inkaverse.com/news/",
      target = "_blank"
    )
  )
  
  # -------------------------------------------------------------------------
  
)