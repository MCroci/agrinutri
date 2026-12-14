# CERZOO example data for the vignettes and the SoftwareX article (Section 3.3-3.4).
# CERZOO is the experimental farm of the Universita Cattolica del Sacro Cuore (Piacenza); its
# field boundaries and yield maps are published with the farm's permission.
# Run from the package root (maintainer only: reads the farm's yield maps, the regional soil
# maps and the ERA5 archive of Open-Meteo). Writes to inst/extdata/:
#   cerzoo_farm.geojson     the eight fields (F01-F10, no F07-F08) with crops 2023-2025, the
#                           measured silage-maize yields, field-mean soil and the farm_balance()
#                           inputs of the 2025 summer crop
#   cerzoo_f09_rotation.csv balance inputs of field F09, crop by crop, 2023-2025
#   rer_soil_cerzoo.tif     regional soil maps 0-30 cm, 100 m, around the farm
#   sentinel-2/S2_cerzoo_F02_20250729.tif  Sentinel-2 L2A over F02 (reflectance x 10000)
# Soil texture, organic matter and C/N are the farm's field means (inst/extdata/cerzoo_field.geojson);
# Olsen P, exchangeable K are field means of the regional maps. The farm keeps no fertilisation
# register for these years: the doses are computed before any organic fertiliser (forg_quantity = 0,
# no previous-year organic N); the slurry source of cerzoo_field.geojson is kept as an attribute.
suppressMessages({ library(sf); library(terra) })
pkgload::load_all(".", quiet = TRUE)
sf_use_s2(FALSE)
X <- "inst/extdata"
LILAS <- Sys.getenv("CERZOO_RAW", "C:/Users/michele.croci/Desktop/LILAS/all_dataset/shp/1_AAA_CERZOO")
SOIL <- Sys.getenv("RER_SOIL", file.path("C:/Users/michele.croci/OneDrive - Università Cattolica del Sacro Cuore",
                   "rds/research/8. db-and-layer-soil-meteo-limits/soil-properties/rer"))
MD <- file.path(LILAS, "Mappe di resa")

fld <- st_transform(st_read(file.path(X, "cerzoo_field.geojson"), quiet = TRUE), 32632)
fld$plot <- sprintf("F%02d", fld$id)

# ---- measured silage-maize yields (t/ha fresh matter), field medians of the yield-monitor points ----
in_field <- function(x) { x <- st_transform(x, 32632); i <- st_intersects(st_buffer(fld, -10), x)
  setNames(lapply(i, function(k) x[k, ]), fld$plot) }
med <- function(pts, col, scale = 1) vapply(in_field(pts), function(p) {
  v <- as.numeric(st_drop_geometry(p)[[col]]) / scale; v <- v[is.finite(v) & v > 0]
  if (length(v) < 30) NA_real_ else stats::median(v) }, numeric(1))
pts <- function(pattern) do.call(rbind, lapply(list.files(MD, pattern, full.names = TRUE), function(f) {
  x <- st_transform(st_read(f, quiet = TRUE), 32632); x$y <- as.numeric(x$vrYieldWet); x[, "y"] }))
y2023 <- med(pts("^Mapp[ae]_resa_Mais_[12]_racc.*2023.*\\.gpkg$"), "y", 1e5)   # 1st crop (F01, F09, F10) and 2nd crop (F02, F04, F05)
tmp <- file.path(tempdir(), "rese2024"); unzip(file.path(MD, "RESE_MAIS_2024.zip"), exdir = tmp)
z24 <- do.call(rbind, lapply(list.files(tmp, "\\.shp$", recursive = TRUE, full.names = TRUE),
                             function(f) st_transform(st_read(f, quiet = TRUE)[, "f_yield"], 32632)))
y2024 <- vapply(fld$plot, function(p) {          # yield zones: area-weighted mean inside the field
  z <- suppressWarnings(st_intersection(z24, st_buffer(fld[fld$plot == p, ], -10)))
  if (!nrow(z)) NA_real_ else stats::weighted.mean(z$f_yield, as.numeric(st_area(z))) }, numeric(1))
tmp25 <- file.path(tempdir(), "fv2025"); unzip(file.path(MD, "Default Client_Default Farm.zip"), exdir = tmp25)
p25 <- do.call(rbind, lapply(list.files(tmp25, "Silage Corn.*\\.shp$", recursive = TRUE, full.names = TRUE),
                             function(f) st_transform(st_read(f, quiet = TRUE)[, "Yld_Mass_W"], 32632)))
y2025 <- med(p25, "Yld_Mass_W")
y2023["F03"] <- NA        # F03 in 2023: an experiment of another project, not used here
Y <- data.frame(plot = fld$plot, y2023 = round(y2023, 1), y2024 = round(y2024, 1), y2025 = round(y2025, 1))
print(Y)

# ---- crops (confirmed with the farm) ---------------------------------------------------------
# 2023: F01, F09, F10 silage maize (1st crop); F02-F05 barley silage, then silage maize (2nd crop)
# 2024: F01, F09, F10 barley silage, then silage maize (2nd crop); F02-F05 silage maize
# 2025: summer crop of cerzoo_field.geojson (F05 wheat)
M1 <- "Silage maize (class 700)"; M2 <- "Silage maize (class 500)"
fld$c2023 <- ifelse(fld$plot %in% c("F01", "F09", "F10"), "Silage maize", ifelse(fld$plot == "F06", NA, "Barley silage + silage maize"))
fld$c2024 <- ifelse(fld$plot %in% c("F01", "F09", "F10"), "Barley silage + silage maize", ifelse(fld$plot == "F06", NA, "Silage maize"))
fld$c2025 <- c("silage maize" = "Silage maize", "silage maize 2°" = "Silage maize (2nd crop)", "wheat" = "Soft wheat")[fld$X2025_crops]

# ---- regional soil maps: Olsen P and exchangeable K, field means --------------------------------
rs <- c(rast(file.path(SOIL, "ARGILLA_0_30.tif")), rast(file.path(SOIL, "SABBIA_0_30.tif")),
        rast(file.path(SOIL, "CORG_0_30.tif")), rast(file.path(SOIL, "npk_0_30/Azoto_N_totale/N_0_30.tif")),
        rast(file.path(SOIL, "npk_0_30/Fosforo_P_assimilabile/P_0_30.tif")),
        rast(file.path(SOIL, "npk_0_30/Potassio_K_scambiabile/K_0_30.tif")))
names(rs) <- c("clay", "sand", "corg", "ntot", "olsen_p", "k_exch")
bb <- ext(vect(st_transform(fld, crs(rs)))) + 1500
rs <- classify(crop(rs, bb, snap = "out"), cbind(-Inf, 0, NA))
writeRaster(round(rs, 2), file.path(X, "rer_soil_cerzoo.tif"), overwrite = TRUE, datatype = "FLT4S",
            gdal = c("COMPRESS=DEFLATE", "PREDICTOR=3"))
ex <- terra::extract(rs[[c("olsen_p", "k_exch")]], vect(st_transform(fld, crs(rs))), fun = mean, na.rm = TRUE, touches = TRUE)
fld$olsen_value <- round(ex$olsen_p, 1); fld$olsen_unit <- "P"; fld$k_value <- round(ex$k_exch, 1); fld$k_unit <- "K"

# ---- ERA5 rainfall (Open-Meteo archive): October-January and February before each crop year ----
ctr <- st_coordinates(st_centroid(st_union(st_transform(fld, 4326))))
u <- sprintf(paste0("https://archive-api.open-meteo.com/v1/archive?latitude=%.4f&longitude=%.4f",
                    "&start_date=2022-10-01&end_date=2025-02-28&daily=precipitation_sum&timezone=Europe%%2FRome"), ctr[2], ctr[1])
d <- jsonlite::fromJSON(u)$daily; dt <- as.Date(d$time); m <- as.integer(format(dt, "%m")); y <- as.integer(format(dt, "%Y"))
cy <- ifelse(m >= 10, y + 1, y)
rain <- data.frame(year = 2023:2025,
                   winter_rain = vapply(2023:2025, function(k) sum(d$precipitation_sum[cy == k & m %in% c(10:12, 1)]), 0),
                   start_spring_rain = vapply(2023:2025, function(k) sum(d$precipitation_sum[cy == k & m == 2]), 0))
print(rain)

# ---- farm layer: the 2025 summer crop of every field ------------------------------------------
# expected yield: the last measured yield of the same crop on the field, else the reference yield
ref <- function(cr) uptake_table$reference_yield[uptake_table$crop == cr][1]
c25 <- c("Silage maize" = M1, "Silage maize (2nd crop)" = M2, "Soft wheat" = "Soft wheat FP/FPS (grain)")
fld$crop <- unname(c25[fld$c2025])
fld$ccp <- c("Silage maize" = "Spring-summer crop 100-130 days", "Silage maize (2nd crop)" = "Spring-summer crop 70-100 days",
             "Soft wheat" = "Autumn-winter crop >150 days")[fld$c2025]
last <- ifelse(fld$c2025 == "Silage maize", Y$y2023[match(fld$plot, Y$plot)],          # 1st crop: 2023 (2024 was a 2nd crop)
        ifelse(fld$c2025 == "Silage maize (2nd crop)", Y$y2023[match(fld$plot, Y$plot)], NA))   # 2nd crop: 2023 (2024 was a 1st crop)
fld$expected_yield_tons_ha <- ifelse(is.na(last), vapply(fld$crop, ref, 0), last)
fld$prev_crop <- ifelse(fld$plot == "F06", "Alfalfa in good conditions",
                 ifelse(fld$c2025 == "Silage maize (2nd crop)", "Winter cereals straw removal", "Maize stalks removed"))
fld$Ntot <- round(fld$SOM / 1.724 * 10 / fld$CN, 3)            # g/kg, from organic C and C/N
fld$oxygen_availability <- "Normal"
r25 <- rain[rain$year == 2025, ]
fld$winter_rain <- round(r25$winter_rain, 1); fld$start_spring_rain <- round(r25$start_spring_rain, 1)
fld$fertorg_frequency <- "every year"
fld$forg_quantity <- 0      # no register: doses before any current-year organic fertiliser
fld$irrigated <- fld$c2025 != "Soft wheat"   # maize irrigated, wheat rainfed (for N_footprint())
fld <- merge(fld, Y, by = "plot")
fld$area_ha <- round(as.numeric(st_area(fld)) / 1e4, 3)
keep <- c("plot", "area_ha", "c2023", "c2024", "c2025", "y2023", "y2024", "y2025", "clay", "sand", "olsen_value",
          "olsen_unit", "k_value", "k_unit", "crop", "ccp", "expected_yield_tons_ha", "prev_crop", "Ntot", "SOM", "CN",
          "oxygen_availability", "winter_rain", "start_spring_rain", "source", "fertorg_frequency", "location", "forg_quantity", "irrigated")
farm <- fld[order(fld$plot), keep]
st_write(farm, file.path(X, "cerzoo_farm.geojson"), delete_dsn = TRUE, quiet = TRUE, layer_options = "COORDINATE_PRECISION=1")
print(st_drop_geometry(farm))

# ---- field F09 crop by crop, 2023-2025 --------------------------------------------------------
f9 <- Y[Y$plot == "F09", ]
rot <- data.frame(
  year = c(2023, 2024, 2024, 2025),
  crop_class = c("Silage maize", "Barley silage", "Silage maize (2nd crop)", "Silage maize"),
  crop = c(M1, "Barley silage", M2, M1),
  ccp = c("Spring-summer crop 100-130 days", "Autumn-winter crop >150 days", "Spring-summer crop 70-100 days", "Spring-summer crop 100-130 days"),
  prev_crop = c("Undefined", "Maize stalks removed", "Winter cereals straw removal", "Maize stalks removed"),
  expected_yield_tons_ha = c(ref(M1), ref("Barley silage"), ref(M2), f9$y2023),   # 2025: the 2023 maize of F09
  measured_yield_tons_ha = c(f9$y2023, NA, f9$y2024, f9$y2025),
  winter_rain = round(rain$winter_rain[c(1, 2, 2, 3)], 1), start_spring_rain = round(rain$start_spring_rain[c(1, 2, 2, 3)], 1))
write.csv(rot, file.path(X, "cerzoo_f09_rotation.csv"), row.names = FALSE)
print(rot)
stopifnot(nrow(farm) == 8, all(is.finite(farm$olsen_value)), all(is.finite(farm$expected_yield_tons_ha)))

# ---- Sentinel-2 L2A scene of 29 July 2025 over field F02 (written by paper/softwarex/fig5_data.R) ----
s2 <- "paper/softwarex/data/rs_s2_20250729.tif"
if (file.exists(s2)) file.copy(s2, file.path(X, "sentinel-2/S2_cerzoo_F02_20250729.tif"), overwrite = TRUE)
