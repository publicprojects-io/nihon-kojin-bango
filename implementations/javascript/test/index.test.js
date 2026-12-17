import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, NihonKojinBango, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["1234 5678 9018", { valid: true }],
    ["123456789018", { valid: true }],
    ["123456789019", { valid: false, error: "Checksum" }],
    ["12345678901", { valid: false, error: "Length" }],
    ["12345678901x", { valid: false, error: "Characters" }],
    ["100000000080", { valid: true }],
    ["100000000030", { valid: true }],
    ["1234 5678 9019", { valid: false, error: "Checksum" }],
    ["§234 5678 9018", { valid: false, error: "Characters" }],
];

describe("@publicprojects/nihon-kojin-bango-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("1234 5678 9018"), { valid: true });
        assert.equal(isValid("1234 5678 9018"), true);
        const id = NihonKojinBango.parse("1234 5678 9018");
        assert.equal(id.value, compact("1234 5678 9018"));
        assert.equal(id.value, "123456789018");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(NihonKojinBango.tryParse("1234 5678 9018")?.equals(id), true);
        assert.equal(NihonKojinBango.parse(compact("1234 5678 9018")).equals(id), true);
        assert.equal(id.equals(null), false);
        assert.equal(id.equals(undefined), false);
        assert.equal(id.equals(id.value), false);
        assert.equal(id.equals({}), false);
    });

    for (const [value, expected] of WORKED) {
        test(`worked example ${JSON.stringify(value)}`, () => {
            assert.deepEqual(validate(value), expected);
            assert.equal(isValid(value), expected.valid);
            if (expected.valid) {
                assert.equal(NihonKojinBango.parse(value).value, compact(value));
            } else {
                assert.throws(() => NihonKojinBango.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(NihonKojinBango.tryParse(value), undefined);
            }
        });
    }

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            assert.equal(compact(once), once);
            assert.deepEqual(validate(once), validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."1234 5678 9018"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                assert.doesNotThrow(() => validate(chars.join("")));
                assert.doesNotThrow(() => compact(chars.join("")));
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ", "𝟘"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                assert.doesNotThrow(() => validate(chars.join("")));
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                assert.doesNotThrow(() => validate(c.repeat(n)));
            }
        }
        // A lone surrogate is a JavaScript string too.
        assert.doesNotThrow(() => validate("\ud800" + "1234 5678 9018"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§234 5678 9018"), { valid: false, error: "Characters" });
        assert.throws(() => NihonKojinBango.parse("§234 5678 9018"), IdentifierError);
        try {
            NihonKojinBango.parse("§234 5678 9018");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(NihonKojinBango.tryParse("§234 5678 9018"), undefined);
        assert.equal(ERROR_MESSAGES.Checksum, "the check digit or check letter does not match");
        assert.equal(Object.isFrozen(ERROR_MESSAGES), true);
    });

    test("a value that is not a string is a programming error", () => {
        // @ts-expect-error: a number is not a string.
        assert.throws(() => validate(42), { name: "TypeError", message: /^validate:/ });
        // @ts-expect-error: a number is not a string.
        assert.throws(() => isValid(42), { name: "TypeError", message: /^isValid:/ });
        // @ts-expect-error: null is not a string.
        assert.throws(() => compact(null), { name: "TypeError", message: /^compact:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => NihonKojinBango.parse(undefined), { name: "TypeError", message: /^NihonKojinBango\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => NihonKojinBango.tryParse(undefined), { name: "TypeError", message: /^NihonKojinBango\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new NihonKojinBango(Symbol("NihonKojinBango"), "1234 5678 9018"), TypeError);
    });
});

describe("@publicprojects/nihon-kojin-bango-with-javascript: scheme-specific cases", () => {
    test("checks remainders zero and one", () => {
        assert.deepEqual(validate("1234 5678 9018"), { valid: true });
        assert.deepEqual(validate("100000000080"), { valid: true });
        assert.deepEqual(validate("100000000030"), { valid: true });
        assert.deepEqual(validate("1234 5678 9019"), { valid: false, error: "Checksum" });
    });
});
