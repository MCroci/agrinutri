# Find and download Sentinel-2 scenes over a field

`s2_scenes()` lists the Sentinel-2 Level-2A scenes that cover a field in
a period, with the share of the field free of clouds and shadows (scene
classification layer) and the median NDVI of the field, so that the
right date can be chosen (for example a clear scene in the top-dressing
window). `s2_download()` writes one scene, cut to the field, as the
10-band GeoTIFF that
[`estimate_biophysical()`](https://mcroci.github.io/agrinutri/reference/estimate_biophysical.md)
and
[`compute_vi()`](https://mcroci.github.io/agrinutri/reference/compute_vi.md)
read.

## Usage

``` r
s2_scenes(field, from, to, max_cloud = 60)

s2_download(field, date = NULL, id = NULL, dest, buffer = 30)
```

## Arguments

- field:

  The field: an `sf`/`sfc` polygon or a
  [`terra::SpatVector`](https://rspatial.github.io/terra/reference/SpatVector-class.html).

- from, to:

  Start and end dates of the search (`Date` or `"YYYY-MM-DD"`).

- max_cloud:

  Skip scenes whose tile cloud cover (percent) is above this value.
  Default 60.

- date:

  Date of the scene to download. When several scenes share the date
  (overlapping orbits or tiles), the one with the clearest field is
  taken. Ignored when `id` is given.

- id:

  Identifier of the scene (column `id` of `s2_scenes()`).

- dest:

  Path of the GeoTIFF to write.

- buffer:

  Margin around the field, in metres. Default 30.

## Value

`s2_scenes()`: a data frame with one row per scene, sorted by date:
`date`, `id`, `tile_cloud` (percent), `field_clear` (percent of the
field in classes 4-5) and `ndvi` (median NDVI of the clear part of the
field).

`s2_download()`: the path `dest`, invisibly.

## Details

The scenes come from the public Microsoft Planetary Computer catalogue
(STAC API, anonymous access); only the window around the field is read.
The 20 m bands are resampled to the 10 m grid (nearest neighbour), the
+1000 offset of processing baseline 04.00 and later is removed, and
pixels outside the scene classes vegetation and bare soil (SCL 4 and 5)
are set to missing. Both functions need an internet connection and the
`jsonlite` package.

## See also

[`estimate_biophysical()`](https://mcroci.github.io/agrinutri/reference/estimate_biophysical.md),
[`compute_NNI_from_S2()`](https://mcroci.github.io/agrinutri/reference/compute_NNI_from_S2.md),
[`build_strip_prescription()`](https://mcroci.github.io/agrinutri/reference/build_strip_prescription.md)

## Examples

``` r
# \donttest{
# Needs internet access to the Microsoft Planetary Computer catalogue
if (requireNamespace("sf", quietly = TRUE) && requireNamespace("curl", quietly = TRUE) &&
    curl::has_internet()) {
  farm <- sf::st_read(system.file("extdata/piacenza_farm.geojson",
                                 package = "agrinutri"), quiet = TRUE)
  p01  <- farm[farm$plot == "P01", ]
  sc   <- s2_scenes(p01, "2024-06-15", "2024-08-15")
  sc[sc$field_clear > 95, ]
  f <- s2_download(p01, date = "2024-07-21", dest = tempfile(fileext = ".tif"))
}
#> Warning: cannot open URL 'https://planetarycomputer.microsoft.com/api/sas/v1/token/sentinel-2-l2a': HTTP status was '502 Bad Gateway'
#> Error in open.connection(con, "rb"): cannot open the connection to 'https://planetarycomputer.microsoft.com/api/sas/v1/token/sentinel-2-l2a'
# }
```
