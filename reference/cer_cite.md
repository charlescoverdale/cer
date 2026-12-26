# Cite a table or a file of the Clean Energy Regulator

Cite a table or a file of the Clean Energy Regulator

## Usage

``` r
cer_cite(x, style = c("text", "bibtex", "apa"), doi = NULL)
```

## Arguments

- x:

  A table from this package, or the address of a file or page.

- style:

  `"text"` (the default), `"bibtex"` or `"apa"`.

- doi:

  The DOI of a copy you have deposited, for example with
  [`cer_deposit_zenodo()`](https://charlescoverdale.github.io/cer/reference/cer_deposit_zenodo.md).
  Leave it out if there is none.

## Value

Text. For a table it gives the day the file was downloaded, the start of
its SHA-256 digest, and the date set with
[`cer_snapshot()`](https://charlescoverdale.github.io/cer/reference/cer_snapshot.md)
if any. For an address it gives today's date as the day of access.

## See also

Other reproducibility:
[`cer_deposit_zenodo()`](https://charlescoverdale.github.io/cer/reference/cer_deposit_zenodo.md),
[`cer_legislative_instrument()`](https://charlescoverdale.github.io/cer/reference/cer_legislative_instrument.md),
[`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md),
[`cer_manifest_clear()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_clear.md),
[`cer_manifest_write()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_write.md),
[`cer_sha256()`](https://charlescoverdale.github.io/cer/reference/cer_sha256.md),
[`cer_snapshot()`](https://charlescoverdale.github.io/cer/reference/cer_snapshot.md)

## Examples

``` r
cer_cite(cer_accu_methods())
cer_cite("https://cer.gov.au/schemes/safeguard-mechanism", style = "apa")
```
