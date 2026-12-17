package io.publicprojects.nihon_kojin_bango

/**
 * A Individual Number (My Number) (Japan) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit:
 * the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for
 * positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder
 * subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0). Unifies tax,
 * social-security, and health-insurance administration under one number.
 *
 * Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right:
 * 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `nihon-kojin-bango`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * NihonKojinBango.validate("1234 5678 9018") // null
 * NihonKojinBango.parse("1234 5678 9018").value // "123456789018"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class NihonKojinBango private constructor(val value: String) : Comparable<NihonKojinBango> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is NihonKojinBango && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: NihonKojinBango): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Individual Number (My Number) (Japan). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.CHECKSUM]: the check digit or check letter does not match the rest of the
         *   number, which usually means a typing mistake.
         *
         * @param value the identifier as typed or stored, with or without separators
         * @return null when every rule passes, otherwise the first rule broken. A passing value is
         *     well formed; it is not proof that the identifier was issued.
         */
        @JvmStatic
        fun validate(value: String): ErrorKind? =
            // Separators are removed first, then the identifier's own rules run on what remains.
            validateCompact(compactUnchecked(value))

        /**
         * True when [validate] accepts the identifier.
         *
         * @param value the identifier as typed or stored
         */
        @JvmStatic
        fun isValid(value: String): Boolean = validate(value) == null

        /**
         * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
         * touched.
         *
         * [validate] calls this first, and [NihonKojinBango] stores its result. It never fails on a
         * string: validation, not normalization, decides whether a value is acceptable. Applying it
         * twice gives the same result as applying it once.
         *
         * @param value the identifier as typed or stored
         * @return the compact form
         */
        @JvmStatic
        fun compact(value: String): String = compactUnchecked(value)

        /**
         * Validates the identifier and keeps its [compact] form.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier
         * @throws IdentifierException naming the first rule broken
         */
        @JvmStatic
        fun parse(value: String): NihonKojinBango {
            validate(value)?.let { throw IdentifierException(it) }
            return NihonKojinBango(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): NihonKojinBango? = if (isValid(value)) NihonKojinBango(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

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

        /** Separators removed; see [compact]. */
        private fun compactUnchecked(value: String): String = stripSeparators(value)
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
private fun stripSeparators(value: String): String =
    value.filter { it != ' ' && it != '.' && it != '-' && it != '/' }

/** True when [s] is non-empty and every character is an ASCII digit. */
private fun isDigits(s: String): Boolean = s.isNotEmpty() && s.all { it in '0'..'9' }

/**
 * Every character a digit (else [ErrorKind.CHARACTERS]), and one of the allowed [lengths] (else
 * [ErrorKind.LENGTH]); null when both hold.
 */
private fun checkDigits(s: String, vararg lengths: Int): ErrorKind? = when {
    !isDigits(s) -> ErrorKind.CHARACTERS
    s.length in lengths -> null
    else -> ErrorKind.LENGTH
}

/** The value of each character of an all-digit string. */
private fun digitsOf(s: String): IntArray = IntArray(s.length) { s[it] - '0' }

/** The decimal value of an all-digit string; a value too large for a Long saturates. */
private fun number(s: String): Long {
    var n = 0L
    for (c in s) {
        val d = (c.code - '0'.code) and 0xFFFF
        n = if (n > (Long.MAX_VALUE - d) / 10) Long.MAX_VALUE else n * 10 + d
    }
    return n
}
