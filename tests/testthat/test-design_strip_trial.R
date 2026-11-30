# On-farm rate trial embedded in a strip prescription.

trial_field <- function() {
  f <- sf::st_sf(geometry = sf::st_sfc(sf::st_polygon(list(rbind(
    c(0, 0), c(300, 0), c(300, 360), c(0, 360), c(0, 0)))), crs = 32632))
  build_strip_prescription(f, machine_width = 24, cell_length = 30, angle_deg = 0,
                           variability = "uniform", n_target = 175)
}

test_that("build_strip_prescription() numbers the machine passes", {
  skip_if_not_installed("sf")
  rx <- trial_field()
  expect_true(all(c("pass", "cell") %in% names(rx)))
  expect_equal(sort(unique(rx$pass)), seq_len(max(rx$pass)))
  expect_false(anyDuplicated(paste(rx$pass, rx$cell)) > 0)
})

test_that("design_strip_trial() lays out a randomised complete block design and keeps the mean", {
  skip_if_not_installed("sf")
  rx <- trial_field()
  rates <- c(low = 125, balance = 175, high = 225)
  ofe <- design_strip_trial(rx, rates, n_rep = 3, seed = 42)
  plan <- attr(ofe, "trial")
  expect_equal(nrow(plan), 9)
  expect_false(anyDuplicated(plan$pass) > 0)
  expect_true(all(tapply(plan$trial, plan$block, function(x) setequal(x, names(rates)))))
  # every cell of a trial pass gets the rate of its treatment
  tr <- sf::st_drop_geometry(ofe[!is.na(ofe$trial), ])
  expect_true(all(tr$dose == rates[tr$trial]))
  expect_true(all(tapply(tr$dose, tr$pass, function(x) length(unique(x)) == 1)))
  # passes of a block are adjacent, and the first and last pass of the field are left out
  expect_true(all(tapply(plan$pass, plan$block, function(p) diff(range(p)) == 2)))
  expect_false(any(plan$pass %in% range(rx$pass)))
  # the field total is unchanged
  expect_equal(weighted.mean(ofe$dose, ofe$area_ha), 175, tolerance = 0.05)
  # reproducible with a seed
  expect_identical(attr(design_strip_trial(rx, rates, n_rep = 3, seed = 42), "trial"), plan)
})

test_that("design_strip_trial() rescales the other cells when the trial is unbalanced", {
  skip_if_not_installed("sf")
  rx <- trial_field()
  ofe <- design_strip_trial(rx, c(low = 100, balance = 175), n_rep = 3, seed = 1)
  out <- ofe$dose[is.na(ofe$trial)]
  expect_true(all(out > 175 & out <= 210))
  expect_equal(weighted.mean(ofe$dose, ofe$area_ha), 175, tolerance = 0.05)
  raw <- design_strip_trial(rx, c(low = 100, balance = 175), n_rep = 3, seed = 1, preserve_mean = FALSE)
  expect_true(all(raw$dose[is.na(raw$trial)] == 175))
  # zero-N strips on a quarter of the field cannot be compensated within the bounds: warned
  expect_warning(design_strip_trial(rx, c(zero = 0, balance = 175), n_rep = 3, seed = 1), "cannot reach")
})

test_that("design_strip_trial() rejects bad inputs", {
  skip_if_not_installed("sf")
  rx <- trial_field()
  expect_error(design_strip_trial(rx, 175), "at least two")
  expect_error(design_strip_trial(rx, c(100, 150, 200, 250), n_rep = 6), "usable passes")
  expect_error(design_strip_trial(sf::st_drop_geometry(rx), c(100, 200)), "build_strip_prescription")
})
