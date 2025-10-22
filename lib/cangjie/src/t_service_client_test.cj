package thrift4cj

import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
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
import std.unittest.testmacro.Fail

/**
 * Test implementation of TServiceClient
 */
class TestServiceClient <: TServiceClient {
    public init(prot: TProtocol) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        super(prot)
    }

    public init(iprot: TProtocol, oprot: TProtocol) { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        super(iprot, oprot)
    }

    // Test methods that directly test the protocol operations
    public func testProtocolOperations(): Unit {
        // Test basic protocol operations
        oprot.writeMessageBegin("testMethod", TMessageType.CALL, 1)
        oprot.writeBool(true)
        oprot.writeMessageEnd()

        // Flush the transport
        oprot.getTransport().flush()
    }

    public func testSequenceIdIncrement(): Unit {
        // This will increment the sequence ID
        seqid++
    }

    public func getSeqId(): Int32 {
        seqid
    }

    public func testSendBase<T>(methodName: String, args: TSerializable<T>): Unit where T <: TSerializable<T> { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        super.sendBase<T>(methodName, args)
    }

    public func testSendBaseOneway<T>(methodName: String, args: TSerializable<T>): Unit where T <: TSerializable<T> { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        super.sendBaseOneway<T>(methodName, args)
    }

    public func testReceiveBase<T>(creator: (TProtocol) -> T, methodName: String): T where T <: TSerializable<T> {
        super.receiveBase<T>(creator, methodName)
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
        transport = TByteArrayTransport()
        protocol = TBinaryProtocol(transport)
        client = TestServiceClient(protocol)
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
        let inputProtocol = client.getInputProtocol()

        // Verify it can be used for basic operations
        inputProtocol.writeBool(true)
        @Assert(true, transport.getSize() > 0)
    }

    @TestCase
    func testGetOutputProtocol(): Unit {
        let outputProtocol = client.getOutputProtocol()

        // Verify it can be used for basic operations
        outputProtocol.writeBool(false)
        @Assert(true, transport.getSize() > 0)
    }

    @TestCase
    func testProtocolOperations(): Unit {
        transport.clear()

        // Test the protocol operations
        client.testProtocolOperations()

        // Verify message was written
        @Assert(true, transport.getSize() > 0)
    }

    @TestCase
    func testSequenceIdIncrement(): Unit {
        let initialSeqId = client.getSeqId()

        // Test sequence ID increment
        client.testSequenceIdIncrement()

        let newSeqId = client.getSeqId()
        @Assert(initialSeqId + 1, newSeqId)
    }

    @TestCase
    func testTransportFlush(): Unit {
        transport.clear()

        // Test that transport flush works
        client.testProtocolOperations()

        // Verify transport was flushed (data is immediately available)
        @Assert(true, transport.getSize() > 0)

        // Read back to verify data integrity
        let proto = TBinaryProtocol(transport)
        let (name, messageType, seqId) = proto.readMessageBegin()

        @Assert("testMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let value = proto.readBool()
        @Assert(true, value)

        proto.readMessageEnd()
    }

    @TestCase
    func testMultipleProtocolOperations(): Unit {
        transport.clear()

        // Perform multiple operations
        client.testProtocolOperations()
        client.testProtocolOperations()
        client.testProtocolOperations()

        // Verify all operations were written
        @Assert(true, transport.getSize() > 0)

        // Read back all operations
        let proto = TBinaryProtocol(transport)

        // Read first operation
        let (name1, messageType1, seqId1) = proto.readMessageBegin()
        @Assert("testMethod", name1)
        @Assert(TMessageType.CALL, messageType1)
        @Assert(1, seqId1)
        let value1 = proto.readBool()
        @Assert(true, value1)
        proto.readMessageEnd()

        // Read second operation
        let (name2, messageType2, seqId2) = proto.readMessageBegin()
        @Assert("testMethod", name2)
        @Assert(TMessageType.CALL, messageType2)
        @Assert(1, seqId2)
        let value2 = proto.readBool()
        @Assert(true, value2)
        proto.readMessageEnd()

        // Read third operation
        let (name3, messageType3, seqId3) = proto.readMessageBegin()
        @Assert("testMethod", name3)
        @Assert(TMessageType.CALL, messageType3)
        @Assert(1, seqId3)
        let value3 = proto.readBool()
        @Assert(true, value3)
        proto.readMessageEnd()
    }

    @TestCase
    func testProtocolStateConsistency(): Unit {
        transport.clear()

        // Test protocol state consistency
        client.testProtocolOperations()

        // Verify protocol state is consistent
        let proto = TBinaryProtocol(transport)

        // Read message
        let (name, messageType, seqId) = proto.readMessageBegin()
        @Assert("testMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        // Read value
        let value = proto.readBool()
        @Assert(true, value)

        // Read message end
        proto.readMessageEnd()

        // Verify that we can read the data successfully
        // The transport state after reading is implementation-dependent
        @Assert(true, true) // Test passed if we reach here without errors
    }

    @TestCase
    func testSequenceIdMultipleIncrements(): Unit {
        let initialSeqId = client.getSeqId()

        // Test multiple sequence ID increments
        client.testSequenceIdIncrement()
        client.testSequenceIdIncrement()
        client.testSequenceIdIncrement()
        client.testSequenceIdIncrement()
        client.testSequenceIdIncrement()

        let finalSeqId = client.getSeqId()
        @Assert(initialSeqId + 5, finalSeqId)
    }

    @TestCase
    func testSequenceIdBoundaryValues(): Unit {
        // Test sequence ID behavior with boundary values
        let initialSeqId = client.getSeqId()

        // Increment many times to test boundary behavior
        for (i in 0..100) {
            client.testSequenceIdIncrement()
        }

        let finalSeqId = client.getSeqId()
        @Assert(initialSeqId + 100, finalSeqId)
    }

    @TestCase
    func testProtocolOperationsWithDifferentMessageTypes(): Unit {
        transport.clear()

        // Test protocol operations with different message types
        let proto = TBinaryProtocol(transport)

        // Write different message types
        proto.writeMessageBegin("callMethod", TMessageType.CALL, 1)
        proto.writeBool(true)
        proto.writeMessageEnd()

        proto.writeMessageBegin("replyMethod", TMessageType.REPLY, 2)
        proto.writeBool(false)
        proto.writeMessageEnd()

        proto.writeMessageBegin("exceptionMethod", TMessageType.EXCEPTION, 3)
        proto.writeBool(true)
        proto.writeMessageEnd()

        proto.writeMessageBegin("onewayMethod", TMessageType.ONEWAY, 4)
        proto.writeBool(false)
        proto.writeMessageEnd()

        // Verify all messages were written
        @Assert(true, transport.getSize() > 0)

        // Read back and verify
        let readProto = TBinaryProtocol(transport)

        // Read CALL message
        let (name1, messageType1, seqId1) = readProto.readMessageBegin()
        @Assert("callMethod", name1)
        @Assert(TMessageType.CALL, messageType1)
        @Assert(1, seqId1)
        let value1 = readProto.readBool()
        @Assert(true, value1)
        readProto.readMessageEnd()

        // Read REPLY message
        let (name2, messageType2, seqId2) = readProto.readMessageBegin()
        @Assert("replyMethod", name2)
        @Assert(TMessageType.REPLY, messageType2)
        @Assert(2, seqId2)
        let value2 = readProto.readBool()
        @Assert(false, value2)
        readProto.readMessageEnd()

        // Read EXCEPTION message
        let (name3, messageType3, seqId3) = readProto.readMessageBegin()
        @Assert("exceptionMethod", name3)
        @Assert(TMessageType.EXCEPTION, messageType3)
        @Assert(3, seqId3)
        let value3 = readProto.readBool()
        @Assert(true, value3)
        readProto.readMessageEnd()

        // Read ONEWAY message
        let (name4, messageType4, seqId4) = readProto.readMessageBegin()
        @Assert("onewayMethod", name4)
        @Assert(TMessageType.ONEWAY, messageType4)
        @Assert(4, seqId4)
        let value4 = readProto.readBool()
        @Assert(false, value4)
        readProto.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithComplexData(): Unit {
        transport.clear()

        // Test protocol operations with complex data types
        let proto = TBinaryProtocol(transport)

        // Write a complex message
        proto.writeMessageBegin("complexMethod", TMessageType.CALL, 1)

        // Write struct begin
        proto.writeStructBegin("ComplexData")

        // Write various field types
        proto.writeFieldBegin(TField("boolField", TType.BOOL, 1))
        proto.writeBool(true)
        proto.writeFieldEnd()

        proto.writeFieldBegin(TField("byteField", TType.BYTE, 2))
        proto.writeByte(42u8)
        proto.writeFieldEnd()

        proto.writeFieldBegin(TField("int16Field", TType.I16, 3))
        proto.writeInt16(12345)
        proto.writeFieldEnd()

        proto.writeFieldBegin(TField("int32Field", TType.I32, 4))
        proto.writeInt32(987654321)
        proto.writeFieldEnd()

        proto.writeFieldBegin(TField("int64Field", TType.I64, 5))
        proto.writeInt64(1234567890123456789)
        proto.writeFieldEnd()

        proto.writeFieldBegin(TField("float64Field", TType.DOUBLE, 6))
        proto.writeFloat64(3.14159265359)
        proto.writeFieldEnd()

        proto.writeFieldBegin(TField("stringField", TType.STRING, 7))
        proto.writeString("Hello, Thrift!")
        proto.writeFieldEnd()

        proto.writeFieldBegin(TField("binaryField", TType.STRING, 8))
        proto.writeBinary([1u8, 2u8, 3u8, 4u8, 5u8].toData())
        proto.writeFieldEnd()

        // Write struct end
        proto.writeFieldStop()
        proto.writeStructEnd()

        proto.writeMessageEnd()

        // Verify message was written
        @Assert(true, transport.getSize() > 0)

        // Read back and verify
        readBackAndAssertComplexData(TBinaryProtocol(transport))
    }

    private static func readBackAndAssertComplexData(readProto: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (name, messageType, seqId) = readProto.readMessageBegin()
        @Assert("complexMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        // Read struct begin
        @Assert(String.empty, readProto.readStructBegin()) // Binary protocol doesn't preserve struct names

        // Read fields
        readSimpleFieldAndAssert(readProto, TType.BOOL, 1, true)
        readSimpleFieldAndAssert(readProto, TType.BYTE, 2, 42u8)
        readSimpleFieldAndAssert(readProto, TType.I16, 3, 12345i16)
        readSimpleFieldAndAssert(readProto, TType.I32, 4, 987654321i32)
        readSimpleFieldAndAssert(readProto, TType.I64, 5, 1234567890123456789i64)
        readSimpleFieldAndAssert(readProto, TType.DOUBLE, 6, 3.14159265359f64)
        readSimpleFieldAndAssert(readProto, TType.STRING, 7, "Hello, Thrift!")
        readSimpleFieldAndAssert(readProto, TType.STRING, 8, [1u8, 2u8, 3u8, 4u8, 5u8].toData())

        // Read struct end
        @Assert(TType.STOP, readProto.readFieldBegin().fieldType)
        readProto.readStructEnd()

        readProto.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithLargeData(): Unit {
        transport.clear()

        // Test protocol operations with large data
        let proto = TBinaryProtocol(transport)

        // Write a large message
        proto.writeMessageBegin("largeMethod", TMessageType.CALL, 1)

        // Write large string
        let largeString = "This is a very long string that contains many characters. "
        var repeatedString = String.empty
        for (i in 0..100) {
            repeatedString = repeatedString + largeString
        }
        proto.writeString(repeatedString)

        // Write large binary data
        let largeBinary: Data = Data(1000) {i => UInt8(i % 256)}
        proto.writeBinary(largeBinary)

        proto.writeMessageEnd()

        // Verify message was written
        @Assert(true, transport.getSize() > 0)

        // Read back and verify
        let readProto = TBinaryProtocol(transport)

        let (name, messageType, seqId) = readProto.readMessageBegin()
        @Assert("largeMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let readString = readProto.readString()
        @Assert(repeatedString, readString)

        let readBinary = readProto.readBinary()
        @Assert(1000, readBinary.size)

        // Verify first few and last few bytes
        @Assert(0u8, readBinary[0])
        @Assert(1u8, readBinary[1])
        @Assert(2u8, readBinary[2])
        @Assert(230u8, readBinary[998]) // 998 % 256 = 230
        @Assert(231u8, readBinary[999]) // 999 % 256 = 231

        readProto.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithEmptyData(): Unit {
        transport.clear()

        // Test protocol operations with empty data
        let proto = TBinaryProtocol(transport)

        // Write message with empty data
        proto.writeMessageBegin("emptyMethod", TMessageType.CALL, 1)
        proto.writeString("")
        proto.writeBinary(Data())
        proto.writeMessageEnd()

        // Verify message was written
        @Assert(true, transport.getSize() > 0)

        // Read back and verify
        let readProto = TBinaryProtocol(transport)

        let (name, messageType, seqId) = readProto.readMessageBegin()
        @Assert("emptyMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let readString = readProto.readString()
        @Assert("", readString)

        let readBinary = readProto.readBinary()
        @Assert(0, readBinary.size)

        readProto.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithNegativeValues(): Unit {
        transport.clear()

        // Test protocol operations with negative values
        let proto = TBinaryProtocol(transport)

        // Write message with negative values
        proto.writeMessageBegin("negativeMethod", TMessageType.CALL, 1)
        proto.writeInt16(-12345)
        proto.writeInt32(-987654321)
        proto.writeInt64(-1234567890123456789)
        proto.writeFloat64(-3.14159265359)
        proto.writeMessageEnd()

        // Verify message was written
        @Assert(true, transport.getSize() > 0)

        // Read back and verify
        let readProto = TBinaryProtocol(transport)

        let (name, messageType, seqId) = readProto.readMessageBegin()
        @Assert("negativeMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let int16Value = readProto.readInt16()
        @Assert(-12345, int16Value)

        let int32Value = readProto.readInt32()
        @Assert(-987654321, int32Value)

        let int64Value = readProto.readInt64()
        @Assert(-1234567890123456789, int64Value)

        let float64Value = readProto.readFloat64()
        @Assert(-3.14159265359, float64Value)

        readProto.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithBoundaryValues(): Unit {
        transport.clear()

        // Test protocol operations with boundary values
        let proto = TBinaryProtocol(transport)

        // Write message with boundary values
        proto.writeMessageBegin("boundaryMethod", TMessageType.CALL, 1)
        proto.writeByte(0u8)
        proto.writeByte(255u8)
        proto.writeInt16(-32768)
        proto.writeInt16(32767)
        proto.writeInt32(-2147483648)
        proto.writeInt32(2147483647)
        proto.writeInt64(-9223372036854775808)
        proto.writeInt64(9223372036854775807)
        proto.writeFloat64(0.0)
        proto.writeFloat64(1.0)
        proto.writeFloat64(-1.0)
        proto.writeMessageEnd()

        // Verify message was written
        @Assert(true, transport.getSize() > 0)

        // Read back and verify
        let readProto = TBinaryProtocol(transport)

        let (name, messageType, seqId) = readProto.readMessageBegin()
        @Assert("boundaryMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let byte1 = readProto.readByte()
        @Assert(0u8, byte1)

        let byte2 = readProto.readByte()
        @Assert(255u8, byte2)

        let int16_1 = readProto.readInt16()
        @Assert(-32768, int16_1)

        let int16_2 = readProto.readInt16()
        @Assert(32767, int16_2)

        let int32_1 = readProto.readInt32()
        @Assert(-2147483648, int32_1)

        let int32_2 = readProto.readInt32()
        @Assert(2147483647, int32_2)

        let int64_1 = readProto.readInt64()
        @Assert(-9223372036854775808, int64_1)

        let int64_2 = readProto.readInt64()
        @Assert(9223372036854775807, int64_2)

        let float64_1 = readProto.readFloat64()
        @Assert(0.0, float64_1)

        let float64_2 = readProto.readFloat64()
        @Assert(1.0, float64_2)

        let float64_3 = readProto.readFloat64()
        @Assert(-1.0, float64_3)

        readProto.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithSpecialCharacters(): Unit {
        transport.clear()

        // Test protocol operations with special characters
        let proto = TBinaryProtocol(transport)

        // Write message with special characters
        let specialString = "Hello\nWorld\tTab\r\nNewLine\0Null"
        proto.writeMessageBegin("specialMethod", TMessageType.CALL, 1)
        proto.writeString(specialString)
        proto.writeMessageEnd()

        // Verify message was written
        @Assert(true, transport.getSize() > 0)

        // Read back and verify
        let readProto = TBinaryProtocol(transport)

        let (name, messageType, seqId) = readProto.readMessageBegin()
        @Assert("specialMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let readString = readProto.readString()
        @Assert(specialString, readString)

        readProto.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithUnicode(): Unit {
        transport.clear()

        // Test protocol operations with unicode characters
        let proto = TBinaryProtocol(transport)

        // Write message with unicode characters
        let unicodeString = "Hello 世界 🌍 Привет こんにちは مرحبا"
        proto.writeMessageBegin("unicodeMethod", TMessageType.CALL, 1)
        proto.writeString(unicodeString)
        proto.writeMessageEnd()

        // Verify message was written
        @Assert(true, transport.getSize() > 0)

        // Read back and verify
        let readProto = TBinaryProtocol(transport)

        let (name, messageType, seqId) = readProto.readMessageBegin()
        @Assert("unicodeMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let readString = readProto.readString()
        @Assert(unicodeString, readString)

        readProto.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsWithMixedTypes(): Unit {
        transport.clear()

        // Test protocol operations with mixed data types
        let proto = TBinaryProtocol(transport)

        // Write message with mixed types
        proto.writeMessageBegin("mixedMethod", TMessageType.CALL, 1)

        // Write struct with mixed fields
        proto.writeStructBegin("MixedData")

        proto.writeFieldBegin(TField("boolField", TType.BOOL, 1))
        proto.writeBool(true)
        proto.writeFieldEnd()

        proto.writeFieldBegin(TField("stringField", TType.STRING, 2))
        proto.writeString("Mixed types test")
        proto.writeFieldEnd()

        proto.writeFieldBegin(TField("intField", TType.I32, 3))
        proto.writeInt32(42)
        proto.writeFieldEnd()

        proto.writeFieldBegin(TField("floatField", TType.DOUBLE, 4))
        proto.writeFloat64(2.718)
        proto.writeFieldEnd()

        proto.writeFieldStop()
        proto.writeStructEnd()

        proto.writeMessageEnd()

        // Verify message was written
        @Assert(true, transport.getSize() > 0)

        // Read back and verify
        readBackAndAssertMixedData(TBinaryProtocol(transport))
    }

    private static func readBackAndAssertMixedData(readProto: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (name, messageType, seqId) = readProto.readMessageBegin()
        @Assert("mixedMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        // Read struct
        let structName = readProto.readStructBegin()
        @Assert(String.empty, structName) // Binary protocol doesn't preserve struct names

        // Read fields
        let field1 = readProto.readFieldBegin()
        @Assert(TType.BOOL, field1.fieldType)
        @Assert(1, field1.id)
        let boolValue = readProto.readBool()
        @Assert(true, boolValue)
        readProto.readFieldEnd()

        let field2 = readProto.readFieldBegin()
        @Assert(TType.STRING, field2.fieldType)
        @Assert(2, field2.id)
        let stringValue = readProto.readString()
        @Assert("Mixed types test", stringValue)
        readProto.readFieldEnd()

        let field3 = readProto.readFieldBegin()
        @Assert(TType.I32, field3.fieldType)
        @Assert(3, field3.id)
        let intValue = readProto.readInt32()
        @Assert(42, intValue)
        readProto.readFieldEnd()

        let field4 = readProto.readFieldBegin()
        @Assert(TType.DOUBLE, field4.fieldType)
        @Assert(4, field4.id)
        let floatValue = readProto.readFloat64()
        @Assert(2.718, floatValue)
        readProto.readFieldEnd()

        // Read struct end
        let stopField = readProto.readFieldBegin()
        @Assert(TType.STOP, stopField.fieldType)
        readProto.readStructEnd()

        readProto.readMessageEnd()
    }

    @TestCase
    func testProtocolOperationsStressTest(): Unit {
        transport.clear()

        // Stress test with many operations
        let proto = TBinaryProtocol(transport)

        // Write many messages
        for (i in 0..50) {
            proto.writeMessageBegin("stressMethod${i}", TMessageType.CALL, Int32(i + 1))
            proto.writeInt32(Int32(i))
            proto.writeString("Message ${i}")
            proto.writeBool(i % 2 == 0)
            proto.writeMessageEnd()
        }

        // Verify messages were written
        @Assert(true, transport.getSize() > 0)

        // Read back and verify
        let readProto = TBinaryProtocol(transport)

        for (i in 0..50) {
            let (name, messageType, seqId) = readProto.readMessageBegin()
            @Assert("stressMethod${i}", name)
            @Assert(TMessageType.CALL, messageType)
            @Assert(Int32(i + 1), seqId)
            let intValue = readProto.readInt32()
            @Assert(Int32(i), intValue)
            let stringValue = readProto.readString()
            @Assert("Message ${i}", stringValue)
            let boolValue = readProto.readBool()
            @Assert(i % 2 == 0, boolValue)
            readProto.readMessageEnd()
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

        Verify.that(
            @Called(
                singleProtocol.writeMessageBegin(eq("testName"),
                eq<TMessageType>(TMessageType.CALL),
                eq(serviceClient.getSeqId()))
            )
                .once())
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

        Verify.that(
            @Called(singleProtocol.writeMessageBegin(eq("testName"), eq<TMessageType>(TMessageType.ONEWAY), eq(serviceClient.getSeqId())))
                .once())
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

        let creator = {proto: TProtocol => -123_i64}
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

        let creator = {proto: TProtocol => -123_i64}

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

        let creator = {proto: TProtocol => -123_i64}

        let e = @ExpectThrows[TApplicationException]({ serviceClient.testReceiveBase<Int64>(creator, "getTestName") })
        @Assert(TApplicationException.BAD_SEQUENCE_ID, e.getOrThrow().exceptionType)

        Verify.that(@Called(singleProtocol.readMessageBegin()).once())
        Verify.that(@Called(singleProtocol.readMessageEnd()).never())
    }
}

/**
 * Read a simple field and assert the value
 */
func readSimpleFieldAndAssert<T>(protocol: TProtocol, ttype: TType, id: Int16, expected: T, reader!: ?(() -> T) = None): Unit where T <: TSerializable<T> { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
    let field = protocol.readFieldBegin()
    @Assert(ttype, field.fieldType)
    @Assert(id, field.id)
    @Assert(T.thriftType(), field.fieldType)
    assertFieldValue(protocol, expected, reader: reader)
    protocol.readFieldEnd()
}

/**
 * Compare a protocol field value with the expected value
 * @throws IllegalArgumentException if the field value is not a boolean or comparable
 */
func assertFieldValue<T>(protocol: TProtocol, expected: T, reader!: ?(() -> T) = None): Unit where T <: TSerializable<T> { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
    match (expected) {
        case e: Bool => @Assert(true, e == protocol.readBool())
        case e: Comparable<T> => @Assert(true, e == (reader?() ?? T.read(protocol)))
        case _ => @Fail("This should not happen")
    }
}

/**
 * Write a simple field and assert the value
 */
func writeSimpleField<T>(protocol: TProtocol, field: TField, value: T, writer!: ?((T) -> Unit) = None): Unit where T <: TSerializable<T> { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
    protocol.writeFieldBegin(field)
    writer?(value) ?? value.write(protocol)
    protocol.writeFieldEnd()
}
