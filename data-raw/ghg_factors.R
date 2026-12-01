# ----------------------------------------------------------------------------
# data-raw/ghg_factors.R
#
# Builds the factor tables of N_footprint() (agrinutri >= 1.4.0), ported from
# the author's agrifoot 0.2.0 (agrifoot/data/factors.json). `checked` is TRUE
# where the value was read from the source when agrifoot was built (automatic
# extraction, to be re-read by hand before relying on it), FALSE where it was
# entered as a standard value and not re-read.
#
# Usage, from the package root:  source("data-raw/ghg_factors.R")
# ----------------------------------------------------------------------------
stopifnot(file.exists("DESCRIPTION"))

S19  <- "IPCC 2019 Refinement, Vol. 4, Ch. 11 (Tables 11.1, 11.3)"
S06  <- "IPCC 2006 Guidelines, Vol. 4, Ch. 11 (Tables 11.1, 11.3)"
SIS  <- "ISPRA 2026, National Inventory Document, sect. 5.5 (Tables 5.46, 5.48)"
SAR  <- "IPCC Assessment Reports, GWP100"
SEM  <- "EMEP/EEA guidebook 2023, ch. 3.D (Table 3-1)"

row <- function(method, parameter, condition, value, source, checked)
  data.frame(method = method, parameter = parameter, condition = condition,
             value = value, source = source, checked = checked)

ghg_factors.table <- rbind(
  row("ipcc2006", c("EF1", "EF4", "EF5", "FracGASF", "FracGASM", "FracLEACH"), "any",
      c(0.01, 0.01, 0.0075, 0.10, 0.20, 0.30), S06, FALSE),
  row("ipcc2019_aggregated", c("EF1", "EF4", "EF5", "FracGASF", "FracGASM", "FracLEACH"), "any",
      c(0.01, 0.01, 0.011, 0.11, 0.21, 0.24), S19, TRUE),
  row("ipcc2019_disaggregated", "EF1", c("wet_synthetic", "wet_other", "dry"),
      c(0.016, 0.006, 0.005), S19, TRUE),
  row("ipcc2019_disaggregated", "EF4", c("wet", "dry"), c(0.014, 0.005), S19, TRUE),
  row("ipcc2019_disaggregated", "FracGASF",
      c("urea", "ammonium", "nitrate", "ammonium_nitrate", "aggregated"),
      c(0.15, 0.08, 0.01, 0.05, 0.11), S19, TRUE),
  row("ipcc2019_disaggregated", c("EF5", "FracGASM", "FracLEACH"), "any",
      c(0.011, 0.21, 0.24), S19, TRUE),
  # National means of the Italian inventory (checked on the NID 2026, pp. 262-268):
  # EF1 synthetic and EF4 are the upper end of the series range; FracGASF and
  # FracLEACH are the 2024 values. The inventory's FracGASM (7.71 percent in 2024)
  # is a share of the N excreted by livestock, not of the N applied, so the IPCC
  # 2019 default for N applied is used instead.
  row("ispra_nid2026", "EF1", c("synthetic", "other"), c(0.00853, 0.00532), SIS, TRUE),
  row("ispra_nid2026", c("EF4", "EF5", "FracGASF", "FracLEACH"), "any",
      c(0.00789, 0.011, 0.1449, 0.227), SIS, TRUE),
  row("ispra_nid2026", "FracGASM", "any", 0.21, S19, TRUE),
  row(c("AR4", "AR5", "AR6"), "GWP_N2O", "any", c(298, 265, 273), SAR, FALSE),
  row("co2", "urea_C", "any", 0.20, "IPCC 2006 Guidelines, Vol. 4, Ch. 11, sect. 11.4", TRUE),
  row("emep2023", "NO_per_N", "any", 0.04, SEM, TRUE)
)

# Production in kg CO2e per kg of product, cradle-to-gate, without the CO2
# captured in urea (counted in the field as hydrolysis). Hoxha & Christensen
# (2018), IFS Proceedings 805 (Fertilizers Europe).
reg <- c("EU", "North_America", "Latin_America", "Africa", "Middle_East", "CIS",
         "SE_Asia", "South_Asia", "Oceania", "China_coal", "China_gas")
prod <- rbind(
  urea = c(0.878, 1.006, 1.013, 0.928, 0.814, 1.105, 0.934, 1.274, 0.751, 2.269, 1.172),
  AN   = c(1.112, 2.249, 2.134, 2.061, 2.396, 2.383, 2.344, 2.267, 2.051, 3.643, 2.836),
  CAN  = c(0.951, 1.870, 1.779, 1.724, 1.996, 1.982, 1.958, 1.905, 1.721, 3.023, 2.358),
  UAN  = c(0.782, 1.332, 1.287, 1.227, 1.342, 1.427, 1.359, 1.438, 1.168, 2.376, 1.657))
colnames(prod) <- reg
ghg_fertilizers.table <- data.frame(
  fertilizer    = rownames(prod),
  n_content     = c(0.46, 0.335, 0.27, 0.30),
  n_form        = c("urea", "ammonium_nitrate", "ammonium_nitrate", "aggregated"),
  urea_fraction = c(1, 0, 0, 0.326),
  emep_class    = c("urea", "AN", "CAN", "N_solutions"),
  prod, row.names = NULL)

# g NH3 per kg N applied, surface broadcast; pH <= 7 normal, > 7 high.
# EMEP/EEA guidebook 2023, ch. 3.D, Table 3-2 (checked on the 2023 FINAL chapter; "other
# straight N compounds" are equivalent to calcium nitrate).
nh3_emep.table <- data.frame(
  emep_class = c("anhydrous_ammonia", "AN", "ammonium_phosphate", "AS", "CAN", "NK",
                 "NPK", "NP", "N_solutions", "other_straight_N", "urea"),
  normal_pH  = c(20, 24, 84, 84, 24, 24, 84, 84, 87, 24, 195),
  high_pH    = c(20, 52, 187, 187, 52, 52, 187, 187, 161, 187, 206))

# IPCC 2019, Vol. 4, Ch. 11, Table 11.1A: N content of above- and below-ground
# residues (kg N / kg DM), ratio of above-ground residue to harvested DM, root to
# shoot ratio, dry matter fraction of the harvested product.
ipcc_residues.table <- data.frame(
  residue_class = c("generic", "generic_grains", "maize", "barley", "winter_wheat",
                    "spring_wheat", "soybean", "beans_pulses", "potato_tubers"),
  N_AG = c(0.008, 0.006, 0.006, 0.007, 0.006, 0.006, 0.008, 0.008, 0.019),
  N_BG = c(0.009, 0.009, 0.007, 0.014, 0.009, 0.009, 0.008, 0.008, 0.014),
  R_AG = c(1.0, 1.3, 1.0, 1.2, 1.3, 1.3, 2.1, 2.1, 0.4),
  RS   = c(0.22, 0.22, 0.22, 0.22, 0.23, 0.28, 0.19, 0.19, 0.20),
  DRY  = c(0.85, 0.88, 0.87, 0.89, 0.89, 0.89, 0.91, 0.91, 0.22))

for (nm in c("ghg_factors.table", "ghg_fertilizers.table", "nh3_emep.table",
             "ipcc_residues.table"))
  save(list = nm, file = file.path("data", paste0(nm, ".rda")), compress = "xz", version = 2)
