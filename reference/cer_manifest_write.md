# Save the session manifest

Save the session manifest

## Usage

``` r
cer_manifest_write(path, format = c("auto", "csv", "yaml", "json"))
```

## Arguments

- path:

  The file to write. It is replaced if it exists.

- format:

  `"csv"`, `"yaml"` or `"json"`, or `"auto"` (the default) to go by the
  end of the file name.

## Value

The full path of the file, invisibly.

## See also

Other reproducibility:
[`cer_cite()`](https://charlescoverdale.github.io/cer/reference/cer_cite.md),
[`cer_deposit_zenodo()`](https://charlescoverdale.github.io/cer/reference/cer_deposit_zenodo.md),
[`cer_legislative_instrument()`](https://charlescoverdale.github.io/cer/reference/cer_legislative_instrument.md),
[`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md),
[`cer_manifest_clear()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_clear.md),
[`cer_sha256()`](https://charlescoverdale.github.io/cer/reference/cer_sha256.md),
[`cer_snapshot()`](https://charlescoverdale.github.io/cer/reference/cer_snapshot.md)

## Examples

``` r
path <- tempfile(fileext = ".csv")
cer_manifest_write(path)
unlink(path)
```
