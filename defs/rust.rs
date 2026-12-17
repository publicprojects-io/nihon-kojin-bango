// ==== nihon-kojin-bango
// EXAMPLE: "1234 5678 9018"
/// Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the
/// right: 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.
fn validate_compact(s: &str) -> Result<(), E> {
    // An Individual Number (My Number) is twelve digits.
    check_digits(s, &[12])?;
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    let sum: u32 = digits_of(&s[..11])
        .iter()
        .rev()
        .zip([2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])
        .map(|(n, w)| n * w)
        .sum();
    let remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    let check = if remainder <= 1 { 0 } else { 11 - remainder };
    // The twelfth digit must equal the computed check, else Checksum.
    if u64::from(check) == number(&s[11..]) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_remainders_zero_and_one() {
    assert_eq!(validate("1234 5678 9018"), Ok(()));
    assert_eq!(validate("100000000080"), Ok(()));
    assert_eq!(validate("100000000030"), Ok(()));
    assert_eq!(validate("1234 5678 9019"), Err(E::Checksum));
}
