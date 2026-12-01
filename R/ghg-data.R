#' Emission factors of N_footprint()
#'
#' N2O emission factors and volatilised and leached fractions of four Tier 1
#' methods, the GWP100 of N2O, the carbon content of urea and the EMEP/EEA NO
#' factor, in long format. Read by [N_footprint()]; replace with
#' [agrinutri_tables()].
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{method}{`ipcc2006`, `ipcc2019_aggregated`, `ipcc2019_disaggregated`,
#'     `ispra_nid2026`; `AR4`/`AR5`/`AR6` for the GWP; `co2`, `emep2023`.}
#'   \item{parameter}{`EF1` (direct N2O-N per N applied), `EF4` (N2O-N per N
#'     volatilised), `EF5` (N2O-N per N leached), `FracGASF`/`FracGASM`
#'     (fraction of mineral/organic N volatilised), `FracLEACH`, `GWP_N2O`,
#'     `urea_C` (t C per t urea), `NO_per_N` (kg NO2 per kg N).}
#'   \item{condition}{Climate, input type or N form the value applies to, or `any`.}
#'   \item{value}{The factor.}
#'   \item{source}{Source document and table.}
#'   \item{checked}{`TRUE` if the value was read on the source when the table
#'     was compiled (automatic extraction), `FALSE` if entered as a standard
#'     value; check both against the source before reporting results.}
#' }
#' @details The `ispra_nid2026` values are national means of the Italian
#'   inventory (2024 fractions); `EF1` for mineral N and `EF4` are the upper end
#'   of the range given for the series. The inventory's FracGASM is a share of
#'   the N excreted by livestock rather than of the N applied, so this method
#'   uses the IPCC 2019 default (0.21) for organic N applied.
#' @source IPCC (2006, 2019), Vol. 4, Ch. 11; ISPRA (2026) National Inventory
#'   Document, sect. 5.5; EMEP/EEA guidebook 2023, ch. 3.D; IPCC AR4-AR6.
"ghg_factors.table"

#' Mineral N fertilisers of N_footprint()
#'
#' N content, N form, urea share, EMEP/EEA class and production footprint of
#' urea, ammonium nitrate (AN), calcium ammonium nitrate (CAN) and urea
#' ammonium nitrate solution (UAN).
#'
#' @format A data frame with columns `fertilizer`, `n_content` (kg N per kg
#'   product), `n_form` (`urea`, `ammonium`, `nitrate`, `ammonium_nitrate`,
#'   `aggregated`), `urea_fraction` (kg urea per kg product, for the CO2 of
#'   hydrolysis), `emep_class` (row of [nh3_emep.table]) and one column per
#'   production region (`EU`, `North_America`, ..., `China_gas`) with kg CO2e
#'   per kg product, cradle-to-gate, without the CO2 captured in urea (counted in
#'   the field).
#' @source Hoxha A., Christensen B. (2018) The carbon footprint of fertiliser
#'   production: regional reference values. International Fertiliser Society,
#'   Proceedings 805.
"ghg_fertilizers.table"

#' Ammonia emission factors of mineral fertilisers
#'
#' Tier 2 NH3 emission factors by fertiliser type for surface broadcast, for
#' soils with pH up to 7 (`normal_pH`) and above 7 (`high_pH`), in g NH3 per kg
#' N applied. Incorporation and urease inhibitors are not represented.
#'
#' @format A data frame with columns `emep_class`, `normal_pH`, `high_pH`.
#' @source EEA (2023) EMEP/EEA air pollutant emission inventory guidebook 2023,
#'   ch. 3.D, Table 3-2.
"nh3_emep.table"

#' Crop residue factors (IPCC 2019)
#'
#' Factors of IPCC 2019 Eq. 11.6 for [residue_N_ipcc()].
#'
#' @format A data frame with columns `residue_class`, `N_AG` and `N_BG` (N
#'   content of above- and below-ground residues, kg N per kg dry matter),
#'   `R_AG` (above-ground residue per harvested dry matter), `RS` (root to shoot
#'   ratio) and `DRY` (dry matter fraction of the harvested product).
#' @source IPCC (2019) 2019 Refinement, Vol. 4, Ch. 11, Table 11.1A.
"ipcc_residues.table"
