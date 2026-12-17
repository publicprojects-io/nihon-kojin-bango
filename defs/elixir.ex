# ==== nihon-kojin-bango
defp validate_compact(s) do
  # An Individual Number (My Number) is twelve digits.
  with :ok <- check_digits(s, [12]) do
    # The first eleven digits, read from the right (the digit next to the check first), are
    # weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    sum =
      binary_part(s, 0, 11)
      |> digits_of()
      |> Enum.reverse()
      |> weighted_sum([2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])

    remainder = rem(sum, 11)
    # Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    check = if remainder <= 1, do: 0, else: 11 - remainder
    # The twelfth digit must equal the computed check, else Checksum.
    if check == number(binary_part(s, 11, 1)), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks remainders zero and one" do
  expect("1234 5678 9018", :ok)
  expect("100000000080", :ok)
  expect("100000000030", :ok)
  expect("1234 5678 9019", :checksum)
end
