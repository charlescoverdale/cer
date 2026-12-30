# Print a table with its source

The package's functions return data frames of class `cer_tbl`, which
print with the address of their source, its licence and the date it was
downloaded. In every other way they are ordinary data frames. A
selection of rows still prints with its source. Tables stacked with
[`rbind()`](https://rdrr.io/r/base/cbind.html) print with the first
source and the number of others, and `attr(x, "cer_source")` has them
all. Most other operations, such as choosing columns, drop it.

## Usage

``` r
# S3 method for class 'cer_tbl'
print(x, ...)
```

## Arguments

- x:

  A table from one of this package's functions.

- ...:

  Passed on to the method for data frames.

## Value

`x`, invisibly.

## Examples

``` r
head(cer_accu_methods(in_force = TRUE), 2)
```
