# nihon-kojin-bango-with-go

Validate the **Individual Number (My Number)** of **Japan** — 個人番号 / マイナンバー (Kojin Bangō / My Number) (日本 (Nihon)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`nihon-kojin-bango`](https://github.com/publicprojects-io/nihon-kojin-bango/tree/main/implementations/rust): same rules, same results.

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
go get github.com/publicprojects-io/nihon-kojin-bango/implementations/go
```

The module needs Go 1.22 or later. Import it as `nihon_kojin_bango "github.com/publicprojects-io/nihon-kojin-bango/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
nihon_kojin_bango.Validate("1234 5678 9018") // nil
nihon_kojin_bango.IsValid("1234 5678 9018") // true

// A malformed value fails with the rule it broke.
errors.Is(nihon_kojin_bango.Validate("§234 5678 9018"), nihon_kojin_bango.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	nihon_kojin_bango "github.com/publicprojects-io/nihon-kojin-bango/implementations/go"
)

func main() {
	typed := "1234 5678 9018"
	if err := nihon_kojin_bango.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	nihon_kojin_bango "github.com/publicprojects-io/nihon-kojin-bango/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, nihon_kojin_bango.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, nihon_kojin_bango.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, nihon_kojin_bango.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, nihon_kojin_bango.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, nihon_kojin_bango.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(nihon_kojin_bango.Validate("§234 5678 9018")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	nihon_kojin_bango "github.com/publicprojects-io/nihon-kojin-bango/implementations/go"
)

func main() {
	id, err := nihon_kojin_bango.Parse("1234 5678 9018")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 123456789018
	// stored 12 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	nihon_kojin_bango "github.com/publicprojects-io/nihon-kojin-bango/implementations/go"
)

func main() {
	fmt.Println(nihon_kojin_bango.Compact("1234 5678 9018"))
	// Output:
	// 123456789018
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	nihon_kojin_bango "github.com/publicprojects-io/nihon-kojin-bango/implementations/go"
)

func main() {
	inputs := []string{"1234 5678 9018", "§234 5678 9018", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if nihon_kojin_bango.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	nihon_kojin_bango "github.com/publicprojects-io/nihon-kojin-bango/implementations/go"
)

func main() {
	_, err := nihon_kojin_bango.Parse("§234 5678 9018")
	var kind nihon_kojin_bango.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == nihon_kojin_bango.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234 5678 9018` | `nil` |
| `123456789018` | `nil` |
| `123456789019` | `nihon_kojin_bango.Checksum` |
| `12345678901` | `nihon_kojin_bango.Length` |
| `12345678901x` | `nihon_kojin_bango.Characters` |
| `100000000080` | `nil` |
| `100000000030` | `nil` |
| `1234 5678 9019` | `nihon_kojin_bango.Checksum` |
| `§234 5678 9018` | `nihon_kojin_bango.Characters` |

## Format

Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit: the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0).

## Validation rules

Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right: 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678901x` |
| `Length` | too few or too many characters once separators are removed | `12345678901` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456789019` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `NihonKojinBango` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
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
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)
- [Specification](spec/index.md)
- Lily Design System `nihon-kojin-bango-input` and `nihon-kojin-bango-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
