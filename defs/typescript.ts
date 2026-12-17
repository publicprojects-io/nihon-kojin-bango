// ==== nihon-kojin-bango
function validateCompact(s: string): ErrorKind | null {
    // An Individual Number (My Number) is twelve digits.
    const e = checkDigits(s, [12]);
    if (e) return e;
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    const sum = weightedSum(digitsOf(s.slice(0, 11)).reverse(), [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6]);
    const remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    const check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return check === number(s.slice(11)) ? null : "Checksum";
}
// TESTS
test("checks remainders zero and one", () => {
    expect(validate("1234 5678 9018")).toEqual({ valid: true });
    expect(validate("100000000080")).toEqual({ valid: true });
    expect(validate("100000000030")).toEqual({ valid: true });
    expect(validate("1234 5678 9019")).toEqual({ valid: false, error: "Checksum" });
});
