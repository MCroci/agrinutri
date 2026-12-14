# Two numbers of the text that have no figure: (1) Section 4, the doses of field F09 2023-2025 with the unit
# N uptake of uptake_table raised by 10 percent; (2) Section 3.4, the median NNI of field F02 on a Sentinel-2
# scene of the other relative orbit (R022) two days after the scene of 29 July 2025 (R065) of Fig. 5.
# Run from the package root after part_rotation.R and fig5_data.R:  Rscript paper/softwarex/part_checks.R
pkgload::load_all(".", quiet = TRUE)
options(swx.nosave = TRUE)
rot <- function() { e <- new.env(); capture.output(source("paper/softwarex/part_rotation.R", local = e)); e$yr }
up <- uptake_table; up$N <- up$N * 1.1
old <- agrinutri_tables(uptake_table = up)
plus <- rot()
options(agrinutri.tables = old)
base <- rot()   # last, so that data/p01_years.csv written by part_rotation.R keeps the bundled tables
d <- data.frame(year = base$year, crop = base$class, N = base$N, N_plus10 = plus$N, diff = plus$N - base$N)
print(d)
nz <- d$N > 0 & !is.na(d$N)
cat(sprintf("Uptake +10 percent: dose change %.0f to %.0f kg N/ha\n", min(d$diff[nz]), max(d$diff[nz])))

field <- sf::st_read("paper/softwarex/data/rs_field.geojson", quiet = TRUE)
ID <- "S2C_MSIL2A_20250731T101041_R022_T32TNQ_20250731T154414"
print(s2_scenes(field, from = "2025-07-20", to = "2025-08-15"))   # the scenes around Fig. 5, with their orbit in the id
f <- s2_download(field, id = ID, dest = file.path(tempdir(), "s2_check.tif"))
bio <- estimate_biophysical(f, output_dir = tempdir(), variables = c("LAI", "Cm", "CNC_Cprot", "FVC"))
nni <- compute_NNI_from_S2(bio$LAI, bio$Cm, bio$CNC_Cprot, cnc_layer = "CNC_Cprot", crop = "maize", fvc = bio$FVC)
fv <- terra::vect(sf::st_transform(field, terra::crs(nni$NNI)))
v <- terra::values(terra::mask(terra::crop(nni$NNI, fv), fv), na.rm = TRUE)
cat(sprintf("%s: %d pixels with a valid NNI, median NNI %.2f\n", ID, length(v), median(v)))

# (3) Section 3.3: plan_distribution() for field F09 in 2025, 30 t/ha of dairy slurry at the three efficiency levels
yr <- read.csv("paper/softwarex/data/f09_years.csv"); N9 <- yr$N[yr$year == 2025]
s9 <- sf::st_drop_geometry(sf::st_read(system.file("extdata/cerzoo_farm.geojson", package = "agrinutri"), quiet = TRUE))
s9 <- s9[s9$plot == "F09", ]
sg <- c("Sabbiosi", "Medio impasto", "Argillosi e limosi")[calc_soil_group_and_id_rag(s9$clay, s9$sand)$id_rag]
SL <- grep("slurry", organic_fertilizers.table$fertilizer, ignore.case = TRUE, value = TRUE)
cat("slurry matrices:", paste(SL, collapse = " | "), "\n")
for (lv in c("bassa", "media", "alta")) {
  p <- plan_distribution(sg, n_balance = N9, organic_rows = list(list(fertilizer = SL[grep("[Dd]airy", SL)[1]],
        quantity_t_ha = 30, year = 2025, modality_epoch = 1, level = lv)))
  cat(sprintf("%s: N delivered %.0f, useful %.0f (%.0f%%), mineral N to add %.0f\n", lv, p$rows$N_kg[1],
              p$totals[["N_useful"]], p$rows$efficiency_pct[1], max(0, N9 - p$totals[["N_useful"]])))
}
cat("Olsen P class:", as.character(classify_P_olsen(s9$olsen_value, unit = "P")$rating),
    "| K class:", as.character(classify_K(s9$k_value, unit = "K", soil_group = calc_soil_group_and_id_rag(s9$clay, s9$sand)$soil.group)$rating), "\n")
