# Panel of Fig. 4 (P and K): P2O5 and K2O doses of field F09 crop by crop, 2023-2025, from the Olsen P and exchangeable
# K of the regional soil maps (field means). Run from the package root after part_rotation.R:  Rscript paper/softwarex/part_pk.R
suppressMessages({ library(ggplot2) })
source("paper/softwarex/theme_swx.R")
yr <- read.csv("paper/softwarex/data/f09_years.csv", stringsAsFactors = FALSE)
NUT <- c("P[2]*O[5]" = "#999933", "K[2]*O" = "#332288")
yr$lab <- factor(paste(yr$year, yr$class), levels = paste(yr$year, yr$class))
yd <- data.frame(lab = rep(yr$lab, 2), nutrient = factor(rep(names(NUT), each = nrow(yr)), levels = names(NUT)),
                 kg = c(yr$P2O5, yr$K2O))
print(yd)
pb <- ggplot(yd, aes(lab, kg)) +
  geom_col(aes(fill = nutrient), position = position_dodge(width = 0.75), width = 0.7, colour = "grey20", linewidth = 0.15) +
  scale_fill_manual(values = NUT, labels = scales::parse_format(), name = NULL) +
  scale_y_continuous(expand = expansion(c(0, 0.05))) +
  labs(x = NULL, y = expression("Dose (kg ha"^-1*")")) +
  theme_sat() + theme(legend.position = "top", legend.key.size = unit(2.5, "mm"))
