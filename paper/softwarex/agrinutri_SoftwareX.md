---
title: "agrinutri: an R package for multi-scale nutrient balances and variable-rate fertiliser prescriptions"
bibliography: references.bib
link-citations: true
---

**Michele Croci**^a,\*^, **Andrea Ferrarini**^a^, **Andrea Fiorini**^a^, **Giorgio Impollonia**^a^, **Manuele Ragazzi**^a^, **Nicolaj Franceschi**^a^, **Vincenzo Tabaglio**^a^, **Stefano Amaducci**^a^

^a^ Department of Sustainable Crop Production (DI.PRO.VE.S.), Università Cattolica del Sacro Cuore, via Emilia Parmense 84, 29122 Piacenza, Italy

^\*^ Corresponding author: michele.croci@unicatt.it

# Abstract

Nutrient balances set fertiliser doses one field at a time, but the same balance is needed for a whole farm, a territory and the cells of a variable-rate map. agrinutri is an open-source R package that runs one nitrogen, phosphorus and potassium balance at all these scales, reports every term and the N~2~O, NH~3~ and CO~2~ emissions of the dose, and keeps the coefficients as replaceable tables. A Sentinel-2 module turns the Nitrogen Nutrition Index into variable-rate prescriptions that keep the balance dose as their field mean. Examples run the balance on 17,332 fields of a plain, a farm, one field through its rotation and the cells of a prescription.

# Keywords

Fertilisation planning; Nitrogen; Nitrous oxide; Ammonia; Precision agriculture; Sentinel-2

```{=openxml}
<w:p><w:r><w:br w:type="page"/></w:r></w:p>
```

# Code metadata

| Nr | Code metadata description | Metadata |
|----|-----------------------|--------------------------------------|
| C1 | Current code version | v1.4.0 |
| C2 | Permanent link to code/repository used for this code version | https://github.com/mcroci/agrinutri/tree/v1.4.0 |
| C3 | Permanent link to reproducible capsule | https://doi.org/10.5281/zenodo.24724022 |
| C4 | Legal code license | MIT License |
| C5 | Code versioning system used | git |
| C6 | Software code languages, tools and services used | R |
| C7 | Compilation requirements, operating environments and dependencies | R ≥ 4.0; imports terra; optional (Suggests): sf, jsonlite, xml2, curl, Rquefts, limSolve, geodata, shiny, shinyjs, DT, ggplot2, patchwork, leaflet; tested on Windows, macOS and Linux |
| C8 | If available, link to developer documentation/manual | https://mcroci.github.io/agrinutri/ |
| C9 | Support email for questions | michele.croci@unicatt.it |

# 1. Motivation and significance

Most nitrogen fertiliser recommendations rest on a predictive balance: the crop demand for an expected yield, minus the nitrogen the soil supplies, plus the losses, minus the credits from the previous crop, past manure and atmospheric inputs. The method was formulated independently in the United States and in France [@stanford1973; @meynard1981], was later made dynamic in decision tools such as AzoFert [@machet2017] and extends to phosphorus and potassium. Its known weak point is the expected yield, which the user must set in advance [@lory2003; @ravier2016].

The method is also the reference structure of European fertilisation schemes. The Nitrates Directive requires fertiliser limits based on a balance between the foreseeable crop requirement and the nitrogen supplied by soil and fertilisers [@nitrates1991], and the Common Agricultural Policy requires Member States to offer farmers a digital tool that computes a nutrient balance at field scale [@eu2021_2115]. Countries fill this structure with their own coefficients. A comparison of ten European schemes found that France, Italy and Spain use an explicit balance, whereas Germany, the Netherlands, the United Kingdom and Ireland use corrected standards or soil indices; for the same wheat field the recommended doses differed by about 100 kg N ha^−1^, mostly because of the reference values rather than the equations [@jordanmeille2023]. The same seven-term equation is written in several Italian regional guidelines [@lazio2025; @dpi2026].

The tools that compute such balances are web services or spreadsheets, such as webBESyD [@donauer2025] and AzoFert [@machet2017], or national algorithms run as services of the FaST platform [@fastplatform; @villalobos2020]. Process-based crop models simulate nitrogen in detail but need calibration and are not the method that recommendations prescribe [@jones2003; @keating2003; @brisson2003]. Sensor-based variable-rate methods modulate a dose that comes from elsewhere but do not compute it [@holland2010; @vizzari2019; @santaga2021], and farm calculators such as the Cool Farm Tool estimate N~2~O and NH~3~ from a dose that the user enters [@hillier2011]. To our knowledge, no open tool combines four uses: computing the balance in batch over fields, years or soil-map pixels; linking the balance dose to satellite diagnosis and to variable-rate machinery without changing the total that the plan justifies; inspecting every term and coefficient; and reporting the emissions of the recommended dose (Table 1). The 2021 review of OVERSEER in New Zealand showed the risk of a nutrient budget model that users cannot inspect; the Parliamentary Commissioner for the Environment called its findings devastating [@pce2021]. Compatibility with the schemes that advisors already use is one factor in whether they adopt a decision tool [@rose2016].

Table: Table 1. Tools that compute or use a fertiliser dose, as described in the cited sources (–: not described).

| Tool | Form | Dose from a balance | Scripted batch use | Variable-rate map | Emissions |
|------------|------------|----------|----------|----------|----------|
| AzoFert [@machet2017] | decision-support software, plot level | yes (dynamic balance) | – | – | – |
| webBESyD [@donauer2025] | web application with programming interface | yes (German ordinance) | through the interface | – | humus and carbon balances |
| FaST [@fastplatform; @villalobos2020] | web and mobile platform | national algorithms as services | – | – | – |
| Cool Farm Tool [@hillier2011] | web calculator | no (dose entered by the user) | – | – | yes |
| agrinutri | R package | yes, every term returned | yes (fields, years, pixels) | yes, field mean kept at the balance dose | N~2~O, NH~3~, CO~2~ |


agrinutri addresses these uses as an open R package [@rcore2025]. Each balance term has its own function, each coefficient table is a replaceable dataset, and the same balance runs per field, per year or per pixel and feeds Nitrogen Nutrition Index (NNI) prescriptions exported in ISOXML. The default coefficients are those of the integrated production guidelines of Emilia-Romagna (Italy) [@dpi2026]; replacing the tables adapts the package to another scheme without changing the code. Advisors can compute traceable plans for every field of a farm in one run, researchers can embed the recommended dose in multi-year or spatial analyses, and the term-by-term output can support teaching.

# 2. Software description

## 2.1. Software architecture

agrinutri is a pure-R package whose only hard dependency is terra [@terra2024]; spatial vectors (sf), the Gaussian-process models (which need jsonlite) and the Shiny interface are optional. It exports 83 functions and 42 lazy-loaded datasets (Fig. 1).

![Fig. 1. agrinutri architecture. Inputs (top) feed the nutrient balance, built from one function per balance term and checked against crop maximum doses; the same balance runs per plot, per year or per pixel, and `N_footprint()` converts its doses into emissions. The remote-sensing module derives canopy traits and the Nitrogen Nutrition Index from Sentinel-2 or unmanned aerial vehicle (UAV) imagery (GPR: Gaussian-process regression; LAI: leaf area index; Cm: leaf dry matter; CNC: canopy N content). The variable-rate functions redistribute the balance dose N\* in space while keeping its field mean, and export machine files. All coefficients are editable R tables (dashed).](figures/fig1_architecture.pdf){width=16cm}

The nitrogen balance is N = A − B + C + D − E − F − G, where A is crop demand (unit uptake × expected yield), B the soil supply from organic-matter mineralisation and readily available N, C the leaching losses in autumn–winter and at the end of winter, D immobilisation and dispersion, E the residues of the previous crop, F the residual effect of organic fertilisation in previous years and G atmospheric deposition plus biological fixation. Each term has its own exported function (`calc_crop_N_demand()`, `soil_fertility()`, `leaching_loss()`, `calc_N_immobilization_loss()`, `nitrogen_from_previous_crop_residues()`, `organic_previous_years_N()`, `natural_contribution()`). `N_balance()` composes them and returns every term, so a dose can be traced line by line. `calculate_N_fertilization()` then applies the share of the balance admitted for the crop phase and a crop ceiling (zero for legumes), and subtracts the current-year organic N. The residues of the previous crop enter E as a credit, except maize stalks, whose immobilisation is counted in D. The coefficients sit in datasets such as `uptake_table` (unit uptake, 234 crop entries) and `mas.table` (crop maximum doses).

## 2.2. Software functionalities

The main functionalities are grouped in Table 2.

Table: Table 2. Main functionalities of agrinutri 1.4.0.

| Area | Functions |
|------------|------------------------------------|
| Nitrogen balance | `N_balance()`, `calculate_N_fertilization()` and one function per term |
| P~2~O~5~ and K~2~O balances | `P_balance()`, `K_balance()`, availability classes, end-of-cycle soil P and K |
| Standard-dose scheme | `dose_standard_N()`, `dose_standard_PK()` |
| Limits and plan | `get_MAS()`, `check_MAS()` (crop maximum dose), `plan_distribution()` (organic and mineral fertilisers, optional check of livestock N against 170 kg N ha^−1^) |
| Soil | texture triangle and texture groups, pH, carbonates, CEC, organic matter; `soilgrids_input()` for SoilGrids 2.0 layers [@poggio2021] |
| Scale | `farm_balance()` (one row per plot or year), `spatial_N_balance()` (one balance per pixel) |
| Emissions | `N_footprint()` (N~2~O, NH~3~, CO~2~ of urea and of fertiliser production), `residue_N_ipcc()`, `ipcc_climate()` |
| Remote sensing | `s2_scenes()`, `s2_download()` (scene search and download), `compute_vi()` (six indices), `estimate_biophysical()`, `compute_NNI_from_S2()`, `diagnose_N_status()` |
| Variable rate | `variable_rate_N()`, `build_strip_prescription()`, `design_strip_trial()` (on-farm rate trial) |
| Coefficient tables | 42 datasets; `agrinutri_tables()` replaces any of them for the session |
| Export and interface | `export_prescription()` (ISOXML, Shapefile, GeoJSON, KML, GeoPackage, John Deere, Trimble), `run_app()` |

The P~2~O~5~ and K~2~O balances follow the same structure. Their doses depend on the availability class of Olsen P and exchangeable K for the texture group: enrichment, maintenance or reduction, with a carbonate-dependent P immobilisation factor and a clay-dependent K leaching term.

The remote-sensing module goes from a Sentinel-2 Level-2A scene to a nitrogen diagnosis. `s2_scenes()` lists the scenes over a field in a period, with the share of the field free of clouds and its median NDVI, from the public Microsoft Planetary Computer catalogue; `s2_download()` writes the chosen scene, cut to the field, in the format the next step reads. `estimate_biophysical()` is an R port of the Sentinel-2 Level-2A Gaussian-process regression models of the pyeogpr library [@kovacs2025; @estevez2022], a retrieval approach reviewed by Verrelst et al. [-@verrelst2015]. It estimates leaf area index, leaf dry matter, chlorophyll and canopy nitrogen content, and processes rasters in blocks to limit memory use. `compute_NNI_from_S2()` combines these traits into the NNI, the ratio of actual to critical N concentration along the critical dilution curve of the species [@lemaire1997; @plenet1999]. The same call classes the map into deficient (< 0.9), optimal and luxury (> 1.1) zones [@houles2007]; `diagnose_N_status()` does the same from measured N content and biomass.

The variable-rate functions turn a vegetation index, such as the normalised difference vegetation index (NDVI), or an NNI map into rates with a calibration ramp, the sufficiency index of Holland and Schepers [-@holland2010], quantile classes or NNI zones. Whatever the method, the rates are rescaled so that their area-weighted mean equals the balance dose N\* within user bounds: the map changes where nitrogen goes, not how much. `build_strip_prescription()` tiles a field along the A–B line of the machine, in the local UTM zone so that working width and cell length are true ground distances, and `design_strip_trial()` turns some of its machine passes into an on-farm rate trial.

`N_footprint()` converts a plan into emissions per hectare and per tonne of product: direct and indirect N~2~O from mineral fertilisers, organic inputs and crop residues with the Tier 1 factors of IPCC [@ipcc2019] or the national means of the Italian inventory [@ispra2026], NH~3~ by fertiliser type and soil pH [@emep2023], and the CO~2~ of urea hydrolysis and of fertiliser production [@hoxha2018]. Its factors are replaceable tables, like the balance coefficients. Because these methods are linear in N, a prescription that keeps the field mean also keeps the emissions of the field: the footprint responds to the dose and to the fertiliser, not to their distribution.

`run_app()` opens a Shiny interface, in English or Italian, that runs the same functions without code, from the balance of one field to the Sentinel-2 scene search, the farm map and the prescription (Fig. 2); a public instance runs at https://01a231b5-ca65-c694-f802-9c8420aff04d.share.connect.posit.cloud/.

![Fig. 2. The web interface opened by `run_app()`, on the data of Sections 3.3 and 3.4. (a) Farm tab with the bundled layer of the CERZOO farm uploaded: balance dose of each field on an aerial base map, farm totals (fields, area, nitrogen, fields above the crop maximum dose, emissions of the doses applied as urea) and the dose by field. (b) Precision N tab on field F02: search of the Sentinel-2 scenes of 20 July–15 August 2025, Nitrogen Nutrition Index of 29 July 2025, its distribution and the area of the NNI zones; the interface computes the NNI on the whole field, without the 10 m inward buffer of Fig. 6, so its zone shares differ from those of Section 3.4. Base map: Esri World Imagery.](figures/fig2_app.pdf){width=16cm}

## 2.3. Quality assurance

The default coefficients follow the regional guidelines, and the documentation lists where the implementation departs from the printed text, for example in the mineralisation rates of sandy soils. The test suite covers every balance term, the crop maximum dose checks, the exact mass balance of the prescriptions, the emission calculations and the export formats, and runs on Windows, macOS and Linux through continuous integration; it also checks every N, P and K term against the values that the reference spreadsheet of the guidelines (Fert_Office v1.26) computes for 400 random field scenarios, within 10^−6^ kg ha^−1^.

# 3. Illustrative examples

The same balance runs at every scale (Fig. 3): one call, a territory of thousands of fields, a farm, and the cells of a single field. The examples follow this sequence on the Po plain near Piacenza (Italy), from the plain to the experimental farm of the university.

![Fig. 3. The same balance at three scales, crop year 2025, on one dose scale: (a) a 16 km × 16 km window of the Piacenza plain, one balance per field (grey: no estimate); (b) the eight fields of the CERZOO farm (Section 3.3); (c) the 24 m × 30 m cells of the prescription of field F02 (Section 3.4). Each orange box is the extent of the next panel.](figures/fig2_scales.pdf){width=16cm}

## 3.1. A field balance

A durum wheat field at 6 t ha^−1^ on a silt-loam soil with imperfect drainage, after maize with stalks removed:

```r
library(agrinutri)
bal <- N_balance(expected_yield_tons_ha = 6, crop = "Durum wheat (grain)",
  ccp = "Autumn-winter crop >150 days", sand = 15.5, clay = 18.5,
  Ntot = 1.5, SOM = 2, CN = 7.73, oxygen_availability = "Slow",
  winter_rain = 150, start_spring_rain = 0, prev_crop = "Maize stalks removed",
  source = "None", location = "Isolated plain", forg_quantity = 0)
calculate_N_fertilization(bal)            # 145.5 kg N/ha
check_MAS("Durum wheat (grain)", 145.5)   # crop maximum dose 190 kg N/ha
P_balance(6, "Durum wheat (grain)", olsen_value = 15, olsen_unit = "P2O5",
          clay = 18.5, sand = 15.5, total_carbonate = 15)   # 100.3 kg P2O5/ha
```

The returned object lists A = 186.6, B = 70.2, C = 0, D = 38.1, E = F = 0 (stalks removed) and G = 9.0 kg N ha^−1^, so that N = 186.6 − 70.2 + 38.1 − 9.0 = 145.5.

## 3.2. A territory

Because the inputs are columns, a whole plain is one call to `farm_balance()`. The fields were delineated from Sentinel-2 with Fields of The World [@kerner2024ftw]; their crops were estimated from AlphaEarth satellite embeddings [@brown2025alphaearth]; soil inputs are field means of the regional 0–30 cm maps of clay, sand, organic carbon, total nitrogen, Olsen P and exchangeable K [@rer_soil; @ungaro2025]; rainfall from October to January and in February comes from the ERA5 reanalysis [@hersbach2020]; and expected yields are the provincial yields [@istat_coltivazioni], or reference yields where these are missing. The 126,667 field-year balances of the 17,332 fields of the plain, from 2019 to 2026, ran in about five minutes on eight cores. The requirement of the mapped fields, before any credit for current-year organic fertilisers, ranged from 8.2 to 11.4 kt N per year over 56,000 to 72,000 ha with a known crop (Fig. 4). As the leaching term C implies, it followed the October–January rainfall (correlation 0.93 with the mean dose; n = 8 years), and in the wet winter of 2021 the balance exceeded the crop maximum dose on 44 percent of the area. At a station of the plain, ERA5 rainfall exceeded the recorded value from October 2024 to January 2025 (463 against 301 mm), so these totals may be an upper bound.

![Fig. 4. The territory through the years: the mapped fields of the Piacenza plain, 2019–2026. (a) N requirement by crop, with the October–January rainfall (line); (b) mean dose of the plain against that rainfall, coloured by the share of the area where the balance exceeds the crop maximum dose.](figures/fig3_territory.pdf){width=16cm}

## 3.3. A farm and one field through the years

The farm is CERZOO, the 32.1 ha experimental farm of the Università Cattolica del Sacro Cuore near Piacenza, with eight fields. In 2025 three carried silage maize, four a second maize crop and one soft wheat. Texture, organic matter and C/N are one value per field, Olsen P and exchangeable K come from the regional maps [@rer_soil], and the rainfall from ERA5 [@hersbach2020]. Expected yields are the last yield-monitor yields of the same crop on the field, or reference yields. With no fertilisation register for these years, all doses exclude organic fertilisers. `farm_balance()` appends the dose, the check against the crop maximum dose and the total nitrogen per field: the farm needs 7.2 t of nitrogen before the crop maximum doses are applied, against 6.2 t from the standard-dose scheme (`dose_standard_N()`; Figs. 3b and 5a). The silage maize needs 274 to 284 kg N ha^−1^ against a standard 240, and F01 exceeds its crop maximum dose of 280. The soft wheat needs 193, above its maximum of 180. Maize after alfalfa (F06) receives an 80 kg N ha^−1^ credit (term E) and needs 104. `N_footprint()` turns these doses into emissions (Fig. 5b). Applied as urea, with irrigated maize, the balance doses of the farm emit 50.7 t CO~2~e (N~2~O, urea hydrolysis and fertiliser production) and the standard doses 43.3 t. Both totals use the dry IPCC climate class of the farm (2019–2025 mean ERA5 rainfall 967 mm, reference evapotranspiration 1006 mm) and would rise by about 77 percent in the wet class. With calcium ammonium nitrate instead of urea, and assuming soils above pH 7, the ammonia lost falls from 1.5 to 0.4 t NH~3~. `plan_distribution()` then splits a dose between organic and mineral fertilisers: for F09 in 2025, 30 t ha^−1^ of dairy slurry bring 153 kg N ha^−1^, of which 24, 36 or 48 percent counts depending on the distribution efficiency, so mineral N makes up 237, 219 or 199 kg N ha^−1^.

Field F09 carried silage maize in 2023, barley silage followed by a second maize in 2024, and silage maize again in 2025 (Fig. 5c). With the soil fixed, the balance dose ranged from 166 kg N ha^−1^ for the barley to 273 for the maize of 2025, and the double crop of 2024 needed 365 kg N ha^−1^ in one year. The October–January and February rainfall set a leaching term C of 38 to 55 kg N ha^−1^. The expected yields, from the reference yield or the previous measurement, were within about 3 percent of the yields measured on the field (66.8, 43.6 and 68.2 t ha^−1^ of fresh silage maize). The P~2~O~5~ and K~2~O balances run on the same inputs (Fig. 5d): Olsen P and exchangeable K are both in the high class, and the doses ranged from 64 to 100 kg P~2~O~5~ ha^−1^ and from 75 to 173 kg K~2~O ha^−1^.

![Fig. 5. The CERZOO farm and one field through the years. (a) Balance terms of the eight fields for the crop of 2025 (Section 2.1), demand and losses to the right and supplies to the left, with the balance dose and the standard dose; F01 and F05 exceed their crop maximum doses of 280 and 180 kg N ha^−1^. (b) Emissions of the balance and standard doses of the same fields applied as urea, in the dry IPCC climate class: N~2~O, CO~2~ of urea hydrolysis and fertiliser production. (c) N balance of field F09 crop by crop, 2023–2025, with the crop maximum dose (none for barley silage); under each crop the October–January + February rainfall (ERA5). (d) P~2~O~5~ and K~2~O doses of F09 for the same crops.](figures/fig4_farm_field.pdf){width=16cm}

## 3.4. Within the field

Field F02 (4.5 ha), maize as a second crop in 2025, illustrates the remote-sensing chain on the Sentinel-2 Level-2A scene of 29 July 2025, in the top-dressing window. A few calls go from the image to an ISOXML task file; the target is the balance dose of the field, N\* = 200 kg N ha^−1^, and the cell doses may range between 80 and 120 percent of it, below the crop maximum dose:

```r
field <- sf::st_read("field.geojson")
s2    <- s2_download(field, date = "2025-07-29", dest = "s2_20250729.tif")
bio   <- estimate_biophysical(s2, output_dir = tempdir(),
                              variables = c("LAI", "Cm", "CNC_Cprot", "FVC"))
nni   <- compute_NNI_from_S2(bio$LAI, bio$Cm, bio$CNC_Cprot, cnc_layer = "CNC_Cprot",
                             crop = "maize", fvc = bio$FVC)
rx    <- build_strip_prescription(field, machine_width = 24, cell_length = 30,
                                  variability = "nni", nni_raster = nni$NNI,
                                  n_target = 200.1, min_dose = 160.1, max_dose = 240.1,
                                  edge_buffer = 10)
export_prescription(rx, "TASKDATA", format = "isoxml")
```

The median leaf area index is 2.9 and the median NNI 1.05. Of 422 pixels with a valid NNI (biomass of at least 1 t ha^−1^), 312 are optimal, 67 in luxury consumption and 43 deficient (Fig. 6). Most deficient pixels lie along the headlands, inside the 10 m buffer that excludes pixels mixing crop and margin, so the example shows the mechanics of the chain rather than an agronomic diagnosis. After the mass balance, 7 deficient cells receive 240.1 kg N ha^−1^, 6 luxury cells 160.7, and the 62 optimal cells, with the 5 cells without a valid NNI, 200.9, so that the area-weighted mean stays at 200.1 kg N ha^−1^. Two days later, from the other orbit, the median NNI was 1.13, so the retrieved NNI is better read as relative status within the field than as an absolute diagnosis.

![Fig. 6. How the prescription of field F02 is built (Sentinel-2 Level-2A, 29 July 2025; N\* = 200 kg N ha^−1^, bounds 160–240): (1) the scene; (2) leaf area index retrieved by Gaussian-process regression; (3) Nitrogen Nutrition Index; (4) NNI zones (deficient < 0.9, optimal, luxury > 1.1; dashed: the 10 m inward buffer); (5) the 24 m × 30 m machine grid; (6) first dose of each cell from its zone; (7) doses after the mass balance, field mean 200.1, as written to the ISOXML task file by `export_prescription()`.](figures/fig5_prescription.pdf){width=16cm}

The spatial patterns of the other ways of distributing the dose can be compared on the same cells (Fig. 7); their agronomic effects are not assessed here. The calibration ramps move nitrogen towards low-vigour or high-vigour areas: a line between two anchors as far apart as the 5th to 95th percentile range of the cell NDVI (NDVI 0.74 and 0.94), flat at the dose bounds beyond them; the quantile classes turn the NDVI into five steps; and the Holland–Schepers sufficiency index follows a curve on the NDVI, with the 95th percentile of the field NDVI as the well-fertilised reference. The balance dose can also be tested in the field: `design_strip_trial()` turns six machine passes into full-length strips at 160, 200 and 240 kg N ha^−1^, in two randomised blocks, and rescales the other cells so that the field total does not change; the trial is exported with the same machine file. Yield-monitor data from such strips can be analysed with geostatistical tools [@jin2021ofe]; no trial results are reported here.

![Fig. 7. Precision-agriculture methods on field F02 (2025), all redistributing the balance dose N\* = 200 kg N ha^−1^ within 80 to 120 percent of it, on 24 m × 30 m cells: (a) on-farm rate trial, three rates in full-length strips and two randomised blocks; (b, c) calibration ramps on the NDVI of 29 July 2025, inverse and direct; (d) five NDVI quantile classes; (e) Holland–Schepers sufficiency index, computed per pixel and averaged to the cells. The map from Nitrogen Nutrition Index zones is panel 7 of Fig. 6. Every map keeps the area-weighted mean at 200 kg N ha^−1^.](figures/fig6_strategies.pdf){width=16cm}

# 4. Impact

agrinutri turns a nutrient balance into a reusable component.

**New research questions.** As a function rather than a set of spreadsheet cells, the balance can be called more than 100,000 times inside other analyses (Section 3.2). Questions that become practical include how the nitrogen requirement of a region follows the weather of each year; how the dose responds to the uncertainty of the soil maps, which `soilgrids_input()` returns as standard-deviation layers; how prescription methods compare when the field total is held constant; how N~2~O and NH~3~ emissions differ between balance and standard doses; and, with `design_strip_trial()`, whether the balance dose holds in on-farm trials across many farms.

**Existing questions and daily practice, at each scale.** At the field, an advisor turns a file of soil analyses into a traceable N, P and K plan with its crop maximum dose check and the emissions of the dose; open SoilGrids layers [@poggio2021] can supply the soil inputs of the N balance where analyses are missing. At the farm, the same run gives the nitrogen of every plot, and `plan_distribution()` splits each dose between organic and mineral fertilisers. At the territory, agencies and researchers can map the nitrogen requirement of a region year by year, as in Section 3.2, and `N_footprint()` could add the emissions of those doses. Within the field, a sensor-driven prescription moves the dose without changing the nitrogen total that the plan justifies. At every scale the script and its version history record how a recommendation was obtained.

**Transferability.** Since the coefficient tables are data, the package can be re-parameterised for other schemes that use the same balance structure, such as other Italian regional guidelines [@lazio2025]; schemes based on corrected standards or soil indices [@jordanmeille2023] may be adapted by editing the term functions. `agrinutri_tables()` replaces any bundled table for the session: raising the unit N uptake of `uptake_table` by 10 percent raises the doses of field F09 by 15 to 26 kg N ha^−1^.

**Use.** agrinutri is public on GitHub with a documentation website, vignettes on bundled real data and continuous integration on three operating systems. The first tagged release dates from November 2026, so no usage figures are available yet.

**Limitations.** Batch and spatial runs need R: the web interface covers single fields and farms. The default coefficients are those of one region, and adapting other schemes means editing the tables and, where the rules differ, the term functions. The emissions use inventory factors, which ignore weather and soil within a climate class.

# 5. Conclusions

agrinutri is an open-source R package for the predictive nutrient balance of nitrogen, phosphorus and potassium. It applies the balance to fields, farms, years and soil maps, returns every term and the emissions of the dose, and links the balance dose to satellite diagnosis and to variable-rate prescriptions whose field mean equals that dose. Planned work covers parameter sets for other regional schemes, site-specific (Tier 2) emission factors and the coupling of the P and K balances with sensor data.

# Declaration of competing interest

The authors declare that they have no known competing financial interests or personal relationships that could have appeared to influence the work reported in this paper.

# CRediT authorship contribution statement

**Michele Croci:** Conceptualization, Methodology, Software, Validation, Formal analysis, Data curation, Visualization, Writing – original draft, Writing – review & editing. **Andrea Ferrarini:** Conceptualization, Methodology, Writing – review & editing. **Andrea Fiorini:** Validation, Writing – review & editing. **Giorgio Impollonia:** Methodology, Software, Writing – review & editing. **Manuele Ragazzi:** Validation, Resources, Writing – review & editing. **Nicolaj Franceschi:** Data curation, Writing – review & editing. **Vincenzo Tabaglio:** Supervision, Writing – review & editing. **Stefano Amaducci:** Conceptualization, Supervision, Resources, Project administration, Writing – review & editing.

# Declaration of generative AI and AI-assisted technologies in the writing process

During the preparation of this work the authors used Claude (Anthropic) to assist with code development, figure scripts, checks of data and references, and drafting and language editing of the manuscript. After using this tool, the authors reviewed and edited the content as needed and take full responsibility for the content of the publication.

# Funding

This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.

# Data availability

The code, the bundled example data and the scripts that produce the figures of this article (`paper/softwarex/`, including the territorial application of Section 3.2 in `paper/softwarex/piacenza/`) are available at https://github.com/mcroci/agrinutri under the MIT License [@agrinutri2026]. The eight field boundaries of the CERZOO farm (Sections 3.3 and 3.4), published with the farm's permission, with their crops, measured silage-maize yields and balance inputs, the crop sequence of field F09, the Sentinel-2 scene of 29 July 2025 over field F02 and a clip of the regional soil maps are bundled with the package (`?cerzoo`); the fields of Section 3.2 are distributed as aggregated results only; the regional soil maps [@rer_soil], Sentinel-2, ERA5 and provincial yield statistics are public.

# Acknowledgements

The authors thank the Sustainable Agriculture Service of the Emilia-Romagna Region for publishing the integrated production guidelines. This work contains modified Copernicus Sentinel data (2025) and Copernicus Climate Change Service information (ERA5 reanalysis, accessed through Open-Meteo).

# References
