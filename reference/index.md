# Package index

## All functions

- [`K_balance()`](https://mcroci.github.io/agrinutri/reference/K_balance.md)
  : Potassium balance (DPI Emilia-Romagna 2026 balance method)

- [`K_leaching_by_clay()`](https://mcroci.github.io/agrinutri/reference/K_leaching_by_clay.md)
  : K leaching by clay content

- [`N_balance()`](https://mcroci.github.io/agrinutri/reference/N_balance.md)
  : Nitrogen Balance Calculation

- [`N_footprint()`](https://mcroci.github.io/agrinutri/reference/N_footprint.md)
  : Greenhouse gas and ammonia footprint of a nitrogen plan

- [`P_balance()`](https://mcroci.github.io/agrinutri/reference/P_balance.md)
  : Phosphorus balance (DPI Emilia-Romagna 2026 balance method)

- [`agrinutri_crop_pars_quefts()`](https://mcroci.github.io/agrinutri/reference/agrinutri_crop_pars_quefts.md)
  : Map agrinutri crop label to QUEFTS crop parameters
  (backward-compatible)

- [`agrinutri_en2it()`](https://mcroci.github.io/agrinutri/reference/agrinutri_en2it.md)
  : Translate an English alias into its canonical Italian agrinutri key

- [`agrinutri_it2en()`](https://mcroci.github.io/agrinutri/reference/agrinutri_it2en.md)
  : Translate an Italian agrinutri canonical key into its English alias

- [`agrinutri_tables()`](https://mcroci.github.io/agrinutri/reference/agrinutri_tables.md)
  : Replace the coefficient tables of the balance

- [`agrinutri_to_quefts_biom()`](https://mcroci.github.io/agrinutri/reference/agrinutri_to_quefts_biom.md)
  : Build QUEFTS biomass list from agrinutri state and Sentinel-2 NNI

- [`agrinutri_to_quefts_crop()`](https://mcroci.github.io/agrinutri/reference/agrinutri_to_quefts_crop.md)
  : Translate agrinutri crop name into QUEFTS crop parameters

- [`agrinutri_to_quefts_soil()`](https://mcroci.github.io/agrinutri/reference/agrinutri_to_quefts_soil.md)
  : Translate agrinutri inputs into QUEFTS soil parameters

- [`biophysical_to_NNI_inputs()`](https://mcroci.github.io/agrinutri/reference/biophysical_to_NNI_inputs.md)
  : Convert GPR biophysical outputs into NNI inputs (low-level helper)

- [`build_strip_prescription()`](https://mcroci.github.io/agrinutri/reference/build_strip_prescription.md)
  : Build a strip-by-strip prescription map from a field polygon

- [`calc_N_immobilization_loss()`](https://mcroci.github.io/agrinutri/reference/calc_N_immobilization_loss.md)
  : Nitrogen Immobilization Loss Calculation

- [`calc_crop_K_demand()`](https://mcroci.github.io/agrinutri/reference/calc_crop_K_demand.md)
  : Crop K2O demand

- [`calc_crop_N_demand()`](https://mcroci.github.io/agrinutri/reference/calc_crop_N_demand.md)
  : Crop requirement estimation

- [`calc_crop_P_demand()`](https://mcroci.github.io/agrinutri/reference/calc_crop_P_demand.md)
  : Crop P2O5 demand

- [`calc_soil_group_and_id_rag()`](https://mcroci.github.io/agrinutri/reference/calc_soil_group_and_id_rag.md)
  : Soil Group and ID_Rag Determination

- [`calculate_N_fertilization()`](https://mcroci.github.io/agrinutri/reference/calculate_N_fertilization.md)
  : Calculate Nitrogen Fertilization Requirement

- [`cerzoo`](https://mcroci.github.io/agrinutri/reference/cerzoo.md) :
  CERZOO example datasets (real field, ready to test the functions)

- [`check_MAS()`](https://mcroci.github.io/agrinutri/reference/check_MAS.md)
  : Check planned N against MAS

- [`classify_CEC()`](https://mcroci.github.io/agrinutri/reference/classify_CEC.md)
  :

  Classify cation exchange capacity (CEC, meq/100 g) From the
  Fert_Office v1.26 K sheet: \< 10 low, 10-20 medium, \> 20 high,
  returned as the Italian labels `"bassa"`, `"media"`, `"alta"`.

- [`classify_K()`](https://mcroci.github.io/agrinutri/reference/classify_K.md)
  : Classify exchangeable potassium availability

- [`classify_P_olsen()`](https://mcroci.github.io/agrinutri/reference/classify_P_olsen.md)
  : Classify Olsen phosphorus availability

- [`classify_SOM()`](https://mcroci.github.io/agrinutri/reference/classify_SOM.md)
  : Classify SOM (soil organic matter) initial content by texture group

- [`classify_carbonate_att()`](https://mcroci.github.io/agrinutri/reference/classify_carbonate_att.md)
  : Classify active carbonate

- [`classify_carbonate_tot()`](https://mcroci.github.io/agrinutri/reference/classify_carbonate_tot.md)
  : Classify total carbonate (CaCO3 %)

- [`classify_pH()`](https://mcroci.github.io/agrinutri/reference/classify_pH.md)
  : Classify soil pH

- [`compute_NNI()`](https://mcroci.github.io/agrinutri/reference/compute_NNI.md)
  : Nitrogen Nutrition Index (NNI)

- [`compute_NNI_from_S2()`](https://mcroci.github.io/agrinutri/reference/compute_NNI_from_S2.md)
  : End-to-end Nitrogen Nutrition Index pipeline from Sentinel-2 L2A

- [`compute_vi()`](https://mcroci.github.io/agrinutri/reference/compute_vi.md)
  : Compute a vegetation index from a multi-band raster

- [`critical_N_curve()`](https://mcroci.github.io/agrinutri/reference/critical_N_curve.md)
  : Critical nitrogen curve parameters (Lemaire & Gastal 1997 framework)

- [`crop_params_NNI()`](https://mcroci.github.io/agrinutri/reference/crop_params_NNI.md)
  : Crop-specific parameters for the Nitrogen Nutrition Index pipeline

- [`design_strip_trial()`](https://mcroci.github.io/agrinutri/reference/design_strip_trial.md)
  : Add an on-farm rate trial to a strip prescription

- [`diagnose_N_status()`](https://mcroci.github.io/agrinutri/reference/diagnose_N_status.md)
  : Diagnose crop N status from biomass and N content (NNI classes)

- [`dose_standard_N()`](https://mcroci.github.io/agrinutri/reference/dose_standard_N.md)
  [`scheda_N()`](https://mcroci.github.io/agrinutri/reference/dose_standard_N.md)
  : Standard-dose scheme - Nitrogen (DPI Emilia-Romagna 2026)

- [`dose_standard_PK()`](https://mcroci.github.io/agrinutri/reference/dose_standard_PK.md)
  [`scheda_PK()`](https://mcroci.github.io/agrinutri/reference/dose_standard_PK.md)
  : Standard-dose scheme - Phosphorus and Potassium (DPI 2026)

- [`estimate_N_rate_from_calibration_curve()`](https://mcroci.github.io/agrinutri/reference/estimate_N_rate_from_calibration_curve.md)
  : Nitrogen Rate Estimation from NDVI using Calibration

- [`estimate_N_rate_from_holland_schepers()`](https://mcroci.github.io/agrinutri/reference/estimate_N_rate_from_holland_schepers.md)
  : Estimate Nitrogen Rate using Holland & Schepers Method

- [`estimate_biophysical()`](https://mcroci.github.io/agrinutri/reference/estimate_biophysical.md)
  : GPR-based estimation of canopy biophysical variables from Sentinel-2
  L2A

- [`estimate_soil_K_end_of_cycle()`](https://mcroci.github.io/agrinutri/reference/estimate_soil_K_end_of_cycle.md)
  : Estimate end-of-cycle soil K2O content (ppm)

- [`estimate_soil_P_end_of_cycle()`](https://mcroci.github.io/agrinutri/reference/estimate_soil_P_end_of_cycle.md)
  : Estimate end-of-cycle soil P2O5 content (ppm)

- [`export_prescription()`](https://mcroci.github.io/agrinutri/reference/export_prescription.md)
  : Export a variable-rate prescription map for farm machinery

- [`export_prescription_all()`](https://mcroci.github.io/agrinutri/reference/export_prescription_all.md)
  : Export a prescription map in many formats at once

- [`farm_balance()`](https://mcroci.github.io/agrinutri/reference/farm_balance.md)
  : Apply the agrinutri balance to every plot of a farm

- [`get_MAS()`](https://mcroci.github.io/agrinutri/reference/get_MAS.md)
  : Maximum Allowed Doses (MAS) per DPI Emilia-Romagna

- [`ghg_factors.table`](https://mcroci.github.io/agrinutri/reference/ghg_factors.table.md)
  : Emission factors of N_footprint()

- [`ghg_fertilizers.table`](https://mcroci.github.io/agrinutri/reference/ghg_fertilizers.table.md)
  : Mineral N fertilisers of N_footprint()

- [`crop_en2it`](https://mcroci.github.io/agrinutri/reference/i18n.md)
  [`prev_crop_en2it`](https://mcroci.github.io/agrinutri/reference/i18n.md)
  [`source_en2it`](https://mcroci.github.io/agrinutri/reference/i18n.md)
  [`modality_epoch_en2it`](https://mcroci.github.io/agrinutri/reference/i18n.md)
  [`level_en2it`](https://mcroci.github.io/agrinutri/reference/i18n.md)
  : English alias dictionaries for the agrinutri reference tables

- [`ipcc_climate()`](https://mcroci.github.io/agrinutri/reference/ipcc_climate.md)
  : IPCC 2019 climate class

- [`ipcc_residues.table`](https://mcroci.github.io/agrinutri/reference/ipcc_residues.table.md)
  : Crop residue factors (IPCC 2019)

- [`leaching_loss()`](https://mcroci.github.io/agrinutri/reference/leaching_loss.md)
  : Leaching Loss of Nitrogen

- [`list_crops()`](https://mcroci.github.io/agrinutri/reference/list_crops.md)
  : List all crops

- [`max_SO_input()`](https://mcroci.github.io/agrinutri/reference/max_SO_input.md)
  : Maximum annual organic matter input (t dry matter / ha)

- [`natural_contribution()`](https://mcroci.github.io/agrinutri/reference/natural_contribution.md)
  : Natural Nitrogen Contribution

- [`nh3_emep.table`](https://mcroci.github.io/agrinutri/reference/nh3_emep.table.md)
  : Ammonia emission factors of mineral fertilisers

- [`nitrogen_from_previous_crop_residues()`](https://mcroci.github.io/agrinutri/reference/nitrogen_from_previous_crop_residues.md)
  : Nitrogen from previous crop residues

- [`nni_from_vi_empirical()`](https://mcroci.github.io/agrinutri/reference/nni_from_vi_empirical.md)
  : Empirical NNI from a vegetation index (no GPR models required)

- [`normalise_soil_group()`](https://mcroci.github.io/agrinutri/reference/normalise_soil_group.md)
  : Normalise a soil-group label across the three agrinutri conventions

- [`optimize_VR_DPI()`](https://mcroci.github.io/agrinutri/reference/optimize_VR_DPI.md)
  : Compliance-aware variable-rate nitrogen prescription

- [`organic_N_efficiency()`](https://mcroci.github.io/agrinutri/reference/organic_N_efficiency.md)
  : Organic nitrogen efficiency by material, soil texture and
  distribution (DPI)

- [`organic_fertilization()`](https://mcroci.github.io/agrinutri/reference/organic_fertilization.md)
  : Nitrogen Provided by Organic Fertilization

- [`organic_previous_years_N()`](https://mcroci.github.io/agrinutri/reference/organic_previous_years_N.md)
  : N from previous years' organic fertilization (term F in DPI balance)

- [`piacenza`](https://mcroci.github.io/agrinutri/reference/piacenza.md)
  : Piacenza plain example datasets (four fields, 2019-2026)

- [`plan_distribution()`](https://mcroci.github.io/agrinutri/reference/plan_distribution.md)
  : Fertilization distribution plan

- [`ratio_K_CEC()`](https://mcroci.github.io/agrinutri/reference/ratio_K_CEC.md)
  :

  K/CEC ratio assessment (Fert_Office K sheet) \<0.1% low; 0.1-2.1
  optimal; 2.1-5.1 high (percentage of CEC), returned as the Italian
  labels `"basso"`, `"ottimale"`, `"alto"`.

- [`ratio_Mg_K()`](https://mcroci.github.io/agrinutri/reference/ratio_Mg_K.md)
  :

  Mg/K ratio assessment (Fert_Office K sheet) 0-0.1 low; 0.1-2.1
  balanced; 2.1-5.1 high; \>5.1 very high, returned as the Italian
  labels `"basso"`, `"equilibrato"`, `"alto"`, `"molto alto"`.

- [`residue_N_ipcc()`](https://mcroci.github.io/agrinutri/reference/residue_N_ipcc.md)
  : N returned to the soil with crop residues (IPCC 2019)

- [`resolve_ccp()`](https://mcroci.github.io/agrinutri/reference/resolve_ccp.md)
  :

  Resolve a `ccp` (crop calendar period) string with whitespace and dash
  normalisation

- [`resolve_crop()`](https://mcroci.github.io/agrinutri/reference/resolve_crop.md)
  : Resolve a crop name to its canonical entry

- [`resolve_id_rag()`](https://mcroci.github.io/agrinutri/reference/resolve_id_rag.md)
  : Resolve a numeric ID_Rag from any soil-group label or clay/sand %

- [`run_app()`](https://mcroci.github.io/agrinutri/reference/run_app.md)
  : Launch the agrinutri Shiny web interface

- [`s2_scenes()`](https://mcroci.github.io/agrinutri/reference/s2_scenes.md)
  [`s2_download()`](https://mcroci.github.io/agrinutri/reference/s2_scenes.md)
  : Find and download Sentinel-2 scenes over a field

- [`soil_K_availability()`](https://mcroci.github.io/agrinutri/reference/soil_K_availability.md)
  : Compute soil K availability terms for the K balance

- [`soil_P_availability()`](https://mcroci.github.io/agrinutri/reference/soil_P_availability.md)
  : Compute soil P availability terms (B1 / A maintenance / B2) for the
  P balance

- [`soil_fertility()`](https://mcroci.github.io/agrinutri/reference/soil_fertility.md)
  : Calculate soil fertility parameters (B = B1 + B2 in DPI).

- [`soilgrids_input()`](https://mcroci.github.io/agrinutri/reference/soilgrids_input.md)
  : Build an agrinutri soil input stack from SoilGrids (open global
  default)

- [`spatial_N_balance()`](https://mcroci.github.io/agrinutri/reference/spatial_N_balance.md)
  : Spatially-explicit Nitrogen Balance

- [`tri2()`](https://mcroci.github.io/agrinutri/reference/tri2.md) :
  Soil Texture Class Determination

- [`tri3()`](https://mcroci.github.io/agrinutri/reference/tri3.md) :
  Soil Texture Class Determination (Simplified)

- [`variable_rate_N()`](https://mcroci.github.io/agrinutri/reference/variable_rate_N.md)
  : Variable-rate nitrogen from balance + NDVI
