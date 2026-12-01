# CRAN submission comments: agrinutri 1.4.0

This is a new submission.

## Test environments

- Local: Windows 11, R 4.5.1
- GitHub Actions: macOS (release), Windows (release), Ubuntu (devel, release, oldrel-1)
- win-builder: R-devel and R-release

## R CMD check results

`R CMD check --as-cran` (with vignettes and `--run-donttest`) returns

    0 errors | 0 warnings | 1 note

* checking CRAN incoming feasibility ... NOTE
  Maintainer: 'Michele Croci <michele.croci@unicatt.it>'
  New submission

  The words flagged as possibly misspelled in DESCRIPTION are author names
  (Lemaire, Gastal), the Italian title of the regional guidelines
  (Disciplinari di Produzione Integrata) and acronyms (IPCC, EMEP, EEA).

## Notes on the package

- `inst/extdata` holds the example data used by the documented workflows:
  three cropped Sentinel-2 scenes, field boundaries, small soil-property
  GeoTIFFs and the pre-trained Gaussian-process models (JSON) used by
  `estimate_biophysical()`. The source package is about 2.7 MB.
- Examples run on the bundled data and write only to `tempdir()`. Examples in
  `\donttest{}` are the ones that take more than a few seconds
  (`spatial_N_balance()`, `variable_rate_N()`, `compute_NNI_from_S2()`), need
  the optional package 'Rquefts' (`optimize_VR_DPI()`), or need internet
  access to the Microsoft Planetary Computer catalogue (`s2_scenes()`,
  `s2_download()`, guarded by `curl::has_internet()`). `run_app()` is wrapped
  in `if (interactive())`.
- Tests that need the network (Sentinel-2 search, SoilGrids) or a browser
  (Shiny app) are skipped on CRAN.
- Bundled data are ASCII; Italian crop names with accents are matched
  accent-insensitively.
- The only hard dependency is 'terra'. Other features (sf, jsonlite, xml2,
  Rquefts, limSolve, shiny, geodata) are optional and loaded from Suggests.

## Reverse dependencies

None (new submission).
