# Individual Number (My Number) (Japan)

Validate the **Individual Number (My Number)** of **Japan** — 個人番号 / マイナンバー (Kojin Bangō / My Number) (日本 (Nihon)) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Japan (日本 (Nihon)), ISO 3166 code `JP` |
| Identifier | Individual Number (My Number) |
| Native name | 個人番号 / マイナンバー (Kojin Bangō / My Number) |
| Example | `1234 5678 9018` (compact form `123456789018`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit: the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0). Unifies tax, social-security, and health-insurance administration under one number.

**Where to find it:** Printed on the Individual Number Card (マイナンバーカード) and the paper Notification Card, and required when enrolling in Japan's National Health Insurance (国民健康保険).

## Format and validation rules

**Format:** Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit: the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0).

**Rules:** Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right: 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/nihon-kojin-bango-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/nihon-kojin-bango-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/nihon-kojin-bango-with-specifications/test-vectors.json)
- [Individual Number](https://en.wikipedia.org/wiki/Individual_Number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`nihon-kojin-bango-c`](nihon-kojin-bango-c/) | [README](nihon-kojin-bango-c/README.md) | [spec](nihon-kojin-bango-c/spec/index.md) |
| C++ | [`nihon-kojin-bango-cpp`](nihon-kojin-bango-cpp/) | [README](nihon-kojin-bango-cpp/README.md) | [spec](nihon-kojin-bango-cpp/spec/index.md) |
| C# | [`nihon-kojin-bango-csharp`](nihon-kojin-bango-csharp/) | [README](nihon-kojin-bango-csharp/README.md) | [spec](nihon-kojin-bango-csharp/spec/index.md) |
| Elixir | [`nihon-kojin-bango-elixir`](nihon-kojin-bango-elixir/) | [README](nihon-kojin-bango-elixir/README.md) | [spec](nihon-kojin-bango-elixir/spec/index.md) |
| Go | [`nihon-kojin-bango-go`](nihon-kojin-bango-go/) | [README](nihon-kojin-bango-go/README.md) | [spec](nihon-kojin-bango-go/spec/index.md) |
| Java | [`nihon-kojin-bango-java`](nihon-kojin-bango-java/) | [README](nihon-kojin-bango-java/README.md) | [spec](nihon-kojin-bango-java/spec/index.md) |
| JavaScript | [`nihon-kojin-bango-javascript`](nihon-kojin-bango-javascript/) | [README](nihon-kojin-bango-javascript/README.md) | [spec](nihon-kojin-bango-javascript/spec/index.md) |
| Kotlin | [`nihon-kojin-bango-kotlin`](nihon-kojin-bango-kotlin/) | [README](nihon-kojin-bango-kotlin/README.md) | [spec](nihon-kojin-bango-kotlin/spec/index.md) |
| PHP | [`nihon-kojin-bango-php`](nihon-kojin-bango-php/) | [README](nihon-kojin-bango-php/README.md) | [spec](nihon-kojin-bango-php/spec/index.md) |
| Python | [`nihon-kojin-bango-python`](nihon-kojin-bango-python/) | [README](nihon-kojin-bango-python/README.md) | [spec](nihon-kojin-bango-python/spec/index.md) |
| Ruby | [`nihon-kojin-bango-ruby`](nihon-kojin-bango-ruby/) | [README](nihon-kojin-bango-ruby/README.md) | [spec](nihon-kojin-bango-ruby/spec/index.md) |
| Rust | [`nihon-kojin-bango-rust`](nihon-kojin-bango-rust/) | [README](nihon-kojin-bango-rust/README.md) | [spec](nihon-kojin-bango-rust/spec/index.md) |
| Swift | [`nihon-kojin-bango-swift`](nihon-kojin-bango-swift/) | [README](nihon-kojin-bango-swift/README.md) | [spec](nihon-kojin-bango-swift/spec/index.md) |
| TypeScript | [`nihon-kojin-bango-typescript`](nihon-kojin-bango-typescript/) | [README](nihon-kojin-bango-typescript/README.md) | [spec](nihon-kojin-bango-typescript/spec/index.md) |
| Zig | [`nihon-kojin-bango-zig`](nihon-kojin-bango-zig/) | [README](nihon-kojin-bango-zig/README.md) | [spec](nihon-kojin-bango-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
