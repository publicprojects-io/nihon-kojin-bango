// ==== nihon-kojin-bango
private static E? ValidateCompact(string s)
{
    // An Individual Number (My Number) is twelve digits.
    if (CheckDigits(s, 12) is { } shape)
    {
        return shape;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    var d = DigitsOf(s[..11]);
    Array.Reverse(d);
    var sum = WeightedSum(d, [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6]);
    var remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    var check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return check == Number(s[11..]) ? null : E.Checksum;
}
// TESTS
/// <summary>Checks remainders zero and one.</summary>
[Fact]
public void ChecksRemaindersZeroAndOne()
{
    Assert.Null(Id.Validate("1234 5678 9018"));
    Assert.Null(Id.Validate("100000000080"));
    Assert.Null(Id.Validate("100000000030"));
    Assert.Equal(E.Checksum, Id.Validate("1234 5678 9019"));
}
