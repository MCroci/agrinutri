# agrinutri Shiny app -- entry point.
#
# Run locally with:
#   shiny::runApp("inst/shinyapp")
# or via the package helper:
#   agrinutri::run_app()

source("global.R", local = TRUE)

# ---------- UI -------------------------------------------------------
ui <- navbarPage(
  id = "agrinutri_nav",
  title = div(class = "agrinutri-brand",
    tags$img(src = "logo.png", alt = "", height = "46", class = "agrinutri-logo"),
    tags$span("agrinutri", class = "agrinutri-brand-name"),
    tags$span(sprintf("v%s", APP_VERSION), class = "agrinutri-brand-version")
  ),
  windowTitle = "agrinutri -- Balance-based & sensor-based N management",
  theme = bslib::bs_theme(
    version = 5, bg = "#FFFFFF", fg = "#10233A",
    primary = "#0F7378", secondary = "#5B6B7C", success = "#1F8A5B",
    info = "#2F5E9E", warning = "#C9861E", danger = "#C2452D",
    # fonts loaded by the browser from Google Fonts (no download on the server)
    base_font = bslib::font_link("Manrope", href = "https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600;700;800&display=swap"),
    code_font = bslib::font_link("JetBrains Mono", href = "https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;600&display=swap"),
    "border-radius" = "0.75rem", "navbar-bg" = "#FFFFFF"
  ),
  collapsible = TRUE,

  header = tagList(
    useShinyjs(),
    tags$head(
      tags$link(rel = "stylesheet", type = "text/css", href = "custom.css"),
      tags$link(rel = "icon", type = "image/png", href = "favicon.png"),
      tags$script(HTML(sprintf("window.AG_CROPS = %s;",
                               jsonlite::toJSON(as.list(agrinutri::crop_en2it), auto_unbox = TRUE)))),
      tags$script(src = "i18n.js")
    ),
    # Mode toggle - visible on every tab, top-right of the navbar
    absolutePanel(
      class = "agrinutri-mode-toggle",
      top = "10px", right = "14px", width = "auto",
      div(class = "agrinutri-mode-row",
        div(class = "ag-lang", role = "group", `aria-label` = "Language / Lingua",
            tags$button(type = "button", `data-lang` = "en", `aria-pressed` = "true", "EN"),
            tags$button(type = "button", `data-lang` = "it", `aria-pressed` = "false", "IT")),
        checkboxInput("research_mode",
                      label = "Research mode", value = FALSE, width = "auto"))
    )
  ),

  tabPanel("Welcome",           icon = icon("home"),          welcomeUI("welcome")),
  tabPanel("N balance",         icon = icon("leaf"),          nBalanceUI("nbal")),
  tabPanel("P & K balance",     icon = icon("flask"),         pkBalanceUI("pkbal")),
  tabPanel("Distribution plan", icon = icon("truck"),         planUI("plan")),
  tabPanel("Precision N",       icon = icon("satellite"),     precisionUI("prec")),
  tabPanel("Spatial balance",   icon = icon("map"),           spatialUI("spat")),
  tabPanel("Farm",    icon = icon("tractor"),       farmUI("farm")),

  tabPanel("About", icon = icon("circle-info"),
           fluidRow(column(10, offset = 1,
             div(class = "agrinutri-card",
               h3("About agrinutri"),
               p("agrinutri is an open-source R package that implements balance-based",
                 "and sensor-based nitrogen fertilisation planning. This web",
                 "interface exposes the core functionality of the package through",
                 "interactive forms and visualisations."),
               p(tags$strong("Reference parameterisation: "),
                 "Emilia-Romagna coefficient tables (default; replaceable with agrinutri_tables())."),
               p(tags$strong("Source code and documentation: "),
                 tags$a(href = "https://github.com/mcroci/agrinutri",
                        "https://github.com/mcroci/agrinutri")),
               p(tags$strong("Licence: "), "MIT."),
               tags$hr(),
               h4("Two working modes"),
               tags$ul(
                 tags$li(tags$strong("Agronomist view (default): "),
                         "clean forms, realtime checks of the crop maximum and livestock N",
                         "constraints, single-click export of the fertilisation",
                         "plan. Designed for extension services and on-farm consulting."),
                 tags$li(tags$strong("Research view: "),
                         "all modules expose additional parameters (coefficient",
                         "overrides, intermediate balance terms, debug logs)",
                         "marked with the dashed gold border. Toggle the",
                         "\"Research mode\" switch at the top-right.")
               ),
               tags$hr(),
               div(class = "agrinutri-footer",
                   sprintf("agrinutri v%s -- build %s. ", APP_VERSION, APP_BUILD),
                   tags$a(href = "https://github.com/mcroci/agrinutri/issues",
                          "Report an issue"), " ",
                   tags$a(href = "https://github.com/mcroci/agrinutri",
                          "Source on GitHub"))
             )
           ))
  )
)

# ---------- Server ---------------------------------------------------
server <- function(input, output, session) {
  research_mode <- reactive(isTRUE(input$research_mode))

  app_state <- reactiveValues(
    n_target  = NULL, p_target = NULL, k_target = NULL,
    n_bal_obj = NULL, p_bal_obj = NULL, k_bal_obj = NULL,
    crop      = NULL, mas_cap  = NULL, plan_obj  = NULL,
    field     = NULL, field_name = NULL   # the user's field boundary, shared by the tabs
  )

  welcomeServer("welcome",   parent_session = session)
  nBalanceServer("nbal",     research_mode, app_state)
  pkBalanceServer("pkbal",   research_mode, app_state)
  planServer("plan",         research_mode, app_state)
  precisionServer("prec",    research_mode, app_state)
  spatialServer("spat",      research_mode, app_state)
  farmServer("farm",         research_mode, app_state)

  observeEvent(input$research_mode, ignoreInit = TRUE, {
    if (isTRUE(input$research_mode))
      showNotification(
        "Research mode enabled -- additional parameters and intermediate outputs are now visible.",
        type = "message", duration = 4)
  })
}

shinyApp(ui, server)
