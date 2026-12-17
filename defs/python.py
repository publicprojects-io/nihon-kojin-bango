# ==== nihon-kojin-bango
def _validate_compact(s: str) -> ErrorKind | None:
    # An Individual Number (My Number) is twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    # The first eleven digits, read from the right (the digit next to the check first), are
    # weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    total = _weighted_sum(_digits_of(s[:11])[::-1], [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])
    remainder = total % 11
    # Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    check = 0 if remainder <= 1 else 11 - remainder
    # The twelfth digit must equal the computed check, else Checksum.
    return None if check == _number(s[11:]) else ErrorKind.CHECKSUM
# TESTS
def test_checks_remainders_zero_and_one() -> None:
    expect("1234 5678 9018", None)
    expect("100000000080", None)
    expect("100000000030", None)
    expect("1234 5678 9019", ErrorKind.CHECKSUM)
