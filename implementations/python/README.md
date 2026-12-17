# nihon-kojin-bango-with-python

Validate the **Individual Number (My Number)** of **Japan** — 個人番号 / マイナンバー (Kojin Bangō / My Number) (日本 (Nihon)) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`nihon-kojin-bango`](https://github.com/publicprojects-io/nihon-kojin-bango/tree/main/implementations/rust): same rules, same results.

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
pip install publicprojects-nihon-kojin-bango
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_nihon_kojin_bango`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_nihon_kojin_bango import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("1234 5678 9018")  # None
is_valid("1234 5678 9018")  # True

# A malformed value fails with the rule it broke.
validate("§234 5678 9018") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_nihon_kojin_bango import is_valid, validate

typed = "1234 5678 9018"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_nihon_kojin_bango import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§234 5678 9018")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_nihon_kojin_bango import NihonKojinBango

number = NihonKojinBango.parse("1234 5678 9018")
assert number.value == "123456789018"
assert str(number) == "123456789018"
assert f"stored {len(number.value)} characters" == "stored 12 characters"
```

### 4. Normalize before storing

```python
from publicprojects_nihon_kojin_bango import compact

assert compact("1234 5678 9018") == "123456789018"
```

### 5. Check many values at once

```python
from publicprojects_nihon_kojin_bango import is_valid, validate

inputs = ["1234 5678 9018", "§234 5678 9018", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["1234 5678 9018"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_nihon_kojin_bango import ErrorKind, IdentifierError, NihonKojinBango

try:
    NihonKojinBango.parse("§234 5678 9018")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert NihonKojinBango.try_parse("§234 5678 9018") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234 5678 9018` | `None` |
| `123456789018` | `None` |
| `123456789019` | `ErrorKind.CHECKSUM` |
| `12345678901` | `ErrorKind.LENGTH` |
| `12345678901x` | `ErrorKind.CHARACTERS` |
| `100000000080` | `None` |
| `100000000030` | `None` |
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
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `NihonKojinBango` | A validated, immutable value: `NihonKojinBango(value)` or `NihonKojinBango.parse(value)` (raise `IdentifierError`), `NihonKojinBango.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_nihon_kojin_bango)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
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
pytest                  # unit tests, worked examples and the README examples
mypy                    # strict type check of src and tests
ruff check && ruff format --check
```

## References

- [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)
- [Specification](spec/index.md)
- Lily Design System `nihon-kojin-bango-input` and `nihon-kojin-bango-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
