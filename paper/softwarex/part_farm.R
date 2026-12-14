# Panel of Fig. 4 (farm): farm_balance() on the eight fields of the CERZOO experimental farm, summer crop of 2025
# (bars: balance terms; diamonds: balance dose; crosses: dose_standard_N()). Inputs: inst/extdata/cerzoo_farm.geojson
# (data-raw/cerzoo_example.R). Run from the package root:  Rscript paper/softwarex/part_farm.R
suppressMessages({ library(sf); library(ggplot2); library(patchwork) })
pkgload::load_all(".", quiet = TRUE)
source("paper/softwarex/theme_swx.R")
D <- "paper/softwarex/data"; RX <- "F02"     # field of the prescription, Figs. 5 and 6

farm <- st_read(system.file("extdata/cerzoo_farm.geojson", package = "agrinutri"), quiet = TRUE)
out <- farm_balance(farm)
stopifnot(all(is.na(out$balance_error)))
args <- c("expected_yield_tons_ha", "crop", "ccp", "sand", "clay", "Ntot", "SOM", "CN",
          "oxygen_availability", "winter_rain", "start_spring_rain", "prev_crop", "source",
          "fertorg_frequency", "location", "forg_quantity")
terms <- do.call(rbind, lapply(seq_len(nrow(out)), function(i) {
  b <- do.call(N_balance, as.list(st_drop_geometry(out)[i, args]))
  data.frame(plot = out$plot[i], A = b$A, C = b$C1 + b$C2, D = b$D, B = -b$B, E = -b$E, F = -b$F, G = -b$G)
}))
out$N_standard <- vapply(out$crop, function(cr) dose_standard_N(cr)$dose_final, numeric(1))
write.csv(cbind(st_drop_geometry(out)[, c("plot", "c2025", "crop", "area_ha", "expected_yield_tons_ha", "y2025",
                                          "N_target", "N_standard", "MAS_cap", "MAS_ok", "N_total_kg")], terms[, -1]),
          file.path(D, "farm.csv"), row.names = FALSE)
st_write(out[out$plot == RX, c("plot", "area_ha")], file.path(D, "rs_field.geojson"), delete_dsn = TRUE, quiet = TRUE)
cat("farm ha", round(sum(out$area_ha), 1), "| N total t", round(sum(out$N_total_kg) / 1000, 2),
    "| standard t", round(sum(out$N_standard * out$area_ha) / 1000, 2),
    "| over MAS:", paste(out$plot[!out$MAS_ok], collapse = ", "), "\n")
print(st_drop_geometry(out)[, c("plot", "c2025", "expected_yield_tons_ha", "y2025", "N_target", "N_standard", "MAS_cap")])

# ---- panel ---------------------------------------------------------------------------------
CROP <- c("Silage maize" = "silage maize", "Silage maize (2nd crop)" = "silage maize, 2nd crop", "Soft wheat" = "soft wheat")
lab <- data.frame(plot = out$plot, name = paste0(out$plot, "  ", CROP[out$c2025]))
tl <- reshape(terms, direction = "long", varying = c("A", "C", "D", "B", "E", "F", "G"), v.names = "kg",
              timevar = "term", times = c("A", "C", "D", "B", "E", "F", "G"), idvar = "plot")
tl$term <- factor(tl$term, levels = c("A", "C", "D", "B", "E", "F", "G"))
tl$plot <- factor(tl$plot, levels = rev(lab$plot))
dose <- data.frame(plot = factor(rep(out$plot, 2), levels = levels(tl$plot)), N = c(out$N_target, out$N_standard),
                   type = rep(c("Balance dose", "Standard dose"), each = nrow(out)))
pb <- ggplot(tl, aes(kg, plot, fill = term)) + geom_col(width = 0.65, colour = "grey20", linewidth = 0.15) +
  geom_vline(xintercept = 0, linewidth = 0.3) +
  geom_point(data = dose, aes(N, plot, shape = type, colour = type), inherit.aes = FALSE,
             fill = "white", size = 1.6, stroke = 0.6) +
  fill_terms() + scale_fill_manual(values = TERM_FILL, name = NULL, guide = guide_legend(nrow = 1, order = 1)) +
  scale_shape_manual(values = c("Balance dose" = 23, "Standard dose" = 4), name = NULL) +
  scale_colour_manual(values = c("Balance dose" = "black", "Standard dose" = OKABE[[6]]), name = NULL) +
  scale_y_discrete(labels = setNames(lab$name, lab$plot)) +
  labs(x = expression("Balance term (kg N ha"^-1*"): supplies (-) | demand, losses (+)"), y = NULL) +
  theme_sat() + theme(legend.position = "top", legend.box = "vertical", legend.spacing.y = unit(0, "mm"),
                      legend.key.size = unit(2.5, "mm"), legend.margin = margin(0, 0, 0, 0))
