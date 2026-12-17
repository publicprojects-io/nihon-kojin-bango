// ==== nihon-kojin-bango
static E validate_compact(const char *s, size_t n) {
    // An Individual Number (My Number) is twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    static const uint32_t weights[11] = {2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6};
    uint32_t sum = 0;
    for (size_t i = 0; i < 11; i++) {
        sum += (uint32_t)(s[10 - i] - '0') * weights[i];
    }
    uint32_t remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    uint32_t check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return (uint64_t)check == number(s + 11, 1) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_remainders_zero_and_one(void) {
    expect("1234 5678 9018", E_OK);
    expect("100000000080", E_OK);
    expect("100000000030", E_OK);
    expect("1234 5678 9019", E_CHECKSUM);
}
