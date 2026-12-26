# The files used in this session

Every file that a function of this package has read since R was started,
or since
[`cer_manifest_clear()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_clear.md).
A file read several times is listed once.

## Usage

``` r
cer_manifest(format = c("df", "yaml", "json"))
```

## Arguments

- format:

  `"df"` for a data frame (the default), `"yaml"` or `"json"` for text.
  JSON needs the jsonlite package.

## Value

One row or entry per file: `url`, `title`, `licence`, `sha256`,
`size_bytes`, `retrieved` (when it was downloaded, in UTC),
`snapshot_date` (see
[`cer_snapshot()`](https://charlescoverdale.github.io/cer/reference/cer_snapshot.md)),
`r_version` and `cer_version`.

## Details

The Regulator overwrites most of its files without keeping old versions,
so an address alone does not say which data were used. The SHA-256
digest does: two files with the same digest are the same file. Keep the
files themselves if you will need them again:
[`cer_cache_info()`](https://charlescoverdale.github.io/cer/reference/cer_cache_info.md)
says where they are.

## See also

Other reproducibility:
[`cer_cite()`](https://charlescoverdale.github.io/cer/reference/cer_cite.md),
[`cer_deposit_zenodo()`](https://charlescoverdale.github.io/cer/reference/cer_deposit_zenodo.md),
[`cer_legislative_instrument()`](https://charlescoverdale.github.io/cer/reference/cer_legislative_instrument.md),
[`cer_manifest_clear()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_clear.md),
[`cer_manifest_write()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_write.md),
[`cer_sha256()`](https://charlescoverdale.github.io/cer/reference/cer_sha256.md),
[`cer_snapshot()`](https://charlescoverdale.github.io/cer/reference/cer_snapshot.md)

## Examples

``` r
cer_manifest()
```
