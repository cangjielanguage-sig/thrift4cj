package thrift4cj

import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.failExpect
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

/**
 * Tests for TBinaryProtocol implementation
 */
@Test
class TBinaryProtocolTest {
    private var transport: TByteArrayTransport
    private var protocol: TBinaryProtocol
    private var buffer: Data = Data()

    init() {
        this.transport = TByteArrayTransport(this.buffer)
        this.protocol = TBinaryProtocol(this.transport)
    }

    @TestCase
    func testWriteAndReadByte(): Unit {
        // Test writeByte and readByte
        this.transport.clear()
        this.protocol.writeByte(42u8)

        let result = this.protocol.readByte()
        @Assert(result, 42u8)
    }

    @TestCase
    func testWriteAndReadInt8(): Unit {
        // Test writeInt8 and readInt8
        this.transport.clear()
        this.protocol.writeInt8(42i8)

        let result = this.protocol.readInt8()
        @Assert(result, 42i8)
    }

    @TestCase
    func testReadInt8PositiveValues(): Unit {
        // Test readInt8 with positive values
        let testValues = [0i8, 1i8, 42i8, 63i8, 127i8]

        for (value in testValues) {
            this.transport.clear()
            this.protocol.writeInt8(value)

            let result = this.protocol.readInt8()
            @Assert(result, value)
        }
    }

    @TestCase
    func testReadInt8NegativeValues(): Unit {
        // Test readInt8 with negative values
        let testValues = [-1i8, -42i8, -64i8, -128i8]

        for (value in testValues) {
            this.transport.clear()
            this.protocol.writeInt8(value)

            let result = this.protocol.readInt8()
            @Assert(result, value)
        }
    }

    @TestCase
    func testReadInt8BoundaryValues(): Unit {
        // Test readInt8 with boundary values
        this.transport.clear()
        this.protocol.writeInt8(Int8.Max)

        let result = this.protocol.readInt8()
        @Assert(result, Int8.Max)

        this.transport.clear()
        this.protocol.writeInt8(Int8.Min)

        let result2 = this.protocol.readInt8()
        @Assert(result2, Int8.Min)
    }

    @TestCase
    func testReadInt8AllValues(): Unit {
        // Test readInt8 with a comprehensive set of values
        let testValues = [0i8, 1i8, -1i8, 2i8, -2i8, 63i8, -63i8, 64i8, -64i8, 127i8, -127i8, -128i8]

        for (value in testValues) {
            this.transport.clear()
            this.protocol.writeInt8(value)

            let result = this.protocol.readInt8()
            @Assert(result, value)
        }
    }

    @TestCase
    func testWriteAndReadBool(): Unit {
        // Test writeBool and readBool
        this.transport.clear()
        this.protocol.writeBool(true)
        this.protocol.writeBool(false)

        let result1 = this.protocol.readBool()
        let result2 = this.protocol.readBool()
        @Assert(result1, true)
        @Assert(result2, false)
    }

    @TestCase
    func testWriteAndReadInt16(): Unit {
        // Test writeInt16 and readInt16
        this.transport.clear()
        this.protocol.writeInt16(12345i16)

        let result = this.protocol.readInt16()
        @Assert(result, 12345i16)
    }

    @TestCase
    func testWriteAndReadInt32(): Unit {
        // Test writeInt32 and readInt32
        this.transport.clear()
        this.protocol.writeInt32(123456789i32)

        let result = this.protocol.readInt32()
        @Assert(result, 123456789i32)
    }

    @TestCase
    func testWriteAndReadInt64(): Unit {
        // Test writeInt64 and readInt64
        this.transport.clear()
        this.protocol.writeInt64(1234567890123456789i64)

        let result = this.protocol.readInt64()
        @Assert(result, 1234567890123456789i64)
    }

    @TestCase
    func testWriteAndReadFloat64(): Unit {
        // Test writeFloat64 and readFloat64
        this.transport.clear()
        let testValue = 3.14159
        this.protocol.writeFloat64(testValue)

        let result = this.protocol.readFloat64()
        @Assert(result, testValue)
    }

    @TestCase
    func testWriteAndReadString(): Unit {
        // Test writeString and readString
        this.transport.clear()
        let testString = "Hello, Thrift!"
        this.protocol.writeString(testString)

        let result = this.protocol.readString()
        @Assert(result, testString)
    }

    @TestCase
    func testDataHashcode(): Unit {
        let testData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        @Assert(testData.hashCode() != 0, true)
    }

    @TestCase
    func testWriteAndReadBinary(): Unit {
        // Test writeBinary and readBinary
        this.transport.clear()
        let testData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        this.protocol.writeBinary(testData)

        let result = this.protocol.readBinary()
        @Assert(result.size, testData.size)
        @Assert(result, testData)
    }

    @TestCase
    func testWriteAndReadMessageBegin(): Unit {
        // Test writeMessageBegin and readMessageBegin
        this.transport.clear()
        let name = "testMethod"
        let messageType = TMessageType.CALL
        let sequenceID = 123i32

        this.protocol.writeMessageBegin(name, messageType, sequenceID)

        let (resultName, resultType, resultSeqID) = this.protocol.readMessageBegin()
        @Assert(resultName, name)
        @Assert(resultType, messageType)
        @Assert(resultSeqID, sequenceID)
    }

    @TestCase
    func testWriteAndReadFieldBegin(): Unit {
        // Test writeFieldBegin and readFieldBegin
        this.transport.clear()
        let field = TField("testField", TType.STRING, 1i16)
        this.protocol.writeFieldBegin(field)

        let result = this.protocol.readFieldBegin()
        @Assert(result.fieldType, field.fieldType)
        @Assert(result.id, field.id)
    }

    @TestCase
    func testWriteAndReadMapBegin(): Unit {
        // Test writeMapBegin and readMapBegin
        this.transport.clear()
        let keyType = TType.STRING
        let valueType = TType.I32
        let size = 10i32

        this.protocol.writeMapBegin(keyType, valueType, size)

        let (resultKeyType, resultValueType, resultSize) = this.protocol.readMapBegin()
        @Assert(resultKeyType, keyType)
        @Assert(resultValueType, valueType)
        @Assert(resultSize, size)
    }

    @TestCase
    func testWriteAndReadSetBegin(): Unit {
        // Test writeSetBegin and readSetBegin
        this.transport.clear()
        let elementType = TType.STRING
        let size = 5i32

        this.protocol.writeSetBegin(elementType, size)

        let (resultElementType, resultSize) = this.protocol.readSetBegin()
        @Assert(resultElementType, elementType)
        @Assert(resultSize, size)
    }

    @TestCase
    func testWriteAndReadListBegin(): Unit {
        // Test writeListBegin and readListBegin
        this.transport.clear()
        let elementType = TType.I32
        let size = 7i32

        this.protocol.writeListBegin(elementType, size)

        let (resultElementType, resultSize) = this.protocol.readListBegin()
        @Assert(resultElementType, elementType)
        @Assert(resultSize, size)
    }

    @TestCase
    func testGetMinSerializedSize(): Unit {
        // Test getMinSerializedSize for different types
        @Assert(this.protocol.getMinSerializedSize(TType.STOP), 0) // STOP
        @Assert(this.protocol.getMinSerializedSize(TType.VOID), 0) // VOID
        @Assert(this.protocol.getMinSerializedSize(TType.BOOL), 1) // BOOL
        @Assert(this.protocol.getMinSerializedSize(TType.BYTE), 1) // BYTE
        @Assert(this.protocol.getMinSerializedSize(TType.DOUBLE), 8) // DOUBLE
        @Assert(this.protocol.getMinSerializedSize(TType.I16), 2) // I16
        @Assert(this.protocol.getMinSerializedSize(TType.I32), 4) // I32
        @Assert(this.protocol.getMinSerializedSize(TType.I64), 8) // I64
        @Assert(this.protocol.getMinSerializedSize(TType.STRING), 4) // STRING
        @Assert(this.protocol.getMinSerializedSize(TType.STRUCT), 1) // STRUCT
        @Assert(this.protocol.getMinSerializedSize(TType.MAP), 6) // MAP
        @Assert(this.protocol.getMinSerializedSize(TType.SET), 5) // SET
        @Assert(this.protocol.getMinSerializedSize(TType.LIST), 5) // LIST
        @Assert(this.protocol.getMinSerializedSize(TType.UUID), 16) // TUUID
    }

    @TestCase
    func testEnsureReadBytesAvailable(): Unit {
        // Test ensureReadBytesAvailable methods (they should not throw)
        let map = TMap<Int32, String>()
        let list = TList<String>()
        let set = TSet<String>()

        // These should not throw exceptions
        this.protocol.ensureReadBytesAvailable(TType.MAP, map.size)
        this.protocol.ensureReadBytesAvailable(TType.LIST, list.size)
        this.protocol.ensureReadBytesAvailable(TType.SET, set.size)

        @Assert(true) // If we get here, no exceptions were thrown
    }

    @TestCase
    func testEmptyStringHandling(): Unit {
        // Test handling of empty strings
        this.transport.clear()
        let emptyString = ""
        this.protocol.writeString(emptyString)

        let result = this.protocol.readString()
        @Assert(result, emptyString)
        @Assert(result.size, 0)
    }

    @TestCase
    func testZeroValueHandling(): Unit {
        // Test handling of zero values for all numeric types
        this.transport.clear()
        this.protocol.writeBool(false)
        this.protocol.writeByte(0u8)
        this.protocol.writeInt16(0i16)
        this.protocol.writeInt32(0i32)
        this.protocol.writeInt64(0i64)
        this.protocol.writeFloat64(0.0)

        @Assert(this.protocol.readBool(), false)
        @Assert(this.protocol.readByte(), 0u8)
        @Assert(this.protocol.readInt16(), 0i16)
        @Assert(this.protocol.readInt32(), 0i32)
        @Assert(this.protocol.readInt64(), 0i64)
        @Assert(this.protocol.readFloat64(), 0.0)
    }

    @TestCase
    func testReadMessageEnd(): Unit {
        // Test readMessageEnd (should be no-op)
        this.protocol.readMessageEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testReadStructBegin(): Unit {
        // Test readStructBegin (should return empty string)
        let result = this.protocol.readStructBegin()
        @Assert(result, String.empty)
    }

    @TestCase
    func testReadStructEnd(): Unit {
        // Test readStructEnd (should be no-op)
        this.protocol.readStructEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testReadFieldEnd(): Unit {
        // Test readFieldEnd (should be no-op)
        this.protocol.readFieldEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testReadMapEnd(): Unit {
        // Test readMapEnd (should be no-op)
        this.protocol.readMapEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testReadSetEnd(): Unit {
        // Test readSetEnd (should be no-op)
        this.protocol.readSetEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testReadListEnd(): Unit {
        // Test readListEnd (should be no-op)
        this.protocol.readListEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testWriteMessageEnd(): Unit {
        // Test writeMessageEnd (should be no-op)
        this.protocol.writeMessageEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testWriteStructBegin(): Unit {
        // Test writeStructBegin (should be no-op)
        this.protocol.writeStructBegin("testStruct")
        @Assert(true) // Should not throw
    }

    @TestCase
    func testWriteStructEnd(): Unit {
        // Test writeStructEnd (should be no-op)
        this.protocol.writeStructEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testWriteFieldStop(): Unit {
        // Test writeFieldStop
        this.transport.clear()
        this.protocol.writeFieldStop()

        let field = this.protocol.readFieldBegin()
        @Assert(field.fieldType, TType.STOP)
        @Assert(field.id, 0i16)
    }

    @TestCase
    func testWriteFieldEnd(): Unit {
        // Test writeFieldEnd (should be no-op)
        this.protocol.writeFieldEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testWriteMapEnd(): Unit {
        // Test writeMapEnd (should be no-op)
        this.protocol.writeMapEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testWriteSetEnd(): Unit {
        // Test writeSetEnd (should be no-op)
        this.protocol.writeSetEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testWriteListEnd(): Unit {
        // Test writeListEnd (should be no-op)
        this.protocol.writeListEnd()
        @Assert(true) // Should not throw
    }

    @TestCase
    func testReadMessageType(): Unit {
        // Test readMessageType
        this.transport.clear()
        this.protocol.writeByte(TMessageType.CALL.toByte())

        let result = this.protocol.readMessageType()
        @Assert(result, TMessageType.CALL)
    }

    @TestCase
    func testNegativeBinarySize(): Unit {
        // Test handling of negative binary size
        this.transport.clear()
        this.protocol.writeInt32(-5i32)

        let exception = @ExpectThrows[TProtocolException]({ this.protocol.readBinary() })
        @Assert(exception.getOrThrow().message.contains("Negative length"))
    }

    @TestCase
    func testNegativeStringLength(): Unit {
        // Test handling of negative string length
        this.transport.clear()
        this.protocol.writeInt32(-10i32)

        let exception = @ExpectThrows[TProtocolException]({ this.protocol.readString() })
        @Assert(exception.getOrThrow().message.contains("Negative length"))
    }

    @TestCase
    func testUnexpectedEndOfInput(): Unit {
        // Test handling of unexpected end of input
        this.transport.clear()
        this.protocol.writeInt32(100i32) // Write size but no data

        let exception = @ExpectThrows[TTransportException]({ this.protocol.readString() })
        @Assert(exception.getOrThrow().message.contains("Not enough bytes available"))
    }

    @TestCase
    func testBigEndianEncoding(): Unit {
        // Test that big-endian encoding is correct
        this.transport.clear()
        let testValue = 0x12345678i32
        this.protocol.writeInt32(testValue)

        let buffer = this.transport.getBuffer()
        // In big-endian, the most significant byte comes first
        @Assert(buffer[0], 0x12u8)
        @Assert(buffer[1], 0x34u8)
        @Assert(buffer[2], 0x56u8)
        @Assert(buffer[3], 0x78u8)
    }

    @TestCase
    func testBigEndianInt16(): Unit {
        // Test big-endian encoding for Int16
        this.transport.clear()
        let testValue = 0x1234i16
        this.protocol.writeInt16(testValue)

        let buffer = this.transport.getBuffer()
        @Assert(buffer[0], 0x12u8)
        @Assert(buffer[1], 0x34u8)
    }

    @TestCase
    func testBigEndianInt64(): Unit {
        // Test big-endian encoding for Int64
        this.transport.clear()
        let testValue = 0x1234567890ABCDEFi64
        this.protocol.writeInt64(testValue)

        let buffer = this.transport.getBuffer()
        @Assert(buffer[0], 0x12u8)
        @Assert(buffer[1], 0x34u8)
        @Assert(buffer[6], 0xCDu8)
        @Assert(buffer[7], 0xEFu8)
    }

    @TestCase
    func testBigEndianFloat64(): Unit {
        // Test big-endian encoding for Float64
        this.transport.clear()
        let testValue = 123.456
        this.protocol.writeFloat64(testValue)

        let buffer = this.transport.getBuffer()
        @Assert(buffer[0] != 0u8)
        @Assert(buffer[1] != 0u8)
    }

    @TestCase
    func testStringBodyReading(): Unit {
        // Test readStringBody indirectly through readString
        this.transport.clear()
        let testString = "Test String"
        this.protocol.writeString(testString)

        let result = this.protocol.readString()
        @Assert(result, testString)
    }

    @TestCase
    func testEmptyStringBody(): Unit {
        // Test reading empty string body
        this.transport.clear()
        this.protocol.writeInt32(0i32) // Length 0

        let result = this.protocol.readString()
        @Assert(result, String.empty)
        @Assert(result.size, 0)
    }

    @TestCase
    func testFieldStopHandling(): Unit {
        // Test reading field with STOP type
        this.transport.clear()
        this.protocol.writeByte(TType.STOP.toByte())

        let field = this.protocol.readFieldBegin()
        @Assert(field.fieldType, TType.STOP)
        @Assert(field.id, 0i16)
    }

    @TestCase
    func testAllMessageTypes(): Unit {
        // Test all message types
        let messageTypes = [TMessageType.CALL, TMessageType.REPLY, TMessageType.EXCEPTION, TMessageType.ONEWAY]

        for (messageType in messageTypes) {
            this.transport.clear()
            this.protocol.writeByte(messageType.toByte())

            let result = this.protocol.readMessageType()
            @Assert(result, messageType)
        }
    }

    @TestCase
    func testAllTTypes(): Unit {
        // Test all TType values
        let types = [TType.STOP, TType.VOID, TType.BOOL, TType.BYTE, TType.DOUBLE, TType.I16, TType.I32, TType.I64,
            TType.STRING, TType.STRUCT, TType.MAP, TType.SET, TType.LIST, TType.UUID]

        for (dataType in types) {
            this.transport.clear()
            this.protocol.writeByte(dataType.toByte())
            this.protocol.writeInt16(1i16)

            let result = this.protocol.readFieldBegin()
            @Assert(result.fieldType, dataType)
        }
    }
    @TestCase
    func testStrictReadVersionedMessage(): Unit {
        // Test strict read with versioned message
        this.transport.clear()
        let strictProtocol = TBinaryProtocol(this.transport, true, false)

        // Write a versioned message (negative size)
        strictProtocol.writeByte(0x80)
        strictProtocol.writeByte(1)
        strictProtocol.writeByte(0)
        strictProtocol.writeByte(1)
        strictProtocol.writeString("testMethod")
        strictProtocol.writeInt32(123i32)

        let (name, messageType, seqid) = strictProtocol.readMessageBegin()
        @Assert(name, "testMethod")
        @Assert(messageType, TMessageType.CALL)
        @Assert(seqid, 123i32)
    }

    @TestCase
    func testStrictReadUnversionedMessage(): Unit {
        // Test strict read with unversioned message (should throw)
        this.transport.clear()
        let strictProtocol = TBinaryProtocol(this.transport, true, false)

        // Write an unversioned message (positive size)
        strictProtocol.writeInt32(10i32) // String length
        strictProtocol.writeString("testMethod")
        strictProtocol.writeByte(TMessageType.CALL.toByte())
        strictProtocol.writeInt32(123i32)

        let exception = @ExpectThrows[TProtocolException]({ strictProtocol.readMessageBegin() })
        @Assert(exception.getOrThrow().message.contains("Missing version in readMessageBegin"))
    }

    @TestCase
    func testNonStrictReadUnversionedMessage(): Unit {
        // Test non-strict read with unversioned message (should work)
        this.transport.clear()
        let nonStrictProtocol = TBinaryProtocol(this.transport, false, false)

        // Write an unversioned message (positive size)
        nonStrictProtocol.writeString("testMethod")
        nonStrictProtocol.writeByte(TMessageType.CALL.toByte())
        nonStrictProtocol.writeInt32(123i32)

        let (name, messageType, seqid) = nonStrictProtocol.readMessageBegin()
        @Assert(name, "testMethod")
        @Assert(messageType, TMessageType.CALL)
        @Assert(seqid, 123i32)
    }

    @TestCase
    func testLargeDataHandling(): Unit {
        // Test with large amounts of data
        this.transport.clear()
        let largeString = String(Array<Rune>(1000) {i => Rune(i % 26 + 97)}) // 1000 character string
        this.protocol.writeString(largeString)

        let result = this.protocol.readString()
        @Assert(result.size, 1000)
        @Assert(result, largeString)
    }

    @TestCase
    func testBinaryDataWithSpecialBytes(): Unit {
        // Test binary data with special byte values
        this.transport.clear()
        let specialBytes = Data(0u8, 255u8, 128u8, 1u8, 254u8)
        this.protocol.writeBinary(specialBytes)

        let result = this.protocol.readBinary()
        @Assert(result.size, 5)
        @Assert(result[0], 0u8)
        @Assert(result[1], 255u8)
        @Assert(result[2], 128u8)
        @Assert(result[3], 1u8)
        @Assert(result[4], 254u8)
    }

    @TestCase
    func testFloat64Precision(): Unit {
        // Test Float64 precision
        let testValues = [0.0, 1.0, -1.0, 3.14159, 2.71828, 1e10, 1e-10]

        for (value in testValues) {
            this.transport.clear()
            this.protocol.writeFloat64(value)

            let result = this.protocol.readFloat64()
            @Assert(result, value)
        }
    }

    @TestCase
    func testInt64Boundaries(): Unit {
        // Test Int64 boundary values
        let testValues = [0i64, 1i64, -1i64, Int64.Max, Int64.Min + 1]

        for (value in testValues) {
            this.transport.clear()
            this.protocol.writeInt64(value)

            let result = this.protocol.readInt64()
            @Assert(result, value)
        }
    }

    @TestCase
    func testInt32Boundaries(): Unit {
        // Test Int32 boundary values
        let testValues = [0i32, 1i32, -1i32, Int32.Max, Int32.Min + 1]

        for (value in testValues) {
            this.transport.clear()
            this.protocol.writeInt32(value)

            let result = this.protocol.readInt32()
            @Assert(result, value)
        }
    }

    @TestCase
    func testInt16Boundaries(): Unit {
        // Test Int16 boundary values
        let testValues = [0i16, 1i16, -1i16, Int16.Max, Int16.Min + 1]

        for (value in testValues) {
            this.transport.clear()
            this.protocol.writeInt16(value)

            let result = this.protocol.readInt16()
            @Assert(result, value)
        }
    }

    @TestCase
    func testByteBoundaries(): Unit {
        // Test Byte boundary values
        let testValues = [0u8, 1u8, 255u8, 128u8]

        for (value in testValues) {
            this.transport.clear()
            this.protocol.writeByte(value)

            let result = this.protocol.readByte()
            @Assert(result, value)
        }
    }

    @TestCase
    func testInt8Boundaries(): Unit {
        // Test Int8 boundary values
        let testValues = [0i8, 1i8, -1i8, Int8.Max, Int8.Min]

        for (value in testValues) {
            this.transport.clear()
            this.protocol.writeInt8(value)

            let result = this.protocol.readInt8()
            @Assert(result, value)
        }
    }

    @TestCase
    func testBoolValues(): Unit {
        // Test all boolean values
        this.transport.clear()
        this.protocol.writeBool(true)
        this.protocol.writeBool(false)

        @Assert(this.protocol.readBool(), true)
        @Assert(this.protocol.readBool(), false)
    }

    @TestCase
    func testComplexMessageStructure(): Unit {
        // Test a complex message structure
        this.transport.clear()
        let name = "complexMethod"
        let messageType = TMessageType.CALL
        let sequenceID = 999i32

        this.protocol.writeMessageBegin(name, messageType, sequenceID)
        this.protocol.writeStructBegin("ComplexStruct")

        // Write some fields
        let field1 = TField("field1", TType.STRING, 1i16)
        let field2 = TField("field2", TType.I32, 2i16)
        let field3 = TField("field3", TType.BOOL, 3i16)

        this.protocol.writeFieldBegin(field1)
        this.protocol.writeString("test value")
        this.protocol.writeFieldEnd()

        this.protocol.writeFieldBegin(field2)
        this.protocol.writeInt32(42i32)
        this.protocol.writeFieldEnd()

        this.protocol.writeFieldBegin(field3)
        this.protocol.writeBool(true)
        this.protocol.writeFieldEnd()

        this.protocol.writeFieldStop()
        this.protocol.writeStructEnd()
        this.protocol.writeMessageEnd()

        // Read back the message
        let (resultName, resultType, resultSeqID) = this.protocol.readMessageBegin()
        @Assert(resultName, name)
        @Assert(resultType, messageType)
        @Assert(resultSeqID, sequenceID)

        let structName = this.protocol.readStructBegin()
        @Assert(structName, String.empty)

        // Read fields
        let readField1 = this.protocol.readFieldBegin()
        @Assert(readField1.fieldType, TType.STRING)
        @Assert(readField1.id, 1i16)
        let value1 = this.protocol.readString()
        @Assert(value1, "test value")
        this.protocol.readFieldEnd()

        let readField2 = this.protocol.readFieldBegin()
        @Assert(readField2.fieldType, TType.I32)
        @Assert(readField2.id, 2i16)
        let value2 = this.protocol.readInt32()
        @Assert(value2, 42i32)
        this.protocol.readFieldEnd()

        let readField3 = this.protocol.readFieldBegin()
        @Assert(readField3.fieldType, TType.BOOL)
        @Assert(readField3.id, 3i16)
        let value3 = this.protocol.readBool()
        @Assert(value3, true)
        this.protocol.readFieldEnd()

        let stopField = this.protocol.readFieldBegin()
        @Assert(stopField.fieldType, TType.STOP)

        this.protocol.readStructEnd()
        this.protocol.readMessageEnd()
    }

    @TestCase
    func testWriteAndReadUUIDMethods(): Unit {
        // Test the new UUID methods
        this.transport.clear()

        // Create a test UUID with known bytes
        let uuidBytes: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8, 6u8, 7u8, 8u8, 9u8, 10u8, 11u8, 12u8, 13u8, 14u8, 15u8, 16u8)
        let testUuid = UUID(uuidBytes)

        // Write UUID using writeUuid method
        this.protocol.writeUuid(testUuid)

        // Verify transport has 16 bytes (no length prefix for UUID)
        @Assert(16, Int64(this.transport.getSize()))

        // Read UUID using readUuid method
        let resultUuid = this.protocol.readUuid()

        // Verify the UUID was read correctly
        let resultBytes = resultUuid.getBytes()
        @Assert(16, resultBytes.size)
        for (i in 0..16) {
            @Assert(uuidBytes[i], resultBytes[i])
        }
    }
}
