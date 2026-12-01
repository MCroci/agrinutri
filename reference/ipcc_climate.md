# IPCC 2019 climate class

Temperate and boreal zones are `"wet"` where annual rainfall exceeds
annual potential evapotranspiration, tropical zones where rainfall
exceeds 1000 mm.

## Usage

``` r
ipcc_climate(annual_rain, annual_pet, tropical = FALSE)
```

## Arguments

- annual_rain, annual_pet:

  Annual rainfall and potential evapotranspiration, mm.

- tropical:

  Tropical zone.

## Value

`"wet"` or `"dry"`.

## Examples

``` r
ipcc_climate(800, 950)   # much of the Po plain: dry
#> [1] "dry"
```
