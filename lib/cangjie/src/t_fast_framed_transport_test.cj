package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

/**
 * Tests for TFastFramedTransport implementation
 */
@Test
class TFastFramedTransportTest {
    @TestCase
    func testBasicWriteAndRead(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)

        let testData = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        fft.write(testData)
        fft.flush()

        // Check that frame header (4 bytes) + payload was written
        let written = underlying.getBuffer()
        @Assert(underlying.getSize(), 9) // 4 bytes header + 5 bytes payload

        // Verify frame header (big-endian length)
        @Assert(written[0], 0u8)
        @Assert(written[1], 0u8)
        @Assert(written[2], 0u8)
        @Assert(written[3], 5u8)

        // Verify payload
        for (i in 0..5) {
            @Assert(written[4 + i], UInt8(i + 1))
        }
    }

    @TestCase
    func testReadFromUnderlying(): Unit {
        // Create frame: header (4 bytes) + payload (3 bytes)
        let frameData = Data(0u8, 0u8, 0u8, 3u8, 10u8, 20u8, 30u8)
        let underlying = TByteArrayTransport(frameData)
        let fft = TFastFramedTransport(underlying)

        let readData = fft.read(3)
        @Assert(readData.size, 3)
        @Assert(readData[0], 10u8)
        @Assert(readData[1], 20u8)
        @Assert(readData[2], 30u8)
    }

    @TestCase
    func testPartialReads(): Unit {
        let frameData = Data(0u8, 0u8, 0u8, 6u8, 1u8, 2u8, 3u8, 4u8, 5u8, 6u8)
        let underlying = TByteArrayTransport(frameData)
        let fft = TFastFramedTransport(underlying)

        // Read in chunks
        let chunk1 = fft.read(2)
        @Assert(chunk1.size, 2)
        @Assert(chunk1[0], 1u8)
        @Assert(chunk1[1], 2u8)

        let chunk2 = fft.read(3)
        @Assert(chunk2.size, 3)
        @Assert(chunk2[0], 3u8)
        @Assert(chunk2[1], 4u8)
        @Assert(chunk2[2], 5u8)

        let chunk3 = fft.read(1)
        @Assert(chunk3.size, 1) // Only 1 byte left
        @Assert(chunk3[0], 6u8)
    }

    @TestCase
    func testEmptyFrame(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)

        fft.flush() // Empty flush

        let written = underlying.getBuffer()
        @Assert(written.size, 4) // Only header
        @Assert(written[0], 0u8)
        @Assert(written[1], 0u8)
        @Assert(written[2], 0u8)
        @Assert(written[3], 0u8)
    }

    @TestCase
    func testClearReadBuffer(): Unit {
        let frameData = Data(0u8, 0u8, 0u8, 3u8, 1u8, 2u8, 3u8)
        let underlying = TByteArrayTransport(frameData)
        let fft = TFastFramedTransport(underlying)

        // Read some data
        let data = fft.read(2)
        @Assert(data.size, 2)

        // Clear buffer
        fft.clear()

        // Buffer should be empty now
        @Assert(fft.getBytesRemainingInBuffer(), 0)
    }

    @TestCase
    func testGetBufferMethods(): Unit {
        let frameData = Data(0u8, 0u8, 0u8, 4u8, 10u8, 20u8, 30u8, 40u8)
        let underlying = TByteArrayTransport(frameData)
        let fft = TFastFramedTransport(underlying)

        // Read some data
        let data = fft.read(2)
        @Assert(data.size, 2)

        // Check buffer state
        let buffer = fft.getBuffer()
        @Assert(buffer.size, 4)
        @Assert(fft.getBufferPosition(), 2)
        @Assert(fft.getBytesRemainingInBuffer(), 2)
    }

    @TestCase
    func testConsumeBuffer(): Unit {
        let frameData = Data(0u8, 0u8, 0u8, 4u8, 1u8, 2u8, 3u8, 4u8)
        let underlying = TByteArrayTransport(frameData)
        let fft = TFastFramedTransport(underlying)

        // Consume 2 bytes
        fft.consumeBuffer(2)
        @Assert(fft.getBufferPosition(), 2)
        @Assert(fft.getBytesRemainingInBuffer(), 2)

        // Consume remaining bytes
        fft.consumeBuffer(2)
        @Assert(fft.getBufferPosition(), 4)
        @Assert(fft.getBytesRemainingInBuffer(), 0)
    }

    @TestCase
    func testTransportState(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)

        @Assert(fft.isOpen(), true)

        fft.open()
        @Assert(fft.isOpen(), true)

        fft.close()
        // close does not change state for byte array transport
        @Assert(fft.isOpen(), true)
    }

    @TestCase
    func testPrimitiveDataTypes(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)

        // Test different primitive data types
        let int32Data = Data(0u8, 0u8, 0u8, 42u8) // Int32: 42
        let stringData = "Hello, World!".toData()
        let boolData = Data(1u8) // Bool: true
        let doubleData = Data(64u8, 9u8, 33u8, 251u8, 84u8, 68u8, 45u8, 24u8) // Double: 3.14159

        fft.write(int32Data)
        fft.write(stringData)
        fft.write(boolData)
        fft.write(doubleData)
        fft.flush()

        // Verify frame was written
        let written = underlying.getBuffer()
        @Assert(written.size > 0, true)
    }

    @TestCase
    func testLargeDataHandling(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying, 2048) // Larger buffer

        // Create large data set
        let largeData = Data(1000) {i => UInt8(i % 256)}
        fft.write(largeData)
        fft.flush()

        let written = underlying.getBuffer()
        @Assert(written.size, 1004) // 4 bytes header + 1000 bytes payload
    }

    @TestCase
    func testMultipleWritesBeforeFlush(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)

        // Multiple writes before flush
        fft.write(Data(1u8, 2u8))
        fft.write(Data(3u8, 4u8))
        fft.write(Data(5u8))
        fft.flush()

        let written = underlying.getBuffer()
        @Assert(written.size, 9) // 4 bytes header + 5 bytes payload

        // Verify all data is in the frame
        @Assert(written[4], 1u8)
        @Assert(written[5], 2u8)
        @Assert(written[6], 3u8)
        @Assert(written[7], 4u8)
        @Assert(written[8], 5u8)
    }

    @TestCase
    func testWriteEmptyData(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)

        fft.write(Data())
        fft.flush()

        let written = underlying.getBuffer()
        @Assert(written.size, 4) // Only header
        @Assert(written[3], 0u8) // Size = 0
    }

    @TestCase
    func testBufferPositionTracking(): Unit {
        let frameData = Data(0u8, 0u8, 0u8, 6u8, 1u8, 2u8, 3u8, 4u8, 5u8, 6u8)
        let underlying = TByteArrayTransport(frameData)
        let fft = TFastFramedTransport(underlying)

        // Initial state
        @Assert(fft.getBufferPosition(), 0)
        @Assert(fft.getBytesRemainingInBuffer(), 0)

        // After first read
        let data1 = fft.read(2)
        @Assert(fft.getBufferPosition(), 2)
        @Assert(fft.getBytesRemainingInBuffer(), 4)

        // After second read
        let data2 = fft.read(3)
        @Assert(fft.getBufferPosition(), 5)
        @Assert(fft.getBytesRemainingInBuffer(), 1)
    }

    @TestCase
    func testCustomBufferCapacity(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying, 512) // Custom capacity

        let testData = Data(100) {i => UInt8(i % 256)}
        fft.write(testData)
        fft.flush()

        let written = underlying.getBuffer()
        @Assert(written.size, 104) // 4 bytes header + 100 bytes payload
    }

    @TestCase
    func testErrorHandlingOnEOF(): Unit {
        // Incomplete frame - only 2 bytes available, need 4 for header
        let incompleteData = Data(1u8, 2u8)
        let underlying = TByteArrayTransport(incompleteData)
        let fft = TFastFramedTransport(underlying)

        let exception = @ExpectThrows[TTransportException]({ fft.read(3) })
        @Assert(exception.getOrThrow().message.contains("Not enough bytes available"))
    }

    @TestCase
    func testErrorHandlingOnIncompletePayload(): Unit {
        // Header says 5 bytes, but only 3 available
        let incompletePayload = Data(0u8, 0u8, 0u8, 5u8, 1u8, 2u8, 3u8)
        let underlying = TByteArrayTransport(incompletePayload)
        let fft = TFastFramedTransport(underlying)

        let exception = @ExpectThrows[TTransportException]({ fft.read(7) })
        @Assert(exception.getOrThrow().message.contains("Not enough bytes available"))
    }

    @TestCase
    func testStructSerialization(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)
        let protocol = TBinaryProtocol(fft)

        // Create a test struct
        let testStruct = TestStruct("hello", 42, true, 3.14)

        // Write struct through framed transport using protocol
        testStruct.write(protocol)
        fft.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 4, true) // At least header + some data

        // Read back through framed transport using protocol
        let readStruct = TestStruct.read(protocol)

        // Verify struct fields match
        @Assert(testStruct.stringField, readStruct.stringField)
        @Assert(testStruct.intField, readStruct.intField)
        @Assert(testStruct.boolField, readStruct.boolField)
        @Assert(testStruct.doubleField, readStruct.doubleField)
    }

    @TestCase
    func testListSerialization(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)
        let protocol = TBinaryProtocol(fft)

        // Create a list of integers
        let intList = TList<Int32>()
        intList.add(1)
        intList.add(2)
        intList.add(3)
        intList.add(4)
        intList.add(5)

        // Write list through framed transport using protocol
        intList.write(protocol)
        fft.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 4, true)

        // Read back through framed transport using protocol
        let readList = TList<Int32>.read(protocol)

        // Verify list size matches
        @Assert(intList.size, readList.size)
    }

    @TestCase
    func testMapSerialization(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)
        let protocol = TBinaryProtocol(fft)

        // Create a map of string to int
        let stringIntMap = TMap<String, Int32>()
        stringIntMap.add("key1", 100)
        stringIntMap.add("key2", 200)
        stringIntMap.add("key3", 300)

        // Write map through framed transport using protocol
        stringIntMap.write(protocol)
        fft.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 4, true)

        // Read back through framed transport using protocol
        let readMap = TMap<String, Int32>.read(protocol)

        // Verify map size matches
        @Assert(stringIntMap.size, readMap.size)
    }

    @TestCase
    func testNestedStructSerialization(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)
        let protocol = TBinaryProtocol(fft)

        // Create nested structs
        let innerStruct1 = TestStruct("inner1", 10, true, 1.1)
        let innerStruct2 = TestStruct("inner2", 20, false, 2.2)
        let outerStruct = TestStruct("outer", 100, true, 10.0)

        // Write multiple structs through framed transport using protocol
        innerStruct1.write(protocol)
        innerStruct2.write(protocol)
        outerStruct.write(protocol)
        fft.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 4, true)

        // Read back through framed transport using protocol
        let readInner1 = TestStruct.read(protocol)
        let readInner2 = TestStruct.read(protocol)
        let readOuter = TestStruct.read(protocol)

        // Verify struct fields match
        @Assert(innerStruct1.stringField, readInner1.stringField)
        @Assert(innerStruct1.intField, readInner1.intField)
        @Assert(innerStruct2.stringField, readInner2.stringField)
        @Assert(innerStruct2.intField, readInner2.intField)
        @Assert(outerStruct.stringField, readOuter.stringField)
        @Assert(outerStruct.intField, readOuter.intField)
    }

    @TestCase
    func testLargeDataSerialization(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying, 4096) // Larger buffer

        // Create large data
        let largeData = Data(1000) {i => UInt8(i % 256)}

        // Write data through framed transport
        fft.write(largeData)
        fft.flush()

        // Verify frame was written
        let written = underlying.getBuffer()
        @Assert(written.size > 1000, true) // Should be much larger than 1000 bytes

        // Read back through framed transport
        let readData = fft.read(1000)
        @Assert(largeData.size, readData.size)
        @Assert(largeData[0], readData[0])
        @Assert(largeData[999], readData[999])
    }

    @TestCase
    func testMixedDataTypesInSingleFrame(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)
        let protocol = TBinaryProtocol(fft)

        // Write different data types in sequence
        let testStruct = TestStruct("test", 42, true, 3.14)
        let intList = TList<Int32>()
        intList.add(1)
        intList.add(2)
        intList.add(3)
        let stringMap = TMap<String, String>()
        stringMap.add("hello", "world")
        stringMap.add("foo", "bar")

        // Write all through framed transport using protocol
        testStruct.write(protocol)
        intList.write(protocol)
        stringMap.write(protocol)
        fft.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 4, true)

        // Read back through framed transport using protocol
        let readStruct = TestStruct.read(protocol)
        let readList = TList<Int32>.read(protocol)
        let readMap = TMap<String, String>.read(protocol)

        // Verify data matches
        @Assert(testStruct.stringField, readStruct.stringField)
        @Assert(testStruct.intField, readStruct.intField)
        @Assert(intList.size, readList.size)
        @Assert(stringMap.size, readMap.size)
    }

    @TestCase
    func testEmptyStructSerialization(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)
        let protocol = TBinaryProtocol(fft)

        // Create empty struct
        let emptyStruct = TestStruct()

        // Write struct through framed transport using protocol
        emptyStruct.write(protocol)
        fft.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 4, true)

        // Read back through framed transport using protocol
        let readStruct = TestStruct.read(protocol)

        // Verify struct fields match
        @Assert(emptyStruct.stringField, readStruct.stringField)
        @Assert(emptyStruct.intField, readStruct.intField)
        @Assert(emptyStruct.boolField, readStruct.boolField)
        @Assert(emptyStruct.doubleField, readStruct.doubleField)
    }

    @TestCase
    func testStructWithSpecialCharacters(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)
        let protocol = TBinaryProtocol(fft)

        // Create struct with special characters
        let specialString = "Hello, 世界! 🌍\n\t\r"
        let specialStruct = TestStruct(specialString, -42, true, -3.14)

        // Write struct through framed transport using protocol
        specialStruct.write(protocol)
        fft.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 4, true)

        // Read back through framed transport using protocol
        let readStruct = TestStruct.read(protocol)

        // Verify struct fields match
        @Assert(specialStruct.stringField, readStruct.stringField)
        @Assert(specialStruct.intField, readStruct.intField)
        @Assert(specialStruct.boolField, readStruct.boolField)
        @Assert(specialStruct.doubleField, readStruct.doubleField)
    }

    @TestCase
    func testConcurrentStructOperations(): Unit {
        let underlying = TByteArrayTransport()
        let fft = TFastFramedTransport(underlying)
        let protocol = TBinaryProtocol(fft)

        // Write multiple structs
        let struct1 = TestStruct("first", 1, true, 1.1)
        let struct2 = TestStruct("second", 2, false, 2.2)
        let struct3 = TestStruct("third", 3, true, 3.3)

        struct1.write(protocol)
        fft.flush()

        struct2.write(protocol)
        fft.flush()

        struct3.write(protocol)
        fft.flush()

        // Verify multiple frames were written
        @Assert(underlying.getSize() > 0, true)

        // Read back through framed transport using protocol
        let readStruct1 = TestStruct.read(protocol)
        let readStruct2 = TestStruct.read(protocol)
        let readStruct3 = TestStruct.read(protocol)

        // Verify struct fields match
        @Assert(struct1.stringField, readStruct1.stringField)
        @Assert(struct1.intField, readStruct1.intField)
        @Assert(struct2.stringField, readStruct2.stringField)
        @Assert(struct2.intField, readStruct2.intField)
        @Assert(struct3.stringField, readStruct3.stringField)
        @Assert(struct3.intField, readStruct3.intField)
    }

    // Helper methods
    private func concat(a: Data, b: Data): Data {
        a.concat(b)
    }

    private func bytes(values: Array<Int32>): Data {
        let n = Int64(values.size)
        var d: Data = Data(n, repeat: 0)
        var i = 0
        for (v in values) {
            d[i] = UInt8(v)
            i += 1
        }
        d
    }
}
