# nihon-kojin-bango-with-c

Validate the **Individual Number (My Number)** of **Japan** — 個人番号 / マイナンバー (Kojin Bangō / My Number) (日本 (Nihon)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`nihon-kojin-bango`](https://github.com/publicprojects-io/nihon-kojin-bango/tree/main/implementations/rust): same rules, same results.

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

Copy `include/nihon_kojin_bango.h` and `src/nihon_kojin_bango.c` into your project, or build the static library:

```sh
make            # build/libnihon_kojin_bango.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "nihon_kojin_bango.h"`.

## Quick start

```c
#include "nihon_kojin_bango.h"

/* A well-formed value passes. */
nihon_kojin_bango_validate("1234 5678 9018"); /* NIHON_KOJIN_BANGO_OK */
nihon_kojin_bango_is_valid("1234 5678 9018"); /* true */

/* A malformed value fails with the rule it broke. */
nihon_kojin_bango_validate("§234 5678 9018"); /* NIHON_KOJIN_BANGO_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "nihon_kojin_bango.h"

void example_validate(void) {
    const char *typed = "1234 5678 9018";
    if (nihon_kojin_bango_validate(typed) == NIHON_KOJIN_BANGO_OK) {
        /* Accept the value. */
    }
    assert(nihon_kojin_bango_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "nihon_kojin_bango.h"

static const char *message(nihon_kojin_bango_result result) {
    switch (result) {
    case NIHON_KOJIN_BANGO_OK:
        return "";
    case NIHON_KOJIN_BANGO_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case NIHON_KOJIN_BANGO_LENGTH:
        return "This number has the wrong number of characters.";
    case NIHON_KOJIN_BANGO_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case NIHON_KOJIN_BANGO_DATE:
        return "The date of birth in this number is not a real date.";
    case NIHON_KOJIN_BANGO_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(nihon_kojin_bango_validate("§234 5678 9018")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "nihon_kojin_bango.h"

void example_parse(void) {
    nihon_kojin_bango_value id;
    if (nihon_kojin_bango_parse("1234 5678 9018", &id) == NIHON_KOJIN_BANGO_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "123456789018") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "nihon_kojin_bango.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = nihon_kojin_bango_compact("1234 5678 9018", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "123456789018") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "nihon_kojin_bango.h"

void example_many(void) {
    const char *inputs[] = {"1234 5678 9018", "§234 5678 9018", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (nihon_kojin_bango_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "nihon_kojin_bango.h"

void example_describe(void) {
    nihon_kojin_bango_result result = nihon_kojin_bango_validate("§234 5678 9018");
    assert(result == NIHON_KOJIN_BANGO_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(nihon_kojin_bango_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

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

## Format

Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit: the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0).

## Validation rules

Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right: 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `NIHON_KOJIN_BANGO_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678901x` |
| `NIHON_KOJIN_BANGO_LENGTH` | too few or too many characters once separators are removed | `12345678901` |
| `NIHON_KOJIN_BANGO_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456789019` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `nihon_kojin_bango_result nihon_kojin_bango_validate(const char *value)` | Check a value: `NIHON_KOJIN_BANGO_OK`, or the kind of the first rule it broke. |
| `bool nihon_kojin_bango_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t nihon_kojin_bango_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `nihon_kojin_bango_validate_n`, `nihon_kojin_bango_is_valid_n`, `nihon_kojin_bango_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `nihon_kojin_bango_result nihon_kojin_bango_parse(const char *value, nihon_kojin_bango_value *out)` | Validate and keep the compact form in a `nihon_kojin_bango_value`. |
| `const char *nihon_kojin_bango_describe(nihon_kojin_bango_result result)` | A short description of the rule, which never contains any part of the input. |
| `nihon_kojin_bango_result` | `NIHON_KOJIN_BANGO_OK` (0), `NIHON_KOJIN_BANGO_CHARACTERS`, `NIHON_KOJIN_BANGO_LENGTH`, `NIHON_KOJIN_BANGO_CHECKSUM`, `NIHON_KOJIN_BANGO_DATE`, `NIHON_KOJIN_BANGO_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `NIHON_KOJIN_BANGO_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `nihon_kojin_bango_` or `NIHON_KOJIN_BANGO_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/nihon_kojin_bango.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)
- [Specification](spec/index.md)
- Lily Design System `nihon-kojin-bango-input` and `nihon-kojin-bango-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
