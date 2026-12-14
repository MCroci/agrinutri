# Panel of Fig. 4 (rotation): field F09 of the CERZOO farm crop by crop, 2023-2025 (silage maize; barley silage and
# silage maize as a second crop in 2024; silage maize). N balance terms, dose and crop maximum dose of each crop, with
# the October-January + February rainfall (ERA5) under each crop. Inputs: inst/extdata/cerzoo_f09_rotation.csv and
# the soil of F09 in cerzoo_farm.geojson. Run from the package root:  Rscript paper/softwarex/part_rotation.R
suppressMessages({ library(sf); library(ggplot2); library(patchwork) })
pkgload::load_all(".", quiet = TRUE)
source("paper/softwarex/theme_swx.R")
D <- "paper/softwarex/data"
s <- st_drop_geometry(st_read(system.file("extdata/cerzoo_farm.geojson", package = "agrinutri"), quiet = TRUE))
s <- s[s$plot == "F09", ]
r <- read.csv(system.file("extdata/cerzoo_f09_rotation.csv", package = "agrinutri"), stringsAsFactors = FALSE)

rows <- lapply(seq_len(nrow(r)), function(i) {
  x <- r[i, ]
  b <- N_balance(expected_yield_tons_ha = x$expected_yield_tons_ha, crop = x$crop, ccp = x$ccp, sand = s$sand,
                 clay = s$clay, Ntot = s$Ntot, SOM = s$SOM, CN = s$CN, oxygen_availability = s$oxygen_availability,
                 winter_rain = x$winter_rain, start_spring_rain = x$start_spring_rain, prev_crop = x$prev_crop,
                 source = s$source, fertorg_frequency = s$fertorg_frequency, location = s$location, forg_quantity = 0)
  pb <- P_balance(x$expected_yield_tons_ha, x$crop, olsen_value = s$olsen_value, olsen_unit = "P", clay = s$clay, sand = s$sand)
  kb <- K_balance(x$expected_yield_tons_ha, x$crop, k_value = s$k_value, k_unit = "K", clay = s$clay, sand = s$sand)
  data.frame(year = x$year, class = x$crop_class, crop = x$crop, prev_crop = x$prev_crop,
             yield = x$expected_yield_tons_ha, measured = x$measured_yield_tons_ha,
             rain = x$winter_rain, spring_rain = x$start_spring_rain,
             A = b$A, C = b$C1 + b$C2, D = b$D, B = -b$B, E = -b$E, F = -b$F, G = -b$G,
             N = calculate_N_fertilization(b), MAS = get_MAS(x$crop)$mas_N,
             P2O5 = pb$P2O5_required, K2O = kb[[grep("K2O_required|K2O", names(kb), value = TRUE)[1]]])
})
yr <- do.call(rbind, rows)
write.csv(yr, file.path(D, "f09_years.csv"), row.names = FALSE)
print(yr[, c("year", "class", "yield", "measured", "rain", "spring_rain", "C", "D", "N", "MAS", "P2O5", "K2O")])

# ---- panel ---------------------------------------------------------------------------------
NAME <- c("Silage maize" = "Silage\nmaize", "Barley silage" = "Barley\nsilage", "Silage maize (2nd crop)" = "Maize,\n2nd crop")
yr$lab <- paste0(yr$year, "\n", NAME[yr$class], "\n", round(yr$rain), "+", round(yr$spring_rain))
yr$lab <- factor(yr$lab, levels = yr$lab)
tl <- reshape(yr[, c("lab", "A", "C", "D", "B", "E", "F", "G")], direction = "long",
              varying = c("A", "C", "D", "B", "E", "F", "G"), v.names = "kg",
              timevar = "term", times = c("A", "C", "D", "B", "E", "F", "G"), idvar = "lab")
tl$term <- factor(tl$term, levels = c("A", "C", "D", "B", "E", "F", "G"))
mk <- yr[is.finite(yr$MAS), ]
pa <- ggplot(tl, aes(lab, kg, fill = term)) + geom_col(width = 0.65, colour = "grey20", linewidth = 0.15) +
  geom_hline(yintercept = 0, linewidth = 0.3) +
  geom_errorbar(data = mk, aes(lab, ymin = MAS, ymax = MAS, colour = "Crop maximum dose"), inherit.aes = FALSE,
                width = 0.7, linewidth = 0.6) +
  geom_point(data = yr, aes(lab, N, shape = "Balance dose"), inherit.aes = FALSE, fill = "white", size = 1.8) +
  fill_terms(nrow = 7) + scale_x_discrete(drop = FALSE) +
  scale_colour_manual(values = c("Crop maximum dose" = OKABE[[6]]), name = NULL, guide = guide_legend(order = 3)) +
  scale_shape_manual(values = c("Balance dose" = 23), name = NULL, guide = guide_legend(order = 2)) +
  labs(x = NULL, y = expression("N balance term (kg N ha"^-1*")")) +
  theme_sat() + theme(legend.position = "right", legend.box = "vertical", legend.spacing.y = unit(0, "mm"),
                      legend.margin = margin(0, 0, 0, 0), legend.key.size = unit(2.5, "mm"),
                      axis.text.x = element_text(size = BASE - 1.5, lineheight = 0.9))
