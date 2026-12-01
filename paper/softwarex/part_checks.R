# Two numbers of the text that have no figure: (1) Section 4, the doses of plot P01 2019-2026 with the unit
# N uptake of uptake_table raised by 10 percent; (2) Section 3.4, the median NNI of P01 on the Sentinel-2
# scene of 19 July 2024 (another orbit, two days before the scene of Fig. 5).
# Run from the package root after part_rotation.R and fig5_data.R:  Rscript paper/softwarex/part_checks.R
pkgload::load_all(".", quiet = TRUE)
options(swx.nosave = TRUE)
rot <- function() { e <- new.env(); capture.output(source("paper/softwarex/part_rotation.R", local = e)); e$yr }
up <- uptake_table; up$N <- up$N * 1.1
old <- agrinutri_tables(uptake_table = up)
plus <- rot()
options(agrinutri.tables = old)
base <- rot()   # last, so that data/p01_years.csv written by part_rotation.R keeps the bundled tables
d <- data.frame(year = base$year, crop = base$crop, N = base$N, N_plus10 = plus$N, diff = plus$N - base$N)
print(d)
nz <- d$N > 0 & !is.na(d$N)
cat(sprintf("Uptake +10 percent: dose change %.0f to %.0f kg N/ha (crops with N > 0); legume dose %s\n",
            min(d$diff[nz]), max(d$diff[nz]), paste(d$N_plus10[!nz & !is.na(d$N)], collapse = ", ")))

field <- sf::st_read("paper/softwarex/data/rs_field.geojson", quiet = TRUE)
f <- s2_download(field, date = "2024-07-19", dest = file.path(tempdir(), "s2_20240719.tif"))
bio <- estimate_biophysical(f, output_dir = tempdir(), variables = c("LAI", "Cm", "CNC_Cprot", "FVC"))
nni <- compute_NNI_from_S2(bio$LAI, bio$Cm, bio$CNC_Cprot, cnc_layer = "CNC_Cprot", crop = "maize", fvc = bio$FVC)
fv <- terra::vect(sf::st_transform(field, terra::crs(nni$NNI)))
v <- terra::values(terra::mask(terra::crop(nni$NNI, fv), fv), na.rm = TRUE)
cat(sprintf("19 July 2024: %d pixels with a valid NNI, median NNI %.2f\n", length(v), median(v)))
