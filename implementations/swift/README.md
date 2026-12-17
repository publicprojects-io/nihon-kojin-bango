# nihon-kojin-bango-with-swift

Validate the **Individual Number (My Number)** of **Japan** — 個人番号 / マイナンバー (Kojin Bangō / My Number) (日本 (Nihon)) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`nihon-kojin-bango`](https://github.com/publicprojects-io/nihon-kojin-bango/tree/main/implementations/rust): same rules, same results.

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

Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/publicprojects-io/nihon-kojin-bango.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsNihonKojinBango", package: "nihon-kojin-bango-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsNihonKojinBango`; the module is named `PublicProjectsNihonKojinBango` and the type `NihonKojinBango`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsNihonKojinBango

// A well-formed value passes.
NihonKojinBango.validate("1234 5678 9018") // nil
NihonKojinBango.isValid("1234 5678 9018") // true

// A malformed value fails with the rule it broke.
NihonKojinBango.validate("§234 5678 9018") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsNihonKojinBango

let typed = "1234 5678 9018"
if NihonKojinBango.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsNihonKojinBango

func message(_ error: ErrorKind) -> String {
    switch error {
    case .characters:
        return "This number contains characters that are not allowed."
    case .length:
        return "This number has the wrong number of characters."
    case .checksum:
        return "This number looks mistyped: its check digit does not match."
    case .date:
        return "The date of birth in this number is not a real date."
    case .structure:
        return "This number does not follow the issuing rules."
    }
}

if let error = NihonKojinBango.validate("§234 5678 9018") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsNihonKojinBango

let id = try NihonKojinBango.parse("1234 5678 9018")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 123456789018
// stored 12 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsNihonKojinBango

print(NihonKojinBango.compact("1234 5678 9018"))
// Prints:
// 123456789018
```

### 5. Check many values at once

```swift
import PublicProjectsNihonKojinBango

let inputs = ["1234 5678 9018", "§234 5678 9018", ""]
let accepted = inputs.filter { NihonKojinBango.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsNihonKojinBango

do {
    _ = try NihonKojinBango.parse("§234 5678 9018")
} catch {
    print(error as? ErrorKind == .characters)
    print(error)
}
// Prints:
// true
// characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234 5678 9018` | `nil` |
| `123456789018` | `nil` |
| `123456789019` | `.checksum` |
| `12345678901` | `.length` |
| `12345678901x` | `.characters` |
| `100000000080` | `nil` |
| `100000000030` | `nil` |
| `1234 5678 9019` | `.checksum` |
| `§234 5678 9018` | `.characters` |

## Format

Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit: the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0).

## Validation rules

Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right: 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678901x` |
| `.length` | too few or too many characters once separators are removed | `12345678901` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456789019` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NihonKojinBango.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `NihonKojinBango.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `NihonKojinBango.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `NihonKojinBango.parse(_ value: String) throws -> NihonKojinBango` | Validate and keep the value; throws the `ErrorKind`. |
| `NihonKojinBango.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `NihonKojinBango` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
| `ErrorKind` | `.characters`, `.length`, `.checksum`, `.date`, `.structure`; an `Error`, `CaseIterable` and `Sendable` enum whose `rawValue` is the Rust variant name and whose `description` is the fixed message. |

Every function is total over strings: none traps or throws anything but an `ErrorKind`. Full documentation is in the Swift doc comments (Quick Help, DocC).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Swift doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Builds with `-warnings-as-errors`; no Foundation, no dependencies.
- **Bytes, not grapheme clusters.** Rules run on the UTF-8 bytes of the string, exactly as the Rust crate's do, so canonical equivalence and grapheme clustering never change a result; equality, hashing and ordering of values compare bytes too.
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
swift build -Xswiftc -warnings-as-errors
swift test   # unit tests, worked examples and the README examples
```

## References

- [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)
- [Specification](spec/index.md)
- Lily Design System `nihon-kojin-bango-input` and `nihon-kojin-bango-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
