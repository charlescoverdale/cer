# Address of a law on the Federal Register of Legislation

Builds the address of a law from its number there. Methods of the ACCU
Scheme, the Safeguard Rule and the NGER determinations are all on the
Register. For a method,
[`cer_method_determination()`](https://charlescoverdale.github.io/cer/reference/cer_method_determination.md)
finds the number too.

## Usage

``` r
cer_legislative_instrument(instrument)
```

## Arguments

- instrument:

  The number, such as `"F2024L01473"`. An instrument has an L, a
  compilation of one a C, and an Act is like `"C2011A00101"`.

## Value

The address of its newest text.

## Details

The number is not looked up, only checked for its form, and the Register
opens a page even for a number that does not exist. Follow the link and
read the title.

## See also

Other reproducibility:
[`cer_cite()`](https://charlescoverdale.github.io/cer/reference/cer_cite.md),
[`cer_deposit_zenodo()`](https://charlescoverdale.github.io/cer/reference/cer_deposit_zenodo.md),
[`cer_manifest()`](https://charlescoverdale.github.io/cer/reference/cer_manifest.md),
[`cer_manifest_clear()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_clear.md),
[`cer_manifest_write()`](https://charlescoverdale.github.io/cer/reference/cer_manifest_write.md),
[`cer_sha256()`](https://charlescoverdale.github.io/cer/reference/cer_sha256.md),
[`cer_snapshot()`](https://charlescoverdale.github.io/cer/reference/cer_snapshot.md)

## Examples

``` r
# Reforestation by Environmental or Mallee Plantings (FullCAM), 2024
cer_legislative_instrument("F2024L01473")
```
