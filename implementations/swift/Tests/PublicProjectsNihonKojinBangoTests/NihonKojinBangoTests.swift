import Foundation
import XCTest
import PublicProjectsNihonKojinBango

final class NihonKojinBangoTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("1234 5678 9018", nil),
        ("123456789018", nil),
        ("123456789019", .checksum),
        ("12345678901", .length),
        ("12345678901x", .characters),
        ("100000000080", nil),
        ("100000000030", nil),
        ("1234 5678 9019", .checksum),
        ("§234 5678 9018", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(NihonKojinBango.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("1234 5678 9018", nil)
        XCTAssertTrue(NihonKojinBango.isValid("1234 5678 9018"))
        let id = try NihonKojinBango.parse("1234 5678 9018")
        sameBytes(id.value, NihonKojinBango.compact("1234 5678 9018"))
        sameBytes(id.value, "123456789018")
        sameBytes(id.description, id.value)
        XCTAssertEqual(NihonKojinBango("1234 5678 9018"), id)
        XCTAssertEqual(NihonKojinBango(id.description), id)
        XCTAssertEqual(try NihonKojinBango.parse(NihonKojinBango.compact("1234 5678 9018")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try NihonKojinBango.parse(NihonKojinBango.compact("1234 5678 9018"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"123456789018\"]")
        XCTAssertEqual(try JSONDecoder().decode([NihonKojinBango].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([NihonKojinBango].self, from: Data("[\"§234 5678 9018\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(NihonKojinBango.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(NihonKojinBango(value) == nil, want != nil)
            do {
                let id = try NihonKojinBango.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, NihonKojinBango.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = NihonKojinBango.compact(value)
            sameBytes(NihonKojinBango.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("1234 5678 9018".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = NihonKojinBango.validate(value)
                _ = NihonKojinBango.compact(value)
                _ = NihonKojinBango(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = NihonKojinBango.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = NihonKojinBango.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = NihonKojinBango.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = NihonKojinBango.validate("§234 5678 9018")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksRemaindersZeroAndOne() {
        expect("1234 5678 9018", nil)
        expect("100000000080", nil)
        expect("100000000030", nil)
        expect("1234 5678 9019", .checksum)
    }
}
