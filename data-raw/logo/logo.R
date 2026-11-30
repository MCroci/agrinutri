# Hex logo drafts for agrinutri (mako palette of the README banner). Run from the package root:
#   Rscript data-raw/logo/logo.R
suppressMessages({ library(sf); library(ggplot2) })
pkgload::load_all(".", quiet = TRUE)
hex <- function(r = 1) { a <- seq(30, 390, by = 60) * pi / 180; data.frame(x = r * cos(a), y = r * sin(a)) }
hex_sf <- function(r = 1) st_sfc(st_polygon(list(as.matrix(hex(r)))))
MAKO <- function(n) viridisLite::mako(n, begin = 0.15, end = 0.92, direction = -1)
INK <- "#0B1E33"
farm <- st_read(system.file("extdata/piacenza_farm.geojson", package = "agrinutri"), quiet = TRUE)
p1 <- st_transform(farm[farm$plot == "P01", ], 32632)
# strip prescription of plot P01 from the bundled scene (NDVI classes): the motif of the logo
s2 <- terra::rast(system.file("extdata/sentinel-2/S2_piacenza_P01_20240721.tif", package = "agrinutri"))
ndvi <- (s2[["B08"]] - s2[["B04"]]) / (s2[["B08"]] + s2[["B04"]])
rx <- st_transform(build_strip_prescription(p1, machine_width = 24, cell_length = 30, variability = "classes",
        vi_raster = ndvi, n_target = 175, min_dose = 140, max_dose = 210), 32632)
fit <- function(g, size = 1.0, dy = 0.2) {            # centre a layer in the hexagon and scale it
  bb <- st_bbox(g); s <- size / max(bb["xmax"] - bb["xmin"], bb["ymax"] - bb["ymin"])
  ctr <- c((bb["xmin"] + bb["xmax"]) / 2, (bb["ymin"] + bb["ymax"]) / 2)
  st_set_geometry(g, (st_geometry(g) - ctr) * s + c(0, dy)) }
base <- function(fill, border) list(geom_polygon(data = hex(1), aes(x, y), fill = fill, colour = border, linewidth = 2.2),
  coord_equal(xlim = c(-1.02, 1.02), ylim = c(-1.02, 1.02), expand = FALSE), theme_void(), theme(legend.position = "none"))
name <- function(col, y = -0.56, size = 5.4) annotate("text", x = 0, y = y, label = "agrinutri", colour = col,
  family = "Arial", fontface = "bold", size = size)
# A: light hexagon, prescription cells of one field
g <- fit(st_set_crs(rx[, "dose"], NA))
A <- ggplot() + base("white", INK) + geom_sf(data = g, aes(fill = dose), colour = "white", linewidth = 0.25) +
  scale_fill_gradientn(colours = MAKO(9)) + name(INK) + coord_sf(xlim = c(-1.02, 1.02), ylim = c(-1.02, 1.02), expand = FALSE, datum = NA)
# B: dark hexagon, same cells
B <- ggplot() + base(INK, "#3B6FA5") + geom_sf(data = g, aes(fill = dose), colour = INK, linewidth = 0.25) +
  scale_fill_gradientn(colours = MAKO(9)) + name("white") + coord_sf(xlim = c(-1.02, 1.02), ylim = c(-1.02, 1.02), expand = FALSE, datum = NA)
# C: the four fields of the example farm coloured by balance dose
fb <- farm_balance(farm); f4 <- fit(st_set_crs(st_transform(fb[, "N_target"], 32632), NA), size = 0.95, dy = 0.22)
C <- ggplot() + base("white", INK) + geom_sf(data = f4, aes(fill = N_target), colour = "white", linewidth = 0.6) +
  scale_fill_gradientn(colours = MAKO(9)) + name(INK) + coord_sf(xlim = c(-1.02, 1.02), ylim = c(-1.02, 1.02), expand = FALSE, datum = NA)
# D: balance bar motif (terms of the N balance) over the name
bars <- data.frame(x = seq(-0.5, 0.5, length.out = 7), h = c(0.75, 0.3, 0.42, 0.25, 0.2, 0.12, 0.55), k = factor(1:7))
D <- ggplot() + base("white", INK) + geom_rect(data = bars, aes(xmin = x - 0.06, xmax = x + 0.06, ymin = -0.15, ymax = -0.15 + h, fill = k)) +
  scale_fill_manual(values = MAKO(7)) + annotate("segment", x = -0.62, xend = 0.62, y = -0.15, yend = -0.15, colour = INK, linewidth = 0.8) +
  name(INK)
for (n in c("A", "B", "C", "D")) ggsave(sprintf("data-raw/logo/logo_%s.png", n), get(n), width = 60, height = 60, units = "mm", dpi = 400, bg = "transparent", device = ragg::agg_png)
cat("logos written\n")

# ---- final logo (variant B): pointy-top hexagon cropped to its bounding box -> man/figures/logo.png ----
R0 <- 0.93                                                # hexagon radius, leaves room for the border
gB <- fit(st_set_crs(rx[, "dose"], NA), size = 0.98, dy = 0.17)
logo <- ggplot() + geom_polygon(data = hex(R0), aes(x, y), fill = INK, colour = "#4C86C6", linewidth = 2.6, linejoin = "mitre") +
  geom_sf(data = gB, aes(fill = dose), colour = INK, linewidth = 0.3) +
  scale_fill_gradientn(colours = viridisLite::mako(9, begin = 0.42, end = 0.95, direction = -1)) +
  annotate("text", x = 0, y = -0.6, label = "agrinutri", colour = "white", family = "Arial", fontface = "bold", size = 6.1) +
  coord_sf(xlim = c(-0.866, 0.866), ylim = c(-1, 1), expand = FALSE, datum = NA) + theme_void() +
  theme(legend.position = "none", plot.margin = margin(0, 0, 0, 0))
ggsave("man/figures/logo.png", logo, width = 51.96, height = 60, units = "mm", dpi = 300, bg = "transparent", device = ragg::agg_png)
cat("logo.png written\n")
