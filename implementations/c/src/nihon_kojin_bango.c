/*
 * nihon_kojin_bango.c: the Individual Number (My Number) (Japan) validator.
 *
 * The C twin of the Rust crate nihon-kojin-bango; the public API is documented in
 * include/nihon_kojin_bango.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * nihon_kojin_bango_ functions declared in the header.
 */
#include "nihon_kojin_bango.h"

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

/* The size of the stack buffer validation compacts into. A longer compact form (far longer
 * than any identifier) is built on the heap, so that the answer is the Rust crate's for every
 * input, however long. */
#define COMPACT_STACK_BUFFER 256

/* ---------------------------------------------------------------------------------------------
 * Private helpers. Each identifier library carries its own copy of the helpers it uses, so the
 * libraries share no code and have no dependencies. */

/* Writes byte c at position at of a compact form being built in out (out_size bytes), when it
 * fits with room left for the terminating NUL; otherwise does nothing. Every compact function
 * writes through emit, so a short buffer is never overrun, and returns the full length. */
static void emit(char *out, size_t out_size, size_t at, char c) {
    if (out != NULL && at + 1 < out_size) {
        out[at] = c;
    }
}

/* The identifier (length bytes) with its separators (space, dot, dash, slash) removed; nothing
 * else is touched. Writes what fits into out (see emit) and returns the full length. */
static size_t strip_separators(const char *value, size_t length, char *out, size_t out_size) {
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        char c = value[i];
        if (c != ' ' && c != '.' && c != '-' && c != '/') {
            emit(out, out_size, len++, c);
        }
    }
    return len;
}

/* True when byte c is an ASCII digit. */
static bool is_digit(char c) {
    return c >= '0' && c <= '9';
}

/* True when s (n bytes) is non-empty and every byte is an ASCII digit. */
static bool is_digits(const char *s, size_t n) {
    if (n == 0) {
        return false;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_digit(s[i])) {
            return false;
        }
    }
    return true;
}

/* Every byte a digit (else Characters), and the length one of the count allowed lengths (else
 * Length); NIHON_KOJIN_BANGO_OK when both hold. */
static nihon_kojin_bango_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return NIHON_KOJIN_BANGO_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return NIHON_KOJIN_BANGO_OK;
        }
    }
    return NIHON_KOJIN_BANGO_LENGTH;
}

/* The decimal value of an all-digit string s (n bytes); long input saturates. */
static uint64_t number(const char *s, size_t n) {
    uint64_t value = 0;
    for (size_t i = 0; i < n; i++) {
        uint64_t d = (uint64_t)(unsigned char)((unsigned char)s[i] - '0');
        if (value > (UINT64_MAX - d) / 10) {
            value = UINT64_MAX;
        } else {
            value = value * 10 + d;
        }
    }
    return value;
}

/* ---------------------------------------------------------------------------------------------
 * The compact form, built into a caller's buffer. */

static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size);

/* The compact form of value (length bytes) as a NUL-terminated string of *len bytes: in buf
 * (buf_size bytes) when it fits, otherwise in a new heap block that the caller frees. NULL only
 * when that heap allocation fails. */
static char *compact_view(const char *value, size_t length, char *buf, size_t buf_size, size_t *len) {
    size_t n = compact_unchecked(value, length, buf, buf_size);
    *len = n;
    if (n < buf_size) {
        buf[n] = '\0';
        return buf;
    }
    char *heap = malloc(n + 1);
    if (heap == NULL) {
        return NULL;
    }
    (void)compact_unchecked(value, length, heap, n + 1);
    heap[n] = '\0';
    return heap;
}

/* ---------------------------------------------------------------------------------------------
 * The validator. It receives the compact form (s, n bytes; s[n] is NUL) and applies the
 * scheme's rules in order, returning the first rule broken, or NIHON_KOJIN_BANGO_OK when every rule
 * passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static nihon_kojin_bango_result validate_compact(const char *s, size_t n) {
    // An Individual Number (My Number) is twelve digits.
    nihon_kojin_bango_result r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != NIHON_KOJIN_BANGO_OK) {
        return r;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    static const uint32_t weights[11] = {2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6};
    uint32_t sum = 0;
    for (size_t i = 0; i < 11; i++) {
        sum += (uint32_t)(s[10 - i] - '0') * weights[i];
    }
    uint32_t remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    uint32_t check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return (uint64_t)check == number(s + 11, 1) ? NIHON_KOJIN_BANGO_OK : NIHON_KOJIN_BANGO_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

nihon_kojin_bango_result nihon_kojin_bango_validate(const char *value) {
    if (value == NULL) {
        return NIHON_KOJIN_BANGO_CHARACTERS;
    }
    return nihon_kojin_bango_validate_n(value, strlen(value));
}

nihon_kojin_bango_result nihon_kojin_bango_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return NIHON_KOJIN_BANGO_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return NIHON_KOJIN_BANGO_LENGTH;
    }
    nihon_kojin_bango_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool nihon_kojin_bango_is_valid(const char *value) {
    return nihon_kojin_bango_validate(value) == NIHON_KOJIN_BANGO_OK;
}

bool nihon_kojin_bango_is_valid_n(const char *value, size_t length) {
    return nihon_kojin_bango_validate_n(value, length) == NIHON_KOJIN_BANGO_OK;
}

size_t nihon_kojin_bango_compact(const char *value, char *out, size_t out_size) {
    return nihon_kojin_bango_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t nihon_kojin_bango_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

nihon_kojin_bango_result nihon_kojin_bango_parse(const char *value, nihon_kojin_bango_value *out) {
    if (out == NULL) {
        return NIHON_KOJIN_BANGO_CHARACTERS;
    }
    out->compact[0] = '\0';
    nihon_kojin_bango_result result = nihon_kojin_bango_validate(value);
    if (result != NIHON_KOJIN_BANGO_OK) {
        return result;
    }
    if (nihon_kojin_bango_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return NIHON_KOJIN_BANGO_LENGTH;
    }
    return NIHON_KOJIN_BANGO_OK;
}

const char *nihon_kojin_bango_describe(nihon_kojin_bango_result result) {
    switch (result) {
    case NIHON_KOJIN_BANGO_OK:
        return "valid";
    case NIHON_KOJIN_BANGO_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case NIHON_KOJIN_BANGO_LENGTH:
        return "the wrong number of characters";
    case NIHON_KOJIN_BANGO_CHECKSUM:
        return "the check digit or check letter does not match";
    case NIHON_KOJIN_BANGO_DATE:
        return "an embedded date that is not a real calendar date";
    case NIHON_KOJIN_BANGO_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
