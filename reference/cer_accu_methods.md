# Methods of the carbon credit scheme

Every method made for the ACCU Scheme and the Carbon Farming Initiative
before it, with the dates it was in force. A method is a law that says
how a kind of project stores carbon or avoids emissions, and how that is
measured. New projects can only be registered under a method that is in
force. A project that began its crediting period before its method ended
can carry on to the end of that period.

## Usage

``` r
cer_accu_methods(in_force = NULL)
```

## Source

Based on content from the Federal Register of Legislation, licensed
under CC BY 4.0. For the latest information on Australian Government
legislation go to <https://www.legislation.gov.au>.

## Arguments

- in_force:

  `TRUE` for methods in force on that date, `FALSE` for ended ones,
  `NULL` (the default) for both.

## Value

A data frame with one row per method (see
[`print.cer_tbl()`](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)):

- `method`: its name without the legal wrapping;

- `year`: the year in its title. A method can have several versions;

- `version`: the number in its title, such as `"1.1"`, if it has one.
  Some early methods were remade within a year;

- `method_type`: the Regulator's grouping, such as `"Vegetation"`, as
  given in its project register. For an unused method it is the group of
  other versions with the same name, and missing if there are none;

- `in_force`, `commenced`, `ended`: from the Federal Register. Many
  early methods were backdated, most of them to 1 July 2010, so
  `commenced` can be before the year in the title. `ended` is the first
  day on which the register shows the method as repealed;

- `instrument`: its number on the Federal Register, and `title`, its
  full title there;

- `source_url`: the address of the law.

## Details

The table comes with the package. It was built from the Federal Register
of Legislation on the date shown when it is printed.

## See also

Other carbon credits:
[`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md)

## Examples

``` r
m <- cer_accu_methods(in_force = TRUE)
m[c("method", "year", "method_type", "commenced")]
```
