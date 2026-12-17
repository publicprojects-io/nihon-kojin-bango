# nihon-kojin-bango-with-kotlin

Validate the **Individual Number (My Number)** of **Japan** — 個人番号 / マイナンバー (Kojin Bangō / My Number) (日本 (Nihon)) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`nihon-kojin-bango`](https://github.com/publicprojects-io/nihon-kojin-bango/tree/main/implementations/rust): same rules, same results.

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

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:nihon-kojin-bango-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>nihon-kojin-bango-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.nihon_kojin_bango`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.nihon_kojin_bango.NihonKojinBango

// A well-formed value passes.
NihonKojinBango.validate("1234 5678 9018") // null
NihonKojinBango.isValid("1234 5678 9018") // true

// A malformed value fails with the rule it broke.
NihonKojinBango.validate("\u00a7234 5678 9018") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.nihon_kojin_bango.NihonKojinBango
import io.publicprojects.nihon_kojin_bango.ErrorKind
import io.publicprojects.nihon_kojin_bango.IdentifierException
import kotlin.test.*

val typed = "1234 5678 9018"
if (NihonKojinBango.validate(typed) == null) {
    // Accept the value.
}
assertTrue(NihonKojinBango.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.nihon_kojin_bango.NihonKojinBango
import io.publicprojects.nihon_kojin_bango.ErrorKind
import io.publicprojects.nihon_kojin_bango.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = NihonKojinBango.validate("\u00a7234 5678 9018")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.nihon_kojin_bango.NihonKojinBango
import io.publicprojects.nihon_kojin_bango.ErrorKind
import io.publicprojects.nihon_kojin_bango.IdentifierException
import kotlin.test.*

val id = NihonKojinBango.parse("1234 5678 9018")
assertEquals("123456789018", id.value)
assertEquals("stored 12 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.nihon_kojin_bango.NihonKojinBango
import io.publicprojects.nihon_kojin_bango.ErrorKind
import io.publicprojects.nihon_kojin_bango.IdentifierException
import kotlin.test.*

assertEquals("123456789018", NihonKojinBango.compact("1234 5678 9018"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.nihon_kojin_bango.NihonKojinBango
import io.publicprojects.nihon_kojin_bango.ErrorKind
import io.publicprojects.nihon_kojin_bango.IdentifierException
import kotlin.test.*

val inputs = listOf("1234 5678 9018", "\u00a7234 5678 9018", "")
val accepted = inputs.filter { NihonKojinBango.isValid(it) }
assertEquals(listOf("1234 5678 9018"), accepted)

val problems = inputs.mapNotNull { NihonKojinBango.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.nihon_kojin_bango.NihonKojinBango
import io.publicprojects.nihon_kojin_bango.ErrorKind
import io.publicprojects.nihon_kojin_bango.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { NihonKojinBango.parse("\u00a7234 5678 9018") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(NihonKojinBango.parseOrNull("\u00a7234 5678 9018"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234 5678 9018` | `null` |
| `123456789018` | `null` |
| `123456789019` | `ErrorKind.CHECKSUM` |
| `12345678901` | `ErrorKind.LENGTH` |
| `12345678901x` | `ErrorKind.CHARACTERS` |
| `100000000080` | `null` |
| `100000000030` | `null` |
| `1234 5678 9019` | `ErrorKind.CHECKSUM` |
| `§234 5678 9018` | `ErrorKind.CHARACTERS` |

## Format

Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit: the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0).

## Validation rules

Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right: 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678901x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `12345678901` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456789019` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NihonKojinBango.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `NihonKojinBango.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `NihonKojinBango.compact(value: String): String` | The normalized form that is validated and stored. |
| `NihonKojinBango` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`. |

Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the KDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with all warnings as errors; `NihonKojinBango` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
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
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)
- [Specification](spec/index.md)
- Lily Design System `nihon-kojin-bango-input` and `nihon-kojin-bango-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
