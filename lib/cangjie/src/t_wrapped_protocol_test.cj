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
import std.unittest.mock.mock
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Matchers
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Fail

@Test
class TWrappedProtocolTest {
    @TestCase
    public func testReadMessageBegin(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readMessageBegin()).returns(("Test", TMessageType.ONEWAY, -15))

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.readMessageBegin()

        Verify.that(@Called(concreteProtocol.readMessageBegin()).once())
    }

    @TestCase
    public func testReadMessageEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readMessageEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.readMessageEnd()

        Verify.that(@Called(concreteProtocol.readMessageEnd()).once())
    }

    @TestCase
    public func testReadStructBegin(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readStructBegin()).returns("Test")

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let result = wrappedProtocol.readStructBegin()
        @Expect("Test", result)

        Verify.that(@Called(concreteProtocol.readStructBegin()).once())
    }

    @TestCase
    public func testReadStructEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readStructEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.readStructEnd()

        Verify.that(@Called(concreteProtocol.readStructEnd()).once())
    }

    @TestCase
    public func testreadFieldBegin(): Unit {
        let concreteProtocol = mock<TProtocol>()
        let tfieldMock = TField()
        @On(concreteProtocol.readFieldBegin()).returns(tfieldMock)

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        @Expect(tfieldMock, wrappedProtocol.readFieldBegin())

        Verify.that(@Called(concreteProtocol.readFieldBegin()).once())
    }

    @TestCase
    public func testReadFieldEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readFieldEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.readFieldEnd()

        Verify.that(@Called(concreteProtocol.readFieldEnd()).once())
    }

    @TestCase
    public func testReadMapBeginAndEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readMapBegin()).returns((TType.I32, TType.STRING, 3_i32))
        @On(concreteProtocol.readMapEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let (kt, vt, sz) = wrappedProtocol.readMapBegin()
        @Expect(TType.I32, kt)
        @Expect(TType.STRING, vt)
        @Assert(3_i32, sz)
        wrappedProtocol.readMapEnd()

        Verify.that(@Called(concreteProtocol.readMapBegin()).once())
        Verify.that(@Called(concreteProtocol.readMapEnd()).once())
    }

    @TestCase
    public func testReadSetBeginAndEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readSetBegin()).returns((TType.I64, 5_i32))
        @On(concreteProtocol.readSetEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let (et, sz) = wrappedProtocol.readSetBegin()
        @Expect(TType.I64, et)
        @Assert(5_i32, sz)
        wrappedProtocol.readSetEnd()

        Verify.that(@Called(concreteProtocol.readSetBegin()).once())
        Verify.that(@Called(concreteProtocol.readSetEnd()).once())
    }

    @TestCase
    public func testReadListBeginAndEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readListBegin()).returns((TType.BOOL, 2_i32))
        @On(concreteProtocol.readListEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let (et, sz) = wrappedProtocol.readListBegin()
        @Expect(TType.BOOL, et)
        @Assert(2_i32, sz)
        wrappedProtocol.readListEnd()

        Verify.that(@Called(concreteProtocol.readListBegin()).once())
        Verify.that(@Called(concreteProtocol.readListEnd()).once())
    }

    @TestCase
    public func testBoolRead(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readBool()).returns(true)

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let v: Bool = wrappedProtocol.readBool()
        @Assert(true, v)

        Verify.that(@Called(concreteProtocol.readBool()).once())
    }

    @TestCase
    public func testBinaryRead(): Unit {
        let concreteProtocol = mock<TProtocol>()
        let binaryData = Data()
        @On(concreteProtocol.readBinary()).returns(binaryData)

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let v: Data = wrappedProtocol.readBinary()
        @Assert(binaryData, v)

        Verify.that(@Called(concreteProtocol.readBinary()).once())
    }

    @TestCase
    public func testByteRead(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readByte()).returns(14)

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let v = wrappedProtocol.readByte()
        @Assert(14, v)

        Verify.that(@Called(concreteProtocol.readByte()).once())
    }

    @TestCase
    public func testInt16Read(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readInt16()).returns(32000)

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let v = wrappedProtocol.readInt16()
        @Assert(32000, v)

        Verify.that(@Called(concreteProtocol.readInt16()).once())
    }

    @TestCase
    public func testInt32Read(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readInt32()).returns(80000)

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let v = wrappedProtocol.readInt32()
        @Assert(80000, v)

        Verify.that(@Called(concreteProtocol.readInt32()).once())
    }

    @TestCase
    public func testInt64Read(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readInt64()).returns(1000000000)

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let v = wrappedProtocol.readInt64()
        @Assert(1000000000, v)

        Verify.that(@Called(concreteProtocol.readInt64()).once())
    }

    @TestCase
    public func testFloat64Read(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readFloat64()).returns(1000000.123456789_f64)

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let v = wrappedProtocol.readFloat64()
        @Assert(1000000.123456789_f64, v)

        Verify.that(@Called(concreteProtocol.readFloat64()).once())
    }

    @TestCase
    public func testStringRead(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readString()).returns("1000000.123456789_f64")

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let v = wrappedProtocol.readString()
        @Assert("1000000.123456789_f64", v)

        Verify.that(@Called(concreteProtocol.readString()).once())
    }

    @TestCase
    public func testTMessageTypeRead(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.readMessageType()).returns(TMessageType.ONEWAY)

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let v = wrappedProtocol.readMessageType()
        @Assert(TMessageType.ONEWAY, v)

        Verify.that(@Called(concreteProtocol.readMessageType()).once())
    }

    @TestCase
    public func testUUIDRead(): Unit {
        let concreteProtocol = mock<TProtocol>()
        let uuid = UUID()
        @On(concreteProtocol.readUuid()).returns(uuid)

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        let v = wrappedProtocol.readUuid()
        @Assert(uuid, v)

        Verify.that(@Called(concreteProtocol.readUuid()).once())
    }

    @TestCase
    public func testWriteMessageBeginAndEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeMessageBegin(eq("svc"), any(), eq(10_i32))).returns()
        @On(concreteProtocol.writeMessageEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeMessageBegin("svc", TMessageType.CALL, 10_i32)
        wrappedProtocol.writeMessageEnd()

        Verify.that(@Called(concreteProtocol.writeMessageBegin(eq("svc"), any(), eq(10_i32))).once())
        Verify.that(@Called(concreteProtocol.writeMessageEnd()).once())
    }

    @TestCase
    public func testWriteStructBeginAndEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeStructBegin(any())).returns()
        @On(concreteProtocol.writeStructEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeStructBegin("S")
        wrappedProtocol.writeStructEnd()

        Verify.that(@Called(concreteProtocol.writeStructBegin(eq("S"))).once())
        Verify.that(@Called(concreteProtocol.writeStructEnd()).once())
    }

    @TestCase
    public func testWriteFieldBeginStopEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        let tfieldMock = TField()

        @On(concreteProtocol.writeFieldBegin(any())).returns()
        @On(concreteProtocol.writeFieldStop()).returns()
        @On(concreteProtocol.writeFieldEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeFieldBegin(tfieldMock)
        wrappedProtocol.writeFieldStop()
        wrappedProtocol.writeFieldEnd()

        Verify.that(@Called(concreteProtocol.writeFieldBegin(eq(tfieldMock))).once())
        Verify.that(@Called(concreteProtocol.writeFieldStop()).once())
        Verify.that(@Called(concreteProtocol.writeFieldEnd()).once())
    }

    @TestCase
    public func testWriteMapBeginAndEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeMapBegin(eq(TType.I32), eq(TType.STRING), eq(2_i32))).returns()
        @On(concreteProtocol.writeMapEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeMapBegin(TType.I32, TType.STRING, 2_i32)
        wrappedProtocol.writeMapEnd()

        Verify.that(@Called(concreteProtocol.writeMapBegin(eq(TType.I32), eq(TType.STRING), eq(2_i32))).once())
        Verify.that(@Called(concreteProtocol.writeMapEnd()).once())
    }

    @TestCase
    public func testWriteSetBeginAndEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeSetBegin(eq(TType.I64), eq(1_i32))).returns()
        @On(concreteProtocol.writeSetEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeSetBegin(TType.I64, 1_i32)
        wrappedProtocol.writeSetEnd()

        Verify.that(@Called(concreteProtocol.writeSetBegin(eq(TType.I64), eq(1_i32))).once())
        Verify.that(@Called(concreteProtocol.writeSetEnd()).once())
    }

    @TestCase
    public func testWriteListBeginAndEnd(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeListBegin(eq(TType.BOOL), eq(3_i32))).returns()
        @On(concreteProtocol.writeListEnd()).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeListBegin(TType.BOOL, 3_i32)
        wrappedProtocol.writeListEnd()

        Verify.that(@Called(concreteProtocol.writeListBegin(eq(TType.BOOL), eq(3_i32))).once())
        Verify.that(@Called(concreteProtocol.writeListEnd()).once())
    }

    @TestCase
    public func testBoolWrite(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeBool(eq(true))).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeBool(true)

        Verify.that(@Called(concreteProtocol.writeBool(eq(true))).once())
    }

    @TestCase
    public func testByteWrite(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeByte(any())).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeByte(14_u8)

        Verify.that(@Called(concreteProtocol.writeByte(eq(14_u8))).once())
    }

    @TestCase
    public func testInt16Write(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeInt16(any())).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeInt16(32000_i16)

        Verify.that(@Called(concreteProtocol.writeInt16(eq(32000_i16))).once())
    }

    @TestCase
    public func testInt32Write(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeInt32(any())).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeInt32(80000_i32)

        Verify.that(@Called(concreteProtocol.writeInt32(eq(80000_i32))).once())
    }

    @TestCase
    public func testInt64Write(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeInt64(any())).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeInt64(1000000000)

        Verify.that(@Called(concreteProtocol.writeInt64(eq(1000000000))).once())
    }

    @TestCase
    public func testFloat64Write(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeFloat64(any())).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeFloat64(1000000.123456789_f64)

        Verify.that(@Called(concreteProtocol.writeFloat64(eq(1000000.123456789_f64))).once())
    }

    @TestCase
    public func testStringWrite(): Unit {
        let concreteProtocol = mock<TProtocol>()
        @On(concreteProtocol.writeString(any())).returns()

        let wrappedProtocol = TWrappedProtocol(concreteProtocol)
        wrappedProtocol.writeString("1000000.123456789_f64")

        Verify.that(@Called(concreteProtocol.writeString(eq("1000000.123456789_f64"))).once())
    }
}
