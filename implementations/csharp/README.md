# PublicProjects.NihonKojinBango

Validate the **Individual Number (My Number)** of **Japan** — 個人番号 / マイナンバー (Kojin Bangō / My Number) (日本 (Nihon)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`nihon-kojin-bango`](https://github.com/publicprojects-io/nihon-kojin-bango/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit: the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0). Unifies tax, social-security, and health-insurance administration under one number.

**Where to find it:** Printed on the Individual Number Card (マイナンバーカード) and the paper Notification Card, and required when enrolling in Japan's National Health Insurance (国民健康保険).

| | |
|---|---|
| Country | Japan (日本 (Nihon)), ISO 3166 code `JP` |
| Identifier | Individual Number (My Number) |
| Native name | 個人番号 / マイナンバー (Kojin Bangō / My Number) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.NihonKojinBango
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
NihonKojinBango.Validate("1234 5678 9018"); // null
NihonKojinBango.IsValid("1234 5678 9018"); // true

// A malformed value fails with the rule it broke.
NihonKojinBango.Validate("\u00a7234 5678 9018"); // NihonKojinBangoError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1234 5678 9018";
if (NihonKojinBango.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(NihonKojinBango.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(NihonKojinBangoError error) => error switch
{
        NihonKojinBangoError.Characters => "This number contains characters that are not allowed.",
        NihonKojinBangoError.Length => "This number has the wrong number of characters.",
        NihonKojinBangoError.Checksum => "This number looks mistyped: its check digit does not match.",
        NihonKojinBangoError.Date => "The date of birth in this number is not a real date.",
        NihonKojinBangoError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = NihonKojinBango.Validate("\u00a7234 5678 9018");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(NihonKojinBango id) => $"stored {id.Value.Length} characters";

var id = NihonKojinBango.Parse("1234 5678 9018");
Assert.Equal("123456789018", id.Value);
Assert.Equal("stored 12 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("123456789018", NihonKojinBango.Compact("1234 5678 9018"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1234 5678 9018", "\u00a7234 5678 9018", ""];
var accepted = inputs.Where(NihonKojinBango.IsValid).ToArray();
Assert.Equal(new[] { "1234 5678 9018" }, accepted);

var problems = inputs.Select(NihonKojinBango.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<NihonKojinBangoException>(() => NihonKojinBango.Parse("\u00a7234 5678 9018"));
Assert.Equal(NihonKojinBangoError.Characters, thrown.Error);
Assert.False(NihonKojinBango.TryParse("\u00a7234 5678 9018", out _));
```

## Examples

Every row below is a test in this package.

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

## Format

Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit: the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0).

## Validation rules

Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right: 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `NihonKojinBangoError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678901x` |
| `NihonKojinBangoError.Length` | too few or too many characters once separators are removed | `12345678901` |
| `NihonKojinBangoError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456789019` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NihonKojinBango.Validate(string) : NihonKojinBangoError?` | Check a value; on failure, name the rule it broke. |
| `NihonKojinBango.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `NihonKojinBango.Compact(string) : string` | The normalized form that is validated and stored. |
| `NihonKojinBango` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `NihonKojinBangoError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `NihonKojinBango.Describe(NihonKojinBangoError) : string` | A fixed description of each error kind. |
| `NihonKojinBangoException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the XML documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.
- **Same as Rust.** Results match the Rust crate `nihon-kojin-bango` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)
- [Specification](spec/index.md)
- Lily Design System `nihon-kojin-bango-input` and `nihon-kojin-bango-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
