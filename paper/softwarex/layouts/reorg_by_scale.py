"""One-off: reorganise Section 3 of the SoftwareX manuscript by scale (territory, farm, field, within field).
Run from paper/softwarex/:  python layouts/reorg_by_scale.py"""
import re

p = 'agrinutri_SoftwareX.md'
s = open(p, encoding='utf-8').read()


def rep(a, b):
    global s
    assert s.count(a) == 1, a[:70]
    s = s.replace(a, b)


def drop_figure(tag):
    global s
    i = s.index(tag)
    j = s.index('\n', i)
    s = s[:i].rstrip('\n') + '\n' + s[j:]


# ---- Section 2 ---------------------------------------------------------------------------------------------
rep('It exports 77 functions and 38 lazy-loaded datasets (Fig. 1).',
    'It exports 78 functions and 38 lazy-loaded datasets (Fig. 1).')
rep('| Variable rate | `variable_rate_N()`, `build_strip_prescription()` |',
    '| Variable rate | `variable_rate_N()`, `build_strip_prescription()`, `design_strip_trial()` (on-farm rate trial) |')
drop_figure('![Fig. 2. The Shiny interface')
rep('from the balance of one field to the farm map and the prescription (Fig. 2).',
    'from the balance of one field to the farm map and the prescription.')
rep('so that working width and cell length are true ground distances.',
    'so that working width and cell length are true ground distances, and `design_strip_trial()` turns some of its '
    'machine passes into an on-farm rate trial.')

# ---- Section 3 ---------------------------------------------------------------------------------------------
i = s.index('# 3. Illustrative examples')
j = s.index('# 4. Impact')
old3 = s[i:j]
sec31 = old3[old3.index('## 3.1. A field balance'):old3.index('## 3.2. A farm')]
k = old3.index('```r\nbio')
code36 = old3[k:old3.index('```\n', k + 5) + 4]

NSTAR = 'N\\*'
new3 = f'''# 3. Illustrative examples

The same balance runs at every scale (Fig. 2): one call, a territory of thousands of fields, a farm, and the cells of a single field. The examples follow this sequence on the Po plain near Piacenza (Italy).

![Fig. 2. The same balance at three scales, crop year 2024, on one dose scale: (a) a 16 km × 16 km window of the Piacenza plain, one balance per field (grey: no estimate); (b) the farm of four fields of Section 3.3; (c) the 24 m × 30 m cells of the prescription of plot P01 (Section 3.4). Each orange box is the extent of the next panel.](figures/fig2_scales.pdf){{width=16cm}}

{sec31}## 3.2. A territory

Because the inputs are columns, a whole plain is one call to `farm_balance()`. The fields were delineated from Sentinel-2 with Fields of The World [@kerner2024ftw]; their crops were estimated from AlphaEarth satellite embeddings [@brown2025alphaearth]; soil inputs are field means of the regional 0–30 cm maps of clay, sand, organic carbon, total nitrogen, Olsen P and exchangeable K [@rer_soil; @ungaro2025]; rainfall from October to January and in February comes from the ERA5 reanalysis [@hersbach2020]; and expected yields are the provincial yields [@istat_coltivazioni], or reference yields where these are missing. The 126,667 field-year balances of the 17,332 fields of the province, from 2019 to 2026, ran in about five minutes on eight cores. The requirement of the mapped fields, before any credit for current-year organic fertilisers, ranged from 8.2 to 11.4 kt N per year over 56,000 to 72,000 ha with a known crop (Fig. 3). It followed the October–January rainfall (correlation 0.93 with the mean dose; n = 8 years), and in the wet winter of 2021 the balance exceeded the crop maximum dose on 44 percent of the area. ERA5 rainfall exceeded a station record of the plain (463 against 301 mm, October 2024 to January 2025), so these totals are likely an upper bound.

![Fig. 3. The territory through the years: the mapped fields of the Piacenza plain, 2019–2026. (a) N requirement by crop, with the October–January rainfall (line); (b) mean dose of the plain against that rainfall, coloured by the share of the area where the balance exceeds the crop maximum dose.](figures/fig3_territory.pdf){{width=16cm}}

## 3.3. A farm and one field through the years

The illustrative farm is made of four neighbouring fields (46.7 ha), one for each crop of 2024, with the inputs of Section 3.2. `farm_balance()` appends the dose, the check against the crop maximum dose and the total nitrogen per plot: the farm needs 6.8 t of nitrogen before any organic fertiliser and before the crop maximum doses are applied (Fig. 4a, b). After processing tomato, soft and durum wheat receive a residue credit of 30 kg N ha^−1^ (term E) and need 134 and 105 kg N ha^−1^. The processing tomato reaches 193 kg N ha^−1^, above its crop maximum dose of 180, and is flagged. The standard-dose scheme (`dose_standard_N()`) gives one value per crop instead: 240 kg N ha^−1^ for maize against a balance of 175, 130 for processing tomato against 193. `plan_distribution()` then splits a dose between organic and mineral fertilisers: for P01 in 2024, 30 t ha^−1^ of dairy slurry bring 153 kg N ha^−1^, of which 26, 41 or 55 percent counts depending on the distribution efficiency, so urea makes up 135, 113 or 90 kg N ha^−1^.

The balance runs over years as easily as over plots. Plot P01 follows a wheat–processing tomato rotation, with maize in 2024 and, in 2026, a summer crop computed as soybean (Fig. 4c); 2025 and 2026 use reference yields, and the crop of 2026 is provisional. With the soil fixed, the balance dose of the non-legume crops ranged from 131 to 220 kg N ha^−1^. The October–January and February rainfall set a leaching term C of 40 to 62 kg N ha^−1^, and the previous crop sets the credits and losses: wheat after tomato receives 30 kg N ha^−1^ (term E), whereas durum wheat after maize in 2025 carries 40 kg N ha^−1^ more immobilisation (term D) and reaches 220 kg N ha^−1^. That dose, the 195 of durum wheat in the wet winter of 2021 and the 187 of processing tomato in 2020 exceed the crop maximum dose, which then sets the plan; the legume of 2026 has a ceiling of zero. The P~2~O~5~ and K~2~O balances run on the same inputs (Fig. 4d): the field-mean Olsen P of 17 mg kg^−1^ (as P) is in the high class (maintenance, 39 to 91 kg P~2~O~5~ ha^−1^), and the 88 mg kg^−1^ of exchangeable K (as K) on a loamy soil in the low class (enrichment, 118 to 164 kg K~2~O ha^−1^ and up to 300 for processing tomato). Around the farm the regional maps classify Olsen P as high or very high on 71 percent of the pixels and exchangeable K as low or very low on 81 percent.

![Fig. 4. The farm and one field through the years. (a) Mineral N dose of the four plots in 2024; the outlined plot exceeds its crop maximum dose. (b) Balance terms per plot, demand and losses to the right (A crop demand, C leaching, D immobilisation) and supplies to the left (B soil supply, E previous crop, F past organic inputs, G deposition and fixation), with the balance dose and the standard dose. (c) N balance of plot P01 through the rotation 2019–2026, with the crop maximum dose; under each crop the October–January + February rainfall (ERA5); the axis is cut at −130 (the 2026 term G is −208 kg N ha^−1^). (d) P~2~O~5~ and K~2~O doses of P01 over the same years.](figures/fig4_farm_field.pdf){{width=16cm}}

## 3.4. Within the field

In 2024 plot P01, the 8.6 ha maize field of Fig. 4, illustrates the remote-sensing chain on the Sentinel-2 Level-2A scene of 21 July 2024, with the maize at about the tenth leaf, in the top-dressing window. A few calls go from the image to an ISOXML task file; the target is the balance dose of the plot, {NSTAR} = 175 kg N ha^−1^, and the cell doses may range between 80 and 120 percent of it:

{code36}
The median leaf area index is 2.4 and the median NNI 1.11. Of 733 pixels with a valid NNI (biomass of at least 1 t ha^−1^), 408 are in luxury consumption, 239 optimal and 86 deficient (Fig. 5); `edge_buffer = 10` excludes the boundary pixels, which mix crop and margin, although low NNI still reaches about 30 m into the headlands. After the mass balance, 12 deficient cells receive 210, 49 optimal cells (and 38 without a valid NNI) 190.3 and 53 luxury cells 152.2 kg N ha^−1^; the area-weighted mean of the 152 cells is 175.0 kg N ha^−1^, so the map follows the diagnosis while the field total stays at the balance dose. Two days earlier, from another orbit, the median NNI was 0.91: the retrieved NNI is better read as a map of relative status within the field than as an absolute diagnosis.

![Fig. 5. How the prescription of plot P01 is built (Sentinel-2 Level-2A, 21 July 2024; {NSTAR} = 175 kg N ha^−1^, bounds 140–210): (1) the scene; (2) leaf area index retrieved by Gaussian-process regression; (3) Nitrogen Nutrition Index; (4) NNI zones (deficient < 0.9, optimal, luxury > 1.1; dashed: the 10 m inward buffer); (5) the 24 m × 30 m machine grid along the A–B line; (6) first dose of each cell from its zone; (7) doses after the mass balance, field mean 175.0; (8) the ISOXML task file written by `export_prescription()`.](figures/fig5_prescription.pdf){{width=16cm}}

The other ways of distributing the dose can be compared on the same cells (Fig. 6). Each method maps a sensed layer to cell doses, then rescales them so that the field mean stays at {NSTAR} within 140 to 210 kg N ha^−1^. The calibration ramps move nitrogen towards low-vigour or high-vigour areas: a line between two anchors (NDVI 0.60 and 0.90, the 5th to 95th percentile range of the cell NDVI), flat at the dose bounds beyond them; the quantile classes turn the NDVI into five steps; and the Holland–Schepers sufficiency index follows a curve on the NDVI, with the 95th percentile of the field NDVI as the well-fertilised reference. The balance dose can also be tested in the field: `design_strip_trial()` turns nine machine passes into full-length strips at 140, 175 and 210 kg N ha^−1^, in three randomised blocks, and rescales the other cells so that the field total does not change; the trial is exported with the same machine file. No trial results are reported here.

![Fig. 6. Precision-agriculture methods on plot P01 (2024), all redistributing the balance dose {NSTAR} = 175 kg N ha^−1^ within 80 to 120 percent of it, on 24 m × 30 m cells: (a) on-farm rate trial, three rates in full-length strips and three randomised blocks; (b, c) calibration ramps on the NDVI of 21 July 2024, inverse and direct; (d) five NDVI quantile classes; (e) Nitrogen Nutrition Index (NNI) zones; (f) Holland–Schepers sufficiency index, computed per pixel and averaged to the cells. Every map keeps the area-weighted mean at 175 kg N ha^−1^.](figures/fig6_strategies.pdf){{width=16cm}}

'''
s = s[:i] + new3 + s[j:]

# ---- Impact and end matter ---------------------------------------------------------------------------------
i = s.index('**New research questions.**')
j = s.index('**Existing questions, pursued better.**')
s = s[:i] + ('**New research questions.** Because the balance is a function rather than a set of spreadsheet cells, it can '
             'be called more than 100,000 times inside other analyses, as for the territory of Section 3.2. Questions that '
             'become practical are how the nitrogen requirement of a region follows the weather of each year, how much of '
             'the dose uncertainty comes from the soil maps, how prescription methods compare when the field total is held '
             'constant, and, with `design_strip_trial()`, whether the balance dose holds in on-farm trials across many '
             'farms.\n\n') + s[j:]
rep('while the legume of 2026 stays at zero (Fig. 8).', 'while the legume of 2026 stays at zero.')
drop_figure('![Fig. 8. Re-parameterising')
rep('The four field boundaries of Sections 3.2 to 3.7,', 'The four field boundaries of Sections 3.3 and 3.4,')
rep('the other fields of Section 4 are distributed as aggregated results only;',
    'the other fields of Section 3.2 are distributed as aggregated results only;')
rep('including the provincial application of Section 4 in `paper/softwarex/piacenza/`',
    'including the territorial application of Section 3.2 in `paper/softwarex/piacenza/`')
open(p, 'w', encoding='utf-8').write(s)

print('figures', re.findall(r'!\[Fig\. (\d)', s))
print('refs', sorted(set(re.findall(r'Figs?\. \d[a-z, ]*', s))))
t = s[s.index('# 1. Motivation'):s.index('# Declaration of competing')]
t = re.sub(r'```.*?```', '', t, flags=re.S)
t = re.sub(r'!\[.*?\]\(.*?\)(\{.*?\})?', '', t)
print('body words', len(re.findall(r"[A-Za-z0-9][\w'’\-\.]*", t)))
