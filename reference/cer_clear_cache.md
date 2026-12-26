# Delete the files this package has downloaded

Downloaded files are kept for a day and then downloaded again. Use this
to get the newest data now, or to free the space. Set another time, in
hours, with `options(cer.cache_ttl = 1)`, and another folder with
`options(cer.cache_dir = "data/cer")`.

## Usage

``` r
cer_clear_cache()
```

## Value

`NULL`, invisibly.

## Details

Only files that this package wrote are deleted. Anything else in the
folder is left alone.

## See also

Other configuration:
[`cer_cache_info()`](https://charlescoverdale.github.io/cer/reference/cer_cache_info.md)

## Examples

``` r
op <- options(cer.cache_dir = file.path(tempdir(), "cer"))
cer_clear_cache()
options(op)
```
