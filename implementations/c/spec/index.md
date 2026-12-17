# Spec: Individual Number (My Number) (Japan) — C

- **Package**: `nihon-kojin-bango-with-c`
- **Source**: [`src/nihon_kojin_bango.c`](../src/nihon_kojin_bango.c)
- **Status**: implemented
- **Twin**: the Rust crate `nihon-kojin-bango`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `nihon-kojin-bango` components and validator; [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Japan (日本 (Nihon)) |
| ISO 3166 code | `JP` |
| Identifier | Individual Number (My Number) |
| Native name | 個人番号 / マイナンバー (Kojin Bangō / My Number) |
| Check digit | yes |

Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit: the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0). Unifies tax, social-security, and health-insurance administration under one number.

Where a person finds it: Printed on the Individual Number Card (マイナンバーカード) and the paper Notification Card, and required when enrolling in Japan's National Health Insurance (国民健康保険).

## Format

Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit: the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0).

## Normalization

### `size_t nihon_kojin_bango_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1234 5678 9018` | `123456789018` |
| `1234 5678 9019` | `123456789019` |

## Contract

### `nihon_kojin_bango_result nihon_kojin_bango_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right: 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.
- The rules are tried in this order and the first broken is returned:

1. `NIHON_KOJIN_BANGO_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `NIHON_KOJIN_BANGO_LENGTH`: too few or too many characters once separators are removed.
3. `NIHON_KOJIN_BANGO_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `NIHON_KOJIN_BANGO_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `NIHON_KOJIN_BANGO_OK`, `Err(Error::K)` ↔ `NIHON_KOJIN_BANGO_K`).

- `nihon_kojin_bango_validate` returns `NIHON_KOJIN_BANGO_OK` (zero) or exactly one of the five error kinds; `NULL` gives `NIHON_KOJIN_BANGO_CHARACTERS`.
- `nihon_kojin_bango_is_valid(x)` is true exactly when `nihon_kojin_bango_validate(x)` is `NIHON_KOJIN_BANGO_OK`.
- `nihon_kojin_bango_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `nihon_kojin_bango_parse(x, &v)` returns what `nihon_kojin_bango_validate(x)` returns; on `NIHON_KOJIN_BANGO_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `nihon_kojin_bango_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `NIHON_KOJIN_BANGO_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `NIHON_KOJIN_BANGO_LENGTH` | `the wrong number of characters` | yes |
| `NIHON_KOJIN_BANGO_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `NIHON_KOJIN_BANGO_DATE` | `an embedded date that is not a real calendar date` | no |
| `NIHON_KOJIN_BANGO_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1234 5678 9018` | `NIHON_KOJIN_BANGO_OK` |
| `123456789018` | `NIHON_KOJIN_BANGO_OK` |
| `123456789019` | `NIHON_KOJIN_BANGO_CHECKSUM` |
| `12345678901` | `NIHON_KOJIN_BANGO_LENGTH` |
| `12345678901x` | `NIHON_KOJIN_BANGO_CHARACTERS` |
| `100000000080` | `NIHON_KOJIN_BANGO_OK` |
| `100000000030` | `NIHON_KOJIN_BANGO_OK` |
| `1234 5678 9019` | `NIHON_KOJIN_BANGO_CHECKSUM` |
| `§234 5678 9018` | `NIHON_KOJIN_BANGO_CHARACTERS` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/nihon_kojin_bango.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)
- Lily Design System `nihon-kojin-bango-input` and `nihon-kojin-bango-view` component documentation.
