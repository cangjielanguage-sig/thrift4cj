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

        let readData = Array(2, repeat: 0_u8)
        transport.read(readData, 0, 2)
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

        let readData = Array(3, repeat: 0_u8)
        transport.read(readData, 0, 3)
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
        @ExpectThrows[TTransportException]({
            transport.readAll(Array(5, repeat: 0_u8), 0, 5)
        })
    }

    @TestCase
    func testReset(): Unit {
        let transport = TByteArrayTransport()
        let testData: Data = Data(5u8, 10u8, 15u8)
        transport.write(testData)

        // Read some data
        let readData = Array(2, repeat: 0_u8)
        transport.read(readData, 0, 2)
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

        let allData = Array(5, repeat: 0_u8)
        transport.read(allData, 0, 5)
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
        let chunk1 = Array(2, repeat: 0_u8)
        transport.read(chunk1, 0, 2)
        @Assert(chunk1.size, 2)
        @Assert(chunk1[0], 10u8)
        @Assert(chunk1[1], 20u8)
        @Assert(transport.getReadPosition(), 2)

        let chunk2 = Array(2, repeat: 0_u8)
        transport.read(chunk2, 0, 2)
        @Assert(chunk2.size, 2)
        @Assert(chunk2[0], 30u8)
        @Assert(chunk2[1], 40u8)
        @Assert(transport.getReadPosition(), 4)

        let chunk3 = Array(1, repeat: 0_u8)
        transport.read(chunk3, 0, 1)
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

        let result = Array(1, repeat: 0_u8)
        let bytesRead = transport.read(result, 0, 1)
        @Assert(0_i64, bytesRead)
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
        let chunk1 = Array(500, repeat: 0_u8)
        transport.read(chunk1, 0, 500)
        @Assert(chunk1.size, 500)
        @Assert(transport.getRemainingSize(), 500)

        let chunk2 = Array(500, repeat: 0_u8)
        transport.read(chunk2, 0, 500)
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
        let data = Array(3, repeat: 0_u8)
        transport.read(data, 0, 3)
        @Assert(data.size, 3)
        @Assert(transport.getReadPosition(), 3)
        @Assert(transport.hasMoreData(), false)
        @Assert(transport.getRemainingSize(), 0)

        // Try to read more
        let result = Array(1, repeat: 0_u8)
        let count = transport.read(result, 0, 1)
        @Assert(count, 0)
    }

    @TestCase
    func testConsecutiveOperations(): Unit {
        let transport = TByteArrayTransport()

        // Write, read, write, read pattern
        transport.write([1u8, 2u8].toData())
        let data1 = Array(2, repeat: 0_u8)
        transport.read(data1, 0, 2)
        @Assert(data1.size, 2)

        transport.write([3u8, 4u8].toData())
        let data2 = Array(2, repeat: 0_u8)
        transport.read(data2, 0, 2)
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
            let data = Array(maxSize + 1, repeat: 0_u8)
            transport.read(data, 0, maxSize + 1) 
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

    @TestCase
    func testResetWritePosition(): Unit {
        let transport = TByteArrayTransport()

        // Write some data
        let testData: Data = Data(10u8, 20u8, 30u8, 40u8)
        transport.write(testData)
        @Assert(transport.getSize(), 4)
        @Assert(transport.getReadPosition(), 0)

        // Read some data to advance read position
        let readData = Array(2, repeat: 0_u8)
        transport.read(readData, 0, 2)
        @Assert(transport.getReadPosition(), 2)
        @Assert(transport.getRemainingSize(), 2)

        // Reset write position
        transport.resetWritePosition()
        @Assert(transport.getSize(), 0)
        @Assert(transport.getReadPosition(), 2) // Read position should remain unchanged
        @Assert(transport.getRemainingSize(), 0)
        @Assert(transport.hasMoreData(), false)

        // Write new data after reset
        let newData: Data = Data(100u8, 200u8)
        transport.write(newData)
        @Assert(transport.getSize(), 2)
        @Assert(transport.getReadPosition(), 2) // Read position still unchanged
        @Assert(transport.getRemainingSize(), 0) // No data available to read from current position

        // Reset read position to read the new data
        transport.reset()
        @Assert(transport.getReadPosition(), 0)
        @Assert(transport.getRemainingSize(), 2)
        @Assert(transport.hasMoreData(), true)

        // Verify the new data can be read
        let verifyData = Array(2, repeat: 0_u8)
        transport.read(verifyData, 0, 2)
        @Assert(verifyData[0], 100u8)
        @Assert(verifyData[1], 200u8)
    }

    @TestCase
    func testResetWritePositionOnEmptyTransport(): Unit {
        let transport = TByteArrayTransport()

        // Reset write position on empty transport
        transport.resetWritePosition()
        @Assert(transport.getSize(), 0)
        @Assert(transport.getReadPosition(), 0)
        @Assert(transport.getRemainingSize(), 0)
        @Assert(transport.hasMoreData(), false)

        // Should still be able to write after reset
        let testData: Data = Data(5u8, 10u8)
        transport.write(testData)
        @Assert(transport.getSize(), 2)
        @Assert(transport.getReadPosition(), 0)
        @Assert(transport.hasMoreData(), true)
    }

    @TestCase
    func testResetWritePositionWithPartialReads(): Unit {
        let transport = TByteArrayTransport()

        // Write data and read partially
        let testData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        transport.write(testData)

        let partialData = Array(3, repeat: 0_u8)
        transport.read(partialData, 0, 3)
        @Assert(transport.getReadPosition(), 3)
        @Assert(transport.getRemainingSize(), 2)

        // Reset write position
        transport.resetWritePosition()
        @Assert(transport.getSize(), 0)
        @Assert(transport.getReadPosition(), 3) // Read position preserved
        @Assert(transport.getRemainingSize(), 0)

        // Write new data
        let newData: Data = Data(10u8, 20u8, 30u8)
        transport.write(newData)
        @Assert(transport.getSize(), 3)
        @Assert(transport.getReadPosition(), 3) // Still at old position
        @Assert(transport.getRemainingSize(), 0) // No data at current read position

        // Reset read position to access new data
        transport.reset()
        @Assert(transport.getReadPosition(), 0)
        @Assert(transport.getRemainingSize(), 3)

        let verifyData = Array(3, repeat: 0_u8)
        transport.read(verifyData, 0, 3)
        @Assert(verifyData[0], 10u8)
        @Assert(verifyData[1], 20u8)
        @Assert(verifyData[2], 30u8)
    }
}
