// Package nihon_kojin_bango validates the Individual Number (My Number) of Japan (個人番号 / マイナンバー
// (Kojin Bangō / My Number)).
//
// Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit:
// the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for
// positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder
// subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0). Unifies tax,
// social-security, and health-insurance administration under one number.
//
// Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right:
// 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.
//
// The rules are tried in order and the first one broken is reported:
//
//   - Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//   - Length: too few or too many characters once separators are removed.
//   - Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
// This module is the Go twin of the Rust crate nihon-kojin-bango: same rules, same error kinds,
// same worked examples. The contract is in spec/index.md.
package nihon_kojin_bango

// ErrorKind is why an identifier failed validation: which rule it broke. It implements error,
// and its message never contains any part of the input, so it is safe to log. The kinds are the
// same in every identifier module of this family, and match the Rust crates' Error variants.
type ErrorKind int

// none is the internal "no rule broken" result of the validator; Validate turns it into nil.
const none ErrorKind = -1

const (
	// Characters: Characters that cannot appear in this identifier. For this identifier: a character
	// outside the identifier's alphabet, such as a letter where only digits belong, a lower-case
	// letter, or a symbol.
	Characters ErrorKind = iota

	// Length: The wrong number of characters. For this identifier: too few or too many characters once
	// separators are removed.
	Length

	// Checksum: The check digit or check letter does not match. For this identifier: the check digit
	// or check letter does not match the rest of the number, which usually means a typing mistake.
	Checksum

	// Date: An embedded date of birth that is not a real calendar date. Never reported by this
	// identifier; it exists so that every identifier package has the same error kinds.
	Date

	// Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
	// impossible serial). Never reported by this identifier; it exists so that every identifier
	// package has the same error kinds.
	Structure
)

// Error returns a short lower-case description of the rule, the same text as the Rust crate's
// Display. It never contains any part of the input.
func (k ErrorKind) Error() string {
	switch k {
	case Characters:
		return "characters that cannot appear in this identifier"
	case Length:
		return "the wrong number of characters"
	case Checksum:
		return "the check digit or check letter does not match"
	case Date:
		return "an embedded date that is not a real calendar date"
	case Structure:
		return "a structural rule of the scheme is broken"
	}
	return "unknown error kind"
}

// String returns the kind's name, such as "Checksum".
func (k ErrorKind) String() string {
	switch k {
	case Characters:
		return "Characters"
	case Length:
		return "Length"
	case Checksum:
		return "Checksum"
	case Date:
		return "Date"
	case Structure:
		return "Structure"
	}
	return "ErrorKind(?)"
}

// Validate validates a Individual Number (My Number) (Japan). The value is first reduced to its
// Compact form; the rules then run in order and the first one broken is returned as an ErrorKind.
// It returns nil when every rule passes. A passing value is well formed; it is not proof that the
// identifier was issued.
func Validate(value string) error {
	// Separators are removed first, then the identifier's own rules run on what remains.
	if k := validateCompact(compactUnchecked(value)); k != none {
		return k
	}
	return nil
}

// IsValid reports whether Validate accepts the identifier.
func IsValid(value string) bool {
	return Validate(value) == nil
}

// Compact returns the form that is validated and stored. The identifier with its separators (space,
// dot, dash, slash) removed; nothing else is touched. It never fails: validation, not
// normalization, decides whether a value is acceptable. Applying it twice gives the same result as
// applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// NihonKojinBango is a Individual Number (My Number) (Japan) that has passed Validate, held in its
// Compact form. Make one with Parse; two spellings of one identifier give equal values. The zero
// value holds an empty string and was never validated.
type NihonKojinBango struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (NihonKojinBango, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return NihonKojinBango{}, k
	}
	return NihonKojinBango{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id NihonKojinBango) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id NihonKojinBango) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *NihonKojinBango) UnmarshalText(text []byte) error {
	parsed, err := Parse(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or none when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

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

// compactUnchecked removes separators; see Compact.
func compactUnchecked(value string) string {
	return stripSeparators(value)
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier module carries its own copy of the helpers it uses, so the
// modules share no code and have no dependencies.

// stripSeparators returns the identifier with its separators (space, dot, dash, slash)
// removed; nothing else is touched.
func stripSeparators(value string) string {
	out := make([]byte, 0, len(value))
	for i := 0; i < len(value); i++ {
		switch value[i] {
		case ' ', '.', '-', '/':
		default:
			out = append(out, value[i])
		}
	}
	return string(out)
}

// isDigits reports whether s is non-empty and every byte is an ASCII digit.
func isDigits(s string) bool {
	if len(s) == 0 {
		return false
	}
	for i := 0; i < len(s); i++ {
		if s[i] < '0' || s[i] > '9' {
			return false
		}
	}
	return true
}

// checkDigits requires every byte to be a digit (else Characters) and the length to be one of
// the allowed lengths (else Length); it returns none when both hold.
func checkDigits(s string, lengths ...int) ErrorKind {
	if !isDigits(s) {
		return Characters
	}
	for _, length := range lengths {
		if len(s) == length {
			return none
		}
	}
	return Length
}

// digitsOf returns the value of each byte of an all-digit string.
func digitsOf(s string) []int {
	digits := make([]int, len(s))
	for i := 0; i < len(s); i++ {
		digits[i] = int(s[i]) - '0'
	}
	return digits
}

// number returns the decimal value of an all-digit string; a value too large saturates at MaxUint64.
func number(s string) uint64 {
	const maxUint64 = ^uint64(0)
	var n uint64
	for i := 0; i < len(s); i++ {
		d := uint64(s[i] - '0')
		if n > (maxUint64-d)/10 {
			n = maxUint64
		} else {
			n = n*10 + d
		}
	}
	return n
}
