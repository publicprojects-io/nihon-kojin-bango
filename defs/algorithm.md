## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [12])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 12, else report
   `Length`.
2. **Check digit.** Let `d = digits_of(s[0..11])`. Read the eleven digits from the right (the
   digit next to the check first) with the weights 2 3 4 5 6 7 2 3 4 5 6; that is, `d[10]` has
   weight 2, `d[9]` weight 3, ..., `d[0]` weight 6. Let `remainder = sum mod 11`; the check is 0
   when the remainder is 0 or 1, else `11 - remainder`. It must equal `number(s[11..])` (the
   twelfth digit), else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [12])                      # Characters, Length
    d = digits_of(s[0..11])
    weights = [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6]
    sum = 0
    for i from 0 to 10:
        sum = sum + d[10 - i] * weights[i]
    remainder = sum mod 11
    check = 0 if remainder <= 1 else 11 - remainder
    if check != number(s[11..]):
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- From the left, the weights on `d[0]` to `d[10]` are 6 5 4 3 2 7 6 5 4 3 2.
- Worked example: `1234 5678 9018`: 1·6 + 2·5 + 3·4 + 4·3 + 5·2 + 6·7 + 7·6 + 8·5 + 9·4 + 0·3 +
  1·2 = 212; 212 mod 11 = 3; 11 - 3 = 8, matching the twelfth digit.
