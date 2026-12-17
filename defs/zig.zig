// ==== nihon-kojin-bango
/// The longest compact form a valid value can have.
const max_compact_length: usize = 12;

fn validateCompact(s: []const u8) ?ErrorKind {
    // An Individual Number (My Number) is twelve digits.
    if (checkDigits(s, &.{12})) |e| return e;
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    const weights = [_]i64{ 2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6 };
    var sum: i64 = 0;
    for (weights, 0..) |w, i| {
        sum += digitValue(s[10 - i]) * w;
    }
    const remainder = @mod(sum, 11);
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    const check = if (remainder <= 1) 0 else 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    if (check == number(s[11..])) return null;
    return .checksum;
}
// TESTS
test "checks_remainders_zero_and_one" {
    try expect("1234 5678 9018", null);
    try expect("100000000080", null);
    try expect("100000000030", null);
    try expect("1234 5678 9019", .checksum);
}
