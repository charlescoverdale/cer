# Accredited renewable power stations

Power stations accredited under the Large-scale Renewable Energy Target
(LRET), which can create Large-scale Generation Certificates (LGCs) for
the electricity they generate.

## Usage

``` r
cer_lgc_power_stations(technology = NULL, state = NULL)
```

## Source

Clean Energy Regulator, Large-scale renewable energy data,
<https://cer.gov.au/markets/reports-and-data/large-scale-renewable-energy-data>.
Licensed under CC BY 4.0. The target is set up by the *Renewable Energy
(Electricity) Act 2000*.

## Arguments

- technology:

  Text to look for in the fuel source, ignoring case: `"solar"`,
  `"wind"`, `"hydro"` or `"biomass"`. Several are matched as "any of".
  `NULL` keeps everything.

- state:

  Australian states to keep, as codes or names.

## Value

A
[cer_tbl](https://charlescoverdale.github.io/cer/reference/print.cer_tbl.md)
with one row per power station: `accreditation_code`,
`power_station_name`, `state`, `installed_capacity` (megawatts),
`postcode` (text), `fuel_source_s`, `accreditation_start_date`,
`approval_date`, `suspension_status`, `baseline_mwh` and `comment`. Only
stations approved this year have an `approval_date`, and only the others
have the last three columns.

## Details

The Regulator publishes the stations approved up to the end of last year
in one file, and those approved since in another. This function joins
them. In January and February, before the Regulator moves last year's
stations across, some may be missing.

## Adding up capacity

Some rows should be left out of a total. Coal power stations that have
burned biomass are listed with their whole capacity, and `comment` says
that it is not counted. `suspension_status` marks the stations that are
suspended.

## See also

Other renewable energy:
[`cer_sres_installations()`](https://charlescoverdale.github.io/cer/reference/cer_sres_installations.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  s <- cer_lgc_power_stations(technology = "solar", state = "VIC")
  sum(s$installed_capacity)
})
options(op)
# }
```
