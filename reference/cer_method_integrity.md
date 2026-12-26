# What the Independent Review said about ACCU methods

The Independent Review of Australian Carbon Credit Units, chaired by Ian
Chubb, looked at four methods in 2022. This gives its finding on each,
and the page of its final report.

## Usage

``` r
cer_method_integrity(tier = NULL, status = NULL)
```

## Arguments

- tier, status:

  No longer used. They stop with an explanation.

## Value

A data frame with columns `method`, `recommendation` (its number in the
report, missing if there was none), `finding` (in this package's words)
and `page`.

## Details

The Review did not rank methods and said nothing about the rest of them,
so neither does this package. Earlier versions sorted all methods into
tiers ("high", "standard", "contested") and attributed some of that to
the Review. It was the package's own opinion, and has been removed.

Human-induced regeneration is still argued over in the literature.
Macintosh et al. (2024) analysed 182 projects and found limited evidence
of regeneration in the areas credited. Moore et al. (2025) say that the
national datasets they used underestimate the recovery, and Macintosh et
al. (2025) reply.

## References

Chubb, I., Bennett, A., Gorring, A. and Hatfield-Dodds, S. (2022).
*Independent Review of ACCUs: Final Report*. Department of Climate
Change, Energy, the Environment and Water, Canberra.
<https://www.dcceew.gov.au/climate-change/emissions-reduction/independent-review-accus>

Macintosh, A., Butler, D. W., Larraondo, P. et al. (2024). Australian
human-induced native forest regeneration carbon offset projects have
limited impact on changes in woody vegetation cover and carbon removals.
*Communications Earth & Environment*, 5, 149.
[doi:10.1038/s43247-024-01313-x](https://doi.org/10.1038/s43247-024-01313-x)

Moore, T. R., O'Reilly-Nugent, A., Clarke, K. D. and Waters, C. (2025).
National-scale datasets underestimate vegetation recovery in Australian
human-induced native forest regeneration carbon sequestration projects.
*Communications Earth & Environment*, 6, 802.
[doi:10.1038/s43247-025-02725-z](https://doi.org/10.1038/s43247-025-02725-z)

Macintosh, A., Evans, M., Butler, D. W. et al. (2025). Reply to:
National-scale datasets underestimate vegetation recovery in Australian
human-induced native forest regeneration carbon sequestration projects.
*Communications Earth & Environment*, 6, 803.
[doi:10.1038/s43247-025-02726-y](https://doi.org/10.1038/s43247-025-02726-y)

## See also

[`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md),
which splits ACCUs issued by these methods.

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
```
