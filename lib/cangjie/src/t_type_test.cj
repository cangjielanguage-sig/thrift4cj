package thrift4cj

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Matchers
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.On
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

@Test
class TTypeTest {
    @TestCase
    func toByteMapping(): Unit {
        @Assert(0_u8, TType.STOP.toByte())
        @Assert(1_u8, TType.VOID.toByte())
        @Assert(2_u8, TType.BOOL.toByte())
        @Assert(3_u8, TType.BYTE.toByte())
        @Assert(4_u8, TType.DOUBLE.toByte())
        @Assert(6_u8, TType.I16.toByte())
        @Assert(8_u8, TType.I32.toByte())
        @Assert(10_u8, TType.I64.toByte())
        @Assert(11_u8, TType.STRING.toByte())
        @Assert(12_u8, TType.STRUCT.toByte())
        @Assert(13_u8, TType.MAP.toByte())
        @Assert(14_u8, TType.SET.toByte())
        @Assert(15_u8, TType.LIST.toByte())
        @Assert(16_u8, TType.UUID.toByte())
    }

    @TestCase
    func equalityOperator(): Unit {
        // Test same types
        @Expect(true, TType.STOP == TType.STOP)
        @Expect(true, TType.VOID == TType.VOID)
        @Expect(true, TType.BOOL == TType.BOOL)
        @Expect(true, TType.BYTE == TType.BYTE)
        @Expect(true, TType.DOUBLE == TType.DOUBLE)
        @Expect(true, TType.I16 == TType.I16)
        @Expect(true, TType.I32 == TType.I32)
        @Expect(true, TType.I64 == TType.I64)
        @Expect(true, TType.STRING == TType.STRING)
        @Expect(true, TType.STRUCT == TType.STRUCT)
        @Expect(true, TType.MAP == TType.MAP)
        @Expect(true, TType.SET == TType.SET)
        @Expect(true, TType.LIST == TType.LIST)
        @Expect(true, TType.UUID == TType.UUID)

        // Test different types
        @Expect(false, TType.STOP == TType.VOID)
        @Expect(false, TType.BOOL == TType.BYTE)
        @Expect(false, TType.I16 == TType.I32)
        @Expect(false, TType.STRING == TType.STRUCT)
        @Expect(false, TType.MAP == TType.SET)
        @Expect(false, TType.LIST == TType.UUID)
    }

    @TestCase
    func hashCodeConsistency(): Unit {
        // Test that hashCode is consistent with toByte()
        @Assert(TType.STOP.toByte().hashCode(), TType.STOP.hashCode())
        @Assert(TType.VOID.toByte().hashCode(), TType.VOID.hashCode())
        @Assert(TType.BOOL.toByte().hashCode(), TType.BOOL.hashCode())
        @Assert(TType.BYTE.toByte().hashCode(), TType.BYTE.hashCode())
        @Assert(TType.DOUBLE.toByte().hashCode(), TType.DOUBLE.hashCode())
        @Assert(TType.I16.toByte().hashCode(), TType.I16.hashCode())
        @Assert(TType.I32.toByte().hashCode(), TType.I32.hashCode())
        @Assert(TType.I64.toByte().hashCode(), TType.I64.hashCode())
        @Assert(TType.STRING.toByte().hashCode(), TType.STRING.hashCode())
        @Assert(TType.STRUCT.toByte().hashCode(), TType.STRUCT.hashCode())
        @Assert(TType.MAP.toByte().hashCode(), TType.MAP.hashCode())
        @Assert(TType.SET.toByte().hashCode(), TType.SET.hashCode())
        @Assert(TType.LIST.toByte().hashCode(), TType.LIST.hashCode())
        @Assert(TType.UUID.toByte().hashCode(), TType.UUID.hashCode())

        // Test that different types have different hash codes
        @Expect(true, TType.STOP.hashCode() != TType.VOID.hashCode())
        @Expect(true, TType.BOOL.hashCode() != TType.BYTE.hashCode())
        @Expect(true, TType.I16.hashCode() != TType.I32.hashCode())
        @Expect(true, TType.STRING.hashCode() != TType.STRUCT.hashCode())
    }

    @TestCase
    func allEnumCasesCovered(): Unit {
        // Check that all types have different byte values
        @Expect(true, TType.STOP.toByte() != TType.VOID.toByte())
        @Expect(true, TType.VOID.toByte() != TType.BOOL.toByte())
        @Expect(true, TType.BOOL.toByte() != TType.BYTE.toByte())
        @Expect(true, TType.BYTE.toByte() != TType.DOUBLE.toByte())
        @Expect(true, TType.DOUBLE.toByte() != TType.I16.toByte())
        @Expect(true, TType.I16.toByte() != TType.I32.toByte())
        @Expect(true, TType.I32.toByte() != TType.I64.toByte())
        @Expect(true, TType.I64.toByte() != TType.STRING.toByte())
        @Expect(true, TType.STRING.toByte() != TType.STRUCT.toByte())
        @Expect(true, TType.STRUCT.toByte() != TType.MAP.toByte())
        @Expect(true, TType.MAP.toByte() != TType.SET.toByte())
        @Expect(true, TType.SET.toByte() != TType.LIST.toByte())
        @Expect(true, TType.LIST.toByte() != TType.UUID.toByte())
    }

    @TestCase
    func testToString(): Unit {
        // Test all TType values have correct string representations
        @Expect("STOP", TType.STOP.toString())
        @Expect("VOID", TType.VOID.toString())
        @Expect("BOOL", TType.BOOL.toString())
        @Expect("BYTE", TType.BYTE.toString())
        @Expect("DOUBLE", TType.DOUBLE.toString())
        @Expect("I16", TType.I16.toString())
        @Expect("I32", TType.I32.toString())
        @Expect("I64", TType.I64.toString())
        @Expect("STRING", TType.STRING.toString())
        @Expect("STRUCT", TType.STRUCT.toString())
        @Expect("MAP", TType.MAP.toString())
        @Expect("SET", TType.SET.toString())
        @Expect("LIST", TType.LIST.toString())
        @Expect("UUID", TType.UUID.toString())
    }

    @TestCase
    func fromByteInvalidThrows(): Unit {
        let ex = @ExpectThrows[TProtocolException]({ TType.fromByte(255u8) })
        @Expect(true, ex.getOrThrow().message.contains("Invalid type byte"))
    }
}
