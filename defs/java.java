// ==== nihon-kojin-bango
private static ErrorKind validateCompact(String s) {
    // An Individual Number (My Number) is twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    int[] d = digitsOf(s.substring(0, 11));
    int[] weights = {2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6};
    int sum = 0;
    for (int i = 0; i < 11; i++) {
        sum += d[10 - i] * weights[i];
    }
    int remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    int check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return check == number(s.substring(11)) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksRemaindersZeroAndOne() {
    expect("1234 5678 9018", null);
    expect("100000000080", null);
    expect("100000000030", null);
    expect("1234 5678 9019", ErrorKind.CHECKSUM);
}
