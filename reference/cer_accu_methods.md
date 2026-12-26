# Methods of the ACCU Scheme

Every method made for the ACCU Scheme and the Carbon Farming Initiative
before it, with the dates it was in force. A method is a law: a project
can only be registered under one that is in force, but a project
registered earlier can go on earning ACCUs after its method has ended.

## Usage

``` r
cer_accu_methods(in_force = NULL)
```

## Source

Federal Register of Legislation, <https://www.legislation.gov.au/>.

## Arguments

- in_force:

  `TRUE` for methods in force, `FALSE` for ended ones, `NULL` (the
  default) for both.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)
with one row per method:

- `method`: its name without the legal wrapping;

- `year`: the year in its title. A method can have several versions;

- `version`: the number in its title, such as `"1.1"`, if it has one.
  Some early methods were remade within a year;

- `method_type`: the Regulator's grouping, such as `"Vegetation"`.
  Missing if no project has used the method;

- `in_force`, `commenced`, `ended`: from the Federal Register. The early
  methods were backdated, to 1 July 2010 in most cases, so `commenced`
  can be before the year in the title;

- `instrument`: its number on the Federal Register, and `title`, its
  full title there;

- `source_url`: the address of the law.

## Details

The table comes with the package. It was built from the Federal Register
of Legislation on the date shown when it is printed.

## See also

Other accu:
[`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md),
[`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md),
[`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md),
[`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md),
[`cer_accu_relinquishments()`](https://charlescoverdale.github.io/cer/reference/cer_accu_relinquishments.md),
[`cer_method_determination()`](https://charlescoverdale.github.io/cer/reference/cer_method_determination.md),
[`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md)

## Examples

``` r
m <- cer_accu_methods(in_force = TRUE)
m[c("method", "year", "method_type", "commenced")]
```
