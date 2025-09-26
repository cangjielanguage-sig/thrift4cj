package thrift4cj

import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.mock.mock
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Matchers
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

@Test
class TCompactProtocolTest {
    private var transport: TByteArrayTransport
    private var protocol: TCompactProtocol
    private var buffer: Data = Data()

    init() {
        this.transport = TByteArrayTransport(this.buffer)
        this.protocol = TCompactProtocol(this.transport)
    }

    @TestCase
    func testWriteAndReadByte(): Unit {
        this.transport.clear()
        this.protocol.writeByte(42u8)
        let result = this.protocol.readByte()
        @Assert(result, 42u8)
    }

    @TestCase
    func testWriteAndReadBool(): Unit {
        this.transport.clear()
        this.protocol.writeBool(true)
        this.protocol.writeBool(false)
        @Assert(this.protocol.readBool(), true)
        @Assert(this.protocol.readBool(), false)
    }

    @TestCase
    func testWriteAndReadInt16_Int32_Int64(): Unit {
        this.transport.clear()
        this.protocol.writeInt16(12345i16)
        this.protocol.writeInt32(123456789i32)
        this.protocol.writeInt64(1234567890123456789i64)
        @Assert(this.protocol.readInt16(), 12345i16)
        @Assert(this.protocol.readInt32(), 123456789i32)
        @Assert(this.protocol.readInt64(), 1234567890123456789i64)
    }

    @TestCase
    func testWriteAndReadFloat64(): Unit {
        this.transport.clear()
        let v = 3.14159
        this.protocol.writeFloat64(v)
        @Assert(this.protocol.readFloat64(), v)
    }

    @TestCase
    func testWriteAndReadString(): Unit {
        this.transport.clear()
        let s = "Hello, Compact!"
        this.protocol.writeString(s)
        let readProtocol = TCompactProtocol(this.transport)
        @Assert(s, readProtocol.readString())
    }

    @TestCase
    func testWriteAndReadBinary(): Unit {
        this.transport.clear()
        let data: Data = Data(1u8, 2u8, 3u8, 4u8)
        this.protocol.writeBinary(data)
        let out = this.protocol.readBinary()
        @Assert(out.size, data.size)
        @Assert(out, data)
    }

    @TestCase
    func testWriteAndReadUuid(): Unit {
        this.transport.clear()
        let uuidBytes: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8, 6u8, 7u8, 8u8, 9u8, 10u8, 11u8, 12u8, 13u8, 14u8, 15u8, 16u8)
        let u = UUID(uuidBytes)
        this.protocol.writeUuid(u)
        let r = this.protocol.readUuid()
        @Assert(r.getBytes(), uuidBytes)
    }

    @TestCase
    func testMessageBeginRoundtrip(): Unit {
        this.transport.clear()
        let name = "testMethod"
        let mtype = TMessageType.CALL
        let seq = 321i32
        this.protocol.writeMessageBegin(name, mtype, seq)
        let (n2, t2, s2) = this.protocol.readMessageBegin()
        @Assert(n2, name)
        @Assert(t2, mtype)
        @Assert(s2, seq)
    }

    @TestCase
    func testStructBeginEnd(): Unit {
        this.transport.clear()
        @Assert(this.protocol.readStructBegin(), String.empty)
        this.protocol.readStructEnd()
        @Assert(true)
    }

    @TestCase
    func testFieldStopHandling(): Unit {
        this.transport.clear()
        this.protocol.writeFieldStop()
        let field = this.protocol.readFieldBegin()
        @Assert(field.fieldType, TType.STOP)
        @Assert(field.id, 0i16)
    }

    @TestCase
    func testMapBeginZeroAndNonZero(): Unit {
        this.transport.clear()
        // size == 0 branch
        this.protocol.writeMapBegin(TType.STRING, TType.I32, 0)
        let (keyType, v0, s0) = this.protocol.readMapBegin()
        @Assert(true, keyType == TType.STOP)
        @Expect(0, s0)

        this.transport.clear()
        // non-zero branch
        this.protocol.writeMapBegin(TType.STRING, TType.I32, 3)
        let (k, v, s) = this.protocol.readMapBegin()
        @Assert(true, k == TType.STRING)
        @Assert(true, v == TType.I32)
        @Expect(3, s)
    }

    @TestCase
    func testSetBeginSmallAndLarge(): Unit {
        this.transport.clear()
        // size <= 14
        this.protocol.writeSetBegin(TType.STRING, 5)
        let (et1, sz1) = this.protocol.readSetBegin()
        @Assert(et1, TType.STRING)
        @Assert(sz1, 5)

        this.transport.clear()
        // size > 14 triggers varint
        this.protocol.writeSetBegin(TType.STRING, 20)
        let (et2, sz2) = this.protocol.readSetBegin()
        @Assert(et2, TType.STRING)
        @Assert(sz2, 20)
    }

    @TestCase
    func testListBeginSmallAndLarge(): Unit {
        this.transport.clear()
        this.protocol.writeListBegin(TType.I32, 7)
        let (et1, sz1) = this.protocol.readListBegin()
        @Assert(et1, TType.I32)
        @Assert(sz1, 7)

        this.transport.clear()
        this.protocol.writeListBegin(TType.I32, 30)
        let (et2, sz2) = this.protocol.readListBegin()
        @Assert(et2, TType.I32)
        @Assert(sz2, 30)
    }

    @TestCase
    func testMessageTypeByteRoundtrip(): Unit {
        this.transport.clear()
        this.protocol.writeByte(TMessageType.EXCEPTION.toByte())
        @Assert(this.protocol.readMessageType(), TMessageType.EXCEPTION)
    }

    @TestCase
    func testGetMinSerializedSize(): Unit {
        @Assert(protocol.getMinSerializedSize(TType.STOP), 0)
        @Assert(protocol.getMinSerializedSize(TType.VOID), 0)
        @Assert(protocol.getMinSerializedSize(TType.BOOL), 1)
        @Assert(protocol.getMinSerializedSize(TType.BYTE), 1)
        @Assert(protocol.getMinSerializedSize(TType.DOUBLE), 8)
        @Assert(protocol.getMinSerializedSize(TType.I16), 2)
        @Assert(protocol.getMinSerializedSize(TType.I32), 4)
        @Assert(protocol.getMinSerializedSize(TType.I64), 8)
        @Assert(protocol.getMinSerializedSize(TType.STRING), 4)
        @Assert(protocol.getMinSerializedSize(TType.STRUCT), 1)
        @Assert(protocol.getMinSerializedSize(TType.MAP), 6)
        @Assert(protocol.getMinSerializedSize(TType.SET), 5)
        @Assert(protocol.getMinSerializedSize(TType.LIST), 5)
        @Assert(protocol.getMinSerializedSize(TType.UUID), 16)
    }
}

@Test
class TCTypeTest {
    @TestCase
    func testValues(): Unit {
        @Assert(TCType.STOP.value, 0)
        @Assert(TCType.TRUE.value, 1)
        @Assert(TCType.FALSE.value, 2)
        @Assert(TCType.I8.value, 3)
        @Assert(TCType.I16.value, 4)
        @Assert(TCType.I32.value, 5)
        @Assert(TCType.I64.value, 6)
        @Assert(TCType.DOUBLE.value, 7)
        @Assert(TCType.BINARY.value, 8)
        @Assert(TCType.LIST.value, 9)
        @Assert(TCType.SET.value, 10)
        @Assert(TCType.MAP.value, 11)
        @Assert(TCType.STRUCT.value, 12)
        @Assert(TCType.TUUID.value, 13)
    }
}
