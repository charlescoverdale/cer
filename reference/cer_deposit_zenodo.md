# Deposit the files used in this session on Zenodo

The Regulator overwrites most of its files and keeps no old versions. A
copy on Zenodo, with its own DOI, lets others repeat an analysis on the
same data. This collects the files in
[`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md),
together with the manifest, and can upload them as a draft.

## Usage

``` r
cer_deposit_zenodo(
  title = NULL,
  description = NULL,
  creators = NULL,
  keywords = c("Clean Energy Regulator", "Australia", "carbon markets"),
  upload = FALSE,
  sandbox = FALSE,
  token = NULL
)
```

## Source

Zenodo's interface: <https://developers.zenodo.org/>.

## Arguments

- title, description:

  The deposit's title and description. By default they say what the
  files are and when they were downloaded.

- creators:

  Who is making the deposit, as a list of lists: each has a `name`
  ("Family name, Given names") and may have an `affiliation` and an
  `orcid`. Needed for an upload.

- keywords:

  Keywords, as text.

- upload:

  `TRUE` to make the draft. `FALSE` (the default) only prepares it.

- sandbox:

  `TRUE` to use Zenodo's test site, which has its own accounts and
  tokens.

- token:

  A Zenodo access token that may write deposits. By default it is read
  from the environment variable `ZENODO_TOKEN`, or
  `ZENODO_SANDBOX_TOKEN` with `sandbox = TRUE`.

## Value

Invisibly, a list: `payload` (what Zenodo is told about the deposit) and
`files`, a data frame with the `path` of each file and its `name` in the
deposit. After an upload also `deposit_id`, `doi` (reserved, and in use
once you publish) and `url`, the address of the draft.

## Details

By default nothing is sent: look at the result first. With
`upload = TRUE` it makes a draft on Zenodo. A draft is private and can
be deleted. You publish it yourself, on Zenodo's website, and that
cannot be undone.

The Regulator's files are under CC BY 4.0, which allows this as long as
it is credited. The description does that.

## See also

Other reproducibility:
[`cer_cite()`](https://charlescoverdale.github.io/cer/reference/cer_cite.md),
[`cer_legislative_instrument()`](https://charlescoverdale.github.io/cer/reference/cer_legislative_instrument.md),
[`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md),
[`cer_manifest_clear()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_clear.md),
[`cer_manifest_write()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_write.md),
[`cer_sha256()`](https://charlescoverdale.github.io/cer/reference/cer_sha256.md),
[`cer_snapshot()`](https://charlescoverdale.github.io/cer/reference/cer_snapshot.md)

## Examples

``` r
# \donttest{
op <- options(cer.cache_dir = tempdir())
try({
  cer_accu_contracts()
  d <- cer_deposit_zenodo(creators = list(list(name = "Coverdale, Charles")))
  d$files$name
})
options(op)
# }
```
