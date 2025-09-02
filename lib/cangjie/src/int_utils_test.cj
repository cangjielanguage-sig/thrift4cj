package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

/**
 * Tests for IntUtils class
 */
@Test
class IntUtilsTest {
    @TestCase
    func testInt8ToUInt8(): Unit {
        // Test int8ToUInt8 with positive values
        @Assert(IntUtils.int8ToUInt8(0i8), 0u8)
        @Assert(IntUtils.int8ToUInt8(42i8), 42u8)
        @Assert(IntUtils.int8ToUInt8(127i8), 127u8)

        // Test int8ToUInt8 with negative values
        @Assert(IntUtils.int8ToUInt8(-1i8), 255u8)
        @Assert(IntUtils.int8ToUInt8(-128i8), 128u8)
    }

    @TestCase
    func testUint8ToInt8(): Unit {
        // Test uint8ToInt8 with values <= 127
        @Assert(IntUtils.uint8ToInt8(0u8), 0i8)
        @Assert(IntUtils.uint8ToInt8(42u8), 42i8)
        @Assert(IntUtils.uint8ToInt8(127u8), 127i8)

        // Test uint8ToInt8 with values > 127
        @Assert(IntUtils.uint8ToInt8(128u8), -128i8)
        @Assert(IntUtils.uint8ToInt8(255u8), -1i8)
    }

    @TestCase
    func testRoundTripConversion(): Unit {
        // Test round-trip conversions for all Int8 values
        for (i in -128..128) {
            let int8Value = Int8(i)
            let uint8Value = IntUtils.int8ToUInt8(int8Value)
            let backToInt8 = IntUtils.uint8ToInt8(uint8Value)
            @Assert(backToInt8, int8Value)
        }

        // Test round-trip conversions for all UInt8 values
        for (i in 0..256) {
            let uint8Value = UInt8(i)
            let int8Value = IntUtils.uint8ToInt8(uint8Value)
            let backToUint8 = IntUtils.int8ToUInt8(int8Value)
            @Assert(backToUint8, uint8Value)
        }
    }
}
