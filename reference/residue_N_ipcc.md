# N returned to the soil with crop residues (IPCC 2019)

Above- and below-ground residue N of the current crop, IPCC 2019 Eq.
11.6 without burning, from the factors of
[ipcc_residues.table](https://mcroci.github.io/agrinutri/reference/ipcc_residues.table.md).

## Usage

``` r
residue_N_ipcc(
  yield_fresh,
  residue_class = "generic",
  frac_removed = 0,
  dry_fraction = NA_real_
)
```

## Arguments

- yield_fresh:

  Yield as harvested, t/ha.

- residue_class:

  A `residue_class` of
  [ipcc_residues.table](https://mcroci.github.io/agrinutri/reference/ipcc_residues.table.md),
  e.g. `"maize"`, `"winter_wheat"`, `"soybean"`, or `"generic"`.

- frac_removed:

  Share of above-ground residues removed from the field.

- dry_fraction:

  Dry matter of the harvested product; `NA` uses the table.

## Value

kg N/ha.

## Examples

``` r
residue_N_ipcc(12, "maize")                         # stalks left in the field
#> [1] 94.7952
residue_N_ipcc(6, "winter_wheat", frac_removed = 1)  # straw baled
#> [1] 25.42374
```
