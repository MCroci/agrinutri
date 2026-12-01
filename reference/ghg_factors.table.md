# Emission factors of N_footprint()

N2O emission factors and volatilised and leached fractions of four Tier
1 methods, the GWP100 of N2O, the carbon content of urea and the
EMEP/EEA NO factor, in long format. Read by
[`N_footprint()`](https://mcroci.github.io/agrinutri/reference/N_footprint.md);
replace with
[`agrinutri_tables()`](https://mcroci.github.io/agrinutri/reference/agrinutri_tables.md).

## Usage

``` r
ghg_factors.table
```

## Format

A data frame with columns:

- method:

  `ipcc2006`, `ipcc2019_aggregated`, `ipcc2019_disaggregated`,
  `ispra_nid2026`; `AR4`/`AR5`/`AR6` for the GWP; `co2`, `emep2023`.

- parameter:

  `EF1` (direct N2O-N per N applied), `EF4` (N2O-N per N volatilised),
  `EF5` (N2O-N per N leached), `FracGASF`/`FracGASM` (fraction of
  mineral/organic N volatilised), `FracLEACH`, `GWP_N2O`, `urea_C` (t C
  per t urea), `NO_per_N` (kg NO2 per kg N).

- condition:

  Climate, input type or N form the value applies to, or `any`.

- value:

  The factor.

- source:

  Source document and table.

- checked:

  `TRUE` if the value was read on the source when the table was compiled
  (automatic extraction), `FALSE` if entered as a standard value; check
  both against the source before reporting results.

## Source

IPCC (2006, 2019), Vol. 4, Ch. 11; ISPRA (2026) National Inventory
Document, sect. 5.5; EMEP/EEA guidebook 2023, ch. 3.D; IPCC AR4-AR6.

## Details

The `ispra_nid2026` values are national means of the Italian inventory
(2024 fractions); `EF1` for mineral N and `EF4` are the upper end of the
range given for the series. The inventory's FracGASM is a share of the N
excreted by livestock rather than of the N applied, so this method uses
the IPCC 2019 default (0.21) for organic N applied.
