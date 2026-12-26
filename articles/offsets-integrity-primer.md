# Offsets integrity primer: reading ACCUs after the Chubb Review

Australian Carbon Credit Units (ACCUs) are not fungible after Chubb
(2022). Different methods have different integrity profiles; some
methods are under active review by the Independent Integrity Assurance
Committee; some are suspended. A headline figure like “185 million ACCUs
issued to date” is only meaningful once decomposed by integrity tier.

This vignette walks through the `cer` integrity layer.

## What changed after Chubb (2022)

The [Independent Review of
ACCUs](https://www.dcceew.gov.au/climate-change/emissions-reduction/independent-review-accus)
(Chubb, Bennett, Gorring and Hatfield-Dodds, December 2022) looked at
four methods:

- **Human-induced regeneration (HIR).** The method is sound, but
  projects should be shown to conform to its intent before more ACCUs
  are issued (recommendation 8).
- **Avoided deforestation.** No new projects should be registered
  (recommendation 9).
- **Landfill gas.** Baselines of new projects, and of extended crediting
  periods, should slope upwards (recommendation 10).
- **Carbon capture and storage.** No recommendation.

Some of the method’s critics disagreed about HIR, in [a response to the
Review](https://law.anu.edu.au/files/2023-10/analysis_of_the_report_of_the_independent_review_of_australian_carbon_credit_units_final_150223.pdf)
and in [a 2024 paper](https://doi.org/10.1038/s43247-024-01313-x), which
[others dispute](https://doi.org/10.1038/s43247-025-02725-z).

The tiers below are this package’s own judgement. The Review did not
rank methods.

## Query the integrity scorecard

``` r

library(cer)
cer_snapshot("2026-04-24")

all_methods <- cer_method_integrity()
all_methods[, c("method_short", "status", "integrity_tier", "chubb_affected")]
```

## Filter to contested methods

``` r

contested <- cer_method_integrity(tier = "contested")
contested[, c("method_short", "method_full_name", "status")]
```

## Aggregating ACCUs by integrity tier

``` r

projects <- cer_accu_projects(status = "all")

by_tier <- cer_accu_aggregate(projects, warn_contested_pct = 0.05)
by_tier
```

The function emits a warning when contested-integrity methods account
for more than 5 per cent of the total : a signal that a single headline
figure is not appropriate.

## Warnings when querying a suspended method

``` r

# Will emit a post-Chubb integrity warning
ad <- cer_accu_projects(method = "avoided deforestation",
                         status = "all")
```

## Linking to the authoritative determination

``` r

cer_method_determination("HIR")
cer_legislative_instrument("F2013L01189")
```

## Rule of thumb

If your analysis depends on an aggregate ACCU figure, report three
numbers: total, high-integrity share, and contested share. A reviewer
will ask for this breakdown; better to have it in the table than in a
footnote.
