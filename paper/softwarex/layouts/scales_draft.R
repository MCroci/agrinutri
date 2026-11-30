# Drafts of the two new figures of the multi-scale reorganisation:
#   S1 the same balance at three scales (territory, farm, within field), one dose scale
#   S2 the territory through the years (requirement by crop, rainfall, share above the crop maximum)
# Needs the local field layer (KWASI_DATA) and paper/softwarex/piacenza/data/tasks.rds. Run from the package root.
suppressMessages({ library(sf); library(ggplot2); library(patchwork) })
pkgload::load_all(".", quiet = TRUE); source("paper/softwarex/theme_swx.R")
HERE <- "paper/softwarex/piacenza"; D <- "paper/softwarex/data"; OUT <- "paper/softwarex/layouts"
KW <- Sys.getenv("KWASI_DATA", "C:/Users/michele.croci/Desktop/tessera-crop-mapping")
LIM <- c(100, 220)
DOSE <- function(...) scale_fill_viridis_c(option = "mako", direction = -1, limits = LIM, oob = scales::squish, na.value = "grey88",
                                          name = expression("Balance dose 2024 (kg N ha"^-1*")"), ...)
tt <- function(t, s) list(labs(title = t, subtitle = s), theme(plot.title = element_text(size = BASE, face = "bold", hjust = 0, margin = margin(b = 0.5)),
                          plot.subtitle = element_text(size = BASE - 1, colour = "grey30", hjust = 0, margin = margin(b = 1.5))))
# territory: every field of the plain, 2024
tk <- readRDS(file.path(HERE, "data/tasks.rds")); d <- tk[tk$year == 2024 & is.finite(tk$dose), ]
d <- aggregate(cbind(Nw = dose * weight, weight) ~ i, d, sum); d$dose <- d$Nw / d$weight
f <- st_read(file.path(KW, "uscita/consegna/crop_maps_shapefiles/crops_15classes.shp"), quiet = TRUE)
f$dose <- NA_real_; f$dose[d$i] <- d$dose
ids <- read.csv(file.path(D, "farm_2024_ids.csv"))$id
box1 <- st_as_sfc(st_bbox(st_buffer(f[f$id %in% ids, ], 900)))
pa <- ggplot(f) + geom_sf(aes(fill = dose), colour = NA) + DOSE() + geom_sf(data = box1, fill = NA, colour = OKABE[[6]], linewidth = 0.5) +
  map_furniture(st_bbox(f), len = 10000) + coord_sf(datum = NA, expand = FALSE) + theme_map() + theme(legend.position = "none") +
  tt("(a) Territory", sprintf("%s fields, one balance each", format(nrow(f), big.mark = ",")))
# farm: the four fields
farm <- st_read(system.file("extdata/piacenza_farm.geojson", package = "agrinutri"), quiet = TRUE)
fb <- st_transform(farm_balance(farm), st_crs(f)); ctr <- st_coordinates(st_centroid(st_geometry(fb)))
p1 <- fb[fb$plot == "P01", ]; box2 <- st_as_sfc(st_bbox(st_buffer(p1, 25)))
pb <- ggplot(fb) + geom_sf(aes(fill = N_target), colour = "grey20", linewidth = 0.2) + DOSE() +
  geom_sf(data = box2, fill = NA, colour = OKABE[[6]], linewidth = 0.5) +
  annotate("label", x = ctr[, 1], y = ctr[, 2], label = sprintf("%s\n%.0f", fb$plot, fb$N_target), size = (BASE - 1.5) / .pt, family = FONT,
           lineheight = 0.85, fill = alpha("white", 0.8), label.padding = unit(0.5, "mm")) +
  map_furniture(st_bbox(fb), len = 200) + coord_sf(datum = NA) + theme_map() + theme(legend.position = "none") +
  tt("(b) Farm", "4 fields, 46.7 ha")
# within field: the strip prescription of plot P01
rx <- st_transform(st_read(file.path(D, "rs_rx.geojson"), quiet = TRUE), st_crs(f))
pc <- ggplot(rx) + geom_sf(aes(fill = dose), colour = "white", linewidth = 0.1) + DOSE() +
  geom_sf(data = p1, fill = NA, colour = "grey20", linewidth = 0.25) + map_furniture(st_bbox(p1), len = 100) +
  coord_sf(datum = NA) + theme_map() + theme(legend.position = "none") +
  tt("(c) Within the field", sprintf("%d cells of 24 m x 30 m, mean %.0f", nrow(rx), weighted.mean(rx$dose, rx$area_ha)))
key <- ggplot(data.frame(x = seq(LIM[1], LIM[2], length.out = 200)), aes(x, 1, fill = x)) + geom_raster() +
  scale_fill_viridis_c(option = "mako", direction = -1, limits = LIM, guide = "none") +
  scale_x_continuous(breaks = c(100, 130, 160, 190, 220), labels = c("<100", "130", "160", "190", ">220"), expand = c(0, 0)) +
  labs(x = expression("Nitrogen dose, crop year 2024 (kg N ha"^-1*")"), y = NULL) + theme_sat() +
  theme(axis.text.y = element_blank(), axis.ticks.y = element_blank(), panel.grid = element_blank(), panel.border = element_blank())
row <- wrap_plots(lapply(list(pa, pb, pc), function(p) wrap_elements(full = p)), nrow = 1, widths = c(1.25, 1, 1))
S1 <- wrap_plots(list(row, plot_spacer() | key | plot_spacer()), ncol = 1, heights = c(1, 0.045))
save_fig(S1, "S1_scales", "double", 78, dir = OUT)

# ---- S2: the territory through the years ----------------------------------------------------------------
bc <- read.csv(file.path(HERE, "data/n_by_crop_year.csv"))
lump <- c("Soft wheat" = "Winter cereals", "Durum wheat" = "Winter cereals", "Barley" = "Winter cereals", "Winter cereals" = "Winter cereals",
          "Silage maize" = "Maize", "Grain maize" = "Maize", "Maize" = "Maize", "Processing tomato" = "Processing tomato", "Meadow" = "Meadows",
          "Sunflower" = "Other summer crops", "Sorghum" = "Other summer crops", "Soybean" = "Other summer crops",
          "Other summer crops" = "Other summer crops", "Alfalfa" = "Alfalfa")
bc$crop <- factor(lump[bc$group], levels = c("Maize", "Winter cereals", "Processing tomato", "Meadows", "Other summer crops", "Alfalfa"))
st <- aggregate(N_t ~ year + crop, bc, sum); st <- st[st$N_t > 0, ]
rain <- read.csv(file.path(HERE, "data/era5_seasonal.csv")); rn <- aggregate(precip_mm.ondj ~ crop_year, rain, mean); names(rn) <- c("year", "ondj")
k <- 12000 / 600
qa <- ggplot(st, aes(factor(year), N_t / 1000, fill = crop)) + geom_col(width = 0.7, colour = "grey20", linewidth = 0.15) +
  geom_line(data = rn, aes(factor(year), ondj * k / 1000, group = 1), inherit.aes = FALSE, linewidth = 0.5) +
  geom_point(data = rn, aes(factor(year), ondj * k / 1000), inherit.aes = FALSE, size = 1) +
  scale_fill_manual(values = unname(OKABE[c(2, 5, 6, 4, 7)]), name = NULL) +
  scale_y_continuous(expand = expansion(c(0, 0.05)), limits = c(0, 13), sec.axis = sec_axis(~ . * 1000 / k, name = "Oct-Jan rainfall (mm), line")) +
  labs(x = NULL, y = "N requirement (kt N)") + theme_sat() + theme(legend.position = "top", legend.key.size = unit(2.5, "mm")) +
  guides(fill = guide_legend(nrow = 2))
cm <- read.csv(file.path(HERE, "data/n_by_comune_year.csv"))        # the statistics quoted in the text: all mapped area
yr <- aggregate(cbind(ha_w, N_kg, over_ha) ~ year, cm, sum); yr$dose <- yr$N_kg / yr$ha_w; yr$over_pct <- 100 * yr$over_ha / yr$ha_w
yr <- merge(yr, rn)
cat("mean dose vs Oct-Jan rain: r =", round(cor(yr$dose, yr$ondj), 2), "
"); print(round(yr[, c("year", "dose", "over_pct", "ondj")], 1))
tot <- aggregate(N_t ~ year, bc, sum); print(round(tot$N_t / 1000, 1))
qb <- ggplot(yr, aes(ondj, dose)) + geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = "grey55", linewidth = 0.4) +
  geom_point(aes(fill = over_pct), shape = 21, size = 2.6, stroke = 0.3) + geom_text(aes(label = year), vjust = -1.1, size = (BASE - 1.5) / .pt, family = FONT) +
  scale_fill_gradient(low = "white", high = OKABE[[6]], name = "Area above the\ncrop maximum (%)") +
  labs(x = "October-January rainfall (mm)", y = expression("Mean dose of the plain (kg N ha"^-1*")")) + theme_sat() +
  theme(legend.position = "top", legend.key.height = unit(1.8, "mm"), legend.key.width = unit(6, "mm")) + expand_limits(y = max(yr$dose) + 6)
save_fig(add_tags(qa + qb + plot_layout(widths = c(1.25, 1))), "S2_territory_years", "double", 80, dir = OUT)
cat("drafts written\n")
