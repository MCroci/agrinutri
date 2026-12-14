# agrinutri News

## Version 1.5.0 (2026-12-14)

* New example data from the CERZOO experimental farm of the Università
  Cattolica del Sacro Cuore (`?cerzoo`): `cerzoo_farm.geojson` (eight fields,
  crops 2023-2025, silage-maize yields from the harvester's yield monitor,
  field soil and the `farm_balance()` inputs of 2025, with an `irrigated`
  column), `cerzoo_f09_rotation.csv`, a clip of the regional soil maps
  (`rer_soil_cerzoo.tif`) and the Sentinel-2 scene of 29 July 2025 over field
  F02. Boundaries and yields are published with the farm's permission.
* Shiny app: the examples use the CERZOO farm (Farm tab, strip prescription,
  Sentinel-2 field list and example scene of field F02). The Farm tab reads
  layers whose field column is `plot`, passes `irrigated` to `N_footprint()`
  and no longer leaves an empty plot under the map. The Sentinel-2 NNI tab
  keeps only the pixels inside the field, so the zone areas add up to the
  field area, and draws the field boundary.

## Version 1.4.1 (2026-12-01)

* Shiny app: the N balance tab shows the emissions of the balance dose and of
  the standard dose (N2O, NH3 and CO2 of urea and of fertiliser production,
  per hectare and per tonne) for a chosen fertiliser, IPCC climate class, soil
  pH and irrigation; the Farm tab adds the emissions of every plot and of the
  farm. English and Italian.

## Version 1.4.0 (2026-12-01)

* New `N_footprint()`: greenhouse gas and ammonia footprint of a nitrogen plan,
  per hectare and per tonne. Direct and indirect N2O from mineral fertilisers,
  organic inputs and crop residues (IPCC 2006, IPCC 2019 aggregated or
  disaggregated by climate and N form, or the national means of the Italian
  inventory, ISPRA 2026), NH3 by fertiliser type and soil pH (EMEP/EEA 2023),
  CO2 of urea hydrolysis and of fertiliser production (Fertilizers Europe).
  Vectorised, so it runs on `farm_balance()` columns and prescription cells.
  Ported from the author's Python engine agrifoot 0.2.0.
* New `residue_N_ipcc()` (IPCC 2019 Eq. 11.6) and `ipcc_climate()`.
* New editable tables `ghg_factors.table`, `ghg_fertilizers.table`,
  `nh3_emep.table` and `ipcc_residues.table`, with their sources; replace them
  with `agrinutri_tables()`.

## Version 1.3.3 (2026-12-01)

* Shiny app: larger logo and name in the header.

## Version 1.3.2 (2026-12-01)

* Shiny app: the field boundary is loaded once and used by every tab (strip
  prescription and Sentinel-2 search), with its name and area shown.
* Shiny app: the Sentinel-2 scenes are listed in one scrollable table, with
  the scenes where the field is clear highlighted and a filter that keeps only
  them; the download button names the scene it will fetch.
* Shiny app: plot titles and axes follow the interface language (English or
  Italian); empty result panels say what to do instead of staying blank; the
  total N input is labelled in g/kg, the unit `N_balance()` uses.
* The Sentinel-2 network test is skipped when the `curl` package is missing.

## Version 1.3.1 (2026-12-01)

* Shiny app restyled: Bootstrap 5 theme (bslib) with the logo's palette,
  Manrope font, white navigation bar with pill tabs, softer cards and tinted
  result tiles, the logo in the header and as favicon; the research-mode switch
  floats at the bottom right on phones. Layout and functions are unchanged.

* New `s2_scenes()` and `s2_download()`: list the Sentinel-2 L2A scenes over a
  field with the clear share of the field and its median NDVI, and download one
  scene cut to the field as the 10-band GeoTIFF read by
  `estimate_biophysical()` (Microsoft Planetary Computer, anonymous access).
* Shiny app: Italian interface (EN/IT switch in the header; crop names from
  `crop_en2it`); Sentinel-2 scenes searched and downloaded from the NNI tab;
  the strip prescription and the Sentinel-2 search take the user's field
  boundary (GeoJSON, GeoPackage, KML or Shapefile); the P and K strategy is
  shown in English; the spatial balance no longer fails on the bundled demo
  (soil layers on different grids are aligned).
* `spatial_N_balance()` about seven times faster (75 s to 10 s on the bundled
  Cremonesi field) with identical results: the terms that do not depend on the
  soil are computed once per call, and lookup tables are normalised once.
* Shiny app, spatial balance: the TN rasters (percent) are converted to g/kg
  before the balance, as `spatial_N_balance()` expects; earlier the soil
  supply was underestimated tenfold.

## Version 1.3.0 (2026-11-30)

* New `design_strip_trial()`: adds an on-farm rate trial to a strip
  prescription. Some machine passes become full-length strips at fixed rates,
  in a randomised complete block design; the other cells are rescaled so that
  the field mean stays at the balance dose, and the result is exported like
  any prescription (ISOXML included).
* `build_strip_prescription()` returns the machine pass (`pass`) and the
  position along it (`cell`) of every cell.

## Version 1.2.4 (2026-11-28)

* `agrinutri_it2en(kind = "crop")` now takes the English name from the crop
  tables (`crop_it` -> `crop` of `uptake_table`, `mas.table`, `crops.table`)
  instead of the `crop_en2it` dictionary, so its output is always a valid
  `crop` for `N_balance()` and `farm_balance()`. It returned short aliases
  that the tables do not know (`"Grano duro (pianta intera)"` gave
  `"Durum wheat (whole)"` instead of `"Durum wheat (whole plant)"`) and left
  most Italian crop names untranslated. Spacing, accents and case of the
  Italian name are now ignored. `agrinutri_en2it(kind = "crop")` also accepts
  the English table names; the old short aliases of `crop_en2it` still work.

## Version 1.2.3 (2026-11-26)

* The crop-keyed tables (`crops.table`, `uptake_table`, `mas.table` and the four
  `standard_*` tables) no longer carry the trailing rows of the spreadsheet
  that were not crops (column headers, counters and the repeated "currently
  selected" crop): each now has 234 rows and `crop_id` identifies a crop.
  Results do not change.

## Version 1.2.2 (2026-11-26)

* The bundled Sentinel-2 scene of plot P01 is now that of 21 July 2024
  (`S2_piacenza_P01_20240721.tif`), when the maize was in the top-dressing
  window; it replaces the scene of 13 August 2024. The vignettes use it, and
  the strip prescription of the farm vignette uses `edge_buffer = 10`.

## Version 1.2.1 (2026-11-26)

* Shiny app, N balance tab: the waterfall now shows the soil supply terms B1 and
  B2 (they were drawn as zero; the net dose was already correct).

## Version 1.2.0 (2026-11-26)

* New `agrinutri_tables()`: replaces any bundled coefficient table (e.g.
  `uptake_table`) for the session, so the balance can be re-parameterised for
  another region without editing the package. `agrinutri_tables()` with no
  arguments restores the bundled tables.
* `build_strip_prescription()` gains `edge_buffer` (metres, default 0): the
  rasters are sampled only inside the field shrunk by that distance, so mixed
  pixels on the boundary no longer drive the doses of the edge cells.
* `export_prescription(format = "isoxml")`: prescriptions with mixed or
  multipart geometries (e.g. strip cells clipped to the field) are now made
  valid and split into single polygons before writing; the export failed on
  them before.

## Version 1.1.0 (2026-11-23)

* `plan_distribution()`: the organic N efficiency now follows Fert_Office
  (foglio `Efficienza`). The lookup used the matrix type (`type_id`) instead
  of the sector code (`sector_id`), so it never matched and every organic
  fertilizer got the 50% fallback. The N dose class (< 125, 125-249,
  >= 250 kg N/ha) now selects `ID_N_org`, and `level` (default `"media"`)
  is the efficiency level of the distribution (`ID_Liv`); manures, composts
  and solid digestate (types 2-3) take the fixed 40%; "fan" maps to
  "fanghi". Results of organic plans change.
* `variable_rate_N()`: explicit `minN` / `maxN` now also bound the
  Holland-Schepers rates (they were applied to the calibration method only),
  while the field mean is still preserved.
* New example data from the Piacenza plain (`?piacenza`): four
  satellite-delineated fields with their crops 2019-2026 and the
  `farm_balance()` inputs (`piacenza_farm.geojson`), the yearly inputs of plot
  P01 (`piacenza_p01_rotation.csv`), the Sentinel-2 L2A scene of 13 August 2024
  over P01 and a clip of the Emilia-Romagna soil maps 0-30 cm
  (`rer_soil_piacenza.tif`, CC BY 4.0). Built by `data-raw/piacenza_example.R`.
* Vignettes rewritten on these data: the spatial balance runs on the regional
  soil maps and is checked against the field balance; the farm vignette adds
  P2O5/K2O, one field through the rotation 2019-2026 and NNI strips from
  Sentinel-2; the remote-sensing and prescription vignettes use the real scene;
  the P/K vignette maps availability classes and doses at scale; the overview
  vignette has a soil-map-to-farm-total figure.
* Documentation: `Ntot` of `N_balance()` and the `TN` layer of
  `spatial_N_balance()` are in g/kg (per mille), as `soil_fertility()` uses them;
  the `spatial_N_balance()` example now converts the percent Cremonesi raster.

## Version 1.0.1 (2026-11-13)

* Test suite: the online SoilGrids test is skipped when the curl package is
  not installed (it made R CMD check fail on CI). No change to the package code.

## Version 1.0.0: package renamed

* The package formerly called NFert is now **agrinutri** (repository
  https://github.com/mcroci/agrinutri). Exported helpers renamed accordingly:
  `nfert_it2en()` -> `agrinutri_it2en()`, `nfert_en2it()` -> `agrinutri_en2it()`,
  `nfert_to_quefts_*()` -> `agrinutri_to_quefts_*()`, `nfert_crop_pars_quefts()` ->
  `agrinutri_crop_pars_quefts()`. Entries below keep the old name.

## Version 1.0.0 (2026-10-14): validated against Fert_Office v1.26

This release aligns every term of the nitrogen, phosphorus and potassium
balances with the regional reference tool Fert_Office v1.26 (DPI 2026) and
adds a validation suite that compares NFert with the spreadsheet on random
field scenarios. **Doses change for most inputs**; results of earlier versions
were exact only for the sample field shipped with Fert_Office.

### Bug fixes

* `tri3.table`: the cell clay 22 %, sand 27 % carried the non-existent code
  "FSS", so `calc_soil_group_and_id_rag()` (and the N balance) stopped with an
  error for that texture; it is now "FL" (silt loam), like its neighbours.
  A test checks that every code of the triangle exists in `soil.table`.

### Breaking changes: nitrogen balance

* `soil_fertility()`: N pronto uses total N capped at 2.1 g/kg and the 20 cm
  soil weights of Fert_Office (28 / 26 / 24 kg per g/kg); mineralised N is
  constant above 3 % organic matter and uses the decomposition rates of the
  DPI footnote (e.g. 35 instead of 36 for sandy soils with balanced C/N).
  `coefN_readily` and `coefN_mineralised` are rebuilt accordingly
  (`data-raw/fertoffice_soil_N_coefficients.R`). Perennial crops in production
  (time coefficient 1) count only mineralised N. No-till seeding reduces the
  soil supply by 10 kg N/ha (was 3 on N pronto), for the crops where the DPI
  allows it. New outputs: `b1_potential`, `no_till_reduction`, `B`, `C_tempo`.
* `leaching_loss()`: perennial crops lose a fixed 30 kg N/ha pool; when winter
  plus February rain exceeds 250 mm the remaining N pronto is lost and 1 kg
  N/ha is added per 10 mm of excess (Fert_Office C&D!C24, C32); no autumn
  loss in the first phase of a cycle. New arguments `perennial`,
  `autumn_loss`.
* `N_balance()`: the precession term E (and its negative part folded into D)
  is counted only for phases where the DPI counts it; F is scaled by the time
  coefficient; biological N fixation of legumes is no longer subtracted from A
  but booked under G when the balance is positive (new argument
  `n_fixation_pct`, new outputs `G_deposition`, `G_fixation`, `C_tempo`,
  `N_pct`, `N_limit`).
* `calculate_N_fertilization()`: the balance is multiplied by the share
  admitted for the phase, bounded to 0 and to the crop ceiling, and the
  current-year organic N is subtracted afterwards.
* `organic_previous_years_N()`: new argument `c_tempo`; `"Manures"` (and other
  amendments) now use the amendment coefficients and `"None"` gives 0 (both
  were treated as cattle slurry).
* `tri2()` / `tri3()`: clay and sand are truncated to whole percentages before
  the triangle lookup, as in Fert_Office (they were rounded).

### Breaking changes: P, K and MAS

* `P_balance()` / `soil_P_availability()`: new argument `total_carbonate`; the
  P immobilisation factor is the texture value plus 0.02 x CaCO3 (it was fixed
  at 1.6). Very high P ("Riduzione") now subtracts the excess over the normal
  range from the crop removal instead of returning 0. Doses are capped at
  250 kg P2O5/ha.
* `K_balance()` / `soil_K_availability()`: low K now adds the enrichment term
  (deficit x soil weight x (1 + 0.018 x clay)), which was 0; high K subtracts
  the excess from A + H instead of returning 0. Doses are capped at
  300 kg K2O/ha.
* `classify_P_olsen()` / `classify_K()`: classes are found on the P and K
  thresholds after conversion, as Fert_Office does, which changes the class
  only for values on a class boundary.
* `get_MAS()` / `check_MAS()` now read the bundled `mas.table` (239 crops, the
  MAS sheet of Fert_Office v1.26). The previous built-in 2026 table used the
  "theoretical maximum" (340 kg N/ha) for several crops and other wrong values,
  e.g. silage maize 340 instead of 280, durum wheat 200 instead of 190, apple
  340 instead of 120. Generic names such as "Mais da insilato" still resolve.

### Fixes

* `spatial_N_balance()` computed `N_to_apply` with the raw balance formula;
  it now uses `calculate_N_fertilization()`, like `farm_balance()` and
  Fert_Office (phase share, crop ceiling, no negative doses).
* `build_strip_prescription()` drew strips in Web Mercator (EPSG:3857) by
  default, so at mid latitudes `machine_width` and `cell_length` were too
  short on the ground (24 m became about 17 m at 45 deg N) and `area_ha` was
  inflated (about x2). Strips are now drawn in the local UTM zone
  (`crs_metric = NULL`). `export_prescription()` likewise computed areas in
  Web Mercator (the ISOXML zone areas and the sliver filter); it now uses the
  true area.
* `build_strip_prescription()` and `variable_rate_N()` now meet the
  mass-balance constraint exactly: the area-weighted (or pixel) mean equals the
  balance dose within the dose bounds (iterative water filling). Before, the
  map was rescaled once and then clipped, so the mean drifted when a bound was
  hit (and `variable_rate_N()` skipped the rescaling below a 1 % gap and
  applied the MAS cap afterwards).
* `optimize_VR_DPI()` now caps the economic optimum with the dose reported by
  `calculate_N_fertilization()` (phase share, crop ceiling, never negative)
  instead of the raw balance.
* `optimize_VR_DPI()` no longer warns "raster has no values" when building
  its output rasters.
* `nni_from_vi_empirical()` names the unsupported crop in its error message.
* `ratio_K_CEC()` returns "non calcolato" for a missing CEC instead of failing.
* Removed a duplicate `%||%` definition that silently overrode the
  zero-length-aware one.
* `export_prescription()` no longer triggers GDAL warnings when writing a new
  Shapefile or KML.
* `build_strip_prescription()` no longer warns about constant attributes.
* `soilgrids_input()` is now documented (its Rd file was missing) and its
  example uses a bundled file.
* Documentation examples and the P/K vignette use the actual inputs of the
  Fert_Office sample field.

### Tests and infrastructure

* New validation suite `test-fertoffice-validation.R` with a fixture of
  random scenarios computed by Fert_Office through Excel
  (`data-raw/fertoffice_validation.py`).
* Benchmark tests now require exact agreement with the Fert_Office sample
  (previously a 120-170 kg/ha window and a 200 % relative tolerance).
* Many new unit tests; line coverage rose from about 63 % to over 85 %.
* Spell check of the documentation (`tests/spelling.R`, `inst/WORDLIST`,
  `Language: en-GB`).
* A smoke test checks that the Shiny app loads and its server starts.
* Publisher reprints are no longer tracked in `references/`.
* `inst/CITATION` lists all authors; new `CITATION.cff` (for GitHub and
  Zenodo) and `LICENSE.md` with the full MIT text.
* The README describes the whole package, with examples that run as written.

## Version 0.14.2 (2026-07-03): Sentinel-2 biophysical scaling fixed

### Fixes

* `estimate_biophysical()`: the default reflectance scaling no longer applies
  the Baseline-04.00 `BOA_ADD_OFFSET` (`apply_offset` now defaults to `FALSE`).
  The bundled scenes, and most analysis-ready L2A products (Copernicus
  harmonized, Google Earth Engine `HARMONIZED`, sen2r), already store
  offset-applied surface reflectance × 10000, which is the 0–1 range the bundled
  GPR models were trained on (per-band training means 0.04–0.41) and the same
  convention `compute_vi()` uses. The old `apply_offset = TRUE` default
  subtracted an extra 1000 DN (~0.1 reflectance): on the CERZOO silage-maize
  scene it drove every visible-band pixel negative, so the `[0, 1.5]` range
  guard masked the whole field and `estimate_biophysical()` returned an all-`NA`
  LAI, which made `compute_NNI_from_S2()` produce an empty NNI map. With the
  corrected default the CERZOO scene now retrieves a plausible LAI (median
  ~3.5), FVC (~0.73) and a fully populated NNI map (median ~1.1). Users feeding
  *raw* Baseline-04.00 L2A DN must now pass `apply_offset = TRUE` explicitly.

* `estimate_biophysical()` now warns when more than half of the valid (non-
  nodata) pixels fall outside the 0–1.5 reflectance range, which points to a
  `scale`/`apply_offset` mismatch, instead of silently writing near-empty maps.

* `data-raw/run_nni_timeseries.R`: its `apply_offset` default is aligned to
  `FALSE` to match the corrected pipeline.

## Version 0.14.1 (2026-06-30): QUEFTS coupling fixed + cleaner build

### Fixes

* `optimize_VR_DPI()`: fixed two bugs that stopped the optional QUEFTS
  economic-optimum coupling from running at all. (1) The fertilizer table passed
  to `Rquefts::optApp()` dropped the `price_kg` column that `optApp()` requires,
  so the call errored on every cell. This was the root cause of the `R-CMD-check`
  and `test-coverage` failures on the Unix runners: the integration test in
  `test-optimize_VR_DPI.R` runs the optimiser only on macOS and Linux (it is
  skipped on Windows because some `Rquefts::optApp` builds segfault there), so the
  deterministic error failed the Unix jobs while Windows stayed green. The table
  now carries `price_kg`. (2) `optApp()` returns the applied N, P and K already in
  kg per ha, but the per-cell rates were multiplied by 100, inflating the economic
  optimum and the P2O5 and K2O prescription rasters by two orders of magnitude;
  the factor is removed. As added robustness, each cell's optimisation is wrapped
  so a single failed cell falls back to the DPI balance cap (with one summarising
  warning) instead of aborting the whole prescription.

* `optimize_VR_DPI()` redistribution now preserves the field mean. The economic
  optimum sets the applied field level, the regulatory budget (DPI dose, MAS, ZVN)
  acts as a ceiling rather than a forced target, and the NNI weights redistribute
  that level in space with a water-filling clip to the per-cell MAS limit, so
  `compliance$mass_balance_ok` holds. New reporting fields: `economics$eonr_mean_N`
  (unconstrained economic optimum), `compliance$field_target_kg_ha` (applied field
  mean) and `compliance$regulatory_binding` (whether the ceiling bound). A zero or
  negative regulatory budget (organic inputs already meeting crop demand) now
  yields a zero mineral-N prescription.

### Build

* `.Rbuildignore` now excludes stray top-level `*.pdf` files (e.g. the bundled
  reprint `1-s2.0-S2772375526002674-main.pdf`) from the package tarball,
  removing the "non-standard files at top level" `R CMD check` NOTE and trimming
  the build size.

## Version 0.13.3 (2026-05-09): Forg aligned with DPI when texture omitted

### Fixes

* `N_balance()` now passes **computed soil texture** (`soil.group` from sand/clay)
  and defaults **`distribution_efficiency = "medium"`** to `organic_fertilization()`
  when those arguments are omitted. Current-year organic N (**Forg**) therefore uses
  the DPI path (N content × efficiency) like Fert_Office **Apporti al terreno**, instead
  of the legacy `f.table` shortcut `value * quantity / 100` that produced unrealistically
  small **Forg** (e.g. 154 m³/ha → ~0.46 kg N/ha). Standalone `organic_fertilization()`
  behaviour is unchanged when `soil_group` is NULL.

### farm_balance

* Reads optional column **`organic_previous_year_N`** (kg N ha⁻¹, DPI term **F**) and passes it to `N_balance()`. **`farm_balance()` documentation** for **`forg_quantity`** now matches **`N_balance()`** (current-year organic material dose, m³/ha or t/ha: not kg N/ha).

## Version 0.13.2 (2026-05-09) - Leaching C1/C2 vs Fert_Office C&D

### Fixes

* `leaching_loss()` now follows DPI 2026 Allegato 2 / Fert_Office v1.26
  foglio `C&D`: **C1** (`C_a`) is the rainfall-dependent fraction of
  readily available N (`b_1`), not the constant tabular column
  `cb.table$C`. **C2** (`C_b`) is only the February contribution on the
  residual `b_1 - C_1`. Thus `C_1 + C_2 <= b_1` and `N_balance()`
  matches the spreadsheet for scenarios such as winter rain exactly 150 mm
  (previously `C1` could wrongly stay at the tabular maximum).
  New regression tests in `tests/testthat/test-leaching_loss.R`.

## Version 0.13.1 (2026-04-24) - Strip-prescription builder + demo Shiny

### New features

* `build_strip_prescription()` tiles a field polygon with
  machine-width strips along an A-B line (or the longest side by
  default) and assigns a per-strip dose using one of four variability
  methods: \code{"uniform"}, \code{"calibration"} (VI curve),
  \code{"nni"} (NNI zones), \code{"classes"} (VI quantile classes).
  The area-weighted mean dose is optionally rescaled to match the
  field-level target, preserving the mass-balance constraint.
  Output is a ready-to-export \code{sf} object consumed natively by
  `export_prescription()`.

* New Shiny sub-tab "Strip prescription (machine width)" inside the
  Precision N tab. Controls: plot selector from the demo farm, machine
  width slider, A-B source (long side / upload LINESTRING),
  variability method, min/max/N-target sliders, \emph{Load demo NDVI}
  and \emph{Load demo NNI} buttons that synthesise plausible rasters
  programmatically. Download bundles all requested formats as a zip.

* Demo loaders in the VRT sub-tab as well: "Load synthetic demo NDVI"
  button bypasses the file-upload step so users can explore the
  pipeline without having a real raster at hand.

### Fixes

* `resolve_crop()` now searches three columns (`crop`, `crop_it`,
  `crop_en`) so legacy Italian strings keep working after the 0.12.0
  English-canonical rebuild.
* Vignette `NFert.Rmd` and test `test-dpi2026-benchmark.R` updated to
  use the English canonical crop names that match the rebuilt tables.
* New vignette `farm-and-prescription-map.Rmd` walks through the
  end-to-end flow from farm GeoJSON to strip export.

### Article

* `NFert_SoftwareX_article_v12.docx` bumps the code metadata to
  v0.13.0 and updates Fig. 1 with the Precision-agriculture module
  listing `estimate_biophysical()`, `compute_NNI_from_S2()`,
  `variable_rate_N()`, `build_strip_prescription()`,
  `farm_balance()` and `export_prescription()`.

## Version 0.13.0 (2026-04-24) - Prescription-map export + legume fix

### New features

* New `export_prescription()` writes a variable-rate prescription layer
  (an `sf` object from `farm_balance()` or a raster from
  `variable_rate_N()`) in one of the seven formats accepted by the
  on-board monitors of modern tractors: Shapefile, GeoJSON, KML,
  GeoPackage, \emph{John Deere-ready} Shapefile (integer `RATE`),
  \emph{Trimble-ready} Shapefile (`TGT_RATE`), and ISOXML
  (ISOBUS ISO 11783-10 `TASKDATA.XML`). Rasters are polygonised
  on-the-fly; output is always reprojected to WGS84, validated,
  sliver-cleaned, and the dose field is renamed to the convention of
  the target format.

* New `export_prescription_all()` convenience wrapper writes several
  formats side-by-side into the same output folder. The Shiny "Farm /
  Azienda" tab exposes it through a "Download prescription bundle"
  button that produces a zip of the selected formats ready to be
  loaded into the farm monitor.

### Fixes

* `calc_crop_N_demand()` now applies the biological N-fixation
  correction for legumes, reducing the gross demand by
  `n_fixation_pct` read from `NFert::crops.table`. Soybean (-90 %),
  alfalfa (-100 %), faba bean / pea / lupin (-85 %), polyphytic legume
  meadows (-50 %) are handled transparently. Non-legume crops are
  unaffected. Set `apply_n_fixation = FALSE` to recover the pre-0.12.1
  behaviour.

* `farm_balance()` now accepts the legacy `oxygen_availability`
  aliases `"Low"` / `"High"` / `"Reduced"` / `"Poor"` / `"Good"` and
  translates them to the canonical `ca.table$availability` keys
  (`"Slow"` / `"Normal"` / `"Fast"`), avoiding the "list cannot be
  converted to double" crash on legacy GeoJSON files.

### Dependencies

* Added `xml2` to Suggests for the ISOXML writer.

## Version 0.12.0 (2026-04-24) - English-only user-facing API

### Breaking change: reference tables are now English-canonical

* All bundled reference tables (`uptake_table`, `mas.table`,
  `crops.table`, `e.table`, `organic_fertilizers.table`,
  `distribution_modalities.table`, `cycle_modality.table`,
  `cycles.table`, `cycle_phases.table`, `fertilizer_types.table`) now
  use the English name in their primary lookup column (`crop`,
  `previous_crop`, `fertilizer`, `modality_epoch`, `level`, `cycle`,
  `type`, `phase_duration`). The Italian translation of each row is
  kept in a secondary `*_it` column for reference.
* `data-raw/build-rda.R` has been extended to swap `crop` and
  `crop_en` columns in the three tables where Italian was still
  primary, and the 182 Italian crop names in the source CSVs have
  been filled in with their English translations. Re-run
  `source("data-raw/build-rda.R")` once in R to regenerate the
  `.rda` files.

### New helpers

* Exported `crop_en2it`, `prev_crop_en2it`, `source_en2it`,
  `modality_epoch_en2it`, `level_en2it` dictionaries plus
  `nfert_en2it()` / `nfert_it2en()` translators. They are now a pure
  convenience for users migrating legacy scripts that still pass
  Italian strings; no code inside NFert depends on them any longer.

### User-facing updates

* `inst/extdata/example_farm.geojson` carries English-only values that
  match the canonical `crop_en` / `previous_crop` / `fertilizer`
  entries of the rebuilt tables (`Silage maize (class 700)`, `Dairy
  cattle slurry`, `Maize stalks removed`, ...).
* The bundled Shiny app (tabs N balance, P/K balance, Distribution
  plan, Precision N, Spatial balance, Farm / Azienda) is now
  English-only: both labels and values passed to the internal
  functions are English strings, matching the tables.
* `farm_balance()` no longer translates its input; it simply routes
  Italian legacy strings through `nfert_it2en()` so users do not
  have to rewrite historical GeoJSONs.

## Version 0.11.0 (2026-04-24) - Farm-level GeoJSON workflow

### New features

* `farm_balance()` reads a vector layer (GeoJSON, Shapefile, GeoPackage
  or an in-memory `sf` object) where every feature is an agronomic plot
  and runs `N_balance()` on each row, using the attributes as arguments.
  Returns an enriched `sf` object with columns `N_target`, `MAS_cap`,
  `MAS_ok`, `N_total_kg` and an optional `balance_error` message. When
  `p_balance = TRUE` or `k_balance = TRUE` the P2O5 and K2O balances
  are computed too (using `olsen_value` and `k_value` columns).
  Italian and English aliases for crops and categorical inputs are both
  accepted. An `output` path writes the enriched layer back to disk.

* New Shiny tab "Farm / Azienda" shows an interactive Leaflet map of
  the plots coloured by N target, KPIs for total ha / total kg N /
  MAS breaches, a per-plot N* bar chart with the ZVN 170 kg/ha
  reference, and the enriched layer can be downloaded as GeoJSON or
  a summary CSV.

* New runnable example `system.file("extdata/example_farm.geojson",
  package = "NFert")`: a 35.5 ha fictitious farm with 8 plots in the
  Pianura Padana, carrying all the columns needed by `N_balance()` so
  the workflow can be exercised end-to-end without external data.

### Dependencies

* Added `sf` and `leaflet` to Suggests (lazy-loaded by
  `farm_balance()` and the Shiny tab only).

## Version 0.10.0 (2026-04-24) - Shiny web interface

### New features

* `run_app()` launches a full-featured Shiny interface that exposes the
  balance, distribution, precision and spatial modules of NFert through
  interactive forms and maps. The app ships with six tabs (Welcome, N
  balance, P & K balance, Distribution plan, Precision N, Spatial
  balance), live MAS and 170 kg N ha-1 ZVN validation, per-pixel VRT
  map preview and a one-click Sentinel-2 -> NNI pipeline driven by
  `compute_NNI_from_S2()`. A dedicated "Research mode" toggle in the
  navbar exposes coefficient overrides and intermediate balance terms
  for advanced users.

* Shiny module layout under `inst/shinyapp/`, with one file per module
  in `modules/` and shared assets in `www/` (custom.css follows the
  same colour palette as the scientific article).

### Dependencies

* Added `shiny (>= 1.7.0)`, `shinyjs`, `DT` and `ggplot2` to Suggests
  (lazy-loaded by `run_app()` only).

## Version 0.9.0 (2026-04-24) - Crop-aware S2->NNI pipeline

### New features

* New `compute_NNI_from_S2()` end-to-end pipeline: takes the LAI, Cm and
  canopy-N rasters returned by `estimate_biophysical()`, looks up the
  crop-specific parameters with `crop_params_NNI()`, applies the leaf-to-
  total biomass partitioning, the N:Chl conversion (or the direct
  protein path), the FVC + SCL masking and the critical-N dilution
  curve, and returns a list of SpatRasters with W, N_actual, N_crit,
  NNI and a categorical zone map (1 deficient / 2 optimal / 3
  excessive). A single call goes from Sentinel-2 traits to an actionable
  zone map.

* New `crop_params_NNI()` exposes the first-guess defaults for eight
  crops (wheat, maize, rice, barley, rapeseed, sorghum, sunflower,
  soybean) with all seven parameters needed by the pipeline: dilution
  coefficients a/b, biomass lower bound w_min, leaf allocation
  alpha_leaf, N:Chl ratio k_NChl and FVC cutoff fvc_min. The function
  accepts Italian aliases ("frumento", "mais", "orzo", ...) and
  documents the literature sources and the calibration caveats (15-30\%
  bias if alpha_leaf and k_NChl are not locally calibrated).

### Changes

* `biophysical_to_NNI_inputs()` now accepts `alpha_leaf` and `k_NChl`
  arguments so the leaf-to-total partitioning and the chlorophyll path
  are explicit; the previous version conflated leaf and total biomass.
  Most users should migrate to the higher-level
  `compute_NNI_from_S2()`.

## Version 0.8.0 (2026-04-24) - GPR biophysical retrieval from Sentinel-2

### New features

* New `estimate_biophysical()` applies pre-trained Gaussian Process
  Regression (GPR) models to a 10-band Sentinel-2 L2A surface-reflectance
  raster (B02, B03, B04, B05, B06, B07, B08, B8A, B11, B12) and returns
  canopy-level biophysical maps: leaf area index `LAI`, leaf dry-matter
  content `Cm`, canopy water content `Cw`, fractional vegetation cover
  `FVC`, leaf chlorophyll `Cab`, the classic pyeogpr `laiCab` product
  and two canopy-N products `CNC_Cab` / `CNC_Cprot`. The implementation
  is a pure-R port of the `pyeogpr` inference pipeline (Estevez et al.,
  2022) validated at correlation 1.0 against the reference Python code
  on a 200-pixel benchmark (relative error < 1.4e-8). Depends only on
  `terra` and `jsonlite`. Models are loaded from user-supplied JSON
  files, so the module can be used with any additional PROSAIL-trained
  GPR variable without touching the source.

* New `biophysical_to_NNI_inputs()` helper converts the GPR outputs
  (`LAI`, `Cm`, `CNC_Cprot`) into the two layers required by
  `compute_NNI()` (aboveground dry biomass `W` and plant N concentration
  `N_actual`), closing the pipeline
  Sentinel-2 -> canopy traits -> NNI map -> VRT modifier.

### Dependencies

* Added `terra` and `jsonlite` to `Suggests` (loaded on demand by
  `estimate_biophysical()` via `requireNamespace()`).

## Version 0.7.0 (2026-04-19) - Remote sensing diagnosis

### New features

* New `compute_vi()` multi-index engine: computes NDVI, NDRE, GNDVI,
  CIred-edge, MCARI and MSAVI2 from a multi-band `RasterStack`
  (Sentinel-2 L2A or UAV multispectral) with configurable band mapping
  and optional integer-DN rescaling (`scale_factor`). All existing
  variable-rate functions (`variable_rate_N()`,
  `estimate_N_rate_from_calibration_curve()`,
  `estimate_N_rate_from_holland_schepers()`) now accept any
  normalised index on a 0-1 scale, so users can switch from NDVI to
  red-edge indices transparently in mid- to late-vegetative stages
  where NDVI saturates (Clarke 2001; Li 2014; Cao 2015).

* New `compute_NNI()` implements the Nitrogen Nutrition Index of
  Lemaire & Gastal (1997): NNI = N_actual / N_c, where
  N_c = a * W^(-b) is the species-specific critical N dilution curve.
  Curves bundled for wheat (Justes 1994), maize (Plenet & Lemaire
  2000), rice (Sheehy 1998), rapeseed (Colnenne 1998), grass (Duru
  1997), sorghum (van Oosterom 2010) and sunflower (Debaeke 2012).
  Accepts scalar/vector/`RasterLayer` inputs and returns the matching
  output type.

* New `diagnose_N_status()` wraps `compute_NNI()` and turns continuous
  NNI into three interpretable classes (deficient / optimal /
  excessive) with user-configurable thresholds. Returns per-pixel
  class raster and aggregated counts for diagnostic maps.

* New `critical_N_curve()` returns the `(a, b, W_min)` coefficients of
  the critical-N dilution curve for a given crop, supporting both
  English and Italian synonyms (frumento, mais, colza, riso, sorgo,
  girasole, prato).

* New vignette `remote-sensing-diagnosis` walking through the full
  diagnosis-to-prescription loop: multi-band stack -> multi-index
  comparison -> NNI diagnosis -> variable-rate prescription guided by
  the NNI classes.

## Version 0.6.0 (2026-04-18) - Spatial nitrogen balance

### New features

* New `spatial_N_balance()` applies `N_balance()` pixel-by-pixel to
  a `RasterStack` of soil properties (TN, SOM, Clay, Sand, CNratio),
  returning a `RasterStack` of spatially-resolved balance terms
  (A, B, C1, C2, D, E, F, Forg, G, N_to_apply).
* Bundled real soil-property rasters for a 12-ha arable field near
  Cremona (Northern Italy) in `inst/extdata/`:
  `Cremonesi_TN.tif`, `Cremonesi_SOM.tif`, `Cremonesi_Clay.tif`,
  `Cremonesi_Sand.tif`, `Cremonesi_Silt.tif`, `Cremonesi_CNratio.tif`
  (~3.5 m resolution, EPSG:4326).
* New vignette `spatial-balance` demonstrating the full workflow:
  load rasters -> `spatial_N_balance()` -> synthetic NDVI ->
  `variable_rate_N(method = "holland")` -> VRT prescription.

## Version 0.5.1 (2026-04-16) - Shiny dashboard removed

### Removed

* `run_NFert_app()` and the bundled Shiny dashboard (`inst/shiny/app.R`)
  have been removed. The package is now a scripting-only R API.
* `shiny`, `bslib`, `DT`, `plotly` and `leaflet` removed from
  Suggests. The core NFert API keeps a single hard dependency
  (`raster`), and Suggests are now limited to `testthat`, `knitr`
  and `rmarkdown`.

## Version 0.5.0 (2026-04-15) - Precision fertilization wrapper

### New features

* New `variable_rate_N()` wrapper that accepts an NDVI `RasterLayer`
  plus a whole-field N dose and returns a spatial prescription under
  a mass-balance constraint (mean rate = `n_dose`, bounded by
  `minN` / `maxN`). Supported methods: `"calibration"` (two- or
  three-point linear regression between user-defined N rates and
  reference NDVI) and `"holland"` (Holland & Schepers
  sufficiency-index redistribution, default
  `NDVI_ref = quantile(ndvi, 0.95)`).

## Version 0.4.0 (2026-04-15) - English-only naming (BREAKING)

* Italian column names and dataset names renamed to English
  equivalents. Italian originals are preserved in `_it` companion
  columns where helpful.
* Crops are now bilingual: new `crop_en` column (54 curated English
  translations, fallback to Italian for the remaining DPI 2026
  entries) plus a `resolve_crop()` helper that accepts either form
  (case-insensitive). `list_crops()` returns the mapping.
* Italian function names kept as backward-compatible aliases
  (`scheda_N()` / `scheda_PK()`).

## Version 0.3.0 (2026-02) - Full P+K + scheda

* Full P2O5 and K2O balance (`P_balance()`, `K_balance()`).
* Scheda a dose Standard for N and PK.
* Fertilization distribution plan (`plan_distribution()`) with organic
  and mineral fertilisers, DPI 2026 efficiency matrix and ZVN 170
  kg N/ha check.
* End-of-cycle soil P and K estimation.
* Soil chemistry classifiers: pH, carbonate, CEC, Mg/K, K/CEC, SOM,
  maximum SO input.
* Alignment with Fert_Office v1.26 (Febbraio 2026).

## Version 0.1.0

* Initial release: N balance following DPI Emilia-Romagna 2018/2020.
