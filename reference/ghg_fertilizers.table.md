# Mineral N fertilisers of N_footprint()

N content, N form, urea share, EMEP/EEA class and production footprint
of urea, ammonium nitrate (AN), calcium ammonium nitrate (CAN) and urea
ammonium nitrate solution (UAN).

## Usage

``` r
ghg_fertilizers.table
```

## Format

A data frame with columns `fertilizer`, `n_content` (kg N per kg
product), `n_form` (`urea`, `ammonium`, `nitrate`, `ammonium_nitrate`,
`aggregated`), `urea_fraction` (kg urea per kg product, for the CO2 of
hydrolysis), `emep_class` (row of
[nh3_emep.table](https://mcroci.github.io/agrinutri/reference/nh3_emep.table.md))
and one column per production region (`EU`, `North_America`, ...,
`China_gas`) with kg CO2e per kg product, cradle-to-gate, without the
CO2 captured in urea (counted in the field).

## Source

Hoxha A., Christensen B. (2018) The carbon footprint of fertiliser
production: regional reference values. International Fertiliser Society,
Proceedings 805.
