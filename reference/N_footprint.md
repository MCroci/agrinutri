# Greenhouse gas and ammonia footprint of a nitrogen plan

Turns the nitrogen of a fertilisation plan into emissions per hectare
and per tonne of product, with the Tier 1 methods of the national
inventories: direct and indirect N2O from mineral fertilisers, organic
inputs and crop residues, CO2 from urea hydrolysis, the production of
the mineral fertiliser and, optionally, NH3 volatilisation per
fertiliser type. Every argument is vectorised, so the columns of
[`farm_balance()`](https://mcroci.github.io/agrinutri/reference/farm_balance.md)
or the cells of a prescription can be passed directly.

## Usage

``` r
N_footprint(
  mineral_N,
  fertilizer = "urea",
  organic_N = 0,
  residue_N = 0,
  yield = NA_real_,
  method = "ipcc2019_disaggregated",
  climate = NULL,
  irrigated = FALSE,
  drip = FALSE,
  leaching = NA,
  volatilization = c("method", "emep2023"),
  soil_pH = NA_real_,
  include_NOx = TRUE,
  region = "EU",
  gwp = "AR6"
)
```

## Arguments

- mineral_N:

  Mineral N applied, kg N/ha (for example the output of
  [`calculate_N_fertilization()`](https://mcroci.github.io/agrinutri/reference/calculate_N_fertilization.md)).

- fertilizer:

  Mineral fertiliser, a `fertilizer` of
  [ghg_fertilizers.table](https://mcroci.github.io/agrinutri/reference/ghg_fertilizers.table.md)
  (`"urea"`, `"AN"`, `"CAN"`, `"UAN"`, or a row added by the user).

- organic_N:

  Total N applied with manure, slurry, digestate or compost, kg N/ha.
  Use the N delivered (column `N_kg` of the organic `rows` of
  [`plan_distribution()`](https://mcroci.github.io/agrinutri/reference/plan_distribution.md)),
  not the efficiency-weighted `N_useful`: the IPCC factors refer to the
  N applied.

- residue_N:

  N returned to the soil with the residues of the current crop, kg N/ha,
  for example from
  [`residue_N_ipcc()`](https://mcroci.github.io/agrinutri/reference/residue_N_ipcc.md).
  This is not the term E of the balance, which credits the residues of
  the previous crop.

- yield:

  Yield, t/ha, for the footprint per tonne (optional).

- method:

  N2O method: `"ipcc2019_disaggregated"` (default; by climate and form
  of N), `"ipcc2019_aggregated"`, `"ipcc2006"` or `"ispra_nid2026"`
  (national means of the Italian inventory).

- climate:

  IPCC 2019 climate class, `"wet"` or `"dry"`, required by the
  disaggregated method: in temperate zones `"wet"` only where annual
  rainfall exceeds potential evapotranspiration (see
  [`ipcc_climate()`](https://mcroci.github.io/agrinutri/reference/ipcc_climate.md)).
  For mineral N the direct factor is 0.016 in wet and 0.005 in dry
  climates.

- irrigated, drip:

  In a dry climate, leaching is counted only under irrigation other than
  drip.

- leaching:

  `TRUE`/`FALSE` forces the leaching pathway; `NA` follows the IPCC
  rule: leaching is counted in wet climates and, in dry climates, only
  under irrigation other than drip. With the IPCC 2006 and aggregated
  2019 methods and no `climate`, it is always counted; the
  `ispra_nid2026` fraction is already a national mean that includes the
  dry areas.

- volatilization:

  `"method"` uses the volatilised fraction of the N2O method;
  `"emep2023"` uses the NH3 factor of each fertiliser type and soil pH
  (EMEP/EEA 2023, surface broadcast) and also returns kg NH3/ha.

- soil_pH:

  Soil pH, used by `"emep2023"` (high-pH factors above 7). `NA` is taken
  as pH 7 or below, with a warning.

- include_NOx:

  With `"emep2023"`, add the NO loss to the volatilised N (the IPCC
  fraction covers NH3 and NOx).

- region:

  Region where the mineral fertiliser was produced, a column of
  [ghg_fertilizers.table](https://mcroci.github.io/agrinutri/reference/ghg_fertilizers.table.md)
  (default `"EU"`).

- gwp:

  Global warming potentials: `"AR6"` (default), `"AR5"` or `"AR4"`.

## Value

A data frame with one row per input: N2O in kg/ha by pathway
(`N2O_direct`, `N2O_volatilisation`, `N2O_leaching`), `NH3` (kg/ha, only
with `"emep2023"`), `CO2_urea` (kg/ha), and in kg CO2e/ha
`CO2e_production`, `CO2e_N2O` and `CO2e_total`, plus `CO2e_per_t` when
`yield` is given. Production is counted for the mineral N fertiliser
only; soil carbon, machinery and the other farm inputs are not included.

## Details

The factors are read from
[ghg_factors.table](https://mcroci.github.io/agrinutri/reference/ghg_factors.table.md),
[ghg_fertilizers.table](https://mcroci.github.io/agrinutri/reference/ghg_fertilizers.table.md)
and
[nh3_emep.table](https://mcroci.github.io/agrinutri/reference/nh3_emep.table.md),
which
[`agrinutri_tables()`](https://mcroci.github.io/agrinutri/reference/agrinutri_tables.md)
can replace like any other table. Because the methods are linear in N,
moving nitrogen between the cells of a field at a constant mean (as the
variable-rate functions do) does not change the field total: the
footprint responds to the dose and to the fertiliser, not to its
distribution.

## References

IPCC (2019) 2019 Refinement to the 2006 IPCC Guidelines for National
Greenhouse Gas Inventories, Vol. 4, Ch. 11. EEA (2023) EMEP/EEA air
pollutant emission inventory guidebook 2023, ch. 3.D. Hoxha A.,
Christensen B. (2018) The carbon footprint of fertiliser production:
regional reference values. International Fertiliser Society, Proceedings
805.

## Examples

``` r
# Balance dose of maize as urea or as calcium ammonium nitrate, dry climate
N_footprint(175, fertilizer = c("urea", "CAN"), organic_N = 0,
            residue_N = residue_N_ipcc(12, "maize"), yield = 12, climate = "dry")
#>   N2O_direct N2O_volatilisation N2O_leaching NH3 CO2_urea CO2e_production
#> 1   2.119819            0.20625            0  NA 278.9855        334.0217
#> 2   2.119819            0.06875            0  NA   0.0000        616.3889
#>   CO2e_N2O CO2e_total CO2e_per_t
#> 1 635.0170   1248.024   104.0020
#> 2 597.4795   1213.868   101.1557
# Ammonia with the EMEP/EEA factors on a calcareous soil
N_footprint(175, "urea", climate = "dry", volatilization = "emep2023", soil_pH = 8)$NH3
#> [1] 36.05
```
