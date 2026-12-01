#' Estimate Nitrogen Rate using Holland & Schepers Method
#'
#' This function estimates nitrogen (N) application rates based on NDVI values using the Holland & Schepers (H&S) algorithm.
#' It calculates a sufficiency index (SI) for each pixel in the NDVI raster, then adjusts a base N rate to determine the recommended N dose.
#'
#' @param ndvi_raster A `terra::SpatRaster` with NDVI (0--1); the layer named
#'   `NDVI` is used if present, else the first layer. Legacy `raster` objects
#'   are accepted and converted with `terra::rast()`.
#' @param base_N_rate The base N rate (kg/ha) to be adjusted (default = 50).
#' @param plot Logical indicating whether to create diagnostic plots (default = TRUE).
#'
#' @return A list containing:
#' - dose_raster: `terra::SpatRaster` with estimated N rates (kg/ha)
#' - sufficiency_index_raster: `terra::SpatRaster` with calculated sufficiency indices
#' @export
#'
#' @examples
#' s2_file <- system.file("extdata/sentinel-2/S2_piacenza_P01_20240721.tif",
#'                        package = "agrinutri")
#' ndvi <- compute_vi(terra::rast(s2_file), "NDVI",
#'                    scale_factor = 10000)
#' result <- estimate_N_rate_from_holland_schepers(ndvi, base_N_rate = 60)
#' terra::plot(result$dose_raster, main = "Recommended N rates")

estimate_N_rate_from_holland_schepers <- function(ndvi_raster, base_N_rate = 50, plot = TRUE) {
  ndvi_raster <- .as_spatraster_ndvi(ndvi_raster)
  # Validate inputs
  crs_txt <- terra::crs(ndvi_raster)
  if (!isTRUE(terra::is.lonlat(ndvi_raster)) &&
      (is.na(crs_txt) || !nzchar(crs_txt))) {
    warning("Raster projection information missing. Ensure NDVI values are in 0-1 range.")
  }
  if (base_N_rate <= 0 || base_N_rate > 300) {
    stop("Base N rate must be between 1-300 kg/ha.")
  }

  # Calculate reference percentiles
  ndvi_vals <- terra::values(ndvi_raster, mat = FALSE)
  q95 <- as.numeric(stats::quantile(ndvi_vals, probs = 0.95, na.rm = TRUE))
  q05 <- as.numeric(stats::quantile(ndvi_vals, probs = 0.05, na.rm = TRUE))

  # Handle low variability case
  delta_SI <- 1 - (q05 / q95)
  if (delta_SI <= 0.01) {
    warning(paste("Low NDVI variability (q95:", round(q95, 3),
                  " q05:", round(q05, 3),
                  "). Results may be unreliable."))
  }

  # Calculate Sufficiency Index components
  SI <- ndvi_raster / q95
  SI[SI > 1] <- 1  # Cap SI at 1
  sufficiency_index <- sqrt((1 - SI) / delta_SI)

  # Calculate final N dose
  dose_raster <- base_N_rate * sufficiency_index
  names(dose_raster) <- "Nrate_kg_ha"

  # Generate diagnostic plots
  if (plot) {
    oldpar <- graphics::par(no.readonly = TRUE)
    on.exit(graphics::par(oldpar))
    graphics::par(mfrow = c(2, 2), mar = c(4, 4, 2, 1))

    # NDVI distribution
    terra::hist(ndvi_raster, main = "NDVI Distribution",
                xlab = "NDVI", col = "darkgreen")

    # SI vs NDVI relationship
    plotSample <- terra::spatSample(ndvi_raster, size = 5000, method = "regular",
                                    values = TRUE, na.rm = FALSE)[[1]]
    plot(plotSample, terra::values(sufficiency_index, mat = FALSE)[!is.na(plotSample)],
         pch = ".", col = "blue",
         xlab = "NDVI", ylab = "Sufficiency Index",
         main = "SI-NDVI Relationship")

    # Dose distribution
    terra::hist(dose_raster, main = "N Rate Distribution",
                xlab = "N Rate (kg/ha)", col = "darkred")

    # Spatial distribution
    terra::plot(dose_raster, main = "Spatial N Rate Distribution",
                col = grDevices::hcl.colors(100, "YlOrBr", rev = TRUE))
  }

  return(list(
    dose_raster = dose_raster,
    sufficiency_index_raster = sufficiency_index
  ))
}
