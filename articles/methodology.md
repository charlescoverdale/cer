# How the numbers are worked out and checked

Most functions in `cer` return what the Clean Energy Regulator (CER)
publishes, with tidier names. This guide shows how to check that, and
works through the few calculations by hand.

``` r

library(cer)
```

## Against the CER’s own totals

The CER states how many facilities the Safeguard Mechanism covered in
2024-25 and what they emitted: 208 facilities and 132.8 million tonnes.

``` r

s <- cer_safeguard_facilities("2024-25")
s <- s[!s$eligible_only, ]
length(unique(s$facility_name))
#> [1] 208
sum(s$covered_emissions)
#> [1] 132805537
```

One mine was sold during the year and has a row for each owner, so there
is one row more than there are facilities.

The report for the September quarter of 2026 gives the number of
projects registered under the ACCU Scheme, without those since revoked.
The register has been updated since then, so leave out newer projects:

``` r

p <- cer_accu_projects()
then <- p[p$status != "revoked" & p$date_project_registered <= as.Date("2026-09-30"), ]
cer_reconcile(nrow(then), "2026-Q3", "accu_cumulative_projects_registered")[c("value", "reference", "diff")]
#>   value reference diff
#> 1  2639      2650  -11
```

The register does not say when a project was revoked. A small gap this
way round is what to expect if a few were revoked after the report came
out.

## A comparison with a headline total

[`cer_reconcile()`](https://charlescoverdale.github.io/cer/reference/cer_reconcile.md)
gives the difference as a share of the CER’s figure. If your total is
158,400,000 and the CER’s is 159,125,069, the difference is -725,069,
and

``` math
\frac{-725{,}069}{159{,}125{,}069} = -0.00456
```

``` r

r <- cer_reconcile(158400000, quarter = "2024-Q4", measure = "accu_cumulative_issuances")
r[c("diff", "pct_diff")]
#>      diff     pct_diff
#> 1 -725069 -0.004556598
```

## The Safeguard baseline

By default a product’s baseline per unit is its emissions intensity in
Schedule 1 of the [Safeguard
Rule](https://www.legislation.gov.au/F2015L01637/latest/text) times the
emissions reduction contribution in section 31. The contribution is
0.951 in 2023-24 and falls by 0.049 a year. For aluminium the intensity
is 1.94 tonnes of carbon dioxide equivalent per tonne. By 2029-30 the
contribution is

``` math
0.951 - 6 \times 0.049 = 0.657
```

and the baseline is $`1.94 \times 0.657 = 1.275`$:

``` r

t <- cer_safeguard_baseline_trajectory("Aluminium", 2023, 2029)
t[t$financial_year == "2029-30", c("decline_factor", "baseline")]
#>   decline_factor baseline
#> 7          0.657  1.27458
```

The step is the same size each year. A fall of 4.9% of the year before
would give 0.740 by 2029-30.

## The digest of a file

Every download is recorded with its SHA-256 digest, so that you can tell
later whether you are looking at the same file. The standard’s own
example is the text “abc”:

``` r

path <- tempfile()
writeBin(charToRaw("abc"), path)
cer_sha256(path)
#> [1] "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
```

The answer should be
`ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad`.

The files read so far, for the record of an analysis:

``` r

m <- cer_manifest()
data.frame(file = basename(m$url), digest = substr(m$sha256, 1, 16))
#>                                      file           digest
#> 1 baselines-and-emissions-table-2024-25-0 38aaacc4fa532f45
#> 2          accu-scheme-project-register-0 b2b847b906b5e919
```
