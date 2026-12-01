# Fig. 4: the farm and one field through the years. (a) mineral N dose of the four plots of the farm (2024) and
# (b) their balance terms with the standard dose; (c) the N balance of plot P01 through the rotation 2019-2026;
# (d) the P2O5 and K2O doses of P01 over the same years; (e) emissions of the balance and standard doses of the
# four plots. Built from part_farm.R, part_rotation.R, part_pk.R and the output of part_footprint.R.
# Run from the package root:  Rscript paper/softwarex/fig4_farm_field.R
options(swx.nosave = TRUE)
run <- function(f) { e <- new.env(); source(file.path("paper/softwarex", f), local = e); e }
fa <- run("part_farm.R"); ro <- run("part_rotation.R"); pk <- run("part_pk.R")
options(swx.nosave = FALSE)
suppressMessages({ library(ggplot2); library(patchwork) }); source("paper/softwarex/theme_swx.R")
rot <- ro$pa + labs(x = "Year, crop and October-January + February rainfall (mm)") + theme(legend.position = "right", legend.key.size = unit(2.5, "mm"), axis.title.x = element_text(size = BASE - 0.5)) + guides(fill = guide_legend(ncol = 1))
yrs <- sub("
.*", "", levels(pk$yd$lab))                      # P and K: years only, the crops are under panel (c)
pkr <- pk$pb + scale_x_discrete(labels = yrs, guide = guide_axis(n.dodge = 2)) + labs(y = expression("P"[2]*"O"[5]*", K"[2]*"O (kg ha"^-1*")")) +
  theme(legend.position = "right", axis.text.x = element_text(size = BASE - 1))
farm_terms <- fa$pb + labs(x = expression("Balance term (kg N ha"^-1*"): supplies (-) | demand (+)"))
top <- fa$pa + farm_terms + plot_layout(widths = c(1, 1.3))
# (e) emissions of the balance and standard doses as urea, from part_footprint.R
em <- read.csv("paper/softwarex/data/footprint_2024_components.csv")
em$component <- factor(em$component, levels = c("Fertiliser production", "CO2 of urea", "N2O"))
em$dose <- factor(em$dose, levels = c("Balance", "Standard"), labels = c("B", "S"))
pem <- ggplot(em, aes(dose, kg_CO2e_ha / 1000, fill = component)) +
  geom_col(width = 0.7, colour = "grey20", linewidth = 0.15) +
  facet_grid(~ plot, switch = "x") +
  scale_fill_manual(values = c("Fertiliser production" = "grey80", "CO2 of urea" = OKABE[[3]], "N2O" = OKABE[[6]]),
                    labels = c("Fertiliser production", expression("CO"[2]*" of urea"), expression("N"[2]*"O")),
                    name = NULL, guide = guide_legend(ncol = 1)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.05))) +
  labs(x = "Plot: balance (B) and standard (S) dose", y = expression("t CO"[2]*"e ha"^-1)) +
  theme_sat() + theme(legend.position = "right", legend.key.size = unit(2.5, "mm"),
                      strip.placement = "outside", panel.spacing.x = unit(1, "mm"),
                      axis.text.x = element_text(size = BASE - 1))
bottom <- pkr + pem + plot_layout(widths = c(1.45, 1))
save_fig(add_tags(top / rot / bottom + plot_layout(heights = c(1, 1.15, 0.6))) & theme(plot.tag.location = "margin"),
         "fig4_farm_field", "double", 205)
