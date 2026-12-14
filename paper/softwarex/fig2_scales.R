# Fig. 2: the same balance at three scales, crop year 2025, one dose scale: (a) territory, a 16 km window of the
# Piacenza plain with every field; (b) the eight fields of the CERZOO farm; (c) the 24 m x 30 m cells of the prescription of
# field F02. Each orange box is the extent of the next panel. Panel (a) needs the local field layer (KWASI_DATA)
# and paper/softwarex/piacenza/data/tasks.rds, which are not distributed. Run from the package root after
# fig5_data.R:  Rscript paper/softwarex/fig2_scales.R
suppressMessages({ library(sf); library(ggplot2); library(patchwork) })
pkgload::load_all(".", quiet = TRUE); source("paper/softwarex/theme_swx.R")
HERE <- "paper/softwarex/piacenza"; D <- "paper/softwarex/data"
KW <- Sys.getenv("KWASI_DATA", "C:/Users/michele.croci/Desktop/tessera-crop-mapping")
LIM <- c(100, 280)
DOSE <- scale_fill_viridis_c(option = "mako", direction = -1, limits = LIM, oob = scales::squish, na.value = "grey88", guide = "none")
sq <- function(g, half) { b <- st_bbox(g); c0 <- c((b[["xmin"]] + b[["xmax"]]) / 2, (b[["ymin"]] + b[["ymax"]]) / 2)   # square window
  st_as_sfc(st_bbox(c(xmin = c0[1] - half, ymin = c0[2] - half, xmax = c0[1] + half, ymax = c0[2] + half), crs = st_crs(g))) }
panel <- function(win, t, s, len) { b <- st_bbox(win)
  list(coord_sf(xlim = b[c("xmin", "xmax")], ylim = b[c("ymin", "ymax")], expand = FALSE, datum = NA), theme_map(),
       map_furniture(b, len = len), labs(title = t, subtitle = s),
       theme(panel.border = element_rect(fill = NA, colour = "grey30", linewidth = 0.4), legend.position = "none",
             plot.title = element_text(size = BASE, face = "bold", hjust = 0, margin = margin(b = 0.5)),
             plot.subtitle = element_text(size = BASE - 1, colour = "grey30", hjust = 0, margin = margin(b = 1.5)))) }
tk <- readRDS(file.path(HERE, "data/tasks.rds")); d <- tk[tk$year == 2025 & is.finite(tk$dose), ]
d <- aggregate(cbind(Nw = dose * weight, weight) ~ i, d, sum); d$dose <- d$Nw / d$weight
f <- st_read(file.path(KW, "uscita/consegna/crop_maps_shapefiles/crops_15classes.shp"), quiet = TRUE)
f$dose <- NA_real_; f$dose[d$i] <- d$dose
farm <- st_read(system.file("extdata/cerzoo_farm.geojson", package = "agrinutri"), quiet = TRUE)
fb <- st_transform(farm_balance(farm), st_crs(f)); p1 <- fb[fb$plot == "F02", ]
rx <- st_transform(st_read(file.path(D, "rs_rx.geojson"), quiet = TRUE), st_crs(f))
wa <- sq(fb, 8000); wb <- sq(fb, max(diff(st_bbox(fb)[c(1, 3)]), diff(st_bbox(fb)[c(2, 4)])) * 0.56)
wc <- sq(p1, max(diff(st_bbox(p1)[c(1, 3)]), diff(st_bbox(p1)[c(2, 4)])) * 0.56)
fa <- suppressWarnings(st_crop(f, wa)); ctr <- st_coordinates(st_centroid(st_geometry(fb)))
ORA <- OKABE[[6]]
pa <- ggplot(fa) + geom_sf(aes(fill = dose), colour = NA) + DOSE + geom_sf(data = wb, fill = NA, colour = ORA, linewidth = 0.6) +
  panel(wa, "(a) Territory", sprintf("%s fields in 16 km x 16 km", format(nrow(fa), big.mark = ",")), 4000)
pb <- ggplot(fb) + geom_sf(aes(fill = N_target), colour = "grey20", linewidth = 0.2) + DOSE +
  geom_sf(data = wc, fill = NA, colour = ORA, linewidth = 0.6) +
  annotate("label", x = ctr[, 1], y = ctr[, 2], label = sprintf("%s
%.0f", fb$plot, fb$N_target), size = (BASE - 1.5) / .pt, family = FONT,
           lineheight = 0.85, fill = alpha("white", 0.8), label.padding = unit(0.5, "mm")) +
  panel(wb, "(b) Farm", sprintf("%d fields, %.1f ha", nrow(fb), sum(fb$area_ha)), 200)
pc <- ggplot(rx) + geom_sf(aes(fill = dose), colour = "white", linewidth = 0.1) + DOSE +
  geom_sf(data = p1, fill = NA, colour = "grey20", linewidth = 0.25) +
  panel(wc, "(c) Within the field", sprintf("%d cells of 24 m x 30 m, mean %.0f", nrow(rx), weighted.mean(rx$dose, rx$area_ha)), 100)
key <- ggplot(data.frame(x = seq(LIM[1], LIM[2], length.out = 200)), aes(x, 1, fill = x)) + geom_raster() +
  scale_fill_viridis_c(option = "mako", direction = -1, limits = LIM, guide = "none") +
  scale_x_continuous(breaks = c(100, 160, 220, 280), labels = c("<100", "160", "220", "280"), expand = c(0, 0)) +
  labs(x = expression("Nitrogen dose, crop year 2025 (kg N ha"^-1*")"), y = NULL) + theme_sat() +
  theme(axis.text.y = element_blank(), axis.ticks.y = element_blank(), panel.grid = element_blank(), panel.border = element_blank())
fig <- wrap_plots(list(pa | pb | pc, plot_spacer() | key | plot_spacer()), ncol = 1, heights = c(1, 0.05))
save_fig(fig, "fig2_scales", "double", 76)
cat("fields in the window:", nrow(fa), "| window ha with a dose:", round(sum(as.numeric(st_area(fa[is.finite(fa$dose), ]))) / 1e4), "
")
