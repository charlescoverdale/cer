# Delete the files this package has downloaded

Downloaded files are saved and used again for a day. Delete them to get
the newest data now, or to free the space.

## Usage

``` r
cer_clear_cache()
```

## Value

`NULL`, invisibly. A message says how many files were deleted.

## Details

Files are saved in `tools::R_user_dir("cer", "cache")`. Two options
change that:

- `options(cer.cache_ttl = 1)` uses saved files for one hour instead of
  24;

- `options(cer.cache_dir = "data/cer")` saves them in a folder of your
  own. Only files that this package wrote are ever deleted from it.

## Examples

``` r
op <- options(cer.cache_dir = file.path(tempdir(), "cer"))
cer_clear_cache()
options(op)
```
