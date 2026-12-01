# Expected values are hand calculations from the factor tables, the same checks
# as the agrifoot 0.2.0 test suite from which N_footprint() is ported.
K <- 44 / 28
n2o <- function(x) x$N2O_direct + x$N2O_volatilisation + x$N2O_leaching

test_that("IPCC 2019 aggregated and IPCC 2006 match the hand calculation", {
  r <- N_footprint(100, "urea", method = "ipcc2019_aggregated")
  expect_equal(n2o(r), 100 * (0.010 + 0.11 * 0.010 + 0.24 * 0.011) * K)
  r <- N_footprint(100, "AN", method = "ipcc2006")
  expect_equal(n2o(r), 100 * (0.01 + 0.10 * 0.01 + 0.30 * 0.0075) * K)
})

test_that("disaggregated method follows climate, irrigation and N input type", {
  min_only <- function(...) n2o(N_footprint(100, "urea", ...))
  org_only <- function(...) n2o(N_footprint(0, "urea", organic_N = 50, ...))
  expect_equal(min_only(climate = "wet"), 100 * (0.016 + 0.15 * 0.014 + 0.24 * 0.011) * K)
  expect_equal(org_only(climate = "wet"), 50 * (0.006 + 0.21 * 0.014 + 0.24 * 0.011) * K)
  expect_equal(min_only(climate = "dry"), 100 * (0.005 + 0.15 * 0.005) * K)       # no leaching
  expect_equal(min_only(climate = "dry", irrigated = TRUE),
               100 * (0.005 + 0.15 * 0.005 + 0.24 * 0.011) * K)
  expect_equal(min_only(climate = "dry", irrigated = TRUE, drip = TRUE), min_only(climate = "dry"))
  expect_error(N_footprint(100, "urea"), "climate")
})

test_that("urea and UAN production plus hydrolysis equal the Fertilizers Europe totals", {
  r <- N_footprint(100 * 0.46, "urea", climate = "dry")      # 100 kg of urea
  expect_equal(r$CO2e_production, 87.8)
  expect_equal(r$CO2_urea, 100 * 0.20 * 44 / 12)
  expect_equal((r$CO2e_production + r$CO2_urea) / 100, 1.611, tolerance = 1e-3)
  r <- N_footprint(100 * 0.30, "UAN", climate = "dry")
  expect_equal((r$CO2e_production + r$CO2_urea) / 100, 1.021, tolerance = 1e-3)
})

test_that("residue N follows IPCC Eq. 11.6 and residues do not volatilise", {
  n <- 8700 * 0.006 + 3828 * 0.007          # 10 t/ha maize, 0.87 dry matter
  expect_equal(residue_N_ipcc(10, "maize"), n)
  expect_equal(residue_N_ipcc(10, "maize", frac_removed = 0.5), 8700 * 0.006 * 0.5 + 3828 * 0.007)
  r <- N_footprint(0, residue_N = n, method = "ipcc2019_aggregated")
  expect_equal(n2o(r), n * (0.010 + 0.24 * 0.011) * K)
  expect_error(residue_N_ipcc(10, "rice"), "residue_class")
})

test_that("aggregated methods drop leaching in a dry climate without irrigation", {
  agg <- function(...) n2o(N_footprint(100, "urea", method = "ipcc2019_aggregated", ...))
  expect_equal(agg(climate = "dry"), 100 * (0.010 + 0.11 * 0.010) * K)
  expect_equal(agg(climate = "dry", irrigated = TRUE), agg())
  expect_equal(agg(climate = "wet"), agg())
  expect_error(N_footprint(100, method = "ipcc2006", climate = "humid"), "climate")
})

test_that("ISPRA national means use separate factors for mineral and other N", {
  expect_equal(n2o(N_footprint(100, "urea", method = "ispra_nid2026")),
               100 * (0.00853 + 0.1449 * 0.00789 + 0.227 * 0.011) * K)
  expect_equal(n2o(N_footprint(0, organic_N = 50, method = "ispra_nid2026")),
               50 * (0.00532 + 0.21 * 0.00789 + 0.227 * 0.011) * K)
})

test_that("EMEP/EEA ammonia factors depend on fertiliser and soil pH", {
  r <- N_footprint(c(100, 50), c("urea", "CAN"), method = "ipcc2019_aggregated",
                   volatilization = "emep2023", soil_pH = 7.5, include_NOx = FALSE)
  expect_equal(sum(r$NH3), 100 * 0.206 + 50 * 0.052)
  expect_equal(sum(r$N2O_volatilisation), (100 * 0.206 + 50 * 0.052) * 14 / 17 * 0.010 * K)
  expect_true(all(is.na(N_footprint(100, method = "ipcc2019_aggregated")$NH3)))
  expect_warning(N_footprint(100, method = "ipcc2019_aggregated", volatilization = "emep2023"),
                 "soil_pH")
})

test_that("organic N enters as N applied, so delivered and useful N differ", {
  # 30 t/ha dairy slurry deliver about 153 kg N/ha, of which 41 percent is useful:
  # passing the useful N would understate N2O by the same share.
  full <- n2o(N_footprint(0, organic_N = 153, method = "ipcc2019_aggregated"))
  part <- n2o(N_footprint(0, organic_N = 153 * 0.41, method = "ipcc2019_aggregated"))
  expect_equal(part / full, 0.41)
})

test_that("inputs are vectorised, per-tonne intensity and GWP are applied", {
  r <- N_footprint(c(0, 100, 200), climate = "dry", yield = 10)
  expect_equal(nrow(r), 3)
  expect_equal(r$CO2e_total[1], 0)
  expect_equal(r$CO2e_total[3], 2 * r$CO2e_total[2])          # linear in N
  expect_equal(r$CO2e_per_t, r$CO2e_total / 10)
  ar5 <- N_footprint(100, climate = "dry", gwp = "AR5")
  expect_equal(ar5$CO2e_N2O, n2o(ar5) * 265)
  expect_identical(ipcc_climate(c(850, 1200), 1000), c("dry", "wet"))
})

test_that("unknown fertilisers and missing production factors are reported", {
  expect_error(N_footprint(100, "TSP", climate = "dry"), "Unknown fertiliser")
  my <- ghg_fertilizers.table
  my <- rbind(my, my[my$fertilizer == "CAN", ])
  my$fertilizer[nrow(my)] <- "AS"
  my$EU[nrow(my)] <- NA
  old <- agrinutri_tables(ghg_fertilizers.table = my)
  on.exit(options(agrinutri.tables = old))
  expect_warning(r <- N_footprint(100, "AS", climate = "dry"), "not counted")
  expect_equal(r$CO2e_production, 0)
})
