// ==== nihon-kojin-bango
private fun validateCompact(s: String): ErrorKind? {
    // An Individual Number (My Number) is twelve digits.
    checkDigits(s, 12)?.let { return it }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    val d = digitsOf(s.substring(0, 11))
    val weights = intArrayOf(2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6)
    var sum = 0
    for (i in 0 until 11) {
        sum += d[10 - i] * weights[i]
    }
    val remainder = sum % 11
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    val check = if (remainder <= 1) 0 else 11 - remainder
    // The twelfth digit must equal the computed check, else Checksum.
    return if (check.toLong() == number(s.substring(11))) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksRemaindersZeroAndOne() {
    expect("1234 5678 9018", null)
    expect("100000000080", null)
    expect("100000000030", null)
    expect("1234 5678 9019", ErrorKind.CHECKSUM)
}
