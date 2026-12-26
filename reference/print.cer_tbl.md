# Print a cer_tbl

The package's functions return data frames of class `cer_tbl`, which
print with where the data came from: the address of the file, its
licence, when it was downloaded and the start of its SHA-256 digest. In
every other way they are ordinary data frames. A selection of rows keeps
the header; most other operations drop it.

## Usage

``` r
# S3 method for class 'cer_tbl'
print(x, ...)
```

## Arguments

- x:

  A `cer_tbl`.

- ...:

  Passed on to the method for data frames.

## Value

`x`, invisibly.

## Examples

``` r
cer_accu_methods(in_force = TRUE)[1:3, c("method", "year")]
```
