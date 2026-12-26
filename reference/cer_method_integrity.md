# ACCU method integrity scorecard

Returns a method-level integrity scorecard for all ACCU methods. Columns
include `integrity_tier` (high / standard / contested), `chubb_affected`
(whether the Chubb 2022 Independent Review flagged the method),
`chubb_recommendation_applies` (whether a specific Chubb recommendation
targets the method), and `federal_register_instrument` (authoritative
legislative instrument ID).

## Usage

``` r
cer_method_integrity(tier = NULL, status = NULL)
```

## Arguments

- tier:

  Optional filter on `integrity_tier`. One or more of `"high"`,
  `"standard"`, `"contested"`.

- status:

  Optional filter on method `status`. One or more of `"active"`,
  `"suspended"`, `"under_review"`, `"superseded"`, `"expired"`.

## Value

A `cer_tbl` with one row per method (19 rows at v0.2.0). The
`register_pattern` column is the regular expression that assigns the
ACCU project register's full legal method names (for example, "Carbon
Credits (Carbon Farming Initiative-Landfill Gas) Methodology
Determination 2015") to each row;
[`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md)
and the `chubb_flag` column of
[`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md)
use it. Register methods that no pattern matches are reported as
`"unclassified"`.

## Details

`integrity_tier` and `status` are this package's own judgement. The
Independent Review did not rank methods. It looked at four of them:
human-induced regeneration, avoided deforestation, landfill gas, and
carbon capture and storage (which has no row here). `chubb_affected` is
`TRUE` for the first three.

Use this to filter or weight ACCU aggregates, or to annotate a chart
with integrity context. For example, an analyst reporting "185 million
ACCUs issued to date" should, at minimum, break the total down by
`integrity_tier` and flag the contested share.

## References

Chubb, I., Bennett, A., Gorring, A. and Hatfield-Dodds, S. (2022).
*Independent Review of ACCUs: Final Report*. Department of Climate
Change, Energy, the Environment and Water, Canberra.
<https://www.dcceew.gov.au/climate-change/emissions-reduction/independent-review-accus>

Macintosh, A., Butler, D., Evans, M.C., Waschka, M. and Ansell, D.
(2023). *Tortured recommendations, incomplete and unsubstantiated
findings: an analysis of the report of the Independent Review of
Australian Carbon Credit Units*. Australian National University.
<https://law.anu.edu.au/files/2023-10/analysis_of_the_report_of_the_independent_review_of_australian_carbon_credit_units_final_150223.pdf>

On human-induced regeneration, see also Macintosh *et al.* (2024),
[doi:10.1038/s43247-024-01313-x](https://doi.org/10.1038/s43247-024-01313-x)
, the comment on it by Moore *et al.* (2025),
[doi:10.1038/s43247-025-02725-z](https://doi.org/10.1038/s43247-025-02725-z)
, and the authors' reply,
[doi:10.1038/s43247-025-02726-y](https://doi.org/10.1038/s43247-025-02726-y)
.

## See also

Other accu:
[`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md),
[`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md),
[`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md),
[`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md),
[`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md),
[`cer_accu_relinquishments()`](https://charlescoverdale.github.io/cer/reference/cer_accu_relinquishments.md),
[`cer_method_determination()`](https://charlescoverdale.github.io/cer/reference/cer_method_determination.md)

## Examples

``` r
cer_method_integrity()
cer_method_integrity(tier = "contested")
cer_method_integrity(status = "active")
```
