# Emissions of the CERZOO farm of Section 3.3 with N_footprint(): balance doses against standard doses,
# mineral N as urea or calcium ammonium nitrate, summer crop of 2025. IPCC 2019 climate class of the farm from
# ERA5 annual rainfall and reference evapotranspiration (Open-Meteo archive, 2019-2025). Silage maize is
# irrigated (not drip), so leaching is counted for maize also in the dry class.
# Run from the package root after part_farm.R:  Rscript paper/softwarex/part_footprint.R
pkgload::load_all(".", quiet = TRUE)
D <- "paper/softwarex/data"

cl_file <- file.path(D, "era5_annual_rain_et0_cerzoo.csv")
if (!file.exists(cl_file)) {
  u <- paste0("https://archive-api.open-meteo.com/v1/archive?latitude=45.006&longitude=9.709",
              "&start_date=2019-01-01&end_date=2025-12-31",
              "&daily=precipitation_sum,et0_fao_evapotranspiration&timezone=Europe%2FRome")
  d <- jsonlite::fromJSON(u)$daily
  y <- substr(d$time, 1, 4)
  write.csv(data.frame(year = sort(unique(y)),
                       rain_mm = tapply(d$precipitation_sum, y, sum, na.rm = TRUE),
                       et0_mm = tapply(d$et0_fao_evapotranspiration, y, sum, na.rm = TRUE)),
            cl_file, row.names = FALSE)
}
cl <- read.csv(cl_file)
CLASS <- ipcc_climate(mean(cl$rain_mm), mean(cl$et0_mm))
cat(sprintf("Mean 2019-2025: rain %.0f mm, ET0 %.0f mm, class %s\n", mean(cl$rain_mm), mean(cl$et0_mm), CLASS))

f <- read.csv(file.path(D, "farm.csv"))
farm_t <- function(x) sum(x * f$area_ha) / 1000
irr <- f$c2025 != "Soft wheat"   # as the column `irrigated` of cerzoo_farm.geojson
fp <- function(dose, fert = "urea", climate = CLASS, ...)
  N_footprint(dose, fert, climate = climate, yield = f$expected_yield_tons_ha, irrigated = irr, ...)

out <- data.frame(plot = f$plot, crop = f$c2025, area_ha = f$area_ha, N_balance = f$N_target, N_standard = f$N_standard,
                  CO2e_balance = fp(f$N_target)$CO2e_total, CO2e_standard = fp(f$N_standard)$CO2e_total)
write.csv(out, file.path(D, "footprint.csv"), row.names = FALSE)

comp <- function(dose, type) {            # components per field and dose, for Fig. 4b
  x <- fp(dose)
  data.frame(plot = f$plot, crop = f$c2025, dose = type,
             component = rep(c("N2O", "CO2 of urea", "Fertiliser production"), each = nrow(f)),
             kg_CO2e_ha = c(x$CO2e_N2O, x$CO2_urea, x$CO2e_production))
}
write.csv(rbind(comp(f$N_target, "Balance"), comp(f$N_standard, "Standard")),
          file.path(D, "footprint_components.csv"), row.names = FALSE)

cat(sprintf("Farm t CO2e, urea, %s class: balance %.1f, standard %.1f\n", CLASS,
            farm_t(out$CO2e_balance), farm_t(out$CO2e_standard)))
cat(sprintf("Same, wet class: balance %.1f, standard %.1f\n",
            farm_t(fp(f$N_target, climate = "wet")$CO2e_total), farm_t(fp(f$N_standard, climate = "wet")$CO2e_total)))
u <- fp(f$N_target, "urea", volatilization = "emep2023", soil_pH = 8)
k <- fp(f$N_target, "CAN", volatilization = "emep2023", soil_pH = 8)
cat(sprintf("Farm t NH3, pH > 7: urea %.2f, CAN %.2f\n", farm_t(u$NH3), farm_t(k$NH3)))
