# ACCU projects in the columns of OffsetsDB

OffsetsDB, by CarbonPlan, puts the projects of the large voluntary
carbon registries in one table. The function `co2_offsets_db()` of the
[carbondata](https://CRAN.R-project.org/package=carbondata) package
downloads it. It does not cover Australia. This gives the ACCU Scheme's
projects the same column names, so that the two can be stacked.

## Usage

``` r
cer_to_carbondata(x)
```

## Source

The columns of OffsetsDB are listed at
<https://github.com/carbonplan/offsets-db-data/blob/main/offsets_db_data/models.py>.

## Arguments

- x:

  Projects from
  [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md).

## Value

A data frame with one row per project: `project_id`, `name`, `registry`,
`proponent`, `project_type`, `status`, `country`, `listed_at` (when it
was registered), `issued` and `retired`, and also `method_name`, which
OffsetsDB does not have.

`retired` is missing. The register does not say which project the ACCUs
that are surrendered or cancelled came from. ACCUs relinquished are
something else: they are given back when carbon is lost or was credited
by mistake.

## Details

The names match but the categories do not: `project_type` is the Clean
Energy Regulator's grouping of methods (`"Vegetation"`, `"Waste"`), and
`status` is the one from
[`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md).

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try(head(cer_to_carbondata(cer_accu_projects(state = "NT"))))
options(op)
# }
```
