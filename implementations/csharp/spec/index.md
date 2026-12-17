# Spec: Individual Number (My Number) (Japan) — C#

- **Package**: `PublicProjects.NihonKojinBango`
- **Source**: [`src/PublicProjects.NihonKojinBango/NihonKojinBango.cs`](../src/PublicProjects.NihonKojinBango/NihonKojinBango.cs)
- **Status**: implemented
- **Twin**: the Rust crate `nihon-kojin-bango`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `nihon-kojin-bango` components and validator; [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `NihonKojinBango.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1234 5678 9018` | `123456789018` |
| `1234 5678 9019` | `123456789019` |

## Contract

### `NihonKojinBango.Validate(string value) : NihonKojinBangoError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right: 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.
- The rules are tried in this order and the first broken is returned:

1. `NihonKojinBangoError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `NihonKojinBangoError.Length`: too few or too many characters once separators are removed.
3. `NihonKojinBangoError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `NihonKojinBangoError.K`).

- `NihonKojinBango.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `NihonKojinBango.Parse(x)` throws `NihonKojinBangoException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `NihonKojinBango.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `NihonKojinBangoError.Characters` | `characters that cannot appear in this identifier` | yes |
| `NihonKojinBangoError.Length` | `the wrong number of characters` | yes |
| `NihonKojinBangoError.Checksum` | `the check digit or check letter does not match` | yes |
| `NihonKojinBangoError.Date` | `an embedded date that is not a real calendar date` | no |
| `NihonKojinBangoError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1234 5678 9018` | `null` |
| `123456789018` | `null` |
| `123456789019` | `NihonKojinBangoError.Checksum` |
| `12345678901` | `NihonKojinBangoError.Length` |
| `12345678901x` | `NihonKojinBangoError.Characters` |
| `100000000080` | `null` |
| `100000000030` | `null` |
| `1234 5678 9019` | `NihonKojinBangoError.Checksum` |
| `§234 5678 9018` | `NihonKojinBangoError.Characters` |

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
2. the code in `src/PublicProjects.NihonKojinBango/NihonKojinBango.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)
- Lily Design System `nihon-kojin-bango-input` and `nihon-kojin-bango-view` component documentation.
