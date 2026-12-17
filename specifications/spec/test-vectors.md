---
title: "Test vectors: Individual Number (My Number) (Japan)"
identifier: nihon-kojin-bango
version: 0.1.1
status: accepted
---

# Test vectors: Individual Number (My Number) (Japan)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `1234 5678 9018` | `Ok` | `123456789018` |
| <a id="tv-2"></a>TV-2 | `123456789018` | `Ok` | `123456789018` |
| <a id="tv-3"></a>TV-3 | `123456789019` | `Checksum` | `123456789019` |
| <a id="tv-4"></a>TV-4 | `12345678901` | `Length` | `12345678901` |
| <a id="tv-5"></a>TV-5 | `12345678901x` | `Characters` | `12345678901x` |
| <a id="tv-6"></a>TV-6 | `100000000080` | `Ok` | `100000000080` |
| <a id="tv-7"></a>TV-7 | `100000000030` | `Ok` | `100000000030` |
| <a id="tv-8"></a>TV-8 | `1234 5678 9019` | `Checksum` | `123456789019` |
| <a id="tv-9"></a>TV-9 | `§234 5678 9018` | `Characters` | `§23456789018` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `1234 5678 9018` | `123456789018` |
| <a id="cv-2"></a>CV-2 | `1234 5678 9019` | `123456789019` |
