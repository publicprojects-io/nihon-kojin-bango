// ==== nihon-kojin-bango
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // An Individual Number (My Number) is twelve digits.
    if (auto e = check_digits(s, {12})) {
        return e;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    const auto d = digits_of(s.substr(0, 11));
    static constexpr long long weights[11] = {2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6};
    long long sum = 0;
    for (std::size_t i = 0; i < 11; ++i) {
        sum += d[10 - i] * weights[i];
    }
    const long long remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    const long long check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    if (check == number(s.substr(11))) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_remainders_zero_and_one() {
    expect("1234 5678 9018", std::nullopt);
    expect("100000000080", std::nullopt);
    expect("100000000030", std::nullopt);
    expect("1234 5678 9019", error_kind::checksum);
}
