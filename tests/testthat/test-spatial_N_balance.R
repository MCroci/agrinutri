# spatial_N_balance() must give, cell by cell, what N_balance() gives for the same soil.

test_that("spatial_N_balance() matches N_balance() on every cell and leaves no cache behind", {
  skip_if_not_installed("terra")
  set.seed(3)
  mk <- function(v) terra::rast(nrows = 3, ncols = 4, vals = v)
  soil <- c(mk(runif(12, 0.8, 2.6)), mk(runif(12, 1, 4)), mk(runif(12, 10, 45)),
            mk(runif(12, 10, 50)), mk(runif(12, 7, 13)))
  names(soil) <- c("TN", "SOM", "Clay", "Sand", "CNratio")
  soil[["TN"]][5] <- NA
  args <- list(expected_yield_tons_ha = 60, crop = "Silage maize (class 700)",
               ccp = "Spring-summer crop 100-130 days", winter_rain = 160, start_spring_rain = 60,
               prev_crop = "Maize stalks removed", source = "Cattle slurry", forg_quantity = 100)
  r <- do.call(spatial_N_balance, c(list(soil_stack = soil, terms = c("B", "D", "Forg", "N_to_apply")), args))
  v <- terra::values(soil)
  for (i in which(stats::complete.cases(v))) {
    nb <- do.call(N_balance, c(args, list(Ntot = v[i, "TN"], SOM = v[i, "SOM"], clay = v[i, "Clay"],
                                         sand = v[i, "Sand"], CN = v[i, "CNratio"])))
    expect_equal(terra::values(r)[i, ], c(B = nb$B, D = nb$D, Forg = nb$Forg,
                                          N_to_apply = calculate_N_fertilization(nb)))
  }
  expect_true(is.na(terra::values(r)[5, "N_to_apply"]))
  expect_length(ls(agrinutri:::.bal_memo, all.names = TRUE), 0)
})
