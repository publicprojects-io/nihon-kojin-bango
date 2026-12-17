// ==== nihon-kojin-bango
private static function validateCompact(string $s): ?ErrorKind
{
    // An Individual Number (My Number) is twelve digits.
    $e = self::checkDigits($s, [12]);
    if ($e !== null) {
        return $e;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    $d = self::digitsOf(substr($s, 0, 11));
    $weights = [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6];
    $sum = 0;
    for ($i = 0; $i < 11; $i++) {
        $sum += $d[10 - $i] * $weights[$i];
    }
    $remainder = $sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    $check = $remainder <= 1 ? 0 : 11 - $remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return $check === self::number(substr($s, 11)) ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksRemaindersZeroAndOne(): void
{
    $this->expect('1234 5678 9018', null);
    $this->expect('100000000080', null);
    $this->expect('100000000030', null);
    $this->expect('1234 5678 9019', ErrorKind::Checksum);
}
