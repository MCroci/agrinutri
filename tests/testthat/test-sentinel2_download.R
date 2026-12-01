# Sentinel-2 search and download from the Planetary Computer (network tests skipped offline and on CRAN).

test_that("s2_download() and s2_scenes() check their arguments", {
  f <- sf::st_sf(geometry = sf::st_sfc(sf::st_polygon(list(rbind(
    c(9.68, 45.06), c(9.69, 45.06), c(9.69, 45.07), c(9.68, 45.07), c(9.68, 45.06)))), crs = 4326))
  expect_error(s2_download(f, dest = tempfile()), "date")
  expect_error(s2_download(f, date = "2024-07-21"), "dest")
  expect_error(s2_scenes(f, "2024-08-01", "2024-07-01"), "from <= to")
})

test_that("s2_scenes() and s2_download() fetch the scene of the example field", {
  skip_on_cran()
  skip_if_not_installed("jsonlite")
  skip_if_not_installed("curl")  # needed by skip_if_offline()
  skip_if_offline("planetarycomputer.microsoft.com")
  farm <- sf::st_read(system.file("extdata/piacenza_farm.geojson", package = "agrinutri"), quiet = TRUE)
  p01 <- farm[farm$plot == "P01", ]
  sc <- s2_scenes(p01, "2024-07-21", "2024-07-21")
  expect_true(nrow(sc) >= 1)
  expect_true(all(c("date", "id", "tile_cloud", "field_clear", "ndvi") %in% names(sc)))
  expect_gt(max(sc$field_clear), 90)
  f <- s2_download(p01, date = "2024-07-21", dest = tempfile(fileext = ".tif"))
  r <- terra::rast(f)
  expect_equal(names(r), c("B02", "B03", "B04", "B05", "B06", "B07", "B08", "B8A", "B11", "B12"))
  expect_equal(terra::res(r), c(10, 10), tolerance = 0.1)
  # same scene as the bundled example: identical reflectance where both are defined
  ref <- terra::rast(system.file("extdata/sentinel-2/S2_piacenza_P01_20240721.tif", package = "agrinutri"))
  expect_equal(stats::median(terra::values(r[["B08"]]), na.rm = TRUE),
               stats::median(terra::values(ref[["B08"]]), na.rm = TRUE), tolerance = 0.05)
})
