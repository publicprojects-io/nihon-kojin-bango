# ==== nihon-kojin-bango
def validate_compact(s)
  # An Individual Number (My Number) is twelve digits.
  shape = check_digits(s, 12)
  return shape if shape

  # The first eleven digits, read from the right (the digit next to the check first), are
  # weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
  sum = weighted_sum(digits_of(s[0...11]).reverse, [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])
  remainder = sum % 11
  # Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
  check = remainder <= 1 ? 0 : 11 - remainder
  # The twelfth digit must equal the computed check, else Checksum.
  check == number(s[11..]) ? nil : :checksum
end
# TESTS
def test_checks_remainders_zero_and_one
  assert_kind "1234 5678 9018", nil
  assert_kind "100000000080", nil
  assert_kind "100000000030", nil
  assert_kind "1234 5678 9019", :checksum
end
