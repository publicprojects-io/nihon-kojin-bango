import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, NihonKojinBango, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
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

describe("@publicprojects/nihon-kojin-bango-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("1234 5678 9018")).toEqual({ valid: true });
        expect(isValid("1234 5678 9018")).toBe(true);
        const id = NihonKojinBango.parse("1234 5678 9018");
        expect(id.value).toBe(compact("1234 5678 9018"));
        expect(id.value).toBe("123456789018");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(NihonKojinBango.tryParse("1234 5678 9018")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(NihonKojinBango.parse(compact("1234 5678 9018")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(NihonKojinBango.parse(value).value).toBe(compact(value));
        } else {
            expect(() => NihonKojinBango.parse(value)).toThrow(IdentifierError);
            try {
                NihonKojinBango.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(NihonKojinBango.tryParse(value)).toBeUndefined();
        }
    });

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            expect(compact(once)).toBe(once);
            expect(validate(once)).toEqual(validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."1234 5678 9018"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                expect(() => validate(chars.join(""))).not.toThrow();
                expect(() => compact(chars.join(""))).not.toThrow();
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                expect(() => validate(chars.join(""))).not.toThrow();
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                expect(() => validate(c.repeat(n))).not.toThrow();
            }
        }
        expect(() => validate("\ud800" + "1234 5678 9018")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§234 5678 9018");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => NihonKojinBango.parse("§234 5678 9018")).toThrow(IdentifierError);
        try {
            NihonKojinBango.parse("§234 5678 9018");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(NihonKojinBango.tryParse("§234 5678 9018")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => NihonKojinBango.parse(undefined as unknown as string)).toThrow(/^NihonKojinBango\.parse:/);
        expect(() => NihonKojinBango.tryParse(undefined as unknown as string)).toThrow(/^NihonKojinBango\.tryParse:/);
    });
});

describe("@publicprojects/nihon-kojin-bango-with-typescript: scheme-specific cases", () => {
    test("checks remainders zero and one", () => {
        expect(validate("1234 5678 9018")).toEqual({ valid: true });
        expect(validate("100000000080")).toEqual({ valid: true });
        expect(validate("100000000030")).toEqual({ valid: true });
        expect(validate("1234 5678 9019")).toEqual({ valid: false, error: "Checksum" });
    });
});
