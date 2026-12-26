# Changelog

## cer (development version)

Every function was checked against the files on the Clean Energy
Regulator’s (CER’s) website, and most of them have been rewritten.
**Results change.** If you have used cer 0.2.1 or earlier, please run
your code again.

### Results that were wrong

- [`cer_sres_installations()`](https://charlescoverdale.github.io/cer/reference/cer_sres_installations.md)
  returned rooftop solar for all of Australia, whatever `technology` and
  `postcode` you asked for. Each technology now comes from its own
  sheet. Wind and hydro are new. The table is in long form, with a row
  for each postcode and month, and battery capacity is in kilowatt
  hours.
- Filters that did nothing now work: `state` and `status` in
  [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md),
  `from` and `to` in
  [`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md),
  `auction` in
  [`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md),
  and `technology` in
  [`cer_lgc_power_stations()`](https://charlescoverdale.github.io/cer/reference/cer_lgc_power_stations.md).
  [`cer_accu_relinquishments()`](https://charlescoverdale.github.io/cer/reference/cer_accu_relinquishments.md)
  returned every project, not only the 21 that have given ACCUs back.
  [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md)
  now gives all projects by default, which is what it did before in
  practice.
- [`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md)
  returned company totals among the power stations, so a sum counted
  everything at least twice. They are left out, unless `totals = TRUE`.
  In four years the first power station was taken for the heading and
  lost.
- [`cer_lgc_power_stations()`](https://charlescoverdale.github.io/cer/reference/cer_lgc_power_stations.md)
  left out every station accredited this year.
- [`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md)
  includes facilities that the scheme does not cover, which the CER
  leaves out of its own totals. A new column, `eligible_only`, marks
  them. Every year now has the same columns, and baselines are numbers,
  not text.
- [`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md)
  had no row for 12 products in the Safeguard Rule, electricity
  generation and rail freight among them. It now has every product with
  a default: 93.
- [`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md)
  gave net energy for 2012-13 as total energy, as the CER’s own heading
  does. 2015-16, which failed, now loads.
- [`cer_nger_scope()`](https://charlescoverdale.github.io/cer/reference/cer_nger_scope.md)
  failed on its default setting for almost every year. It now adds scope
  1 and scope 2, and market-based scope 2 is new.
- [`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md)
  listed ten closed methods as active, with wrong dates. It is now built
  from the Federal Register of Legislation, and has every method made
  for the scheme.
- [`cer_method_determination()`](https://charlescoverdale.github.io/cer/reference/cer_method_determination.md)
  linked 18 of 19 methods to unrelated laws, such as a food standard.
  Each now links to its own.
- [`cer_to_carbondata()`](https://charlescoverdale.github.io/cer/reference/cer_to_carbondata.md)
  used column names that no source has, and counted ACCUs given back as
  credits retired. It now returns the columns of OffsetsDB, which
  `carbondata` reads, and `retired` is missing because the register does
  not give it.
- [`cer_reconcile()`](https://charlescoverdale.github.io/cer/reference/cer_reconcile.md)
  counted a misspelt column as zero.
  [`cer_qcmr_reference()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr_reference.md)
  gave the wrong figure numbers as its source, and said that the count
  of projects includes revoked ones. The CER leaves them out.
- [`cer_deposit_zenodo()`](https://charlescoverdale.github.io/cer/reference/cer_deposit_zenodo.md)
  uploaded a list of the files and not the files. It now sends both, as
  a private draft, and needs to know who is making the deposit. It
  follows Zenodo’s documentation but has not been tried on the live
  service.

### Opinions and references that are gone

- [`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md)
  sorted methods into tiers and attributed some of that to the
  Independent Review of ACCUs. The tiers were this package’s own
  opinion. The function now gives the Review’s finding on each of the
  four methods it looked at, with the page of the report. The
  `chubb_flag` column of
  [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md)
  is replaced by `chubb_recommendation`.
- Every reference was looked up. Four papers and reports could not be
  traced: “The emperor’s new clothes: assessing the integrity of ACCUs”,
  “Response to the Chubb Review”, “Carbon Market Indicators: methodology
  and data dictionary”, and an issues paper for the 2026 ACCU review.
  `citation("cer")` included the first; if you copied it, please take it
  out. References that had nothing to do with the functions citing them
  have been removed too.
- [`cer_international_comparator()`](https://charlescoverdale.github.io/cer/reference/cer-defunct.md)
  is gone. Its prices had been typed in, with no date or exact source.
  Use the `carbondata` package.
  [`cer_nger_climate_active()`](https://charlescoverdale.github.io/cer/reference/cer-defunct.md)
  is gone too: it changed nothing in any table.

### Other changes

- Downloads are fetched again after a day. Before, they were kept for
  ever, so registers that the CER updates each month never changed. The
  printed date is the day the file was downloaded, not the day you asked
  for it. Set `options(cer.cache_ttl = )`, in seconds, to change this.
- When the CER’s website does not answer, the error says so. It used to
  say that the dataset did not exist.
- A change in the layout of a file is an error or a warning. It used to
  give a table with a column missing, or a filter that did nothing.
- [`cer_clear_cache()`](https://charlescoverdale.github.io/cer/reference/cer_clear_cache.md)
  deletes only files that cer downloaded. If you had pointed
  `options(cer.cache_dir = )` at a folder with your own work in it, it
  deleted everything there, including subfolders.
- `cer_manifest("yaml")` works, and the manifest records the title of
  each file.
- [`cer_qcmr()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr.md)
  takes a figure’s number and returns it as a table of numbers. The CER
  has published these workbooks since the December quarter of 2023. For
  2022 the function tried to read a PDF.
- `year` defaults to the newest year published in
  [`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md),
  [`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md)
  and
  [`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md).
- The guides are rewritten and show real results. The one on renewable
  energy certificates gave the wrong charge for small-scale certificates
  (AUD 40; it is AUD 65), and charged for a shortfall that can be
  carried forward.
- The package needs httr2 1.2.2 or later, and no longer needs digest or
  openssl.

## cer 0.2.1

CRAN release: 2026-12-02

- [`cer_qcmr()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr.md)
  works again. In late November 2026 the Clean Energy Regulator stopped
  linking the Quarterly Carbon Market Report data workbooks from its
  reports page and moved each one onto that quarter’s own report page,
  so every call failed, for `"latest"` and for named quarters alike. The
  lookup now follows the quarter’s report page, ignores the infographics
  that share the `qcmr` name, and still uses direct links if the CER
  restores them. When the reports page cannot be loaded, the error now
  says so instead of reporting that no workbook was found.

## cer 0.2.0

CRAN release: 2026-11-01

Data-correctness release. A live audit found functions returning web
pages and truncated files as data, and three bundled reference tables
whose values did not match their stated sources. Every bundled table is
now built by a script in `data-raw/` from the published source, and
records that source row by row.

### Functions that returned the wrong data

- [`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md)
  and
  [`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md)
  returned the CER home page parsed as a one-column data frame. The CER
  moved each NGER reporting year to its own page, so the link search
  found nothing, and the link scraper then returned the site’s base URL
  because [`paste0()`](https://rdrr.io/r/base/paste.html) recycles an
  empty vector. The scraper now returns nothing when nothing matches,
  the NGER functions look on the per-year pages, and `cer_fetch_auto()`
  refuses any download that is an HTML page.

- The 2024-25 NGER files are Windows-1252, not UTF-8.
  [`read.csv()`](https://rdrr.io/r/utils/read.table.html) with
  `fileEncoding = "UTF-8"` stopped at the first non-UTF-8 byte with only
  a warning: `cer_nger_corporate(2025)` returned 7 of 398 rows and
  `cer_nger_electricity(2025)` 273 of 809. Downloaded CSVs are now
  decoded explicitly, falling back to Windows-1252.

- [`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md)
  could not reach 2008-09 to 2011-12: those files are named without
  “registered-corporation”. All years from 2008-09 load; column names
  follow the CER’s wording for each year.

- [`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md)
  failed for 2016-17 to 2021-22 (the CER renamed those files
  `safeguard-facility-data-<year>`) and for 2023-24
  (`<year>-baselines-and-emissions-table`). All years from 2016-17 load.

- Quantities with thousands separators (“30,439,497”) were returned as
  text, and
  [`cer_nger_scope()`](https://charlescoverdale.github.io/cer/reference/cer_nger_scope.md)
  coerced them with
  [`as.numeric()`](https://rdrr.io/r/base/numeric.html), giving `NA`.
  Columns made up entirely of plain or comma-grouped numbers are now
  numeric; identifier-like columns (postcodes, ABNs) are untouched.

- The method-integrity layer classified nothing. The ACCU project
  register names each method by its full legal title (“Carbon Credits
  (Carbon Farming Initiative-Landfill Gas) Methodology Determination
  2015”), and
  [`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md)
  and the `chubb_flag` column of
  [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md)
  joined it exactly against the scorecard’s short names, which matched
  none of the register’s 75 methods. Every project was “unclassified”,
  so the contested-share warning could never fire. The scorecard now
  carries a `register_pattern` per method, which assigns 38 of the 75
  register methods (86% of ACCUs issued); the rest (among them the 2015
  savanna and 2021 soil carbon methods, which the scorecard does not
  cover) stay “unclassified”. Contested methods account for 75% of all
  ACCUs issued.

- [`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md)
  summed `accus_issued` by default, a column the register does not have,
  so on
  [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md)
  output it fell back to counting projects (with a warning) and reported
  shares of projects, not of ACCUs. It now sums
  `accus_total_units_issued`, and
  [`cer_to_carbondata()`](https://charlescoverdale.github.io/cer/reference/cer_to_carbondata.md)
  maps that column to `issued_credits_to_date`.

### Bundled reference tables rebuilt from their sources

- **[`cer_qcmr_reference()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr_reference.md)**
  did not match the Quarterly Carbon Market Report: it gave 161 million
  cumulative ACCU issuances for 2023-Q4 and 185 million for 2024-Q4,
  where the QCMR data workbook gives 140.3 million and 159.1 million. It
  is now read from the September quarter 2026 workbook and covers every
  quarter in it: ACCU issuances and registrations, Safeguard ACCU and
  SMC surrenders, LGC validations and rooftop solar installations, each
  quarterly and cumulative. Measures the workbook does not publish (spot
  prices, active projects, covered emissions, SMC issuance, STC
  surrenders) are no longer bundled. The `source` column names the
  workbook, figure and column for every value.

- **[`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md)**
  listed 20 industries whose default intensities did not match Schedule
  1 of the Safeguard Rule (aluminium 1.650 against the Rule’s 1.94;
  alumina 0.800 against 0.545; ammonia 1.600 against 1.87). It now
  returns all 81 production variables in Schedule 1 that have a default,
  with section number, the Rule’s unit wording, and the compilation
  date. The unsourced ANZSIC column is dropped.

- **[`cer_safeguard_baseline_trajectory()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_baseline_trajectory.md)**
  compounded a 4.9 per cent decline from a 2023-24 factor of 1. Section
  31 of the Rule sets a linear emissions reduction contribution: 0.951
  in 2023-24, falling by 0.049 a year to 0.657 in 2029-30, then by
  0.03285 a year to zero. The old formula overstated the 2029-30
  baseline by 13 per cent. The function now applies the Rule’s ERC to
  the Schedule 1 intensity, accepts a production variable name or
  section number, and runs past

  2030. 

- **[`cer_safeguard_teba_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_teba_facilities.md)**
  listed 13 facilities, including one that closed in 2022, that did not
  match the CER’s register. It now holds the CER’s 24 TEBA
  determinations with their dates and ERCs, and
  [`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md)
  flags `teba_declared` only when a determination covers that financial
  year.

## cer 0.1.0

CRAN release: 2026-04-28

Initial CRAN submission. First public release. Provides R access to data
published by the Australian Clean Energy Regulator, with a post-Chubb
carbon-integrity layer, Safeguard-reform regime handling, NGER scope
discipline, QCMR reconciliation, and a full reproducibility spine.

### Data-access functions

#### ACCU Scheme (Australian Carbon Credit Units)

- [`cer_accu_projects()`](https://charlescoverdale.github.io/cer/reference/cer_accu_projects.md):
  tidy project register (method, proponent, state, crediting period,
  permanence period, ACCUs issued and relinquished). Attaches a
  post-Chubb `chubb_flag` column via the bundled integrity scorecard;
  warns when the user filters on a suspended or under-review method.
- [`cer_accu_issuances()`](https://charlescoverdale.github.io/cer/reference/cer_accu_issuances.md):
  issuance history by project and method.
- [`cer_accu_contracts()`](https://charlescoverdale.github.io/cer/reference/cer_accu_contracts.md):
  Carbon Abatement Contract register covering Emissions Reduction Fund
  auctions.
- [`cer_accu_methods()`](https://charlescoverdale.github.io/cer/reference/cer_accu_methods.md):
  static lookup of approved ACCU methods across Agriculture, Energy
  Efficiency, Landfill and Waste, Mining / Oil / Gas, and Vegetation
  sectors.
- [`cer_accu_relinquishments()`](https://charlescoverdale.github.io/cer/reference/cer_accu_relinquishments.md):
  voluntary and compliance relinquishments by project.

#### ACCU integrity layer (post-Chubb)

- [`cer_method_integrity()`](https://charlescoverdale.github.io/cer/reference/cer_method_integrity.md):
  bundled 19-method scorecard with integrity tier (high / standard /
  contested), Chubb 2022 affected flag, and Federal Register instrument
  IDs.
- [`cer_method_determination()`](https://charlescoverdale.github.io/cer/reference/cer_method_determination.md):
  Federal Register URL for a method identifier.
- [`cer_accu_aggregate()`](https://charlescoverdale.github.io/cer/reference/cer_accu_aggregate.md):
  integrity-weighted aggregation that breaks ACCU totals by tier; warns
  when the contested share exceeds 5 per cent of the total.

#### Safeguard Mechanism and NGER

- [`cer_safeguard_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_facilities.md):
  covered emissions, baselines, and Safeguard Mechanism Credits (SMCs)
  for facilities above the 100,000 tonne CO2e threshold. URL resolved
  dynamically from the CER Safeguard landing page so the function
  survives CER slug changes across reporting years. Carries a `regime`
  column (pre-reform vs post-reform for 1 July 2023 transition) and a
  `teba_declared` column joining the bundled Trade-Exposed
  Baseline-Adjusted facility list.
- [`cer_safeguard_baseline_trajectory()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_baseline_trajectory.md):
  4.9 per cent p.a. declining industry-average baseline formula.
- [`cer_safeguard_industry_baselines()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_industry_baselines.md),
  [`cer_safeguard_teba_facilities()`](https://charlescoverdale.github.io/cer/reference/cer_safeguard_teba_facilities.md):
  bundled reference tables.
- [`cer_nger_corporate()`](https://charlescoverdale.github.io/cer/reference/cer_nger_corporate.md):
  corporate-level Scope 1 and 2 emissions from the National Greenhouse
  and Energy Reporting scheme.
- [`cer_nger_electricity()`](https://charlescoverdale.github.io/cer/reference/cer_nger_electricity.md):
  facility-level emissions for electricity generators.
- [`cer_nger_scope()`](https://charlescoverdale.github.io/cer/reference/cer_nger_scope.md):
  explicit Scope 1 / Scope 2 market / Scope 2 location selector with
  clear error when the requested column is absent.
- [`cer_nger_climate_active()`](https://charlescoverdale.github.io/cer/reference/cer-defunct.md):
  column renaming to a Climate Active carbon-neutral inventory template.

#### Renewable Energy Target

- [`cer_lgc_power_stations()`](https://charlescoverdale.github.io/cer/reference/cer_lgc_power_stations.md):
  accredited power stations eligible to create Large-scale Generation
  Certificates (LGCs).
- [`cer_sres_installations()`](https://charlescoverdale.github.io/cer/reference/cer_sres_installations.md):
  monthly rooftop solar PV, solar water heater, heat pump, and battery
  installation counts and capacity by postcode.

#### Quarterly Carbon Market Report

- [`cer_qcmr()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr.md):
  aggregated certificate volumes, prices (where published), and
  abatement statistics from the CER’s Quarterly Carbon Market Report
  data workbook.
- [`cer_qcmr_reference()`](https://charlescoverdale.github.io/cer/reference/cer_qcmr_reference.md),
  [`cer_reconcile()`](https://charlescoverdale.github.io/cer/reference/cer_reconcile.md):
  diff live-fetched aggregates against QCMR headline totals; warns on
  gaps above 2 per cent.

### Reproducibility spine

- [`cer_snapshot()`](https://charlescoverdale.github.io/cer/reference/cer_snapshot.md):
  pin a session snapshot date, recorded in every `cer_tbl` provenance
  header, manifest entry, and citation.
- [`cer_sha256()`](https://charlescoverdale.github.io/cer/reference/cer_sha256.md) +
  sidecar integrity verification: every cached file is hashed at first
  download and verified on cache hit. Drift emits a warning (critical
  because CER restates retroactively).
- [`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md),
  [`cer_manifest_clear()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_clear.md),
  [`cer_manifest_write()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_write.md):
  session registry of every fetch (URL, SHA-256, snapshot pin, R and cer
  versions). Output as data frame, YAML, JSON, or CSV for paper
  appendices.
- [`cer_deposit_zenodo()`](https://charlescoverdale.github.io/cer/reference/cer_deposit_zenodo.md):
  stage or submit a Zenodo deposit for a DOI on a data vintage. Dry run
  by default; call with `upload = TRUE` and a `ZENODO_TOKEN` to mint a
  DOI.
- [`cer_cite()`](https://charlescoverdale.github.io/cer/reference/cer_cite.md):
  text / APA / BibTeX citation with snapshot, SHA-256 digest, and
  optional DOI fields.

### Legislative citation layer

- [`cer_legislative_instrument()`](https://charlescoverdale.github.io/cer/reference/cer_legislative_instrument.md):
  Federal Register URL resolver.
- `@references` section on every exported function citing governing Acts
  (Carbon Farming Initiative Act 2011, NGER Act 2007, Renewable Energy
  (Electricity) Act 2000, Safeguard Mechanism (Crediting) Amendment Act
  2023), the Chubb Review (2022) and Climate Change Authority reviews.
- `inst/CITATION` with a bibentry for the Chubb Review.

### International comparator

- [`cer_to_carbondata()`](https://charlescoverdale.github.io/cer/reference/cer_to_carbondata.md):
  remap ACCU projects to the `carbondata` Verra / Gold Standard
  voluntary-project schema for cross-market comparison.
- [`cer_international_comparator()`](https://charlescoverdale.github.io/cer/reference/cer-defunct.md):
  bundled indicative ACCU vs EU ETS / NZ ETS / WCI / Verra / Gold
  Standard reference.

### Cache management

- [`cer_cache_info()`](https://charlescoverdale.github.io/cer/reference/cer_cache_info.md):
  inspect the local cache.
- [`cer_clear_cache()`](https://charlescoverdale.github.io/cer/reference/cer_clear_cache.md):
  clear locally cached files.

### Vignettes

- `offsets-integrity-primer`: Chubb Review context and
  integrity-weighted aggregation.
- `safeguard-reform`: pre- vs post-2023 regime handling.
- `nger-scope-reconciliation`: Scope 1 / 2 discipline.
- `ret-compliance-primer`: LGC / SRES primer.
- `methodology`: hand-computed worked examples.

### Data source

Data is published by the Clean Energy Regulator at
<https://cer.gov.au/markets/reports-and-data> under a Creative Commons
Attribution 4.0 International licence. All downloads are cached locally
on first use with SHA-256 integrity verification.
