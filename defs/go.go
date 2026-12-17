// ==== nihon-kojin-bango
func validateCompact(s string) ErrorKind {
	// An Individual Number (My Number) is twelve digits.
	if e := checkDigits(s, 12); e != none {
		return e
	}
	// The first eleven digits, read from the right (the digit next to the check first), are
	// weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
	d := digitsOf(s[:11])
	weights := []int{2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6}
	sum := 0
	for i := 0; i < 11; i++ {
		sum += d[10-i] * weights[i]
	}
	remainder := sum % 11
	// Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
	check := 11 - remainder
	if remainder <= 1 {
		check = 0
	}
	// The twelfth digit must equal the computed check, else Checksum.
	if check == int(number(s[11:])) {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksRemaindersZeroAndOne(t *testing.T) {
	expect(t, "1234 5678 9018", none)
	expect(t, "100000000080", none)
	expect(t, "100000000030", none)
	expect(t, "1234 5678 9019", Checksum)
}
