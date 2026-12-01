#' Greenhouse gas and ammonia footprint of a nitrogen plan
#'
#' Turns the nitrogen of a fertilisation plan into emissions per hectare and per
#' tonne of product, with the Tier 1 methods of the national inventories: direct
#' and indirect N2O from mineral fertilisers, organic inputs and crop residues,
#' CO2 from urea hydrolysis, the production of the mineral fertiliser and,
#' optionally, NH3 volatilisation per fertiliser type. Every argument is
#' vectorised, so the columns of [farm_balance()] or the cells of a prescription
#' can be passed directly.
#'
#' The factors are read from [ghg_factors.table], [ghg_fertilizers.table] and
#' [nh3_emep.table], which [agrinutri_tables()] can replace like any other table.
#' Because the methods are linear in N, moving nitrogen between the cells of a
#' field at a constant mean (as the variable-rate functions do) does not change
#' the field total: the footprint responds to the dose and to the fertiliser, not
#' to its distribution.
#'
#' @param mineral_N Mineral N applied, kg N/ha (for example the output of
#'   [calculate_N_fertilization()]).
#' @param fertilizer Mineral fertiliser, a `fertilizer` of [ghg_fertilizers.table]
#'   (`"urea"`, `"AN"`, `"CAN"`, `"UAN"`, or a row added by the user).
#' @param organic_N Total N applied with manure, slurry, digestate or compost,
#'   kg N/ha. Use the N delivered (column `N_kg` of the organic `rows` of
#'   [plan_distribution()]), not the efficiency-weighted `N_useful`: the IPCC
#'   factors refer to the N applied.
#' @param residue_N N returned to the soil with the residues of the current crop,
#'   kg N/ha, for example from [residue_N_ipcc()]. This is not the term E of the
#'   balance, which credits the residues of the previous crop.
#' @param yield Yield, t/ha, for the footprint per tonne (optional).
#' @param method N2O method: `"ipcc2019_disaggregated"` (default; by climate and
#'   form of N), `"ipcc2019_aggregated"`, `"ipcc2006"` or `"ispra_nid2026"`
#'   (national means of the Italian inventory).
#' @param climate IPCC 2019 climate class, `"wet"` or `"dry"`, required by the
#'   disaggregated method: in temperate zones `"wet"` only where annual rainfall
#'   exceeds potential evapotranspiration (see [ipcc_climate()]). For mineral N
#'   the direct factor is 0.016 in wet and 0.005 in dry climates.
#' @param irrigated,drip In a dry climate, leaching is counted only under
#'   irrigation other than drip.
#' @param leaching `TRUE`/`FALSE` forces the leaching pathway; `NA` follows the
#'   IPCC rule: leaching is counted in wet climates and, in dry climates, only
#'   under irrigation other than drip. With the IPCC 2006 and aggregated 2019
#'   methods and no `climate`, it is always counted; the `ispra_nid2026`
#'   fraction is already a national mean that includes the dry areas.
#' @param volatilization `"method"` uses the volatilised fraction of the N2O
#'   method; `"emep2023"` uses the NH3 factor of each fertiliser type and soil pH
#'   (EMEP/EEA 2023, surface broadcast) and also returns kg NH3/ha.
#' @param soil_pH Soil pH, used by `"emep2023"` (high-pH factors above 7). `NA`
#'   is taken as pH 7 or below, with a warning.
#' @param include_NOx With `"emep2023"`, add the NO loss to the volatilised N
#'   (the IPCC fraction covers NH3 and NOx).
#' @param region Region where the mineral fertiliser was produced, a column of
#'   [ghg_fertilizers.table] (default `"EU"`).
#' @param gwp Global warming potentials: `"AR6"` (default), `"AR5"` or `"AR4"`.
#'
#' @return A data frame with one row per input: N2O in kg/ha by pathway
#'   (`N2O_direct`, `N2O_volatilisation`, `N2O_leaching`), `NH3` (kg/ha, only
#'   with `"emep2023"`), `CO2_urea` (kg/ha), and in kg CO2e/ha `CO2e_production`,
#'   `CO2e_N2O` and `CO2e_total`, plus `CO2e_per_t` when `yield` is given.
#'   Production is counted for the mineral N fertiliser only; soil carbon,
#'   machinery and the other farm inputs are not included.
#' @references
#' IPCC (2019) 2019 Refinement to the 2006 IPCC Guidelines for National
#' Greenhouse Gas Inventories, Vol. 4, Ch. 11.
#' EEA (2023) EMEP/EEA air pollutant emission inventory guidebook 2023, ch. 3.D.
#' Hoxha A., Christensen B. (2018) The carbon footprint of fertiliser production:
#' regional reference values. International Fertiliser Society, Proceedings 805.
#' @export
#' @examples
#' # Balance dose of maize as urea or as calcium ammonium nitrate, dry climate
#' N_footprint(175, fertilizer = c("urea", "CAN"), organic_N = 0,
#'             residue_N = residue_N_ipcc(12, "maize"), yield = 12, climate = "dry")
#' # Ammonia with the EMEP/EEA factors on a calcareous soil
#' N_footprint(175, "urea", climate = "dry", volatilization = "emep2023", soil_pH = 8)$NH3
N_footprint <- function(mineral_N, fertilizer = "urea", organic_N = 0, residue_N = 0,
                        yield = NA_real_, method = "ipcc2019_disaggregated",
                        climate = NULL, irrigated = FALSE, drip = FALSE, leaching = NA,
                        volatilization = c("method", "emep2023"), soil_pH = NA_real_,
                        include_NOx = TRUE, region = "EU", gwp = "AR6") {
  volatilization <- match.arg(volatilization)
  fac <- agrinutri_data_get("ghg_factors.table")
  fer <- agrinutri_data_get("ghg_fertilizers.table")
  methods <- c("ipcc2006", "ipcc2019_aggregated", "ipcc2019_disaggregated", "ispra_nid2026")
  if (!method %in% methods)
    stop(sprintf("`method` must be one of: %s.", paste(methods, collapse = ", ")), call. = FALSE)
  disagg <- method == "ipcc2019_disaggregated"
  if (disagg && is.null(climate))
    stop("The disaggregated IPCC 2019 method needs `climate` (\"wet\" or \"dry\"); ",
         "see ipcc_climate().", call. = FALSE)
  if (is.null(climate)) climate <- NA_character_
  if ((disagg && !all(climate %in% c("wet", "dry"))) ||
      !all(climate %in% c("wet", "dry", NA)))
    stop("`climate` must be \"wet\" or \"dry\".", call. = FALSE)
  if (!region %in% names(fer))
    stop(sprintf("`region` must be a column of ghg_fertilizers.table: %s.",
                 paste(setdiff(names(fer), c("fertilizer", "n_content", "n_form",
                                             "urea_fraction", "emep_class")), collapse = ", ")),
         call. = FALSE)

  n <- max(lengths(list(mineral_N, fertilizer, organic_N, residue_N, yield, climate,
                        irrigated, drip, leaching, soil_pH)))
  r <- function(x) rep_len(x, n)
  minN <- r(mineral_N); orgN <- r(organic_N); resN <- r(residue_N); yld <- r(yield)
  clim <- r(climate); irr <- r(irrigated); drp <- r(drip); lch <- r(leaching)
  fert <- r(fertilizer); ph <- r(soil_pH)

  i <- match(fert, fer$fertilizer)
  if (anyNA(i))
    stop(sprintf("Unknown fertiliser: %s. Use one of %s, or add a row with agrinutri_tables(ghg_fertilizers.table = ...).",
                 paste(unique(fert[is.na(i)]), collapse = ", "),
                 paste(fer$fertilizer, collapse = ", ")), call. = FALSE)
  f <- fer[i, , drop = FALSE]

  par <- function(p, cond = "any") {
    v <- fac$value[match(paste(method, p, cond), paste(fac$method, fac$parameter, fac$condition))]
    if (anyNA(v)) stop(sprintf("Factor %s (%s) of method %s not found in ghg_factors.table.",
                               p, cond[is.na(v)][1], method), call. = FALSE)
    v
  }
  const <- function(m, p) fac$value[fac$method == m & fac$parameter == p][1]

  if (disagg) {
    ef1_syn <- ifelse(clim == "dry", par("EF1", "dry"), par("EF1", "wet_synthetic"))
    ef1_oth <- ifelse(clim == "dry", par("EF1", "dry"), par("EF1", "wet_other"))
    ef4     <- par("EF4", clim)
    frac_f  <- par("FracGASF", f$n_form)
    lch     <- ifelse(is.na(lch), clim == "wet" | (irr & !drp), lch)
  } else if (method == "ispra_nid2026") {
    ef1_syn <- par("EF1", "synthetic"); ef1_oth <- par("EF1", "other")
    ef4 <- par("EF4"); frac_f <- rep_len(par("FracGASF"), n)
    lch <- ifelse(is.na(lch), TRUE, lch)
  } else {
    ef1_syn <- ef1_oth <- par("EF1"); ef4 <- par("EF4"); frac_f <- rep_len(par("FracGASF"), n)
    lch <- ifelse(is.na(lch), is.na(clim) | clim == "wet" | (irr & !drp), lch)
  }

  nh3 <- rep(NA_real_, n)
  if (volatilization == "emep2023") {
    em <- agrinutri_data_get("nh3_emep.table")
    j <- match(f$emep_class, em$emep_class)
    if (anyNA(j)) stop("A fertiliser has an `emep_class` missing from nh3_emep.table.", call. = FALSE)
    if (anyNA(ph)) warning("`soil_pH` missing: NH3 factors for pH 7 or below used.", call. = FALSE)
    g <- ifelse(!is.na(ph) & ph > 7, em$high_pH[j], em$normal_pH[j]) / 1000   # kg NH3 / kg N
    nh3 <- minN * g
    frac_f <- g * 14 / 17 + if (include_NOx) const("emep2023", "NO_per_N") * 14 / 46 else 0
  }

  direct <- minN * ef1_syn + (orgN + resN) * ef1_oth
  vol    <- (minN * frac_f + orgN * par("FracGASM")) * ef4          # residues do not volatilise
  leach  <- ifelse(lch, (minN + orgN + resN) * par("FracLEACH") * par("EF5"), 0)
  k <- 44 / 28
  product <- minN / f$n_content
  ef_prod <- f[[region]]
  if (any(is.na(ef_prod) & !is.na(product) & product > 0))
    warning("Production of some fertilisers not counted: no factor for region ", region, ".",
            call. = FALSE)
  prod_co2e <- ifelse(is.na(ef_prod), 0, product * ef_prod)
  co2_urea <- product * f$urea_fraction * const("co2", "urea_C") * 44 / 12
  gw <- fac$value[fac$method == gwp & fac$parameter == "GWP_N2O"]
  if (length(gw) != 1) stop("`gwp` must be \"AR4\", \"AR5\" or \"AR6\".", call. = FALSE)

  out <- data.frame(N2O_direct = direct * k, N2O_volatilisation = vol * k,
                    N2O_leaching = leach * k, NH3 = nh3, CO2_urea = co2_urea,
                    CO2e_production = prod_co2e)
  out$CO2e_N2O   <- (out$N2O_direct + out$N2O_volatilisation + out$N2O_leaching) * gw
  out$CO2e_total <- out$CO2e_N2O + out$CO2_urea + out$CO2e_production
  out$CO2e_per_t <- out$CO2e_total / yld
  out
}

#' N returned to the soil with crop residues (IPCC 2019)
#'
#' Above- and below-ground residue N of the current crop, IPCC 2019 Eq. 11.6
#' without burning, from the factors of [ipcc_residues.table].
#'
#' @param yield_fresh Yield as harvested, t/ha.
#' @param residue_class A `residue_class` of [ipcc_residues.table], e.g.
#'   `"maize"`, `"winter_wheat"`, `"soybean"`, or `"generic"`.
#' @param frac_removed Share of above-ground residues removed from the field.
#' @param dry_fraction Dry matter of the harvested product; `NA` uses the table.
#' @return kg N/ha.
#' @export
#' @examples
#' residue_N_ipcc(12, "maize")                         # stalks left in the field
#' residue_N_ipcc(6, "winter_wheat", frac_removed = 1)  # straw baled
residue_N_ipcc <- function(yield_fresh, residue_class = "generic", frac_removed = 0,
                           dry_fraction = NA_real_) {
  t <- agrinutri_data_get("ipcc_residues.table")
  i <- match(residue_class, t$residue_class)
  if (anyNA(i)) stop(sprintf("`residue_class` must be one of: %s.",
                             paste(t$residue_class, collapse = ", ")), call. = FALSE)
  t <- t[i, , drop = FALSE]
  crop_dm <- yield_fresh * 1000 * ifelse(is.na(dry_fraction), t$DRY, dry_fraction)
  ag <- crop_dm * t$R_AG
  bg <- (crop_dm + ag) * t$RS
  ag * t$N_AG * (1 - frac_removed) + bg * t$N_BG
}

#' IPCC 2019 climate class
#'
#' Temperate and boreal zones are `"wet"` where annual rainfall exceeds annual
#' potential evapotranspiration, tropical zones where rainfall exceeds 1000 mm.
#'
#' @param annual_rain,annual_pet Annual rainfall and potential
#'   evapotranspiration, mm.
#' @param tropical Tropical zone.
#' @return `"wet"` or `"dry"`.
#' @export
#' @examples
#' ipcc_climate(800, 950)   # much of the Po plain: dry
ipcc_climate <- function(annual_rain, annual_pet, tropical = FALSE) {
  ifelse(if (isTRUE(tropical)) annual_rain > 1000 else annual_rain > annual_pet, "wet", "dry")
}
