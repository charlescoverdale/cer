# Forget the files used so far

Empties
[`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md).
Downloaded files stay where they are: to delete those, use
[`cer_clear_cache()`](https://charlescoverdale.github.io/cer/reference/cer_clear_cache.md).

## Usage

``` r
cer_manifest_clear()
```

## Value

`NULL`, invisibly.

## See also

Other reproducibility:
[`cer_cite()`](https://charlescoverdale.github.io/cer/reference/cer_cite.md),
[`cer_deposit_zenodo()`](https://charlescoverdale.github.io/cer/reference/cer_deposit_zenodo.md),
[`cer_legislative_instrument()`](https://charlescoverdale.github.io/cer/reference/cer_legislative_instrument.md),
[`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md),
[`cer_manifest_write()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_write.md),
[`cer_sha256()`](https://charlescoverdale.github.io/cer/reference/cer_sha256.md),
[`cer_snapshot()`](https://charlescoverdale.github.io/cer/reference/cer_snapshot.md)

## Examples

``` r
cer_manifest_clear()
```
