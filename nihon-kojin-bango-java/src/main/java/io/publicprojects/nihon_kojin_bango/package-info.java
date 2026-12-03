/**
 * Validate the Individual Number (My Number) of Japan (個人番号 / マイナンバー (Kojin Bangō / My Number)).
 *
 * <p>Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit:
 * the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for
 * positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder
 * subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0). Unifies tax,
 * social-security, and health-insurance administration under one number.
 *
 * <p>Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right:
 * 11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code nihon-kojin-bango}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.nihon_kojin_bango;
