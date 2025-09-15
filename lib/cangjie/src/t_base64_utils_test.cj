package thrift4cj

import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

/**
 * Tests for TBase64Utils implementation
 */
@Test
class TBase64UtilsTest {
    @TestCase
    public func testEncodeSingleByte(): Unit {
        // Test encoding 1 byte
        let src: Array<UInt8> = [0x41u8] // 'A'
        let dst: Array<UInt8> = [0u8, 0u8] // 2 bytes output

        TBase64Utils.encode(src, 0, 1, dst, 0)

        // Expected: 'A' (0x41) -> 'QQ==' -> [0x51, 0x51, 0x3D, 0x3D]
        // But we only encode 1 byte, so we get 'QQ' -> [0x51, 0x51]
        @Assert(0x51u8, dst[0]) // 'Q'
        @Assert(0x51u8, dst[1]) // 'Q'
    }

    @TestCase
    public func testEncodeTwoBytes(): Unit {
        // Test encoding 2 bytes
        let src: Array<UInt8> = [0x41u8, 0x42u8] // 'AB'
        let dst: Array<UInt8> = [0u8, 0u8, 0u8] // 3 bytes output

        TBase64Utils.encode(src, 0, 2, dst, 0)

        // Expected: 'AB' (0x4142) -> 'QUI=' -> [0x51, 0x55, 0x49, 0x3D]
        // But we only encode 2 bytes, so we get 'QUI' -> [0x51, 0x55, 0x49]
        @Assert(0x51u8, dst[0]) // 'Q'
        @Assert(0x55u8, dst[1]) // 'U'
        @Assert(0x49u8, dst[2]) // 'I'
    }

    @TestCase
    public func testEncodeThreeBytes(): Unit {
        // Test encoding 3 bytes
        let src: Array<UInt8> = [0x41u8, 0x42u8, 0x43u8] // 'ABC'
        let dst: Array<UInt8> = [0u8, 0u8, 0u8, 0u8] // 4 bytes output

        TBase64Utils.encode(src, 0, 3, dst, 0)

        // Expected: 'ABC' (0x414243) -> 'QUJD' -> [0x51, 0x55, 0x4A, 0x44]
        @Assert(0x51u8, dst[0]) // 'Q'
        @Assert(0x55u8, dst[1]) // 'U'
        @Assert(0x4Au8, dst[2]) // 'J'
        @Assert(0x44u8, dst[3]) // 'D'
    }

    @TestCase
    public func testEncodeWithOffset(): Unit {
        // Test encoding with source and destination offsets
        let src: Array<UInt8> = [0u8, 0u8, 0x41u8, 0x42u8, 0x43u8, 0u8] // 'ABC' at offset 2
        let dst: Array<UInt8> = [0u8, 0u8, 0u8, 0u8, 0u8, 0u8] // 6 bytes buffer

        TBase64Utils.encode(src, 2, 3, dst, 1) // Encode from src[2], store at dst[1]

        // Expected: 'ABC' -> 'QUJD' -> [0x51, 0x55, 0x4A, 0x44]
        @Assert(0u8, dst[0]) // Unchanged
        @Assert(0x51u8, dst[1]) // 'Q'
        @Assert(0x55u8, dst[2]) // 'U'
        @Assert(0x4Au8, dst[3]) // 'J'
        @Assert(0x44u8, dst[4]) // 'D'
        @Assert(0u8, dst[5]) // Unchanged
    }

    @TestCase
    public func testDecodeTwoBytes(): Unit {
        // Test decoding 2 bytes (1 output byte)
        let src: Array<UInt8> = [0x51u8, 0x51u8] // 'QQ'
        let dst: Array<UInt8> = [0u8] // 1 byte output

        TBase64Utils.decode(src, 0, 2, dst, 0)

        // Expected: 'QQ' -> 0x41 ('A')
        @Assert(0x41u8, dst[0])
    }

    @TestCase
    public func testDecodeThreeBytes(): Unit {
        // Test decoding 3 bytes (2 output bytes)
        let src: Array<UInt8> = [0x51u8, 0x55u8, 0x49u8] // 'QUI'
        let dst: Array<UInt8> = [0u8, 0u8] // 2 bytes output

        TBase64Utils.decode(src, 0, 3, dst, 0)

        // Expected: 'QUI' -> 'AB'
        @Assert(0x41u8, dst[0]) // 'A'
        @Assert(0x42u8, dst[1]) // 'B'
    }

    @TestCase
    public func testDecodeFourBytes(): Unit {
        // Test decoding 4 bytes (3 output bytes)
        let src: Array<UInt8> = [0x51u8, 0x55u8, 0x4Au8, 0x44u8] // 'QUJD'
        let dst: Array<UInt8> = [0u8, 0u8, 0u8] // 3 bytes output

        TBase64Utils.decode(src, 0, 4, dst, 0)

        // Expected: 'QUJD' -> 'ABC'
        @Assert(0x41u8, dst[0]) // 'A'
        @Assert(0x42u8, dst[1]) // 'B'
        @Assert(0x43u8, dst[2]) // 'C'
    }

    @TestCase
    public func testDecodeWithOffset(): Unit {
        // Test decoding with source and destination offsets
        let src: Array<UInt8> = [0u8, 0u8, 0x51u8, 0x55u8, 0x4Au8, 0x44u8, 0u8] // 'QUJD' at offset 2
        let dst: Array<UInt8> = [0u8, 0u8, 0u8, 0u8, 0u8] // 5 bytes buffer

        TBase64Utils.decode(src, 2, 4, dst, 1) // Decode from src[2], store at dst[1]

        // Expected: 'QUJD' -> 'ABC'
        @Assert(0u8, dst[0]) // Unchanged
        @Assert(0x41u8, dst[1]) // 'A'
        @Assert(0x42u8, dst[2]) // 'B'
        @Assert(0x43u8, dst[3]) // 'C'
        @Assert(0u8, dst[4]) // Unchanged
    }

    @TestCase
    public func testRoundTripEncoding(): Unit {
        // Test that encode followed by decode returns original data
        let original: Array<UInt8> = [0x41u8, 0x42u8, 0x43u8] // 'ABC'
        let encoded: Array<UInt8> = [0u8, 0u8, 0u8, 0u8] // 4 bytes for encoding
        let decoded: Array<UInt8> = [0u8, 0u8, 0u8] // 3 bytes for decoding

        // Encode
        TBase64Utils.encode(original, 0, 3, encoded, 0)

        // Decode
        TBase64Utils.decode(encoded, 0, 4, decoded, 0)

        // Verify round trip
        @Assert(original[0], decoded[0])
        @Assert(original[1], decoded[1])
        @Assert(original[2], decoded[2])
    }

    @TestCase
    public func testEncodeAllZeroBytes(): Unit {
        // Test encoding all zero bytes
        let src: Array<UInt8> = [0u8, 0u8, 0u8]
        let dst: Array<UInt8> = [0u8, 0u8, 0u8, 0u8]

        TBase64Utils.encode(src, 0, 3, dst, 0)

        // All zeros should encode to 'AAAA' -> [0x41, 0x41, 0x41, 0x41]
        @Assert(0x41u8, dst[0]) // 'A'
        @Assert(0x41u8, dst[1]) // 'A'
        @Assert(0x41u8, dst[2]) // 'A'
        @Assert(0x41u8, dst[3]) // 'A'
    }

    @TestCase
    public func testDecodeAllACharacters(): Unit {
        // Test decoding all 'A' characters
        let src: Array<UInt8> = [0x41u8, 0x41u8, 0x41u8, 0x41u8] // 'AAAA'
        let dst: Array<UInt8> = [0u8, 0u8, 0u8]

        TBase64Utils.decode(src, 0, 4, dst, 0)

        // 'AAAA' should decode to all zeros
        @Assert(0u8, dst[0])
        @Assert(0u8, dst[1])
        @Assert(0u8, dst[2])
    }

    @TestCase
    public func testEncodeMaxValues(): Unit {
        // Test encoding maximum byte values
        let src: Array<UInt8> = [0xFFu8, 0xFFu8, 0xFFu8]
        let dst: Array<UInt8> = [0u8, 0u8, 0u8, 0u8]

        TBase64Utils.encode(src, 0, 3, dst, 0)

        // 0xFFFFFF should encode to '////' -> [0x2F, 0x2F, 0x2F, 0x2F]
        @Assert(0x2Fu8, dst[0]) // '/'
        @Assert(0x2Fu8, dst[1]) // '/'
        @Assert(0x2Fu8, dst[2]) // '/'
        @Assert(0x2Fu8, dst[3]) // '/'
    }

    @TestCase
    public func testDecodeMaxValues(): Unit {
        // Test decoding maximum values
        let src: Array<UInt8> = [0x2Fu8, 0x2Fu8, 0x2Fu8, 0x2Fu8] // '////'
        let dst: Array<UInt8> = [0u8, 0u8, 0u8]

        TBase64Utils.decode(src, 0, 4, dst, 0)

        // '////' should decode to 0xFFFFFF
        @Assert(0xFFu8, dst[0])
        @Assert(0xFFu8, dst[1])
        @Assert(0xFFu8, dst[2])
    }

    @TestCase
    public func testEncodeSingleByteWithPadding(): Unit {
        // Test encoding 1 byte (should produce 2 output characters)
        let src: Array<UInt8> = [0x4Du8] // 'M'
        let dst: Array<UInt8> = [0u8, 0u8]

        TBase64Utils.encode(src, 0, 1, dst, 0)

        // 'M' (0x4D) -> 'TQ==' -> [0x54, 0x51, 0x3D, 0x3D]
        // But we only encode 1 byte, so we get 'TQ' -> [0x54, 0x51]
        @Assert(0x54u8, dst[0]) // 'T'
        @Assert(0x51u8, dst[1]) // 'Q'
    }

    @TestCase
    public func testEncodeTwoBytesWithPadding(): Unit {
        // Test encoding 2 bytes (should produce 3 output characters)
        let src: Array<UInt8> = [0x4Du8, 0x61u8] // 'Ma'
        let dst: Array<UInt8> = [0u8, 0u8, 0u8]

        TBase64Utils.encode(src, 0, 2, dst, 0)

        // 'Ma' (0x4D61) -> 'TWE=' -> [0x54, 0x57, 0x45, 0x3D]
        // But we only encode 2 bytes, so we get 'TWE' -> [0x54, 0x57, 0x45]
        @Assert(0x54u8, dst[0]) // 'T'
        @Assert(0x57u8, dst[1]) // 'W'
        @Assert(0x45u8, dst[2]) // 'E'
    }

    @TestCase
    public func testDecodeWithDifferentLengths(): Unit {
        // Test decoding with different input lengths
        let src2: Array<UInt8> = [0x51u8, 0x51u8] // 'QQ' -> 1 byte output
        let src3: Array<UInt8> = [0x51u8, 0x55u8, 0x49u8] // 'QUI' -> 2 bytes output
        let src4: Array<UInt8> = [0x51u8, 0x55u8, 0x4Au8, 0x44u8] // 'QUJD' -> 3 bytes output

        let dst1: Array<UInt8> = [0u8]
        let dst2: Array<UInt8> = [0u8, 0u8]
        let dst3: Array<UInt8> = [0u8, 0u8, 0u8]

        TBase64Utils.decode(src2, 0, 2, dst1, 0)
        TBase64Utils.decode(src3, 0, 3, dst2, 0)
        TBase64Utils.decode(src4, 0, 4, dst3, 0)

        // All should decode to 'A', 'AB', 'ABC' respectively
        @Assert(0x41u8, dst1[0]) // 'A'
        @Assert(0x41u8, dst2[0]) // 'A'
        @Assert(0x42u8, dst2[1]) // 'B'
        @Assert(0x41u8, dst3[0]) // 'A'
        @Assert(0x42u8, dst3[1]) // 'B'
        @Assert(0x43u8, dst3[2]) // 'C'
    }

    @TestCase
    public func testEncodeDecodeEdgeCases(): Unit {
        // Test various edge cases
        let testCases: Array<(Array<UInt8>, Int32)> = [
            ([0u8], 1), // Single zero
            ([0xFFu8], 1), // Single max value
            ([0u8, 0u8], 2), // Two zeros
            ([0xFFu8, 0xFFu8], 2), // Two max values
            ([0u8, 0u8, 0u8], 3), // Three zeros
            ([0xFFu8, 0xFFu8, 0xFFu8], 3) // Three max values
        ]

        for ((original, len) in testCases) {
            let encodedSize = match (len) {
                case 1 => 2
                case 2 => 3
                case _ => 4
            }
            let encoded: Array<UInt8> = Array(Int64(encodedSize), repeat: 0u8)
            let decoded: Array<UInt8> = Array(Int64(len), repeat: 0u8)

            // Encode
            TBase64Utils.encode(original, 0, len, encoded, 0)

            // Decode
            TBase64Utils.decode(encoded, 0, Int32(encodedSize), decoded, 0)

            // Verify round trip
            for (i in 0..len) {
                @Assert(original[Int64(i)], decoded[Int64(i)])
            }
        }
    }
}
