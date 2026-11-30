# Fig. 4: the farm and one field through the years. (a) mineral N dose of the four plots of the farm (2024) and
# (b) their balance terms with the standard dose; (c) the N balance of plot P01 through the rotation 2019-2026;
# (d) the P2O5 and K2O doses of P01 over the same years. Built from part_farm.R, part_rotation.R and part_pk.R.
# Run from the package root:  Rscript paper/softwarex/fig4_farm_field.R
options(swx.nosave = TRUE)
run <- function(f) { e <- new.env(); source(file.path("paper/softwarex", f), local = e); e }
fa <- run("part_farm.R"); ro <- run("part_rotation.R"); pk <- run("part_pk.R")
options(swx.nosave = FALSE)
suppressMessages({ library(ggplot2); library(patchwork) }); source("paper/softwarex/theme_swx.R")
rot <- ro$pa + labs(x = "Year, crop and October-January + February rainfall (mm)") + theme(legend.position = "right", legend.key.size = unit(2.5, "mm"), axis.title.x = element_text(size = BASE - 0.5)) + guides(fill = guide_legend(ncol = 1))
yrs <- sub("
.*", "", levels(pk$yd$lab))                      # P and K: years only, the crops are under panel (c)
pkr <- pk$pb + scale_x_discrete(labels = yrs) + labs(y = expression("P"[2]*"O"[5]*", K"[2]*"O (kg ha"^-1*")")) +
  theme(legend.position = "right", axis.text.x = element_text(size = BASE - 1))
farm_terms <- fa$pb + labs(x = expression("Balance term (kg N ha"^-1*"): supplies (-) | demand (+)"))
top <- fa$pa + farm_terms + plot_layout(widths = c(1, 1.3))
save_fig(add_tags(top / rot / pkr + plot_layout(heights = c(1, 1.15, 0.5))) & theme(plot.tag.location = "margin"),
         "fig4_farm_field", "double", 195)
