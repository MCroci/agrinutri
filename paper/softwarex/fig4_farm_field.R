# Fig. 4: the CERZOO farm and one field through the years. (a) balance terms and (b) emissions of the balance and
# standard doses of the eight fields (summer crop of 2025) on the same rows (the farm map is in Fig. 2b); (c) N balance
# of field F09 crop by crop, 2023-2025; (d) P2O5 and K2O doses of F09 for the same crops. Built from part_farm.R,
# part_rotation.R, part_pk.R and the output of part_footprint.R.
# Run from the package root:  Rscript paper/softwarex/fig4_farm_field.R
options(swx.nosave = TRUE)
run <- function(f) { e <- new.env(); source(file.path("paper/softwarex", f), local = e); e }
fa <- run("part_farm.R"); ro <- run("part_rotation.R"); pk <- run("part_pk.R")
options(swx.nosave = FALSE)
suppressMessages({ library(ggplot2); library(patchwork) }); source("paper/softwarex/theme_swx.R")

terms <- fa$pb + labs(x = expression("Balance term (kg N ha"^-1*")"))

em <- read.csv("paper/softwarex/data/footprint_components.csv")
em$component <- factor(em$component, levels = c("Fertiliser production", "CO2 of urea", "N2O"))
em$dose <- factor(em$dose, levels = c("Standard", "Balance"))
em$plot <- factor(em$plot, levels = sort(unique(em$plot)))
pem <- ggplot(em, aes(kg_CO2e_ha / 1000, dose, fill = component)) +
  geom_col(width = 0.75, colour = "grey20", linewidth = 0.15) +
  facet_grid(plot ~ ., switch = "y") +
  scale_fill_manual(values = c("Fertiliser production" = "grey80", "CO2 of urea" = OKABE[[3]], "N2O" = OKABE[[6]]),
                    labels = c("Production", expression("CO"[2]*" of urea"), expression("N"[2]*"O")),
                    name = NULL, guide = guide_legend(nrow = 1, reverse = TRUE)) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.05))) +
  labs(x = expression("Emissions (t CO"[2]*"e ha"^-1*")"), y = NULL) +
  theme_sat() + theme(legend.position = "top", legend.key.size = unit(2.5, "mm"),
                      strip.text = element_blank(), panel.spacing.y = unit(2.2, "mm"),
                      legend.margin = margin(0, 0, 0, 0))

rot <- ro$pa + labs(x = "Year, crop and October-January + February rainfall (mm)") +
  theme(legend.position = "right", legend.key.size = unit(2.5, "mm"), axis.title.x = element_text(size = BASE - 0.5)) +
  guides(fill = guide_legend(ncol = 1))
pkr <- pk$pb + scale_x_discrete(labels = function(x) sub("Silage maize \\(2nd crop\\)", "maize, 2nd crop", sub("Barley silage", "barley silage", sub("Silage maize$", "", x)))) +
  labs(x = NULL, y = expression("P"[2]*"O"[5]*", K"[2]*"O (kg ha"^-1*")")) +
  theme(legend.position = "right", axis.text.x = element_text(size = BASE - 1))

farm <- terms + pem + plot_layout(widths = c(1.5, 1))
field <- free(rot / pkr + plot_layout(heights = c(1.15, 0.45)), side = "l")
p <- add_tags(farm / field + plot_layout(heights = c(0.9, 1.6))) & theme(plot.tag.location = "margin")
save_fig(p, "fig4_farm_field", "double", 195)
