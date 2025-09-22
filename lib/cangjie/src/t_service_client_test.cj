package thrift4cj

import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.mock.ConfigureMock
import std.unittest.mock.StubMode
import std.unittest.mock.mock
import std.unittest.mock.ValueListener
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.mock.Matchers
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows


/**
 * Concrete implementation of TServiceClient for testing purposes
 */
class TestServiceClient <: TServiceClient {
    public init(prot: TProtocol) {
        super(prot)
    }

    public init(iprot: TProtocol, oprot: TProtocol) {
        super(iprot, oprot)
    }

    // Test methods that directly test the protocol operations
    public func testProtocolOperations(): Unit {
        // Test basic protocol operations
        this.oprot.writeMessageBegin("testMethod", TMessageType.CALL, 1)
        this.oprot.writeBool(true)
        this.oprot.writeMessageEnd()

        // Flush the transport
        this.oprot.getTransport().flush()
    }

    public func testSequenceIdIncrement(): Unit {
        // This will increment the sequence ID
        this.seqid++
    }

    public func getSeqId(): Int32 {
        this.seqid
    }

    public func testSendBase<T>(methodName: String, args: TSerializable<T>): Unit where T <: TSerializable<T> {
        super.sendBase<T>(methodName, args)
    }

    public func testSendBaseOneway<T>(methodName: String, args: TSerializable<T>): Unit where T <: TSerializable<T> {
        super.sendBaseOneway<T>(methodName, args)
    }

    public func testReceiveBase<T>(creator: (TProtocol) -> T, methodName: String): T where T <: TSerializable<T> {
        return super.receiveBase<T>(creator, methodName)
    }
}

/**
 * Tests for TServiceClient implementation
 */
@Test
class TServiceClientTest {

    private var transport: TByteArrayTransport
    private var protocol: TBinaryProtocol
    private var client: TestServiceClient

    init() {
        this.transport = TByteArrayTransport()
        this.protocol = TBinaryProtocol(this.transport)
        this.client = TestServiceClient(this.protocol)
    }

    @TestCase
    func testConstructorWithSingleProtocol(): Unit {
        let singleTransport = TByteArrayTransport()
        let singleProtocol = TBinaryProtocol(singleTransport)
        let singleClient = TestServiceClient(singleProtocol)

        // Check if the protocols are accessible and working
        let inputProtocol = singleClient.getInputProtocol()
        let outputProtocol = singleClient.getOutputProtocol()

        // Verify they can be used for basic operations
        inputProtocol.writeBool(true)
        outputProtocol.writeBool(false)

        @Assert(true, singleTransport.getSize() > 0)
    }

    @TestCase
    func testConstructorWithSeparateProtocols(): Unit {
        let inputTransport = TByteArrayTransport()
        let outputTransport = TByteArrayTransport()
        let inputProtocol = TBinaryProtocol(inputTransport)
        let outputProtocol = TBinaryProtocol(outputTransport)
        let separateClient = TestServiceClient(inputProtocol, outputProtocol)

        // Check if the protocols are accessible and working
        let clientInputProtocol = separateClient.getInputProtocol()
        let clientOutputProtocol = separateClient.getOutputProtocol()

        // Verify they can be used for basic operations
        clientInputProtocol.writeBool(true)
        clientOutputProtocol.writeBool(false)

        @Assert(true, inputTransport.getSize() > 0)
        @Assert(true, outputTransport.getSize() > 0)
    }

    @TestCase
    func testGetInputProtocol(): Unit {
        let inputProtocol = this.client.getInputProtocol()

        // Verify it can be used for basic operations
        inputProtocol.writeBool(true)
        @Assert(true, this.transport.getSize() > 0)
    }

    @TestCase
    func testGetOutputProtocol(): Unit {
        let outputProtocol = this.client.getOutputProtocol()

        // Verify it can be used for basic operations
        outputProtocol.writeBool(false)
        @Assert(true, this.transport.getSize() > 0)
    }

    @TestCase
    func testProtocolOperations(): Unit {
        this.transport.clear()

        // Test the protocol operations
        this.client.testProtocolOperations()

        // Verify message was written
        @Assert(true, this.transport.getSize() > 0)
    }

    @TestCase
    func testSequenceIdIncrement(): Unit {
        let initialSeqId = this.client.getSeqId()

        // Test sequence ID increment
        this.client.testSequenceIdIncrement()

        let newSeqId = this.client.getSeqId()
        @Assert(initialSeqId + 1, newSeqId)
    }

    @TestCase
    func testTransportFlush(): Unit {
        this.transport.clear()

        // Test that transport flush works
        this.client.testProtocolOperations()

        // Verify transport was flushed (data is immediately available)
        @Assert(true, this.transport.getSize() > 0)

        // Read back to verify data integrity
        let protocol = TBinaryProtocol(this.transport)
        let (name, messageType, seqId) = protocol.readMessageBegin()

        @Assert("testMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let value = protocol.readBool()
        @Assert(true, value)

        protocol.readMessageEnd()
    }

    @TestCase
    func testMultipleProtocolOperations(): Unit {
        this.transport.clear()

        // Perform multiple operations
        this.client.testProtocolOperations()
        this.client.testProtocolOperations()
        this.client.testProtocolOperations()

        // Verify all operations were written
        @Assert(true, this.transport.getSize() > 0)

        // Read back all operations
        let protocol = TBinaryProtocol(this.transport)

        // Read first operation
        let (name1, messageType1, seqId1) = protocol.readMessageBegin()
        @Assert("testMethod", name1)
        @Assert(TMessageType.CALL, messageType1)
        @Assert(1, seqId1)
        let value1 = protocol.readBool()
        @Assert(true, value1)
        protocol.readMessageEnd()

        // Read second operation
        let (name2, messageType2, seqId2) = protocol.readMessageBegin()
        @Assert("testMethod", name2)
        @Assert(TMessageType.CALL, messageType2)
        @Assert(1, seqId2)
        let value2 = protocol.readBool()
        @Assert(true, value2)
        protocol.readMessageEnd()

        // Read third operation
        let (name3, messageType3, seqId3) = protocol.readMessageBegin()
        @Assert("testMethod", name3)
        @Assert(TMessageType.CALL, messageType3)
        @Assert(1, seqId3)
        let value3 = protocol.readBool()
        @Assert(true, value3)
        protocol.readMessageEnd()
    }

    @TestCase
    func testProtocolStateConsistency(): Unit {
        this.transport.clear()

        // Test protocol state consistency
        this.client.testProtocolOperations()

        // Verify protocol state is consistent
        let protocol = TBinaryProtocol(this.transport)

        // Read message
        let (name, messageType, seqId) = protocol.readMessageBegin()
        @Assert("testMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        // Read value
        let value = protocol.readBool()
        @Assert(true, value)

        // Read message end
        protocol.readMessageEnd()

        // Verify that we can read the data successfully
        // The transport state after reading is implementation-dependent
        @Assert(true, true) // Test passed if we reach here without errors
    }

    @TestCase
    func testSequenceIdMultipleIncrements(): Unit {
        let initialSeqId = this.client.getSeqId()

        // Test multiple sequence ID increments
        this.client.testSequenceIdIncrement()
        this.client.testSequenceIdIncrement()
        this.client.testSequenceIdIncrement()
        this.client.testSequenceIdIncrement()
        this.client.testSequenceIdIncrement()

        let finalSeqId = this.client.getSeqId()
        @Assert(initialSeqId + 5, finalSeqId)
    }

    @TestCase
    func testSequenceIdBoundaryValues(): Unit {
        // Test sequence ID behavior with boundary values
        let initialSeqId = this.client.getSeqId()

        // Increment many times to test boundary behavior
        for (i in 0..100) {
            this.client.testSequenceIdIncrement()
        }

        let finalSeqId = this.client.getSeqId()
        @Assert(initialSeqId + 100, finalSeqId)
    }

    @TestCase
    func testProtocolOperationsWithDifferentMessageTypes(): Unit {
        this.transport.clear()

        // Test protocol operations with different message types
        let protocol = TBinaryProtocol(this.transport)

        // Write different message types
        protocol.writeMessageBegin("callMethod", TMessageType.CALL, 1)
        protocol.writeBool(true)
        protocol.writeMessageEnd()

        protocol.writeMessageBegin("replyMethod", TMessageType.REPLY, 2)
        protocol.writeBool(false)
        protocol.writeMessageEnd()

        protocol.writeMessageBegin("exceptionMethod", TMessageType.EXCEPTION, 3)
        protocol.writeBool(true)
        protocol.writeMessageEnd()

        protocol.writeMessageBegin("onewayMethod", TMessageType.ONEWAY, 4)
        protocol.writeBool(false)
        protocol.writeMessageEnd()

        // Verify all messages were written
        @Assert(true, this.transport.getSize() > 0)

        // Read back and verify
        let readProtocol = TBinaryProtocol(this.transport)

        // Read CALL message
        let (name1, messageType1, seqId1) = readProtocol.readMessageBegin()
        @Assert("callMethod", name1)
        @Assert(TMessageType.CALL, messageType1)
        @Assert(1, seqId1)
        let value1 = readProtocol.readBool()
        @Assert(true, value1)
        readProtocol.readMessageEnd()

        // Read REPLY message
        let (name2, messageType2, seqId2) = readProtocol.readMessageBegin()
        @Assert("replyMethod", name2)
        @Assert(TMessageType.REPLY, messageType2)
        @Assert(2, seqId2)
        let value2 = readProtocol.readBool()
        @Assert(false, value2)
        readProtocol.readMessageEnd()

        // Read EXCEPTION message
        let (name3, messageType3, seqId3) = readProtocol.readMessageBegin()
        @Assert("exceptionMethod", name3)
        @Assert(TMessageType.EXCEPTION, messageType3)
        @Assert(3, seqId3)
        let value3 = readProtocol.readBool()
        @Assert(true, value3)
        readProtocol.readMessageEnd()

        // Read ONEWAY message
        let (name4, messageType4, seqId4) = readProtocol.readMessageBegin()
        @Assert("onewayMethod", name4)
        @Assert(TMessageType.ONEWAY, messageType4)
        @Assert(4, seqId4)
        let value4 = readProtocol.readBool()
        @Assert(false, value4)
        readProtocol.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithComplexData(): Unit {
        this.transport.clear()

        // Test protocol operations with complex data types
        let protocol = TBinaryProtocol(this.transport)

        // Write a complex message
        protocol.writeMessageBegin("complexMethod", TMessageType.CALL, 1)

        // Write struct begin
        protocol.writeStructBegin("ComplexData")

        // Write various field types
        protocol.writeFieldBegin(TField("boolField", TType.BOOL, 1))
        protocol.writeBool(true)
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("byteField", TType.BYTE, 2))
        protocol.writeByte(42u8)
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("int16Field", TType.I16, 3))
        protocol.writeInt16(12345)
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("int32Field", TType.I32, 4))
        protocol.writeInt32(987654321)
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("int64Field", TType.I64, 5))
        protocol.writeInt64(1234567890123456789)
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("float64Field", TType.DOUBLE, 6))
        protocol.writeFloat64(3.14159265359)
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("stringField", TType.STRING, 7))
        protocol.writeString("Hello, Thrift!")
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("binaryField", TType.STRING, 8))
        protocol.writeBinary([1u8, 2u8, 3u8, 4u8, 5u8].toData())
        protocol.writeFieldEnd()

        // Write struct end
        protocol.writeFieldStop()
        protocol.writeStructEnd()

        protocol.writeMessageEnd()

        // Verify message was written
        @Assert(true, this.transport.getSize() > 0)

        // Read back and verify
        let readProtocol = TBinaryProtocol(this.transport)

        let (name, messageType, seqId) = readProtocol.readMessageBegin()
        @Assert("complexMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        // Read struct begin
        let structName = readProtocol.readStructBegin()
        @Assert(String.empty, structName) // Binary protocol doesn't preserve struct names

        // Read fields
        let field1 = readProtocol.readFieldBegin()
        @Assert(TType.BOOL, field1.fieldType)
        @Assert(1, field1.id)
        let boolValue = readProtocol.readBool()
        @Assert(true, boolValue)
        readProtocol.readFieldEnd()

        let field2 = readProtocol.readFieldBegin()
        @Assert(TType.BYTE, field2.fieldType)
        @Assert(2, field2.id)
        let byteValue = readProtocol.readByte()
        @Assert(42u8, byteValue)
        readProtocol.readFieldEnd()

        let field3 = readProtocol.readFieldBegin()
        @Assert(TType.I16, field3.fieldType)
        @Assert(3, field3.id)
        let int16Value = readProtocol.readInt16()
        @Assert(12345, int16Value)
        readProtocol.readFieldEnd()

        let field4 = readProtocol.readFieldBegin()
        @Assert(TType.I32, field4.fieldType)
        @Assert(4, field4.id)
        let int32Value = readProtocol.readInt32()
        @Assert(987654321, int32Value)
        readProtocol.readFieldEnd()

        let field5 = readProtocol.readFieldBegin()
        @Assert(TType.I64, field5.fieldType)
        @Assert(5, field5.id)
        let int64Value = readProtocol.readInt64()
        @Assert(1234567890123456789, int64Value)
        readProtocol.readFieldEnd()

        let field6 = readProtocol.readFieldBegin()
        @Assert(TType.DOUBLE, field6.fieldType)
        @Assert(6, field6.id)
        let float64Value = readProtocol.readFloat64()
        @Assert(3.14159265359, float64Value)
        readProtocol.readFieldEnd()

        let field7 = readProtocol.readFieldBegin()
        @Assert(TType.STRING, field7.fieldType)
        @Assert(7, field7.id)
        let stringValue = readProtocol.readString()
        @Assert("Hello, Thrift!", stringValue)
        readProtocol.readFieldEnd()

        let field8 = readProtocol.readFieldBegin()
        @Assert(TType.STRING, field8.fieldType)
        @Assert(8, field8.id)
        let binaryValue = readProtocol.readBinary()
        @Assert(5, binaryValue.size)
        @Assert(1u8, binaryValue[0])
        @Assert(2u8, binaryValue[1])
        @Assert(3u8, binaryValue[2])
        @Assert(4u8, binaryValue[3])
        @Assert(5u8, binaryValue[4])
        readProtocol.readFieldEnd()

        // Read struct end
        let stopField = readProtocol.readFieldBegin()
        @Assert(TType.STOP, stopField.fieldType)
        readProtocol.readStructEnd()

        readProtocol.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithLargeData(): Unit {
        this.transport.clear()

        // Test protocol operations with large data
        let protocol = TBinaryProtocol(this.transport)

        // Write a large message
        protocol.writeMessageBegin("largeMethod", TMessageType.CALL, 1)

        // Write large string
        let largeString = "This is a very long string that contains many characters. "
        var repeatedString = String.empty
        for (i in 0..100) {
            repeatedString = repeatedString + largeString
        }
        protocol.writeString(repeatedString)

        // Write large binary data
        let largeBinary: Data = Data(1000) {i => UInt8(i % 256)}
        protocol.writeBinary(largeBinary)

        protocol.writeMessageEnd()

        // Verify message was written
        @Assert(true, this.transport.getSize() > 0)

        // Read back and verify
        let readProtocol = TBinaryProtocol(this.transport)

        let (name, messageType, seqId) = readProtocol.readMessageBegin()
        @Assert("largeMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let readString = readProtocol.readString()
        @Assert(repeatedString, readString)

        let readBinary = readProtocol.readBinary()
        @Assert(1000, readBinary.size)

        // Verify first few and last few bytes
        @Assert(0u8, readBinary[0])
        @Assert(1u8, readBinary[1])
        @Assert(2u8, readBinary[2])
        @Assert(230u8, readBinary[998]) // 998 % 256 = 230
        @Assert(231u8, readBinary[999]) // 999 % 256 = 231

        readProtocol.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithEmptyData(): Unit {
        this.transport.clear()

        // Test protocol operations with empty data
        let protocol = TBinaryProtocol(this.transport)

        // Write message with empty data
        protocol.writeMessageBegin("emptyMethod", TMessageType.CALL, 1)
        protocol.writeString("")
        protocol.writeBinary(Data())
        protocol.writeMessageEnd()

        // Verify message was written
        @Assert(true, this.transport.getSize() > 0)

        // Read back and verify
        let readProtocol = TBinaryProtocol(this.transport)

        let (name, messageType, seqId) = readProtocol.readMessageBegin()
        @Assert("emptyMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let readString = readProtocol.readString()
        @Assert("", readString)

        let readBinary = readProtocol.readBinary()
        @Assert(0, readBinary.size)

        readProtocol.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithNegativeValues(): Unit {
        this.transport.clear()

        // Test protocol operations with negative values
        let protocol = TBinaryProtocol(this.transport)

        // Write message with negative values
        protocol.writeMessageBegin("negativeMethod", TMessageType.CALL, 1)
        protocol.writeInt16(-12345)
        protocol.writeInt32(-987654321)
        protocol.writeInt64(-1234567890123456789)
        protocol.writeFloat64(-3.14159265359)
        protocol.writeMessageEnd()

        // Verify message was written
        @Assert(true, this.transport.getSize() > 0)

        // Read back and verify
        let readProtocol = TBinaryProtocol(this.transport)

        let (name, messageType, seqId) = readProtocol.readMessageBegin()
        @Assert("negativeMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let int16Value = readProtocol.readInt16()
        @Assert(-12345, int16Value)

        let int32Value = readProtocol.readInt32()
        @Assert(-987654321, int32Value)

        let int64Value = readProtocol.readInt64()
        @Assert(-1234567890123456789, int64Value)

        let float64Value = readProtocol.readFloat64()
        @Assert(-3.14159265359, float64Value)

        readProtocol.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithBoundaryValues(): Unit {
        this.transport.clear()

        // Test protocol operations with boundary values
        let protocol = TBinaryProtocol(this.transport)

        // Write message with boundary values
        protocol.writeMessageBegin("boundaryMethod", TMessageType.CALL, 1)
        protocol.writeByte(0u8)
        protocol.writeByte(255u8)
        protocol.writeInt16(-32768)
        protocol.writeInt16(32767)
        protocol.writeInt32(-2147483648)
        protocol.writeInt32(2147483647)
        protocol.writeInt64(-9223372036854775808)
        protocol.writeInt64(9223372036854775807)
        protocol.writeFloat64(0.0)
        protocol.writeFloat64(1.0)
        protocol.writeFloat64(-1.0)
        protocol.writeMessageEnd()

        // Verify message was written
        @Assert(true, this.transport.getSize() > 0)

        // Read back and verify
        let readProtocol = TBinaryProtocol(this.transport)

        let (name, messageType, seqId) = readProtocol.readMessageBegin()
        @Assert("boundaryMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let byte1 = readProtocol.readByte()
        @Assert(0u8, byte1)

        let byte2 = readProtocol.readByte()
        @Assert(255u8, byte2)

        let int16_1 = readProtocol.readInt16()
        @Assert(-32768, int16_1)

        let int16_2 = readProtocol.readInt16()
        @Assert(32767, int16_2)

        let int32_1 = readProtocol.readInt32()
        @Assert(-2147483648, int32_1)

        let int32_2 = readProtocol.readInt32()
        @Assert(2147483647, int32_2)

        let int64_1 = readProtocol.readInt64()
        @Assert(-9223372036854775808, int64_1)

        let int64_2 = readProtocol.readInt64()
        @Assert(9223372036854775807, int64_2)

        let float64_1 = readProtocol.readFloat64()
        @Assert(0.0, float64_1)

        let float64_2 = readProtocol.readFloat64()
        @Assert(1.0, float64_2)

        let float64_3 = readProtocol.readFloat64()
        @Assert(-1.0, float64_3)

        readProtocol.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithSpecialCharacters(): Unit {
        this.transport.clear()

        // Test protocol operations with special characters
        let protocol = TBinaryProtocol(this.transport)

        // Write message with special characters
        let specialString = "Hello\nWorld\tTab\r\nNewLine\0Null"
        protocol.writeMessageBegin("specialMethod", TMessageType.CALL, 1)
        protocol.writeString(specialString)
        protocol.writeMessageEnd()

        // Verify message was written
        @Assert(true, this.transport.getSize() > 0)

        // Read back and verify
        let readProtocol = TBinaryProtocol(this.transport)

        let (name, messageType, seqId) = readProtocol.readMessageBegin()
        @Assert("specialMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let readString = readProtocol.readString()
        @Assert(specialString, readString)

        readProtocol.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithUnicode(): Unit {
        this.transport.clear()

        // Test protocol operations with unicode characters
        let protocol = TBinaryProtocol(this.transport)

        // Write message with unicode characters
        let unicodeString = "Hello 世界 🌍 Привет こんにちは مرحبا"
        protocol.writeMessageBegin("unicodeMethod", TMessageType.CALL, 1)
        protocol.writeString(unicodeString)
        protocol.writeMessageEnd()

        // Verify message was written
        @Assert(true, this.transport.getSize() > 0)

        // Read back and verify
        let readProtocol = TBinaryProtocol(this.transport)

        let (name, messageType, seqId) = readProtocol.readMessageBegin()
        @Assert("unicodeMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let readString = readProtocol.readString()
        @Assert(unicodeString, readString)

        readProtocol.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithMixedTypes(): Unit {
        this.transport.clear()

        // Test protocol operations with mixed data types
        let protocol = TBinaryProtocol(this.transport)

        // Write message with mixed types
        protocol.writeMessageBegin("mixedMethod", TMessageType.CALL, 1)

        // Write struct with mixed fields
        protocol.writeStructBegin("MixedData")

        protocol.writeFieldBegin(TField("boolField", TType.BOOL, 1))
        protocol.writeBool(true)
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("stringField", TType.STRING, 2))
        protocol.writeString("Mixed types test")
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("intField", TType.I32, 3))
        protocol.writeInt32(42)
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("floatField", TType.DOUBLE, 4))
        protocol.writeFloat64(2.718)
        protocol.writeFieldEnd()

        protocol.writeFieldStop()
        protocol.writeStructEnd()

        protocol.writeMessageEnd()

        // Verify message was written
        @Assert(true, this.transport.getSize() > 0)

        // Read back and verify
        let readProtocol = TBinaryProtocol(this.transport)

        let (name, messageType, seqId) = readProtocol.readMessageBegin()
        @Assert("mixedMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        // Read struct
        let structName = readProtocol.readStructBegin()
        @Assert(String.empty, structName) // Binary protocol doesn't preserve struct names

        // Read fields
        let field1 = readProtocol.readFieldBegin()
        @Assert(TType.BOOL, field1.fieldType)
        @Assert(1, field1.id)
        let boolValue = readProtocol.readBool()
        @Assert(true, boolValue)
        readProtocol.readFieldEnd()

        let field2 = readProtocol.readFieldBegin()
        @Assert(TType.STRING, field2.fieldType)
        @Assert(2, field2.id)
        let stringValue = readProtocol.readString()
        @Assert("Mixed types test", stringValue)
        readProtocol.readFieldEnd()

        let field3 = readProtocol.readFieldBegin()
        @Assert(TType.I32, field3.fieldType)
        @Assert(3, field3.id)
        let intValue = readProtocol.readInt32()
        @Assert(42, intValue)
        readProtocol.readFieldEnd()

        let field4 = readProtocol.readFieldBegin()
        @Assert(TType.DOUBLE, field4.fieldType)
        @Assert(4, field4.id)
        let floatValue = readProtocol.readFloat64()
        @Assert(2.718, floatValue)
        readProtocol.readFieldEnd()

        // Read struct end
        let stopField = readProtocol.readFieldBegin()
        @Assert(TType.STOP, stopField.fieldType)
        readProtocol.readStructEnd()

        readProtocol.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsStressTest(): Unit {
        this.transport.clear()

        // Stress test with many operations
        let protocol = TBinaryProtocol(this.transport)

        // Write many messages
        for (i in 0..50) {
            protocol.writeMessageBegin("stressMethod${i}", TMessageType.CALL, Int32(i + 1))
            protocol.writeInt32(Int32(i))
            protocol.writeString("Message ${i}")
            protocol.writeBool(i % 2 == 0)
            protocol.writeMessageEnd()
        }

        // Verify messages were written
        @Assert(true, this.transport.getSize() > 0)

        // Read back and verify
        let readProtocol = TBinaryProtocol(this.transport)

        for (i in 0..50) {
            let (name, messageType, seqId) = readProtocol.readMessageBegin()
            @Assert("stressMethod${i}", name)
            @Assert(TMessageType.CALL, messageType)
            @Assert(Int32(i + 1), seqId)
            let intValue = readProtocol.readInt32()
            @Assert(Int32(i), intValue)
            let stringValue = readProtocol.readString()
            @Assert("Message ${i}", stringValue)
            let boolValue = readProtocol.readBool()
            @Assert(i % 2 == 0, boolValue)
            readProtocol.readMessageEnd()
        }
    }

    @TestCase
    func testSendBase(): Unit {
        let singleProtocol = mock<TProtocol>(StubMode.ReturnsDefaults)
        @On(singleProtocol.writeMessageBegin(_, _, _)).returns()
        @On(singleProtocol.writeMessageEnd()).returns()

        let singleProtocolTransport = mock<TTransport>(StubMode.ReturnsDefaults)
        @On(singleProtocol.getTransport()).returns(singleProtocolTransport)
        
        let serviceClient = TestServiceClient(singleProtocol)

        let seqId = serviceClient.getSeqId()
        serviceClient.testSendBase<Int64>("testName", -123_i64)
        
        @Assert(seqId+1, serviceClient.getSeqId())

        Verify.that(@Called(singleProtocol.writeMessageBegin(eq("testName"), eq<TMessageType>(TMessageType.CALL), eq(serviceClient.getSeqId()))).once())
        Verify.that(@Called(singleProtocol.writeInt64(eq(-123_i64))).once())
        Verify.that(@Called(singleProtocol.writeMessageEnd()).once())
        Verify.that(@Called(singleProtocolTransport.flush()).once())
    }

    @TestCase
    func testSendBaseOneway(): Unit {
        let singleProtocol = mock<TProtocol>(StubMode.ReturnsDefaults)
        @On(singleProtocol.writeMessageBegin(_, _, _)).returns()
        @On(singleProtocol.writeMessageEnd()).returns()

        let singleProtocolTransport = mock<TTransport>(StubMode.ReturnsDefaults)
        @On(singleProtocol.getTransport()).returns(singleProtocolTransport)
        
        let serviceClient = TestServiceClient(singleProtocol)

        let seqId = serviceClient.getSeqId()
        serviceClient.testSendBaseOneway<Int64>("testName", -123_i64)
        
        @Assert(seqId+1, serviceClient.getSeqId())

        Verify.that(@Called(singleProtocol.writeMessageBegin(eq("testName"), eq<TMessageType>(TMessageType.ONEWAY), eq(serviceClient.getSeqId()))).once())
        Verify.that(@Called(singleProtocol.writeInt64(eq(-123_i64))).once())
        Verify.that(@Called(singleProtocol.writeMessageEnd()).once())
        Verify.that(@Called(singleProtocolTransport.flush()).once())
    }

    @TestCase
    func testReceiveBaseSuccess(): Unit {
        let singleProtocol = mock<TProtocol>(StubMode.ReturnsDefaults)
        @On(singleProtocol.readMessageBegin()).returns(("TestName", TMessageType.REPLY, 0))
        @On(singleProtocol.readMessageEnd()).returns()
        
        let serviceClient = TestServiceClient(singleProtocol)
        
        // check default value
        @Assert(0, serviceClient.getSeqId())

        let creator = { proto: TProtocol => -123_i64 }    
        let retValue = serviceClient.testReceiveBase<Int64>(creator, "testName")

        @Assert(-123_i64, retValue)
        Verify.that(@Called(singleProtocol.readMessageBegin()).once())
        Verify.that(@Called(singleProtocol.readMessageEnd()).once())
    }

    @TestCase
    func testReceiveBaseWithMessageTypeException(): Unit {
        let singleProtocol = mock<TProtocol>(StubMode.ReturnsDefaults)
        @On(singleProtocol.readMessageBegin()).returns(("TestName", TMessageType.EXCEPTION, 0))
        @On(singleProtocol.readMessageEnd()).returns()

        @On(singleProtocol.readStructBegin()).returns("ignored data")
        let stopField = TField()
        @On(singleProtocol.readFieldBegin()).returns(stopField)
        @On(singleProtocol.readStructEnd()).returns()
        
        let serviceClient = TestServiceClient(singleProtocol)
        
        let creator = { proto: TProtocol => -123_i64 }    

        let e = @ExpectThrows[TApplicationException]({ serviceClient.testReceiveBase<Int64>(creator, "getTestName") })
        @Assert(TApplicationException.UNKNOWN, e.getOrThrow().exceptionType)
    }

    @TestCase
    func testReceiveBaseWithInvalidSeqId(): Unit {
        let singleProtocol = mock<TProtocol>(StubMode.ReturnsDefaults)
        @On(singleProtocol.readMessageBegin()).returns(("TestName", TMessageType.REPLY, 5))
        
        let serviceClient = TestServiceClient(singleProtocol)
        
        // check default value
        @Assert(true, serviceClient.getSeqId() != 5)

        let creator = { proto: TProtocol => -123_i64 }

        let e = @ExpectThrows[TApplicationException]({ serviceClient.testReceiveBase<Int64>(creator, "getTestName") })
        @Assert(TApplicationException.BAD_SEQUENCE_ID, e.getOrThrow().exceptionType)

        Verify.that(@Called(singleProtocol.readMessageBegin()).once())
        Verify.that(@Called(singleProtocol.readMessageEnd()).never())
    }
}
