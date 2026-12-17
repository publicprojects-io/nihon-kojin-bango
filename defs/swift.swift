// ==== nihon-kojin-bango
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // An Individual Number (My Number) is twelve digits.
    if let e = checkDigits(s, 12) {
        return e
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    let sum = weightedSum(digitsOf(s[0..<11]).reversed(), [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])
    let remainder = sum % 11
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    let check = remainder <= 1 ? 0 : 11 - remainder
    // The twelfth digit must equal the computed check, else Checksum.
    return check == Int(number(s[11...])) ? nil : .checksum
}
// TESTS
func testChecksRemaindersZeroAndOne() {
    expect("1234 5678 9018", nil)
    expect("100000000080", nil)
    expect("100000000030", nil)
    expect("1234 5678 9019", .checksum)
}
