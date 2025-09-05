package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

/**
 * Tests for TByteArrayTransport implementation
 */
@Test
class TByteArrayTransportTest {
    @TestCase
    func testDefaultConstructor(): Unit {
        let transport = TByteArrayTransport()
        @Assert(transport.getSize(), 0)
        @Assert(transport.getReadPosition(), 0)
        @Assert(transport.hasMoreData(), false)
        @Assert(transport.getRemainingSize(), 0)
    }

    @TestCase
    func testConstructorWithData(): Unit {
        let testData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        let transport = TByteArrayTransport(testData)
        @Assert(transport.getSize(), 5)
        @Assert(transport.getReadPosition(), 0)
        @Assert(transport.hasMoreData(), true)
        @Assert(transport.getRemainingSize(), 5)
    }

    @TestCase
    func testWriteAndRead(): Unit {
        let transport = TByteArrayTransport()
        let testData: Data = Data(10u8, 20u8, 30u8)

        transport.write(testData)
        @Assert(transport.getSize(), 3)
        @Assert(transport.getReadPosition(), 0)

        let readData = transport.read(2)
        @Assert(readData.size, 2)
        @Assert(readData[0], 10u8)
        @Assert(readData[1], 20u8)
        @Assert(transport.getReadPosition(), 2)
        @Assert(transport.hasMoreData(), true)
        @Assert(transport.getRemainingSize(), 1)
    }

    @TestCase
    func testReadAll(): Unit {
        let transport = TByteArrayTransport()
        let testData: Data = Data(100u8, 200u8, 150u8)
        transport.write(testData)

        let readData = transport.readAll(3)
        @Assert(readData.size, 3)
        @Assert(readData[0], 100u8)
        @Assert(readData[1], 200u8)
        @Assert(readData[2], 150u8)
        @Assert(transport.getReadPosition(), 3)
        @Assert(transport.hasMoreData(), false)
    }

    @TestCase
    func testReadAllInsufficientData(): Unit {
        let transport = TByteArrayTransport()
        let testData: Data = Data(1u8, 2u8)
        transport.write(testData)

        let exception = @ExpectThrows[TTransportException]({ transport.readAll(5) })
        @Assert(exception.getOrThrow().message.contains("Not enough data available"))
    }

    @TestCase
    func testReadBeyondEnd(): Unit {
        let transport = TByteArrayTransport()
        let testData: Data = Data(1u8, 2u8)
        transport.write(testData)

        let exception = @ExpectThrows[TTransportException]({ transport.read(5) })
        @Assert(exception.getOrThrow().message.contains("Not enough data available"))
    }

    @TestCase
    func testReset(): Unit {
        let transport = TByteArrayTransport()
        let testData: Data = Data(5u8, 10u8, 15u8)
        transport.write(testData)

        // Read some data
        transport.read(2)
        @Assert(transport.getReadPosition(), 2)
        @Assert(transport.getRemainingSize(), 1)

        // Reset position
        transport.reset()
        @Assert(transport.getReadPosition(), 0)
        @Assert(transport.getRemainingSize(), 3)
        @Assert(transport.hasMoreData(), true)
    }

    @TestCase
    func testClear(): Unit {
        let transport = TByteArrayTransport()
        let testData: Data = Data(1u8, 2u8, 3u8)
        transport.write(testData)

        @Assert(transport.getSize(), 3)
        @Assert(transport.hasMoreData(), true)

        transport.clear()
        @Assert(transport.getSize(), 0)
        @Assert(transport.getReadPosition(), 0)
        @Assert(transport.hasMoreData(), false)
        @Assert(transport.getRemainingSize(), 0)
    }

    @TestCase
    func testSetBuffer(): Unit {
        let transport = TByteArrayTransport()
        let initialData: Data = Data(1u8, 2u8)
        transport.write(initialData)

        let newData: Data = Data(100u8, 200u8, 234u8)
        transport.setBuffer(newData)

        @Assert(transport.getSize(), 3)
        @Assert(transport.getReadPosition(), 0)
        @Assert(transport.hasMoreData(), true)
        @Assert(transport.getRemainingSize(), 3)
    }

    @TestCase
    func testMultipleWrites(): Unit {
        let transport = TByteArrayTransport()

        transport.write([1u8, 2u8].toData())
        transport.write([3u8, 4u8].toData())
        transport.write([5u8].toData())

        @Assert(transport.getSize(), 5)
        @Assert(transport.getReadPosition(), 0)

        let allData = transport.readAll(5)
        @Assert(allData.size, 5)
        @Assert(allData[0], 1u8)
        @Assert(allData[1], 2u8)
        @Assert(allData[2], 3u8)
        @Assert(allData[3], 4u8)
        @Assert(allData[4], 5u8)
    }

    @TestCase
    func testPartialReads(): Unit {
        let transport = TByteArrayTransport()
        let testData: Data = Data(10u8, 20u8, 30u8, 40u8, 50u8)
        transport.write(testData)

        // Read in chunks
        let chunk1 = transport.read(2)
        @Assert(chunk1.size, 2)
        @Assert(chunk1[0], 10u8)
        @Assert(chunk1[1], 20u8)
        @Assert(transport.getReadPosition(), 2)

        let chunk2 = transport.read(2)
        @Assert(chunk2.size, 2)
        @Assert(chunk2[0], 30u8)
        @Assert(chunk2[1], 40u8)
        @Assert(transport.getReadPosition(), 4)

        let chunk3 = transport.read(1)
        @Assert(chunk3.size, 1)
        @Assert(chunk3[0], 50u8)
        @Assert(transport.getReadPosition(), 5)
        @Assert(transport.hasMoreData(), false)
    }

    @TestCase
    func testEmptyDataHandling(): Unit {
        let transport = TByteArrayTransport()
        let emptyData: Data = Data()

        transport.write(emptyData)
        @Assert(transport.getSize(), 0)
        @Assert(transport.hasMoreData(), false)

        let exception = @ExpectThrows[TTransportException]({ transport.read(1) })
        @Assert(exception.getOrThrow().message.contains("Not enough data available"))
    }

    @TestCase
    func testTransportState(): Unit {
        let transport = TByteArrayTransport()

        // Initially closed state
        @Assert(transport.isOpen(), true)

        // Open and close should be no-ops
        transport.open()
        @Assert(transport.isOpen(), true)

        transport.close()
        @Assert(transport.isOpen(), true)

        // Flush should be no-op
        transport.flush()
        @Assert(transport.getSize(), 0)
    }

    @TestCase
    func testLargeDataHandling(): Unit {
        let transport = TByteArrayTransport()
        let largeData: Data = Data(1000) {i => UInt8(i % 256)}

        transport.write(largeData)
        @Assert(transport.getSize(), 1000)
        @Assert(transport.getRemainingSize(), 1000)

        // Read in large chunks
        let chunk1 = transport.read(500)
        @Assert(chunk1.size, 500)
        @Assert(transport.getRemainingSize(), 500)

        let chunk2 = transport.read(500)
        @Assert(chunk2.size, 500)
        @Assert(transport.getRemainingSize(), 0)
        @Assert(transport.hasMoreData(), false)
    }

    @TestCase
    func testBoundaryConditions(): Unit {
        let transport = TByteArrayTransport()
        let testData: Data = Data(1u8, 2u8, 3u8)
        transport.write(testData)

        // Read exactly what's available
        let data = transport.read(3)
        @Assert(data.size, 3)
        @Assert(transport.getReadPosition(), 3)
        @Assert(transport.hasMoreData(), false)
        @Assert(transport.getRemainingSize(), 0)

        // Try to read more
        let exception = @ExpectThrows[TTransportException]({ transport.read(1) })
        @Assert(exception.getOrThrow().message.contains("Not enough data available"))
    }

    @TestCase
    func testConsecutiveOperations(): Unit {
        let transport = TByteArrayTransport()

        // Write, read, write, read pattern
        transport.write([1u8, 2u8].toData())
        let data1 = transport.read(2)
        @Assert(data1.size, 2)

        transport.write([3u8, 4u8].toData())
        let data2 = transport.read(2)
        @Assert(data2.size, 2)
        @Assert(data2[0], 3u8)
        @Assert(data2[1], 4u8)

        @Assert(transport.getSize(), 4)
        @Assert(transport.getReadPosition(), 4)
    }

    @TestCase
    func testMaxMessageSize(): Unit {
        // Test with custom configuration
        let config = TConfiguration()
        config.setMaxMessageSize(1000)
        let transport = TByteArrayTransport(config)
        let maxSize = transport.getConfiguration().getMaxMessageSize()
        @Assert(maxSize, 1000)

        // Test that we can write data up to max size
        let largeData: Data = Data(maxSize) {i => UInt8(i % 256)}
        transport.write(largeData)
        @Assert(transport.getSize(), Int32(maxSize))

        // Test that reading beyond max size throws exception
        let exception = @ExpectThrows[TTransportException]({ 
            transport.read(Int32(maxSize + 1)) 
        })
        @Assert(exception.getOrThrow().getType(), TTransportException.MESSAGE_SIZE_LIMIT)
    }

    @TestCase
    func testConstructorWithConfiguration(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(500)
        config.setMaxFrameSize(100)

        let transport = TByteArrayTransport(config)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 500)
        @Assert(transport.getConfiguration().getMaxFrameSize(), 100)
        @Assert(transport.getSize(), 0)
        @Assert(transport.getReadPosition(), 0)
    }

    @TestCase
    func testConstructorWithDataAndConfiguration(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(1000)
        let testData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)

        let transport = TByteArrayTransport(config, testData)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 1000)
        @Assert(transport.getSize(), 5)
        @Assert(transport.getReadPosition(), 0)
        @Assert(transport.getBuffer(), testData)
    }
}
