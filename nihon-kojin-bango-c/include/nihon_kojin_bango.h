/**
 * @file nihon_kojin_bango.h
 * @brief Validate the Individual Number (My Number) of Japan (個人番号 / マイナンバー (Kojin Bangō / My
 *     Number)).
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
 * The rules are tried in order and the first one broken is reported:
 *
 * - NIHON_KOJIN_BANGO_CHARACTERS: a character outside the identifier's alphabet, such as a letter
 *   where only digits belong, a lower-case letter, or a symbol.
 * - NIHON_KOJIN_BANGO_LENGTH: too few or too many characters once separators are removed.
 * - NIHON_KOJIN_BANGO_CHECKSUM: the check digit or check letter does not match the rest of the
 *   number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate nihon-kojin-bango: same rules, same error kinds,
 * same worked examples. The contract is in spec/index.md.
 */
#ifndef NIHON_KOJIN_BANGO_H
#define NIHON_KOJIN_BANGO_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: NIHON_KOJIN_BANGO_OK, or why the identifier failed (which rule it
 * broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with nihon_kojin_bango_describe(); the description never
 * contains any part of the input, so it is safe to log.
 */
typedef enum nihon_kojin_bango_result {
    /** Every rule passes: the value is well formed. */
    NIHON_KOJIN_BANGO_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    NIHON_KOJIN_BANGO_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    NIHON_KOJIN_BANGO_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    NIHON_KOJIN_BANGO_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    NIHON_KOJIN_BANGO_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    NIHON_KOJIN_BANGO_STRUCTURE = 5,
} nihon_kojin_bango_result;

/**
 * The size of nihon_kojin_bango_value::compact: longer than the compact form of any valid value.
 */
#define NIHON_KOJIN_BANGO_VALUE_CAPACITY 64

/**
 * A Individual Number (My Number) (Japan) that has passed nihon_kojin_bango_validate(), held in its
 * compact form. Make one with nihon_kojin_bango_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct nihon_kojin_bango_value {
    /** The compact form, NUL-terminated. */
    char compact[NIHON_KOJIN_BANGO_VALUE_CAPACITY];
} nihon_kojin_bango_value;

/**
 * Validates a Individual Number (My Number) (Japan). The value is first reduced to its compact form
 * (see nihon_kojin_bango_compact()); the rules then run in order and the first one broken is
 * returned. A passing value is well formed; it is not proof that the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              NIHON_KOJIN_BANGO_CHARACTERS.
 * @return NIHON_KOJIN_BANGO_OK when every rule passes, otherwise the kind of the first rule broken.
 */
nihon_kojin_bango_result nihon_kojin_bango_validate(const char *value);

/**
 * True when nihon_kojin_bango_validate() returns NIHON_KOJIN_BANGO_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool nihon_kojin_bango_is_valid(const char *value);

/**
 * As nihon_kojin_bango_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as NIHON_KOJIN_BANGO_CHARACTERS.
 * @param length The number of bytes.
 */
nihon_kojin_bango_result nihon_kojin_bango_validate_n(const char *value, size_t length);

/**
 * True when nihon_kojin_bango_validate_n() returns NIHON_KOJIN_BANGO_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool nihon_kojin_bango_is_valid_n(const char *value, size_t length);

/**
 * Writes the form that is validated and stored. The identifier with its separators (space, dot,
 * dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
 * decides whether a value is acceptable. Applying it twice gives the same result as applying it
 * once.
 *
 * It behaves like snprintf: it returns the length of the whole compact form (without the NUL)
 * and, when out_size is not zero, writes as much of it as fits in out_size - 1 bytes followed by
 * a NUL. The result was cut short exactly when the return value is out_size or more; a cut may
 * fall inside a multi-byte character. Nothing is written when out_size is zero.
 *
 * @param value    A NUL-terminated string; NULL compacts to the empty string.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t nihon_kojin_bango_compact(const char *value, char *out, size_t out_size);

/**
 * As nihon_kojin_bango_compact(), for a string given by its bytes and length rather than
 * NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t nihon_kojin_bango_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as nihon_kojin_bango_validate() does and, when it is valid, keeps its compact
 * form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as NIHON_KOJIN_BANGO_CHARACTERS).
 * @param out   Receives the compact form when the result is NIHON_KOJIN_BANGO_OK, and the empty
 *              string
 *              otherwise; NULL is rejected as NIHON_KOJIN_BANGO_CHARACTERS.
 * @return The same result as nihon_kojin_bango_validate().
 */
nihon_kojin_bango_result nihon_kojin_bango_parse(const char *value, nihon_kojin_bango_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for NIHON_KOJIN_BANGO_OK). It never contains any part of the
 * input.
 *
 * @param result A nihon_kojin_bango_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *nihon_kojin_bango_describe(nihon_kojin_bango_result result);

#ifdef __cplusplus
}
#endif

#endif /* NIHON_KOJIN_BANGO_H */
