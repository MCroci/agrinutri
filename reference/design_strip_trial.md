# Add an on-farm rate trial to a strip prescription

Turns some machine passes of a prescription built with
[`build_strip_prescription()`](https://mcroci.github.io/agrinutri/reference/build_strip_prescription.md)
into full-length trial strips, each applied at a fixed rate, so that the
recommended dose can be tested in the field with the same variable-rate
spreader and the same machine file. The trial is a randomised complete
block design: the passes long enough to be used are split into `n_rep`
blocks across the field, and in each block a run of adjacent passes
receives the treatments in random order.

## Usage

``` r
design_strip_trial(
  rx,
  rates,
  n_rep = 3,
  n_target = NULL,
  min_dose = NULL,
  max_dose = NULL,
  preserve_mean = TRUE,
  min_length = 0.6,
  edge_passes = 1,
  seed = NULL
)
```

## Arguments

- rx:

  An `sf` prescription from
  [`build_strip_prescription()`](https://mcroci.github.io/agrinutri/reference/build_strip_prescription.md),
  with the columns `pass`, `dose` and `area_ha`.

- rates:

  Numeric vector of trial rates (kg ha\\^{-1}\\), one per treatment,
  optionally named (e.g. `c(low = 120, balance = 175, high = 230)`). At
  least two.

- n_rep:

  Number of blocks (replicates). Default 3.

- n_target:

  Field mean to keep (kg ha\\^{-1}\\). `NULL` (default) uses the
  area-weighted mean of `rx`.

- min_dose, max_dose:

  Bounds of the cells outside the trial when the mean is preserved.
  Default 80 and 120 percent of `n_target`.

- preserve_mean:

  Logical. Rescale the cells outside the trial so that the field mean
  equals `n_target`. Default `TRUE`.

- min_length:

  Passes shorter than this fraction of the longest pass (by area) are
  not used for the trial. Default 0.6.

- edge_passes:

  Number of passes skipped on each side of the field (headlands).
  Default 1.

- seed:

  Optional integer for a reproducible randomisation.

## Value

`rx` with the trial doses and two new columns: `trial` (treatment name,
`NA` outside the trial) and `block` (replicate, `NA` outside the trial).
The attribute `"trial"` holds one row per trial strip (block, pass,
treatment, rate, area).

## Details

The cells outside the trial keep the pattern of the prescription. With
`preserve_mean = TRUE` their doses are rescaled (within `min_dose` and
`max_dose`) so that the area-weighted mean of the whole field, trial
included, stays at `n_target`: the experiment does not change the
nitrogen total of the plan.

## References

Jin H, Shuvo Bakar K, Henderson BL, Bramley RGV, Gobbett DL (2021). An
efficient geostatistical analysis tool for on-farm experiments targeted
at localised treatment. Biosystems Engineering 205, 121-136.
[doi:10.1016/j.biosystemseng.2021.02.009](https://doi.org/10.1016/j.biosystemseng.2021.02.009)

## See also

[`build_strip_prescription()`](https://mcroci.github.io/agrinutri/reference/build_strip_prescription.md),
[`export_prescription()`](https://mcroci.github.io/agrinutri/reference/export_prescription.md)

## Examples

``` r
farm  <- sf::st_read(system.file("extdata/piacenza_farm.geojson",
                                 package = "agrinutri"), quiet = TRUE)
rx <- build_strip_prescription(farm[farm$plot == "P01", ], machine_width = 24,
                               cell_length = 30, variability = "uniform",
                               n_target = 175)
ofe <- design_strip_trial(rx, rates = c(low = 125, balance = 175, high = 225),
                          n_rep = 3, seed = 1)
attr(ofe, "trial")
#>   block pass   trial rate   area_ha
#> 1     1    2    high  225 0.5092996
#> 2     1    3     low  125 0.6380035
#> 3     1    4 balance  175 0.6451028
#> 4     2    6    high  225 0.6547241
#> 5     2    7     low  125 0.6692480
#> 6     2    8 balance  175 0.6959954
#> 7     3   11    high  225 0.7514984
#> 8     3   12     low  125 0.7449033
#> 9     3   13 balance  175 0.7326519
weighted.mean(ofe$dose, ofe$area_ha)     # still 175
#> [1] 175.0131
```
