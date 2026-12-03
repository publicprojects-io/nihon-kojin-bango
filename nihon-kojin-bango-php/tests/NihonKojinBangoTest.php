<?php

declare(strict_types=1);

namespace PublicProjects\NihonKojinBango\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\NihonKojinBango\ErrorKind;
use PublicProjects\NihonKojinBango\IdentifierException;
use PublicProjects\NihonKojinBango\NihonKojinBango;

final class NihonKojinBangoTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1234 5678 9018', null],
            ['123456789018', null],
            ['123456789019', ErrorKind::Checksum],
            ['12345678901', ErrorKind::Length],
            ['12345678901x', ErrorKind::Characters],
            ['100000000080', null],
            ['100000000030', null],
            ['1234 5678 9019', ErrorKind::Checksum],
            ['§234 5678 9018', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, NihonKojinBango::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1234 5678 9018', null);
        self::assertTrue(NihonKojinBango::isValid('1234 5678 9018'));
        $id = NihonKojinBango::parse('1234 5678 9018');
        self::assertSame(NihonKojinBango::compact('1234 5678 9018'), $id->value());
        self::assertSame('123456789018', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = NihonKojinBango::tryParse('1234 5678 9018');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(NihonKojinBango::parse(NihonKojinBango::compact('1234 5678 9018'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"123456789018"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, NihonKojinBango::isValid($value));
        if ($expected === null) {
            self::assertSame(NihonKojinBango::compact($value), NihonKojinBango::parse($value)->value());
        } else {
            try {
                NihonKojinBango::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(NihonKojinBango::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = NihonKojinBango::compact($value);
        self::assertSame($once, NihonKojinBango::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1234 5678 9018', -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {
            foreach (['é', '€', '𝟘', "\0", 'a', 'Z', '-', ' '] as $replacement) {
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }
        }
        for ($i = 0; $i + 1 < $n; $i++) {
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }
        }
        for ($k = 0; $k < 40; $k++) {
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {
                $values[] = str_repeat($c, $k);
            }
        }
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\xff\xfe";
        foreach ($values as $value) {
            $result = NihonKojinBango::validate($value);
            self::assertSame($result === null, NihonKojinBango::isValid($value));
            $once = NihonKojinBango::compact($value);
            self::assertSame($once, NihonKojinBango::compact($once));
            self::assertSame($result, NihonKojinBango::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§234 5678 9018', ErrorKind::Characters);
        try {
            NihonKojinBango::parse('§234 5678 9018');
            self::fail('parse accepted an invalid value');
        } catch (IdentifierException $e) {
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {
            self::assertSame($kind->name, $kind->value);
        }
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    public function testChecksRemaindersZeroAndOne(): void
    {
        $this->expect('1234 5678 9018', null);
        $this->expect('100000000080', null);
        $this->expect('100000000030', null);
        $this->expect('1234 5678 9019', ErrorKind::Checksum);
    }
}
