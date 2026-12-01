# global.R -- loaded once when the Shiny app starts.
# Defines constants, helpers and loads the module UI/server functions.

suppressPackageStartupMessages({
  library(shiny)
  library(shinyjs)
  library(DT)
  library(ggplot2)
  if (!requireNamespace("agrinutri", quietly = TRUE))
    stop("Package 'agrinutri' must be installed to run the Shiny app.")
  library(agrinutri)
})

# Runtime constants
APP_VERSION <- tryCatch(
  as.character(utils::packageVersion("agrinutri")),
  error = function(e) "0.9.0"
)
APP_BUILD   <- format(Sys.Date(), "%Y-%m-%d")

# --- Helpers shared by several modules -------------------------------

# Crop choice list. Starting with agrinutri 0.12.0 the reference tables are
# English-canonical, so list_crops() already returns English names; we
# use them both as label and as value (identity named vector).
.agrinutri_crop_choices <- function() {
  en_names <- tryCatch({
    ct <- agrinutri::list_crops()
    if (is.data.frame(ct) && "crop" %in% names(ct))
      sort(unique(as.character(ct$crop)))
    else sort(as.character(ct))
  },
  error = function(e) names(agrinutri::crop_en2it))
  setNames(en_names, en_names)
}

.agrinutri_default_crop <- function() {
  d <- .agrinutri_crop_choices()
  want <- "Silage maize (class 700)"
  if (want %in% d) want else d[[1]]
}

# English-only labels for the domain-specific dropdowns. Values are the
# canonical keys expected by the agrinutri reference tables (Italian where
# required). Visible labels on the left, canonical values on the right.
.CCP_CHOICES <- c(
  "Spring-summer crop <70 days"     = "Spring-summer crop <70 days",
  "Spring-summer crop 70-100 days"  = "Spring-summer crop 70-100 days",
  "Spring-summer crop 100-130 days" = "Spring-summer crop 100-130 days",
  "Spring-summer crop >130 days"    = "Spring-summer crop >130 days",
  "Autumn-winter crop <150 days"    = "Autumn-winter crop <150 days",
  "Autumn-winter crop >150 days"    = "Autumn-winter crop >150 days",
  "Second harvest"                   = "second harvest",
  "Full cycle (forage)"              = "full cycle",
  "1st cut"                          = "1st cut",
  "2nd cut or later"                 = "2nd cut or later"
)
# Previous-crop and source choices are English-canonical in the rebuilt
# tables: label == value (identity named vector).
.PREV_CROP_CHOICES <- c(
  "None"                             = "None",
  "Sugar beet"                       = "Sugar beet",
  "Winter cereals straw removal"     = "Winter cereals straw removal",
  "Winter cereals straw burial"      = "Winter cereals straw burial",
  "Rapeseed"                         = "Rapeseed",
  "Sunflower"                        = "Sunflower",
  "Maize stalks removed"             = "Maize stalks removed",
  "Maize stalks buried"              = "Maize stalks buried",
  "Alfalfa thinned"                  = "Alfalfa thinned",
  "Alfalfa in good conditions"       = "Alfalfa in good conditions",
  "Leaf vegetables"                  = "Leaf vegetables",
  "Potato"                           = "Potato",
  "Tomato and other vegetables"      = "Tomato and other vegetables",
  "Short meadow or clover"           = "Short meadow or clover",
  "Soybean"                          = "Soybean",
  "Sorghum"                          = "Sorghum",
  "Legume green manure"              = "Legume green manure",
  "Grain legume (pea, bean, chickpea, etc.)" =
    "Grain legume (pea, bean, chickpea, etc.)",
  "Undefined"                        = "Undefined")

# N_balance() expects one of the four broad f.table categories, not the
# specific fertilizer product. Choose per-product applications at the
# Distribution plan step (plan_distribution()).
.SOURCE_CHOICES <- c(
  "None"                          = "None",
  "Cattle slurry"                  = "Cattle slurry",   # covers cattle + digestate
  "Pig slurry or poultry manure"  = "Pig slurry or poultry manure",
  "Manures"                        = "Manures")

.FERTORG_CHOICES <- c(
  "every year"       = "every year",
  "every 2 years"    = "every 2 years",
  "every 3 years"    = "every 3 years",
  "occasional"       = "occasional")

.LOCATION_CHOICES <- c(
  "Plain adjacent to urbanized areas" = "Plain adjacent to urbanized areas",
  "Isolated plain"                     = "Isolated plain",
  "Hill or mountain"                   = "Hill or mountain")
# ca.table$availability accepts Slow / Normal / Fast (drainage speed =
# oxygen availability proxy).
.O2_CHOICES <- c("Slow (poorly drained)" = "Slow",
                 "Normal"                 = "Normal",
                 "Fast (well drained)"    = "Fast")

# English crops supported by crop_params_NNI()
.NNI_CROP_CHOICES <- c(
  "Wheat"     = "wheat",
  "Maize"     = "maize",
  "Rice"      = "rice",
  "Barley"    = "barley",
  "Rapeseed"  = "rapeseed",
  "Sorghum"   = "sorghum",
  "Sunflower" = "sunflower",
  "Soybean"   = "soybean")

.agrinutri_fmt <- function(x, digits = 1) {
  if (is.null(x) || length(x) == 0 || !is.finite(x)) "--"
  else format(round(x, digits), big.mark = " ", scientific = FALSE)
}

.agrinutri_download_csv <- function(outputId, df_reactive, filename_prefix) {
  downloadHandler(
    filename = function()
      sprintf("%s_%s.csv", filename_prefix, format(Sys.time(), "%Y%m%d_%H%M")),
    content = function(file) {
      df <- df_reactive()
      if (is.null(df)) df <- data.frame()
      utils::write.csv(df, file, row.names = FALSE)
    }
  )
}

.agrinutri_card <- function(...) div(class = "agrinutri-card", ...)
.agrinutri_research_box <- function(...) div(class = "agrinutri-research-box", ...)

# --- Shared plot helpers ---------------------------------------------
source("helpers_plots.R", local = TRUE)

# --- Source modules ---------------------------------------------------
source("modules/welcome.R",   local = TRUE)
source("modules/nbalance.R",  local = TRUE)
source("modules/pkbalance.R", local = TRUE)
source("modules/plan.R",      local = TRUE)
source("modules/precision.R", local = TRUE)
source("modules/spatial.R",   local = TRUE)
source("modules/farm.R",      local = TRUE)

# Field boundary uploaded by the user: GeoJSON, GeoPackage, KML, or a Shapefile given as its
# .shp + .shx + .dbf (+ .prj) files selected together. Returns the first feature, valid, in WGS84.
.agrinutri_read_field <- function(f) {
  paths <- file.path(dirname(f$datapath[1]), f$name)
  todo <- !file.exists(paths)  # shapefile parts need their own names; skip if already renamed
  ok <- file.rename(f$datapath[todo], paths[todo])
  main <- paths[grepl("[.](geojson|json|gpkg|kml|shp)$", paths, ignore.case = TRUE)][1]
  validate(need(!is.na(main) && all(ok),
                "Choose a .geojson, .gpkg or .kml file, or the .shp together with its .shx, .dbf and .prj."))
  x <- tryCatch(sf::st_read(main, quiet = TRUE), error = function(e) NULL)
  validate(need(!is.null(x) && nrow(x) > 0, "The file could not be read as a vector layer."))
  x <- x[sf::st_geometry_type(x) %in% c("POLYGON", "MULTIPOLYGON"), ]
  validate(need(nrow(x) > 0, "The file has no polygon."),
           need(!is.na(sf::st_crs(x)), "The file has no coordinate reference system (add the .prj)."))
  sf::st_transform(sf::st_make_valid(x[1, ]), 4326)
}

.agrinutri_field_input <- function(id) {
  tagList(
    fileInput(id, "Field boundary (polygon)", multiple = TRUE,
              accept = c(".geojson", ".json", ".gpkg", ".kml", ".shp", ".shx", ".dbf", ".prj", ".cpg")),
    div(class = "agrinutri-muted", style = "margin-top: -10px; margin-bottom: 12px;",
        "GeoJSON, GeoPackage or KML; for a Shapefile select the .shp, .shx, .dbf and .prj together. The first polygon is used.")
  )
}

# Soil rasters on slightly different grids (e.g. the bundled Sand layer): resample onto the first one.
.agrinutri_align_stack <- function(paths) {
  r <- lapply(paths, terra::rast)
  terra::rast(lapply(r, function(x) if (terra::compareGeom(x, r[[1]], stopOnError = FALSE)) x
                                    else terra::resample(x, r[[1]], method = "bilinear")))
}

# Plot labels in the language chosen in the browser (input$lang, set by www/i18n.js).
# Reading the input inside renderPlot() redraws the plot when the language changes;
# outside a session (e.g. the HTML report) labels stay in English.
.PLOT_IT <- c(
  "Net N*" = "N* netto", "Net" = "Netto", "max" = "massimo", "limit" = "limite", "N target" = "Obiettivo N",
  "Net N*  vs  crop maximum" = "N* netto  vs  massimo coltura",
  "Livestock N  vs  170 kg/ha" = "N effluenti  vs  170 kg/ha",
  "no balance terms available" = "nessun termine del bilancio disponibile",
  "value" = "valore", "no data" = "nessun dato", "pixel count" = "numero di pixel",
  "area fraction (%)" = "quota di superficie (%)",
  "Deficient" = "Carente", "Optimal" = "Ottimale", "Excessive" = "Eccessivo",
  "Applied N" = "N apportato", "Pre-sowing organic" = "Organico in pre-semina",
  "In-season mineral" = "Minerale in copertura",
  "N* (kg N/ha)" = "N* (kg N/ha)", "Input VI" = "Indice di vegetazione in ingresso",
  "VRT prescription (kg N/ha)" = "Prescrizione a dose variabile (kg N/ha)",
  "N rate (kg N/ha)" = "Dose di N (kg N/ha)",
  "NNI (%s -> %s regression)" = "NNI (regressione %s -> %s)",
  "Zones (1 deficient / 2 optimal / 3 excessive)" = "Zone (1 carente / 2 ottimale / 3 eccessivo)",
  "dose (kg N/ha)" = "dose (kg N/ha)", "area (ha)" = "superficie (ha)",
  "Mineral N to apply (kg N/ha)" = "N minerale da apportare (kg N/ha)"
)
.L <- function(x) {
  d <- shiny::getDefaultReactiveDomain()
  lang <- if (!is.null(d)) tryCatch(d$rootScope()$input$lang, error = function(e) NULL)
  if (identical(lang, "it") && !is.na(.PLOT_IT[x])) unname(.PLOT_IT[x]) else x
}
.L_all <- function(x) vapply(as.character(x), .L, character(1), USE.NAMES = FALSE)
