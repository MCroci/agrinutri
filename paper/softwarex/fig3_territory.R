# Fig. 3: the territory through the years. (a) N requirement of the mapped fields of the Piacenza plain by crop,
# 2019-2026, with the October-January rainfall; (b) mean dose of the plain against that rainfall, coloured by the
# share of the area where the balance exceeds the crop maximum dose. Uses the aggregated results in
# paper/softwarex/piacenza/data. Run from the package root:  Rscript paper/softwarex/fig3_territory.R
suppressMessages({ library(sf); library(ggplot2); library(patchwork) })
pkgload::load_all(".", quiet = TRUE); source("paper/softwarex/theme_swx.R")
HERE <- "paper/softwarex/piacenza"; D <- "paper/softwarex/data"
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
  geom_point(aes(fill = over_pct), shape = 21, size = 2.6, stroke = 0.3) + geom_text(aes(label = year, vjust = ifelse(year %in% c(2022, 2026), 2.1, -1.1)), size = (BASE - 1.5) / .pt, family = FONT) +
  scale_fill_gradient(low = "white", high = OKABE[[6]], name = "Area above the\ncrop maximum (%)") +
  labs(x = "October-January rainfall (mm)", y = expression("Mean dose of the plain (kg N ha"^-1*")")) + theme_sat() +
  theme(legend.position = "top", legend.key.height = unit(1.8, "mm"), legend.key.width = unit(6, "mm")) + expand_limits(y = c(min(yr$dose) - 6, max(yr$dose) + 6))
save_fig(add_tags(qa + qb + plot_layout(widths = c(1.25, 1))), "fig3_territory", "double", 80)
