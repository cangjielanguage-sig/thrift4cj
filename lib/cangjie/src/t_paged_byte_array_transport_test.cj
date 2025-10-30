package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

/**
 * Tests for TPagedByteArrayTransport implementation
 */
@Test
class TPagedByteArrayTransportTest {
    @TestCase
    func testDefaultConstructor(): Unit {
        let transport = TPagedByteArrayTransport()
        @Assert(true, transport.isOpen())
        @Assert(false, transport.isClosed())

        // Test that we can write and read data
        let testData = Data(1u8, 2u8, 3u8)
        transport.write(testData)
        let readData = transport.read(3)
        @Assert(3, readData.size)
        @Assert(1u8, readData[0])
        @Assert(2u8, readData[1])
        @Assert(3u8, readData[2])
    }

    @TestCase
    func testConstructorWithCapacity(): Unit {
        let capacity = 2048i64
        let transport = TPagedByteArrayTransport(capacity)
        @Assert(true, transport.isOpen())
        @Assert(false, transport.isClosed())

        // Test that we can write and read data
        let testData = Data(1u8, 2u8, 3u8, 4u8)
        transport.write(testData)
        let readData = transport.read(4)
        @Assert(4, readData.size)
        @Assert(1u8, readData[0])
        @Assert(2u8, readData[1])
        @Assert(3u8, readData[2])
        @Assert(4u8, readData[3])
    }

    @TestCase
    func testConstructorWithConfiguration(): Unit {
        let config = TConfiguration()
        let transport = TPagedByteArrayTransport(config)
        @Assert(true, transport.isOpen())
        @Assert(false, transport.isClosed())

        // Test that we can write and read data
        let testData = Data(5u8, 6u8, 7u8)
        transport.write(testData)
        let readData = transport.read(3)
        @Assert(3, readData.size)
        @Assert(5u8, readData[0])
        @Assert(6u8, readData[1])
        @Assert(7u8, readData[2])
    }

    @TestCase
    func testConstructorWithConfigAndCapacity(): Unit {
        let config = TConfiguration()
        let capacity = 4096i64
        let transport = TPagedByteArrayTransport(config, capacity)
        @Assert(true, transport.isOpen())
        @Assert(false, transport.isClosed())

        // Test that we can write and read data
        let testData = Data(8u8, 9u8, 10u8, 11u8, 12u8)
        transport.write(testData)
        let readData = transport.read(5)
        @Assert(5, readData.size)
        @Assert(8u8, readData[0])
        @Assert(9u8, readData[1])
        @Assert(10u8, readData[2])
        @Assert(11u8, readData[3])
        @Assert(12u8, readData[4])
    }

    @TestCase
    func testConstructorWithCapacityAndPageCount(): Unit {
        let capacity = 1024i64
        let pageCount = 5i64
        let transport = TPagedByteArrayTransport(capacity, pageCount)
        @Assert(true, transport.isOpen())
        @Assert(false, transport.isClosed())

        // Test that we can write and read data
        let testData = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        transport.write(testData)
        let readData = transport.read(5)
        @Assert(5, readData.size)
        @Assert(1u8, readData[0])
        @Assert(2u8, readData[1])
        @Assert(3u8, readData[2])
        @Assert(4u8, readData[3])
        @Assert(5u8, readData[4])
    }

    @TestCase
    func testConstructorWithSmallCapacity(): Unit {
        let capacity = 1i64
        let transport = TPagedByteArrayTransport(capacity)
        @Assert(true, transport.isOpen())
        @Assert(false, transport.isClosed())

        // Test that we can still write and read data
        let testData = Data(1u8, 2u8)
        transport.write(testData)
        let readData = transport.read(2)
        @Assert(2, readData.size)
        @Assert(1u8, readData[0])
        @Assert(2u8, readData[1])
    }

    @TestCase
    func testConstructorWithZeroPageCount(): Unit {
        let capacity = 100i64
        let pageCount = 0i64
        let transport = TPagedByteArrayTransport(capacity, pageCount)
        @Assert(true, transport.isOpen())
        @Assert(false, transport.isClosed())

        // Test that we can still write and read data
        let testData = Data(3u8, 4u8, 5u8)
        transport.write(testData)
        let readData = transport.read(3)
        @Assert(3, readData.size)
        @Assert(3u8, readData[0])
        @Assert(4u8, readData[1])
        @Assert(5u8, readData[2])
    }

    @TestCase
    func testConstructorWithLargeCapacity(): Unit {
        let capacity = 1024 * 1024i64 // 1MB
        let transport = TPagedByteArrayTransport(capacity)
        @Assert(true, transport.isOpen())
        @Assert(false, transport.isClosed())

        // Test that we can write and read data
        let testData = Data(6u8, 7u8, 8u8, 9u8, 10u8, 11u8)
        transport.write(testData)
        let readData = transport.read(6)
        @Assert(6, readData.size)
        @Assert(6u8, readData[0])
        @Assert(7u8, readData[1])
        @Assert(8u8, readData[2])
        @Assert(9u8, readData[3])
        @Assert(10u8, readData[4])
        @Assert(11u8, readData[5])
    }

    @TestCase
    func testConstructorWithLargePageCount(): Unit {
        let capacity = 100i64
        let pageCount = 10i64
        let transport = TPagedByteArrayTransport(capacity, pageCount)
        @Assert(true, transport.isOpen())
        @Assert(false, transport.isClosed())

        // Test that we can write and read data
        let testData = Data(12u8, 13u8, 14u8, 15u8)
        transport.write(testData)
        let readData = transport.read(4)
        @Assert(4, readData.size)
        @Assert(12u8, readData[0])
        @Assert(13u8, readData[1])
        @Assert(14u8, readData[2])
        @Assert(15u8, readData[3])
    }

    @TestCase
    func testBasicWriteAndRead(): Unit {
        let transport = TPagedByteArrayTransport()
        let testData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)

        transport.write(testData)
        @Assert(true, transport.isOpen())

        let readData = transport.read(3)
        @Assert(3, readData.size)
        @Assert(1u8, readData[0])
        @Assert(2u8, readData[1])
        @Assert(3u8, readData[2])
    }

    @TestCase
    func testReadAll(): Unit {
        let transport = TPagedByteArrayTransport()
        let testData: Data = Data(10u8, 20u8, 30u8, 40u8, 50u8)
        transport.write(testData)

        let readData = Array(5, repeat: 0_u8)
        transport.readAll(readData, 0, 5)
        @Assert(5, readData.size)
        @Assert(10u8, readData[0])
        @Assert(20u8, readData[1])
        @Assert(30u8, readData[2])
        @Assert(40u8, readData[3])
        @Assert(50u8, readData[4])
    }

    @TestCase
    func testReadAllInsufficientData(): Unit {
        let transport = TPagedByteArrayTransport()
        let testData: Data = Data(1u8, 2u8)
        transport.write(testData)

        @ExpectThrows[TTransportException]({
            transport.readAll(Array(5, repeat: 0_u8), 0, 5)
        })
    }

    @TestCase
    func testOpenAndClose(): Unit {
        let transport = TPagedByteArrayTransport()

        // Open should be no-op
        transport.open()
        @Assert(true, transport.isOpen())

        // Close should be no-op
        transport.close()
        @Assert(true, transport.isOpen())
    }

    @TestCase
    func testEmptyWrite(): Unit {
        let transport = TPagedByteArrayTransport()
        let emptyData: Data = Data()

        transport.write(emptyData)
        @Assert(true, transport.isOpen())
    }

    @TestCase
    func testReadFromEmptyTransport(): Unit {
        let transport = TPagedByteArrayTransport()

        let readData = transport.read(5)
        @Assert(0, readData.size)
        @Assert(true, transport.isOpen())
    }

    @TestCase
    func testLargeDataPaging(): Unit {
        // Create transport with small page size to force paging
        let transport = TPagedByteArrayTransport(100i64) // Small page size
        let largeData = Data(1000, repeat: 42u8)

        transport.write(largeData)
        @Assert(true, transport.isOpen())

        // Read all data
        let readData = Array(1000, repeat: 0_u8)
        transport.readAll(readData, 0, 1000)
        @Assert(1000, readData.size)

        // Verify all bytes are correct
        for (i in 0..1000) {
            @Assert(42u8, readData[i])
        }
    }

    @TestCase
    func testTBinaryProtocolIntegration(): Unit {
        let transport = TPagedByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Test various data types
        protocol.writeBool(true)
        protocol.writeByte(42u8)
        protocol.writeInt8(127i8)
        protocol.writeInt16(32000i16)
        protocol.writeInt32(2000000000i32)
        protocol.writeInt64(9000000000000000000i64)
        protocol.writeFloat64(3.14159)
        protocol.writeString("Hello, World!")

        let binaryData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        protocol.writeBinary(binaryData)

        // Read back all values
        @Assert(true, protocol.readBool())
        @Assert(42u8, protocol.readByte())
        @Assert(127i8, protocol.readInt8())
        @Assert(32000i16, protocol.readInt16())
        @Assert(2000000000i32, protocol.readInt32())
        @Assert(9000000000000000000i64, protocol.readInt64())
        @Assert(3.14159, protocol.readFloat64())
        @Assert("Hello, World!", protocol.readString())

        let readBinaryData = protocol.readBinary()
        @Assert(5, readBinaryData.size)
        for (i in 0..5) {
            @Assert(UInt8(i + 1), readBinaryData[i])
        }
    }

    @TestCase
    func testTBinaryProtocolWithLargeData(): Unit {
        let transport = TPagedByteArrayTransport(100i64) // Small page size
        let protocol = TBinaryProtocol(transport)

        // Write large binary data with simple pattern
        let largeData = Data(500, repeat: 0u8)
        for (i in 0..500) {
            largeData[i] = UInt8(i % 256)
        }
        protocol.writeBinary(largeData)

        // Write some more data
        protocol.writeString("Test String")
        protocol.writeInt32(12345)

        // Read back
        let readLargeData = protocol.readBinary()
        @Assert(500, readLargeData.size)
        for (i in 0..500) {
            @Assert(UInt8(i % 256), readLargeData[i])
        }

        @Assert("Test String", protocol.readString())
        @Assert(12345, protocol.readInt32())
    }

    @TestCase
    func testTBinaryProtocolMessageHandling(): Unit {
        let transport = TPagedByteArrayTransport(5)
        let protocol = TBinaryProtocol(transport)

        // Write a complete message
        protocol.writeMessageBegin("testMethod", TMessageType.CALL, 1)
        protocol.writeFieldBegin(TField("testField", TType.I32, 1))
        protocol.writeInt32(42)
        protocol.writeFieldEnd()
        protocol.writeMessageEnd()

        // Read the message
        let (name, messageType, seqId) = protocol.readMessageBegin()
        @Assert("testMethod", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        let field = protocol.readFieldBegin()
        @Assert("", field.name)
        @Assert(TType.I32, field.fieldType)
        @Assert(1, field.id)

        let value = protocol.readInt32()
        @Assert(42, value)

        protocol.readFieldEnd()
        protocol.readMessageEnd()
    }

    @TestCase
    func testPageReuse(): Unit {
        let transport = TPagedByteArrayTransport(100i64) // Small page size

        // Write data that fills multiple pages
        let data1 = Data(150, repeat: 1u8)
        transport.write(data1)

        // Read all data to free pages
        let tempRead = Array(150, repeat: 0_u8)
        transport.readAll(tempRead, 0, 150)

        // Write new data - should reuse freed pages
        let data2 = Data(200, repeat: 2u8)
        transport.write(data2)

        @Assert(true, transport.isOpen())

        // Verify data integrity
        let readData = Array(200, repeat: 0_u8)
        transport.readAll(readData, 0, 200)
        @Assert(200, readData.size)
        for (i in 0..200) {
            @Assert(2u8, readData[i])
        }
    }

    @TestCase
    func testMultipleWritesAndReads(): Unit {
        let transport = TPagedByteArrayTransport()

        // Multiple writes
        transport.write(Data(1u8, 2u8, 3u8))
        transport.write(Data(4u8, 5u8, 6u8))
        transport.write(Data(7u8, 8u8, 9u8))

        @Assert(true, transport.isOpen())

        // Read in chunks
        let chunk1 = transport.read(3)
        @Assert(3, chunk1.size)
        @Assert(1u8, chunk1[0])
        @Assert(2u8, chunk1[1])
        @Assert(3u8, chunk1[2])

        let chunk2 = transport.read(3)
        @Assert(3, chunk2.size)
        @Assert(4u8, chunk2[0])
        @Assert(5u8, chunk2[1])
        @Assert(6u8, chunk2[2])

        let chunk3 = transport.read(3)
        @Assert(3, chunk3.size)
        @Assert(7u8, chunk3[0])
        @Assert(8u8, chunk3[1])
        @Assert(9u8, chunk3[2])
    }

    @TestCase
    func testReadBeyondAvailableData(): Unit {
        let transport = TPagedByteArrayTransport()
        let testData: Data = Data(1u8, 2u8, 3u8)
        transport.write(testData)

        // Read more than available
        @ExpectThrows[TTransportException]({
            transport.read(10)
        })
    }

    @TestCase
    func testZeroSizeRead(): Unit {
        let transport = TPagedByteArrayTransport()
        let testData: Data = Data(1u8, 2u8, 3u8)
        transport.write(testData)

        let readData = transport.read(0)
        @Assert(0, readData.size)
        @Assert(true, transport.isOpen())
    }

    @TestCase
    func testStressTestWithManyPages(): Unit {
        let transport = TPagedByteArrayTransport(50i64) // Very small page size

        // Write data in chunks with simple pattern
        for (i in 0..20) {
            let chunkSize = 50
            let chunk = Data(chunkSize, repeat: UInt8(i % 256))
            transport.write(chunk)
        }

        @Assert(true, transport.isOpen())

        // Read all data and verify
        let readData = Array(1000, repeat: 0_u8)
        transport.readAll(readData, 0, 1000)
        @Assert(1000, readData.size)

        for (i in 0..1000) {
            let expectedValue = UInt8((i / 50) % 256)
            @Assert(expectedValue, readData[i])
        }
    }

    @TestCase
    func testClear(): Unit {
        let transport = TPagedByteArrayTransport()
        let testData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        transport.write(testData)

        @Assert(true, transport.isOpen())

        transport.clear()
        @Assert(true, transport.isOpen())

        // After clear, reading should return empty data
        let readData = transport.read(5)
        @Assert(0, readData.size)
    }

    @TestCase
    func testFlush(): Unit {
        let transport = TPagedByteArrayTransport()
        let testData: Data = Data(1u8, 2u8, 3u8)
        transport.write(testData)

        // Flush should be no-op for in-memory transport
        transport.flush()
        @Assert(true, transport.isOpen())

        // Data should still be readable after flush
        let readData = transport.read(3)
        @Assert(3, readData.size)
        @Assert(1u8, readData[0])
        @Assert(2u8, readData[1])
        @Assert(3u8, readData[2])
    }

    @TestCase
    func testTBinaryProtocolWithStructs(): Unit {
        let transport = TPagedByteArrayTransport(5)
        let protocol = TBinaryProtocol(transport)

        // Write a struct-like message
        protocol.writeMessageBegin("testStruct", TMessageType.CALL, 1)
        protocol.writeStructBegin("TestStruct")

        // Write fields
        protocol.writeFieldBegin(TField("stringField", TType.STRING, 1))
        protocol.writeString("Hello World")
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("intField", TType.I32, 2))
        protocol.writeInt32(42)
        protocol.writeFieldEnd()

        protocol.writeFieldBegin(TField("boolField", TType.BOOL, 3))
        protocol.writeBool(true)
        protocol.writeFieldEnd()

        protocol.writeFieldStop()
        protocol.writeStructEnd()
        protocol.writeMessageEnd()

        // Read the struct
        let (name, messageType, seqId) = protocol.readMessageBegin()
        @Assert("testStruct", name)
        @Assert(TMessageType.CALL, messageType)
        @Assert(1, seqId)

        protocol.readStructBegin()

        // Read fields
        let field1 = protocol.readFieldBegin()
        @Assert("", field1.name)
        @Assert(TType.STRING, field1.fieldType)
        @Assert(1, field1.id)
        let stringValue = protocol.readString()
        @Assert("Hello World", stringValue)
        protocol.readFieldEnd()

        let field2 = protocol.readFieldBegin()
        @Assert("", field2.name)
        @Assert(TType.I32, field2.fieldType)
        @Assert(2, field2.id)
        let intValue = protocol.readInt32()
        @Assert(42, intValue)
        protocol.readFieldEnd()

        let field3 = protocol.readFieldBegin()
        @Assert("", field3.name)
        @Assert(TType.BOOL, field3.fieldType)
        @Assert(3, field3.id)
        let boolValue = protocol.readBool()
        @Assert(true, boolValue)
        protocol.readFieldEnd()

        protocol.readStructEnd()
        protocol.readMessageEnd()
    }
}
