# Apply the agrinutri balance to every plot of a farm

Reads a vector layer (GeoJSON, Shapefile, GeoPackage, or an in-memory
`sf` object) in which each feature is an agronomic plot, runs
[`N_balance`](https://mcroci.github.io/agrinutri/reference/N_balance.md)
on every feature using the attributes as arguments, and returns an
enriched `sf` object with the field-scale target N\* (`N_target`, kg N
ha\\^{-1}\\), the crop- specific MAS cap, a compliance flag and the
total N (kg) required by each plot (`N_total_kg = N_target * area_ha`).
The enriched layer can be written back to disk as GeoJSON or any other
OGR format.

## Usage

``` r
farm_balance(
  x,
  p_balance = FALSE,
  k_balance = FALSE,
  output = NULL,
  quiet = TRUE
)
```

## Arguments

- x:

  Either a path to a file readable by
  [`st_read`](https://r-spatial.github.io/sf/reference/st_read.html)
  (GeoJSON, Shapefile, GeoPackage, ...) or a pre-loaded `sf` object.

- p_balance:

  Logical. If `TRUE` also run
  [`P_balance`](https://mcroci.github.io/agrinutri/reference/P_balance.md)
  per plot, using the columns `olsen_value` (ppm) and `olsen_unit`
  (default `"P2O5"`). Adds `P2O5_target` and `P2O5_total_kg`.

- k_balance:

  Logical. Same for
  [`K_balance`](https://mcroci.github.io/agrinutri/reference/K_balance.md),
  with columns `k_value` (ppm) and `k_unit` (default `"K2O"`).

- output:

  Optional path where to write the enriched layer (the extension
  determines the driver used by
  [`st_write`](https://r-spatial.github.io/sf/reference/st_write.html);
  `.geojson` is a common choice).

- quiet:

  Logical, passed to
  [`st_read`](https://r-spatial.github.io/sf/reference/st_read.html) and
  [`st_write`](https://r-spatial.github.io/sf/reference/st_write.html).

## Value

The enriched `sf` object. If `output` is given, the file is also written
to disk (existing files are overwritten).

## Expected attribute columns

Every feature must carry at least:

|  |  |  |
|----|----|----|
| **Column** | **Example** | **Notes** |
| `crop` | "Silage maize (class 700)" | DPI 2026 name |
| `expected_yield_tons_ha` | 60 | target yield |
| `ccp` | "Spring-summer crop 100-130 days" | climate period |
| `sand`, `clay` | 50, 35 | pct of texture |
| `Ntot`, `SOM`, `CN` | 1.2, 1.2, 9.5 | soil analysis |
| `oxygen_availability` | "Normal" / "Low" / "High" |  |
| `winter_rain`, `start_spring_rain` | 160, 40 | mm |
| `prev_crop` | "Winter cereals straw removal" |  |
| `source` | "Cattle slurry" or "None"/NA | organic source |
| `fertorg_frequency` | "every year" |  |
| `location` | "Plain adjacent to urbanized areas" |  |
| `forg_quantity` | 100 | organic dose this year (m\\^3\\/ha or t/ha, see [`N_balance`](https://mcroci.github.io/agrinutri/reference/N_balance.md)) |
| `organic_previous_year_N` | 50 | optional; kg N ha\\^{-1}\\ from organic applied last year (term `F`) |
| `area_ha` | 5.2 | used to derive `N_total_kg` |

## Output columns added to the layer

- `N_target`:

  Net mineral N to apply (kg N ha\\^{-1}\\).

- `MAS_cap`:

  Crop-specific maximum allowed dose.

- `MAS_ok`:

  Logical - `N_target <= MAS_cap`.

- `N_total_kg`:

  `N_target * area_ha` (kg N for the plot).

- `balance_error`:

  `NA` on success, error message otherwise (rows that fail are not
  dropped).

## See also

[`N_balance`](https://mcroci.github.io/agrinutri/reference/N_balance.md),
[`P_balance`](https://mcroci.github.io/agrinutri/reference/P_balance.md),
[`K_balance`](https://mcroci.github.io/agrinutri/reference/K_balance.md),
[`plan_distribution`](https://mcroci.github.io/agrinutri/reference/plan_distribution.md)

## Examples

``` r
if (requireNamespace("sf", quietly = TRUE)) {
  ex <- system.file("extdata/example_farm.geojson", package = "agrinutri")
  farm <- farm_balance(ex)
  print(farm[, c("plot_id", "crop", "area_ha", "N_target", "MAS_cap", "N_total_kg")])
  # Write the enriched layer for GIS use
  farm_balance(ex, output = file.path(tempdir(), "farm_with_Ntargets.geojson"))
}
#> Simple feature collection with 8 features and 6 fields
#> Geometry type: POLYGON
#> Dimension:     XY
#> Bounding box:  xmin: 9.7122 ymin: 45.048 xmax: 9.7257 ymax: 45.05645
#> Geodetic CRS:  WGS 84
#>   plot_id                           crop area_ha N_target MAS_cap N_total_kg
#> 1     P01       Silage maize (class 700)     5.2     26.1     280      135.7
#> 2     P02 Soft wheat FF - strong (grain)     3.4    190.2     190      646.7
#> 3     P03    Grain maize 500-700 (grain)     7.8     73.6     280      574.1
#> 4     P04                Soybean (grain)     2.1      0.0      30        0.0
#> 5     P05                        Alfalfa     4.5      0.0     170        0.0
#> 6     P06       Silage maize (class 500)     6.0     35.5     280      213.0
#> 7     P07            Durum wheat (grain)     3.7    137.6     190      509.1
#> 8     P08                 Barley (grain)     2.8     27.6     150       77.3
#>                         geometry
#> 1 POLYGON ((9.715 45.048, 9.7...
#> 2 POLYGON ((9.7187 45.048, 9....
#> 3 POLYGON ((9.7215 45.048, 9....
#> 4 POLYGON ((9.7125 45.051, 9....
#> 5 POLYGON ((9.7122 45.0535, 9...
#> 6 POLYGON ((9.7185 45.0512, 9...
#> 7 POLYGON ((9.7222 45.0512, 9...
#> 8 POLYGON ((9.7155 45.0542, 9...
#> Simple feature collection with 8 features and 24 fields
#> Geometry type: POLYGON
#> Dimension:     XY
#> Bounding box:  xmin: 9.7122 ymin: 45.048 xmax: 9.7257 ymax: 45.05645
#> Geodetic CRS:  WGS 84
#>   plot_id      plot_name area_ha                           crop
#> 1     P01   Campo Grande     5.2       Silage maize (class 700)
#> 2     P02   Poplar Strip     3.4 Soft wheat FF - strong (grain)
#> 3     P03    Lower Ditch     7.8    Grain maize 500-700 (grain)
#> 4     P04 Dovecote Field     2.1                Soybean (grain)
#> 5     P05     Old Meadow     4.5                        Alfalfa
#> 6     P06      Riverbank     6.0       Silage maize (class 500)
#> 7     P07       New Barn     3.7            Durum wheat (grain)
#> 8     P08  Woodlot Field     2.8                 Barley (grain)
#>   expected_yield_tons_ha                             ccp sand clay Ntot SOM
#> 1                   60.0 Spring-summer crop 100-130 days   50   35  1.2 1.2
#> 2                    7.5    Autumn-winter crop <150 days   38   42  1.4 1.5
#> 3                   11.0 Spring-summer crop 100-130 days   55   30  1.1 1.1
#> 4                    4.5 Spring-summer crop 100-130 days   60   22  1.0 1.0
#> 5                   12.0 Spring-summer crop 100-130 days   33   45  1.6 2.1
#> 6                   55.0 Spring-summer crop 100-130 days   48   34  1.2 1.3
#> 7                    6.5    Autumn-winter crop <150 days   58   27  1.0 0.9
#> 8                    5.2    Autumn-winter crop <150 days   42   36  1.3 1.4
#>     CN oxygen_availability winter_rain start_spring_rain
#> 1  9.5              Normal         160                40
#> 2  9.0              Normal         170                50
#> 3 10.1              Normal         155                38
#> 4 10.8              Normal         158                42
#> 5  8.8              Normal         172                50
#> 6  9.6                Slow         165                45
#> 7 10.5              Normal         152                38
#> 8  9.2              Normal         168                46
#>                    prev_crop        source fertorg_frequency
#> 1       Maize stalks removed Cattle slurry        every year
#> 2                    Soybean          None        occasional
#> 3                    Soybean Cattle slurry     every 2 years
#> 4        Maize stalks buried          None        occasional
#> 5 Alfalfa in good conditions          None        every year
#> 6        Maize stalks buried Cattle slurry        every year
#> 7                 Sugar beet          None        occasional
#> 8        Maize stalks buried Cattle slurry     every 2 years
#>                            location forg_quantity
#> 1 Plain adjacent to urbanized areas           100
#> 2 Plain adjacent to urbanized areas             0
#> 3 Plain adjacent to urbanized areas            60
#> 4 Plain adjacent to urbanized areas             0
#> 5 Plain adjacent to urbanized areas             0
#> 6 Plain adjacent to urbanized areas            90
#> 7                    Isolated plain             0
#> 8                    Isolated plain            45
#>                         geometry N_target MAS_cap MAS_ok N_total_kg
#> 1 POLYGON ((9.715 45.048, 9.7...     26.1     280   TRUE      135.7
#> 2 POLYGON ((9.7187 45.048, 9....    190.2     190  FALSE      646.7
#> 3 POLYGON ((9.7215 45.048, 9....     73.6     280   TRUE      574.1
#> 4 POLYGON ((9.7125 45.051, 9....      0.0      30   TRUE        0.0
#> 5 POLYGON ((9.7122 45.0535, 9...      0.0     170   TRUE        0.0
#> 6 POLYGON ((9.7185 45.0512, 9...     35.5     280   TRUE      213.0
#> 7 POLYGON ((9.7222 45.0512, 9...    137.6     190   TRUE      509.1
#> 8 POLYGON ((9.7155 45.0542, 9...     27.6     150   TRUE       77.3
#>   balance_error
#> 1          <NA>
#> 2          <NA>
#> 3          <NA>
#> 4          <NA>
#> 5          <NA>
#> 6          <NA>
#> 7          <NA>
#> 8          <NA>
```
