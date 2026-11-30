# Entry point for hosting the agrinutri Shiny interface (Posit Connect Cloud or any Shiny server).
# The interface itself lives in the package (inst/shinyapp); this file only starts it.
# Regenerate manifest.json after a new release:
#   remotes::install_github("MCroci/agrinutri@vX.Y.Z")
#   rsconnect::writeManifest("deploy/connect-cloud")
library(shiny)
library(agrinutri)
library(DT); library(ggplot2); library(shinyjs); library(sf); library(terra)
library(leaflet); library(patchwork); library(jsonlite); library(rmarkdown)
shinyAppDir(system.file("shinyapp", package = "agrinutri"))
