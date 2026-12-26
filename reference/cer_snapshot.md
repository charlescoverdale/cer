# Label a session with a date

Records a date that is then written into the header of every table, into
[`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md)
and into
[`cer_cite()`](https://charlescoverdale.github.io/cer/reference/cer_cite.md).
Use it to say which edition of the data an analysis is meant to be based
on.

## Usage

``` r
cer_snapshot(date)
```

## Arguments

- date:

  A date, or text such as `"2026-04-24"`. `NULL` removes it. Leave it
  out to see the date set.

## Value

The date, or `NULL` if there is none. Invisibly when setting it.

## Details

It is only a label. It does not fetch the data as they were on that
date: the Regulator does not publish old versions of most files. To be
able to repeat an analysis, keep the files (see
[`cer_cache_info()`](https://charlescoverdale.github.io/cer/reference/cer_cache_info.md))
and the manifest.

## See also

Other reproducibility:
[`cer_cite()`](https://charlescoverdale.github.io/cer/reference/cer_cite.md),
[`cer_deposit_zenodo()`](https://charlescoverdale.github.io/cer/reference/cer_deposit_zenodo.md),
[`cer_legislative_instrument()`](https://charlescoverdale.github.io/cer/reference/cer_legislative_instrument.md),
[`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md),
[`cer_manifest_clear()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_clear.md),
[`cer_manifest_write()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_write.md),
[`cer_sha256()`](https://charlescoverdale.github.io/cer/reference/cer_sha256.md)

## Examples

``` r
cer_snapshot("2026-04-24")
cer_snapshot()
cer_snapshot(NULL)
```
