# Translate an Italian agrinutri canonical key into its English alias

For `kind = "crop"` the Italian name is looked up in the `crop_it`
column of the crop tables (`uptake_table`, `mas.table`, `crops.table`;
spacing, accents and case are ignored) and the English `crop` name of
that row is returned, so the result can be passed to
[`N_balance()`](https://mcroci.github.io/agrinutri/reference/N_balance.md)
as is. The other kinds use the dictionaries in
[`i18n`](https://mcroci.github.io/agrinutri/reference/i18n.md) (exact
match).

## Usage

``` r
agrinutri_it2en(
  x,
  kind = c("crop", "prev_crop", "source", "modality_epoch", "level")
)
```

## Arguments

- x:

  Character vector of Italian canonical strings.

- kind:

  One of `"crop"`, `"prev_crop"`, `"source"`, `"modality_epoch"`,
  `"level"`.

## Value

A character vector of English aliases.

## Examples

``` r
agrinutri_it2en("Mais trinciato classe 700", kind = "crop")
#> [1] "Silage maize (class 700)"
```
