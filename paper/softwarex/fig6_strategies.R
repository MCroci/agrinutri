# Fig. 6: precision-agriculture methods on field F02 of the CERZOO farm (Figs. 2-5): for each method the rule (cell dose against the
#     driving layer) and the prescription map; all redistribute the balance dose N* on the same 24 m x 30 m cells.
#     (a) input layers NDVI and NNI and the dose scale; (b-g) uniform, calibration ramps, NDVI classes, NNI zones, sufficiency index.
# Run from the package root after part_farm.R and fig5_data.R:  Rscript paper/softwarex/fig6_strategies.R
suppressMessages({ library(terra); library(sf); library(ggplot2); library(patchwork) })
pkgload::load_all(".", quiet = TRUE)
source("paper/softwarex/theme_swx.R")
D <- Sys.getenv("SWX_DATA", "paper/softwarex/data")   # another case study: set SWX_DATA, SWX_SCENE, SWX_FIGDIR
SCENE <- Sys.getenv("SWX_SCENE", "20250729"); SCENE_LAB <- format(as.Date(SCENE, "%Y%m%d"), "%d %b %Y")

fm <- read.csv(file.path(D, "farm.csv"), stringsAsFactors = FALSE)

# ---- within field F02 ---------------------------------------------------------------------
field <- st_read(file.path(D, "rs_field.geojson"), quiet = TRUE)

Nstar <- fm$N_target[fm$plot == "F02"]; lo <- 0.8 * Nstar; hi <- min(1.2 * Nstar, fm$MAS_cap[fm$plot == "F02"])
s2  <- rast(file.path(D, paste0("rs_s2_", SCENE, ".tif")))
ndvi <- (s2[["B08"]] - s2[["B04"]]) / (s2[["B08"]] + s2[["B04"]]); names(ndvi) <- "NDVI"
nni <- rast(file.path(D, "rs_NNI_full.tif"))
# inward buffer of one S2 pixel (as edge_buffer = 10 in fig5_data.R): boundary pixels mix crop and margin
inner <- vect(sf::st_buffer(st_transform(field, crs(ndvi)), -10))
ndvi <- mask(ndvi, inner); nni <- mask(nni, project(inner, crs(nni)))
ANC <- list(inv = c(0.35, 0.80), dir = c(0.35, 0.80))    # package defaults, replaced below
strip <- function(v, inv = TRUE) { a <- ANC[[if (inv) "inv" else "dir"]]
  build_strip_prescription(field, machine_width = 24, cell_length = 30,
  variability = v, vi_raster = ndvi, nni_raster = nni, n_target = Nstar, min_dose = lo, max_dose = hi,
  vi_low = a[1], vi_high = a[2], calibration_inverse = inv, preserve_mean = TRUE) }
cells <- strip("uniform")
# two-point calibration with baselines: the anchors are as far apart as the 5th-95th percentile of
# cell NDVI, so a few cells sit on each plateau (max dose below the low anchor, min dose above the high
# one), and the pair is shifted along NDVI until the area-weighted mean of the clamped ramp equals N*.
# The mean is then already the balance dose, the rescaling changes nothing and the cells lie on the ramp.
ndvi_cell <- terra::extract(ndvi, vect(st_transform(cells, crs(ndvi))), fun = mean, na.rm = TRUE, ID = FALSE)[, 1]
area <- as.numeric(st_area(cells))
q <- quantile(ndvi_cell, c(0.05, 0.95), na.rm = TRUE)  # skewed NDVI: the high anchor lands above the field maximum
ramp_mean <- function(sh, inv) weighted.mean(agrinutri:::.dose_from_calibration(ndvi_cell, lo, hi,
  q[1] + sh, q[2] + sh, inv), area, na.rm = TRUE) - Nstar
for (k in c("inv", "dir")) {
  sh <- uniroot(ramp_mean, c(-0.5, 0.5), inv = k == "inv")$root
  ANC[[k]] <- unname(q + sh)
}
stopifnot(abs(ramp_mean(ANC$inv[1] - q[1], TRUE)) < 0.01)
cat("calibration anchors: inverse", round(ANC$inv, 3), "| direct", round(ANC$dir, 3), "
")
zonal <- function(r) {                                   # pixel prescription -> cell means, field mean kept
  cv <- st_transform(cells, crs(r))
  z <- terra::extract(r, vect(cv), fun = mean, na.rm = TRUE, ID = FALSE)[, 1]
  z[!is.finite(z)] <- mean(z, na.rm = TRUE)
  z
}
hs <- variable_rate_N(ndvi, n_dose = Nstar, method = "holland", minN = lo, maxN = hi)
hs_r <- hs$rate_raster
# on-farm rate trial: three rates in full-length strips, two randomised blocks, on a uniform background
ofe <- design_strip_trial(cells, rates = c(low = lo, balance = Nstar, high = hi), n_rep = 2, seed = 2025)   # the field has 8 usable 24 m passes
TRIAL <- attr(ofe, "trial"); cat("trial strips:", nrow(TRIAL), "| passes:", paste(TRIAL$pass, collapse = " "), "
")
M <- list("On-farm trial" = ofe$dose,
          "Calibration (inverse)" = strip("calibration", TRUE)$dose,
          "Calibration (direct)" = strip("calibration", FALSE)$dose,
          "NDVI quantile classes" = strip("classes", TRUE)$dose,
          "Holland-Schepers" = .preserve_mean(zonal(hs_r), as.numeric(st_area(cells)), Nstar, lo, hi))  # cell means rescaled like the pixels
mm <- do.call(rbind, lapply(names(M), function(k) {
  g <- cells[, "geometry"]; g$dose <- M[[k]]; g$method <- k; g }))
mu <- sapply(M, function(x) weighted.mean(x, as.numeric(st_area(cells))))
lv <- sprintf("%s (mean %.0f)", names(M), mu)
mm$method <- factor(sprintf("%s (mean %.0f)", mm$method, mu[mm$method]), levels = lv)
summ <- aggregate(dose ~ method, cbind(st_drop_geometry(mm), a = as.numeric(st_area(mm))),
                  function(x) round(c(min = min(x), max = max(x)), 1))
cat("N* F02:", Nstar, "\n"); print(summ)
write.csv(data.frame(method = names(M), t(sapply(M, function(x) c(min = min(x), max = max(x),
          mean = weighted.mean(x, as.numeric(st_area(cells))))))), file.path(D, "methods_f02.csv"), row.names = FALSE)

# ---- figure: precision-agriculture methods, the rule of each method and the map it produces ------------
SHORT <- c("On-farm trial" = "On-farm rate trial", "Calibration (inverse)" = "Calibration ramp, inverse",
           "Calibration (direct)" = "Calibration ramp, direct", "NDVI quantile classes" = "Quantile classes",
           "NNI zones" = "NNI management zones", "Holland-Schepers" = "Sufficiency index")
DRV <- c("On-farm trial" = "3 rates x 2 blocks, strips", "Calibration (inverse)" = "more N where NDVI is low",
         "Calibration (direct)" = "more N where NDVI is high", "NDVI quantile classes" = "five NDVI classes",
         "NNI zones" = "deficient / optimal / luxury", "Holland-Schepers" = "Holland-Schepers curve")
XV <- c("On-farm trial" = "NDVI", "Calibration (inverse)" = "NDVI", "Calibration (direct)" = "NDVI",
        "NDVI quantile classes" = "NDVI", "NNI zones" = "NNI", "Holland-Schepers" = "NDVI")
cellmean <- function(r) terra::extract(r, vect(st_transform(cells, crs(r))), fun = mean, na.rm = TRUE, ID = FALSE)[, 1]
idx <- list(NDVI = cellmean(ndvi), NNI = cellmean(nni))
area <- as.numeric(st_area(cells))
DOSE <- fill_N(name = NULL, limits = c(floor(lo), ceiling(hi)))
COL  <- scale_colour_viridis_c(option = "mako", direction = -1, limits = c(floor(lo), ceiling(hi)), guide = "none")
TIT <- c("On-farm trial" = "On-farm trial", "Calibration (inverse)" = "Ramp, inverse", "Calibration (direct)" = "Ramp, direct",
         "NDVI quantile classes" = "Quantile classes", "NNI zones" = "NNI zones", "Holland-Schepers" = "Sufficiency index")
rule_plot <- function(k, first = FALSE) {
  d <- data.frame(x = idx[[XV[[k]]]], dose = M[[k]], area = area)
  ggplot(d[is.finite(d$x), ], aes(x, dose)) +
    geom_hline(yintercept = Nstar, linetype = "dotted", linewidth = 0.3) +
    { if (XV[[k]] == "NNI") geom_vline(xintercept = c(0.9, 1.1), linewidth = 0.25, colour = "grey55") } +
    { if (grepl("Calibration", k)) {
        inv <- k == "Calibration (inverse)"
        a <- ANC[[if (inv) "inv" else "dir"]]           # the line runs past both anchors to show both baselines
        xs <- seq(max(0.3, min(d$x, a, na.rm = TRUE) - 0.03), max(d$x, a, na.rm = TRUE) + 0.07, length.out = 200)
        ys <- approx(a, if (inv) c(hi, lo) else c(lo, hi), xs, rule = 2)$y
        CAL <<- list(geom_line(data = data.frame(x = xs, dose = ys), linetype = "dashed", linewidth = 0.5, colour = OKABE[[6]]),
             geom_point(data = data.frame(x = a, dose = if (inv) c(hi, lo) else c(lo, hi)),
                        shape = 4, size = 1.5, stroke = 0.7, colour = OKABE[[6]]))
        NULL
      } else { CAL <<- NULL; NULL } } +
    geom_point(aes(fill = dose, size = area), shape = 21, colour = "grey35", stroke = 0.12) + DOSE + CAL +
    guides(fill = "none") + scale_size_area(max_size = 1, guide = "none") +
    scale_y_continuous(limits = c(lo - 3, hi + 3), breaks = round(c(lo, Nstar, hi))) +
    { if (XV[[k]] == "NDVI") scale_x_continuous(limits = c(0.3, 1.05), breaks = c(0.4, 0.6, 0.8, 1.0))
      else scale_x_continuous(breaks = c(0.6, 0.9, 1.1)) } +
    labs(title = sprintf("(%s) %s", letters[match(k, names(M))], TIT[[k]]), subtitle = sprintf("mean %.0f", mu[[k]]), x = XV[[k]],
         y = if (first) expression("Cell dose (kg N ha"^-1*")") else NULL) +
    theme_sat() + theme(panel.grid.major = element_blank(),
                        plot.title = element_text(face = "bold", size = BASE - 0.5, margin = margin(b = 0)),
                        plot.subtitle = element_text(size = BASE - 1.5, colour = "grey30", margin = margin(b = 1)),
                        axis.title = element_text(size = BASE - 0.5), axis.text = element_text(size = BASE - 1),
                        axis.text.y = if (first) element_text(size = BASE - 1) else element_blank(),
                        axis.ticks.length = unit(0.6, "mm"), plot.margin = margin(1, 1.5, 1, 1.5))
}
map_plot <- function(k) {
  g <- cells[, "geometry"]; g$dose <- M[[k]]
  ggplot(g) + geom_sf(aes(fill = dose), colour = "white", linewidth = 0.05) +
    geom_sf(data = field, fill = NA, colour = "grey20", linewidth = 0.2) + DOSE +
    coord_sf(datum = NA, expand = FALSE) + theme_map() + theme(legend.position = "none", plot.margin = margin(0, 1, 0, 1))
}
key <- ggplot(data.frame(x = seq(lo, hi, length.out = 200)), aes(x, 1, fill = x)) + geom_raster() + DOSE +
  annotate("segment", x = Nstar, xend = Nstar, y = 0.5, yend = 1.5, linetype = "dotted", linewidth = 0.4) +
  scale_x_continuous(breaks = round(c(lo, Nstar, hi)), expand = c(0, 0)) +
  labs(x = expression("Prescribed N dose (kg N ha"^-1*"); dotted: balance dose N*"), y = NULL) +
  theme_sat() + theme(legend.position = "none", axis.text.y = element_blank(), axis.ticks.y = element_blank(),
                      panel.grid = element_blank(), panel.border = element_blank(), plot.tag = element_blank())
# maps only: two rows of three, method and field mean in the title of each map
mapt <- function(k) map_plot(k) + labs(title = sprintf("(%s) %s", letters[match(k, names(M))], TIT[[k]]),
                                       subtitle = sprintf("%s; mean %.0f", DRV[[k]], mu[[k]])) +
  theme(plot.title = element_text(family = FONT, face = "bold", size = BASE, hjust = 0, margin = margin(b = 0.5)),
        plot.subtitle = element_text(family = FONT, size = BASE - 1, colour = "grey30", hjust = 0, margin = margin(b = 1)),
        plot.margin = margin(2, 2, 2, 2))
bb <- st_bbox(st_transform(field, 32632)); asp <- min(max(as.numeric((bb["ymax"] - bb["ymin"]) / (bb["xmax"] - bb["xmin"])), 0.8), 1.6)
grid <- wrap_plots(lapply(names(M), function(k) wrap_elements(full = mapt(k))), ncol = 3)   # equal cells: titles never overlap
fig <- wrap_plots(list(grid, plot_spacer() | key | plot_spacer()), ncol = 1, heights = c(2, 0.05))
save_fig(fig, "fig6_strategies", "double", 2 * (50 * asp + 12) + 14)
