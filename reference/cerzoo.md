# CERZOO example datasets (real field, ready to test the functions)

agrinutri ships a small, real-world example from the CERZOO experimental
farm of the Universita Cattolica del Sacro Cuore (Po Valley, Piacenza,
Italy) so that users can run the full pipeline on actual data out of the
box. The files are stored under `inst/extdata` and accessed with
[`system.file()`](https://rdrr.io/r/base/system.file.html):

## Details

- `extdata/cerzoo_field.geojson`: field boundaries of the CERZOO farm
  with the agronomic attributes used by
  [`N_balance()`](https://mcroci.github.io/agrinutri/reference/N_balance.md)
  and
  [`farm_balance()`](https://mcroci.github.io/agrinutri/reference/farm_balance.md)
  (crop, expected yield, sand, clay, SOM, C/N, previous crop). Field
  `id = 3` is the case-study silage-maize plot (3.24 ha, 37 percent
  clay, 16.8 percent sand, 1.74 percent organic matter, C/N 8.84).

- `extdata/sentinel-2/S2_cerzoo_field3_20240813.tif`: Sentinel-2
  Level-2A surface-reflectance subset (10 bands, canonical order B02,
  B03, B04, B05, B06, B07, B08, B8A, B11, B12) cropped and masked to
  CERZOO Field 3 for the acquisition of 13 August 2024.

- `extdata/cerzoo_farm.geojson`: the eight fields (F01-F10, no F07-F08)
  with their crops 2023-2025, the silage-maize yields measured by the
  forage harvester's yield monitor (`y2023`-`y2025`, t/ha fresh matter),
  field-mean soil (texture, organic matter and C/N from the farm; Olsen
  P and exchangeable K as elements from the regional maps, for
  `p_balance` and `k_balance`) and the
  [`farm_balance()`](https://mcroci.github.io/agrinutri/reference/farm_balance.md)
  inputs of the 2025 crop. The expected yield is the last yield of the
  same crop measured on the field. No organic fertiliser is entered
  (`forg_quantity = 0`); `irrigated` is TRUE for the maize fields and
  FALSE for the wheat, for
  [`N_footprint()`](https://mcroci.github.io/agrinutri/reference/N_footprint.md).

- `extdata/cerzoo_f09_rotation.csv`: balance inputs of field F09 crop by
  crop, 2023-2025 (silage maize; barley silage and a second maize;
  silage maize), with ERA5 rainfall and the measured yields.

- `extdata/sentinel-2/S2_cerzoo_F02_20250729.tif`: Sentinel-2 L2A over
  field F02 (maize as a second crop) on 29 July 2025, same band order.

- `extdata/rer_soil_cerzoo.tif`: Emilia-Romagna regional soil maps 0-30
  cm (clay, sand, organic C, total N, Olsen P, exchangeable K), 100 m,
  around the farm.

The field boundaries and yields are published with the farm's
permission. The rasters store digital-number reflectance scaled by 10000
(use `scale_factor = 10000` in
[`compute_vi()`](https://mcroci.github.io/agrinutri/reference/compute_vi.md)).

## See also

[`compute_vi()`](https://mcroci.github.io/agrinutri/reference/compute_vi.md),
[`build_strip_prescription()`](https://mcroci.github.io/agrinutri/reference/build_strip_prescription.md),
[`spatial_N_balance()`](https://mcroci.github.io/agrinutri/reference/spatial_N_balance.md),
[`farm_balance()`](https://mcroci.github.io/agrinutri/reference/farm_balance.md)

## Examples

``` r
if (requireNamespace("sf", quietly = TRUE)) {
  field <- sf::st_read(system.file("extdata/cerzoo_field.geojson",
                                   package = "agrinutri"), quiet = TRUE)
  field3 <- field[field$id == 3, ]
  s2   <- terra::rast(system.file("extdata/sentinel-2/S2_cerzoo_field3_20240813.tif",
                                  package = "agrinutri"))
  ndvi <- compute_vi(s2, "NDVI", scale_factor = 10000)
  rx <- build_strip_prescription(
    field3, machine_width = 24, cell_length = 30,
    variability = "calibration", vi_raster = ndvi,
    vi_low = 0.35, vi_high = 0.80,
    n_target = 200, min_dose = 165, max_dose = 235)
}
```
