package io.publicprojects.nihon_kojin_bango

import io.publicprojects.nihon_kojin_bango.NihonKojinBango.Companion.compact
import io.publicprojects.nihon_kojin_bango.NihonKojinBango.Companion.isValid
import io.publicprojects.nihon_kojin_bango.NihonKojinBango.Companion.parse
import io.publicprojects.nihon_kojin_bango.NihonKojinBango.Companion.parseOrNull
import io.publicprojects.nihon_kojin_bango.NihonKojinBango.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class NihonKojinBangoTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "1234 5678 9018" to null,
            "123456789018" to null,
            "123456789019" to ErrorKind.CHECKSUM,
            "12345678901" to ErrorKind.LENGTH,
            "12345678901x" to ErrorKind.CHARACTERS,
            "100000000080" to null,
            "100000000030" to null,
            "1234 5678 9019" to ErrorKind.CHECKSUM,
            "\u00a7234 5678 9018" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("1234 5678 9018", null)
        assertTrue(isValid("1234 5678 9018"))
        val id = parse("1234 5678 9018")
        assertEquals(compact("1234 5678 9018"), id.value)
        assertEquals("123456789018", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("1234 5678 9018"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("1234 5678 9018")).hashCode())
        assertEquals(0, id.compareTo(parse("1234 5678 9018")))
    }

    @Test
    fun workedExamples() {
        for ((value, expected) in worked) {
            expect(value, expected)
            assertEquals(expected == null, isValid(value), value)
            if (expected == null) {
                assertEquals(compact(value), parse(value).value, value)
            } else {
                val thrown = assertFailsWith<IdentifierException>(value) { parse(value) }
                assertEquals(expected, thrown.kind, value)
                assertNull(parseOrNull(value), value)
            }
        }
    }

    @Test
    fun compactIsIdempotent() {
        for ((value, expected) in worked) {
            val once = compact(value)
            assertEquals(once, compact(once), value)
            expect(once, expected)
        }
    }

    @Test
    fun validationIsTotal() {
        val chars = "1234 5678 9018".codePoints().toArray().map { String(Character.toChars(it)) }
        for (i in chars.indices) {
            for (replacement in listOf("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                val value = chars.toMutableList().also { it[i] = replacement }.joinToString("")
                validate(value)
                compact(value)
            }
        }
        for (i in 0 until chars.size - 1) {
            for (replacement in listOf("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                val value = chars.subList(0, i).joinToString("") + replacement +
                    chars.subList(i + 2, chars.size).joinToString("")
                validate(value)
            }
        }
        for (n in 0 until 40) {
            for (c in listOf("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                validate(c.repeat(n))
            }
        }
    }

    @Test
    fun errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a7234 5678 9018", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7234 5678 9018") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertEquals(ErrorKind.CHARACTERS.description, thrown.message)
        assertFalse(assertNotNull(thrown.message).contains("\u00a7"))
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description)
        assertEquals(
            listOf(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
            ErrorKind.entries.toList(),
        )
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    fun checksRemaindersZeroAndOne() {
        expect("1234 5678 9018", null)
        expect("100000000080", null)
        expect("100000000030", null)
        expect("1234 5678 9019", ErrorKind.CHECKSUM)
    }
}
