#' Find and download Sentinel-2 scenes over a field
#'
#' `s2_scenes()` lists the Sentinel-2 Level-2A scenes that cover a field in a
#' period, with the share of the field free of clouds and shadows (scene
#' classification layer) and the median NDVI of the field, so that the right
#' date can be chosen (for example a clear scene in the top-dressing window).
#' `s2_download()` writes one scene, cut to the field, as the 10-band GeoTIFF
#' that [estimate_biophysical()] and [compute_vi()] read.
#'
#' The scenes come from the public Microsoft Planetary Computer catalogue
#' (STAC API, anonymous access); only the window around the field is read.
#' The 20 m bands are resampled to the 10 m grid (nearest neighbour), the
#' +1000 offset of processing baseline 04.00 and later is removed, and pixels
#' outside the scene classes vegetation and bare soil (SCL 4 and 5) are set to
#' missing. Both functions need an internet connection and the `jsonlite`
#' package.
#'
#' @param field The field: an `sf`/`sfc` polygon or a `terra::SpatVector`.
#' @param from,to Start and end dates of the search (`Date` or `"YYYY-MM-DD"`).
#' @param max_cloud Skip scenes whose tile cloud cover (percent) is above this
#'   value. Default 60.
#' @return `s2_scenes()`: a data frame with one row per scene, sorted by date:
#'   `date`, `id`, `tile_cloud` (percent), `field_clear` (percent of the field
#'   in classes 4-5) and `ndvi` (median NDVI of the clear part of the field).
#' @seealso [estimate_biophysical()], [compute_NNI_from_S2()],
#'   [build_strip_prescription()]
#' @export
#' @examples
#' \donttest{
#' # Needs internet access to the Microsoft Planetary Computer catalogue
#' if (requireNamespace("sf", quietly = TRUE) && requireNamespace("curl", quietly = TRUE) &&
#'     curl::has_internet()) {
#'   farm <- sf::st_read(system.file("extdata/piacenza_farm.geojson",
#'                                  package = "agrinutri"), quiet = TRUE)
#'   p01  <- farm[farm$plot == "P01", ]
#'   sc   <- s2_scenes(p01, "2024-06-15", "2024-08-15")
#'   sc[sc$field_clear > 95, ]
#'   f <- s2_download(p01, date = "2024-07-21", dest = tempfile(fileext = ".tif"))
#' }
#' }
s2_scenes <- function(field, from, to, max_cloud = 60) {
  items <- .s2_search(field, from, to)
  if (!length(items)) return(.s2_empty())
  tok <- .s2_token()
  rows <- lapply(items, function(it) {
    cc <- .s2_num(it$properties$`eo:cloud_cover`)
    if (is.finite(cc) && cc > max_cloud) return(NULL)
    fv <- NULL
    rd <- function(b) { r <- .s2_cog(it, b, tok); fv <<- .s2_field(field, r)
      terra::crop(r, terra::ext(fv) + 40, snap = "out") }
    scl <- rd("SCL")
    v <- terra::extract(scl, fv, ID = FALSE)[, 1]
    off <- .s2_offset(it)
    b4 <- rd("B04"); b8 <- rd("B08")
    nd <- terra::extract((b8 - b4) / (b8 + b4 - 2 * off), fv, ID = FALSE)[, 1]
    clear <- v %in% 4:5
    data.frame(date = as.Date(substr(it$properties$datetime, 1, 10)), id = it$id, tile_cloud = round(cc, 1),
               field_clear = round(100 * mean(clear), 1),
               ndvi = if (any(clear)) round(stats::median(nd[clear], na.rm = TRUE), 3) else NA_real_)
  })
  out <- do.call(rbind, rows)
  if (is.null(out)) return(.s2_empty())
  out <- out[order(out$date, -out$field_clear), ]
  rownames(out) <- NULL
  out
}

#' @rdname s2_scenes
#' @param date Date of the scene to download. When several scenes share the
#'   date (overlapping orbits or tiles), the one with the clearest field is
#'   taken. Ignored when `id` is given.
#' @param id Identifier of the scene (column `id` of `s2_scenes()`).
#' @param dest Path of the GeoTIFF to write.
#' @param buffer Margin around the field, in metres. Default 30.
#' @return `s2_download()`: the path `dest`, invisibly.
#' @export
s2_download <- function(field, date = NULL, id = NULL, dest, buffer = 30) {
  if (is.null(id) && is.null(date)) stop("Give the `date` or the `id` of the scene.", call. = FALSE)
  if (missing(dest)) stop("Give `dest`, the path of the GeoTIFF to write.", call. = FALSE)
  if (is.null(id)) {
    sc <- s2_scenes(field, date, date, max_cloud = 100)
    if (!nrow(sc)) stop("No Sentinel-2 scene over the field on ", date, ".", call. = FALSE)
    id <- sc$id[which.max(sc$field_clear)]
    date <- sc$date[1]
  }
  d <- if (is.null(date)) as.Date(substr(sub("^S2._MSIL2A_", "", id), 1, 8), "%Y%m%d") else as.Date(date)
  items <- .s2_search(field, d, d)
  it <- Filter(function(x) identical(x$id, id), items)
  if (!length(it)) stop("Scene ", id, " not found over the field.", call. = FALSE)
  it <- it[[1]]
  tok <- .s2_token()
  ref <- .s2_cog(it, "B02", tok)
  fv <- .s2_field(field, ref)
  win <- terra::crop(ref, terra::ext(fv) + buffer, snap = "out")
  bands <- c(.S2_BANDS, "SCL")
  x <- terra::rast(lapply(bands, function(b) {
    r <- terra::crop(.s2_cog(it, b, tok), terra::ext(win) + 20, snap = "out")
    if (isTRUE(all.equal(terra::res(r), terra::res(win)))) terra::crop(r, win) else terra::resample(r, win, method = "near")
  }))
  names(x) <- bands
  scl <- x[["SCL"]]
  x <- terra::clamp(x[[.S2_BANDS]] - .s2_offset(it), lower = 0, values = TRUE)
  x <- terra::mask(x, scl >= 4 & scl <= 5, maskvalues = FALSE)
  terra::writeRaster(x, dest, overwrite = TRUE, NAflag = 0, datatype = "INT2U")
  invisible(dest)
}

.S2_PC <- "https://planetarycomputer.microsoft.com/api"

.s2_empty <- function() data.frame(date = as.Date(character()), id = character(), tile_cloud = numeric(),
                                   field_clear = numeric(), ndvi = numeric())

.s2_num <- function(x) if (is.null(x)) NA_real_ else as.numeric(x)

.s2_field <- function(field, r) {
  v <- if (inherits(field, "SpatVector")) field else terra::vect(sf::st_as_sf(sf::st_geometry(field)))
  terra::project(v, terra::crs(r))
}

.s2_search <- function(field, from, to) {
  if (!requireNamespace("jsonlite", quietly = TRUE))
    stop("Package 'jsonlite' is needed to search Sentinel-2 scenes.", call. = FALSE)
  v <- if (inherits(field, "SpatVector")) field else terra::vect(sf::st_as_sf(sf::st_geometry(field)))
  bb <- as.vector(terra::ext(terra::project(v, "EPSG:4326")))[c(1, 3, 2, 4)]
  from <- as.Date(from); to <- as.Date(to)
  if (is.na(from) || is.na(to) || to < from) stop("`from` and `to` must be dates with from <= to.", call. = FALSE)
  url <- sprintf("%s/stac/v1/search?collections=sentinel-2-l2a&bbox=%s&datetime=%sT00:00:00Z/%sT23:59:59Z&limit=200",
                 .S2_PC, paste(round(bb, 5), collapse = ","), from, to)
  # shortcut: one page of up to 200 scenes (about 1.5 years over one tile), enough for a season; page for longer periods
  jsonlite::fromJSON(url, simplifyVector = FALSE)$features
}

.s2_token <- function() jsonlite::fromJSON(paste0(.S2_PC, "/sas/v1/token/sentinel-2-l2a"))$token

.s2_cog <- function(it, band, tok) terra::rast(paste0("/vsicurl/", it$assets[[band]]$href, "?", tok))

.s2_offset <- function(it) {
  pb <- .s2_num(it$properties$`s2:processing_baseline`)
  if (is.finite(pb) && pb >= 4) 1000 else 0
}
