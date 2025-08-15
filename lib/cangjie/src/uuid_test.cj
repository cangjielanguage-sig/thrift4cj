package thrift4cj

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class UUIDTest {
    @TestCase
    func randomUuidBytesLength(): Unit {
        let u = UUID()
        let bytes = u.getBytes()
        @Assert(16, bytes.size)
    }

    @TestCase
    func toStringHasFourHyphensWhenValidBytes(): Unit {
        let u = UUID()
        let s = u.toString()
        // Should not be empty for valid 16-byte UUID
        @Expect(false, s.isEmpty())

        // Count hyphens
        var count = 0
        for (ch in s.toRuneArray()) {
            if (ch == r'-') {
                count += 1
            }
        }
        @Assert(4, count)
    }

    @TestCase
    func equalityAndHashMatchString(): Unit {
        let u1 = UUID()
        let u2 = UUID(u1.getBytes())
        @Expect(true, u1 == u2)
        @Expect(u1.hashCode(), u2.hashCode())
        @Assert(u1.toString(), u2.toString())
    }

    @TestCase
    func invalidBytesProduceEmptyState(): Unit {
        let bad = Data(15, repeat: 0)
        let u = UUID(bad)
        @Assert(0, u.getBytes().size)
        @Expect(true, u.toString().isEmpty())
    }

    @TestCase
    func parseFromStringRoundtrip(): Unit {
        let u1 = UUID()
        let s = u1.toString()

        let u2 = UUID(s)
        @Expect(s, u2.toString())
        @Assert(16, u2.getBytes().size)
    }

    @TestCase
    func parseInvalidStringReturnsEmpty(): Unit {
        let u = UUID("not-a-uuid")
        @Expect(true, u.toString().isEmpty())
        @Assert(0, u.getBytes().size)
        @Expect(true, u.toString().isEmpty())
    }

    @TestCase
    func parseInvalidLongStringReturnsEmpty(): Unit {
        // 8+4+4 = 16 символов после удаления дефисов → зайдём на line 69, затем clean.size != 32
        let u = UUID("00000000-0000-0000")
        @Assert(0, u.getBytes().size)
        @Expect(true, u.toString().isEmpty())
    }

    // cjlint-ignore -start !G.OTH.02
    @TestCase
    func parseValidHexStringProducesExpectedBytes(): Unit {
        let s = "00112233-4455-6677-8899-aabbccddeeff"
        let u = UUID(s)
        let b = u.getBytes()
        @Assert(16, b.size)
        var exp = Data(16, repeat: 0)
        exp[0] = 0
        exp[1] = 17
        exp[2] = 34
        exp[3] = 51
        exp[4] = 68
        exp[5] = 85
        exp[6] = 102
        exp[7] = 119
        exp[8] = 136
        exp[9] = 153
        exp[10] = 170
        exp[11] = 187
        exp[12] = 204
        exp[13] = 221
        exp[14] = 238
        exp[15] = 255
        @Expect(exp, b)
    }

    @TestCase
    func parseUppercaseHex(): Unit {
        let s = "00112233-4455-6677-8899-AABBCCDDEEFF"
        let u = UUID(s)
        @Assert(16, u.getBytes().size)
    }
    // cjlint-ignore -end !G.OTH.02

    @TestCase
    func toStringPadsSingleHexDigits(): Unit {
        // Ensure byteToHex branches into the zero-padding path
        var b = Data(16, repeat: 0)
        b[0] = 10 // 0x0A -> should render as "0a"
        b[1] = 1 // 0x01 -> should render as "01"
        let u = UUID(b)
        let s = u.toString()
        @Assert("0a", s[0..2])
        @Assert("01", s[2..4])
    }
}
