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
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class TConfigurationTest {
    @TestCase
    public func testDefaultConstructor(): Unit {
        let config = TConfiguration()
        @Assert(TConfiguration.DEFAULT_MAX_MESSAGE_SIZE, config.getMaxMessageSize())
        @Assert(TConfiguration.DEFAULT_MAX_FRAME_SIZE, config.getMaxFrameSize())
    }

    @TestCase
    public func testConstructorWithParameters(): Unit {
        let config = TConfiguration(1024 * 1024, 2048 * 1024)
        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(2048 * 1024, config.getMaxFrameSize())
    }

    @TestCase
    public func testStaticConstants(): Unit {
        @Assert(100 * 1024 * 1024, TConfiguration.DEFAULT_MAX_MESSAGE_SIZE)
        @Assert(16384000, TConfiguration.DEFAULT_MAX_FRAME_SIZE)
        @Assert(64, TConfiguration.DEFAULT_RECURSION_DEPTH)
    }

    @TestCase
    public func testGetMaxMessageSize(): Unit {
        let config = TConfiguration()
        let maxMessageSize = config.getMaxMessageSize()
        @Assert(TConfiguration.DEFAULT_MAX_MESSAGE_SIZE, maxMessageSize)
        @Assert(100 * 1024 * 1024, maxMessageSize)
    }

    @TestCase
    public func testGetMaxFrameSize(): Unit {
        let config = TConfiguration()
        let maxFrameSize = config.getMaxFrameSize()
        @Assert(TConfiguration.DEFAULT_MAX_FRAME_SIZE, maxFrameSize)
        @Assert(16384000, maxFrameSize)
    }

    @TestCase
    public func testGetRecursionLimitAndSetters(): Unit {
        let config = TConfiguration()
        @Assert(TConfiguration.DEFAULT_RECURSION_DEPTH, config.getRecursionLimit())
        config.setRecursionLimit(128)
        @Assert(128, config.getRecursionLimit())
    }

    @TestCase
    public func testSetMaxMessageSize(): Unit {
        let config = TConfiguration()
        let newSize = 50 * 1024 * 1024
        config.setMaxMessageSize(newSize)
        @Assert(newSize, config.getMaxMessageSize())
    }

    @TestCase
    public func testSetMaxFrameSize(): Unit {
        let config = TConfiguration()
        let newSize = 8192000
        config.setMaxFrameSize(newSize)
        @Assert(newSize, config.getMaxFrameSize())
    }

    @TestCase
    public func testMultipleSetOperations(): Unit {
        let config = TConfiguration()

        // Set multiple values
        config.setMaxMessageSize(1024 * 1024)
        config.setMaxFrameSize(2048 * 1024)

        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(2048 * 1024, config.getMaxFrameSize())

        // Change values again
        config.setMaxMessageSize(2048 * 1024)
        config.setMaxFrameSize(4096 * 1024)

        @Assert(2048 * 1024, config.getMaxMessageSize())
        @Assert(4096 * 1024, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithZeroValues(): Unit {
        let config = TConfiguration(0, 0)
        @Assert(0, config.getMaxMessageSize())
        @Assert(0, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithNegativeValues(): Unit {
        let config = TConfiguration(-1024, -2048)
        @Assert(-1024, config.getMaxMessageSize())
        @Assert(-2048, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithLargeValues(): Unit {
        let largeMessageSize = 1024 * 1024 * 1024 // 1GB
        let largeFrameSize = 512 * 1024 * 1024 // 512MB

        let config = TConfiguration(largeMessageSize, largeFrameSize)
        @Assert(largeMessageSize, config.getMaxMessageSize())
        @Assert(largeFrameSize, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithSmallValues(): Unit {
        let smallMessageSize = 1024 // 1KB
        let smallFrameSize = 512 // 512B

        let config = TConfiguration(smallMessageSize, smallFrameSize)
        @Assert(smallMessageSize, config.getMaxMessageSize())
        @Assert(smallFrameSize, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithPowerOfTwoValues(): Unit {
        let messageSize = 64 * 1024 // 64KB
        let frameSize = 32 * 1024 // 32KB

        let config = TConfiguration(messageSize, frameSize)
        @Assert(messageSize, config.getMaxMessageSize())
        @Assert(frameSize, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithPrimeValues(): Unit {
        let messageSize = 1048573 // Prime number close to 1MB
        let frameSize = 524287 // Prime number close to 512KB

        let config = TConfiguration(messageSize, frameSize)
        @Assert(messageSize, config.getMaxMessageSize())
        @Assert(frameSize, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithBoundaryValues(): Unit {
        let config1 = TConfiguration(Int.Max, Int.Max)
        @Assert(Int.Max, config1.getMaxMessageSize())
        @Assert(Int.Max, config1.getMaxFrameSize())

        let config2 = TConfiguration(Int.Min, Int.Min)
        @Assert(Int.Min, config2.getMaxMessageSize())
        @Assert(Int.Min, config2.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithMixedValues(): Unit {
        let config = TConfiguration(1024 * 1024, 16384000)
        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(16384000, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithEqualValues(): Unit {
        let size = 1024 * 1024
        let config = TConfiguration(size, size)
        @Assert(size, config.getMaxMessageSize())
        @Assert(size, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithDefaultValues(): Unit {
        let config = TConfiguration()
        @Assert(TConfiguration.DEFAULT_MAX_MESSAGE_SIZE, config.getMaxMessageSize())
        @Assert(TConfiguration.DEFAULT_MAX_FRAME_SIZE, config.getMaxFrameSize())
        @Assert(TConfiguration.DEFAULT_RECURSION_DEPTH, config.getRecursionLimit())

        // Verify the actual values
        @Assert(100 * 1024 * 1024, config.getMaxMessageSize())
        @Assert(16384000, config.getMaxFrameSize())
    }

    @TestCase
    public func testDefaultStaticInstanceAndBuilder(): Unit {
        // DEFAULT should be equivalent to builder().build()
        let def = TConfiguration.DEFAULT
        let viaBuilder = TConfiguration.custom().build()
        @Assert(def.getMaxMessageSize(), viaBuilder.getMaxMessageSize())
        @Assert(def.getMaxFrameSize(), viaBuilder.getMaxFrameSize())
        @Assert(def.getRecursionLimit(), viaBuilder.getRecursionLimit())

        // Custom builder values propagate
        let custom = TConfiguration
            .custom()
            .setMaxMessageSize(1234)
            .setMaxFrameSize(5678)
            .setRecursionLimit(42)
            .build()
        @Assert(1234, custom.getMaxMessageSize())
        @Assert(5678, custom.getMaxFrameSize())
        @Assert(42, custom.getRecursionLimit())
    }

    @TestCase
    public func testConfigurationWithCustomValues(): Unit {
        let customMessageSize = 256 * 1024 * 1024 // 256MB
        let customFrameSize = 128 * 1024 * 1024 // 128MB

        let config = TConfiguration(customMessageSize, customFrameSize)
        @Assert(customMessageSize, config.getMaxMessageSize())
        @Assert(customFrameSize, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithKilobyteValues(): Unit {
        let messageSize = 1024 // 1KB
        let frameSize = 2048 // 2KB

        let config = TConfiguration(messageSize, frameSize)
        @Assert(messageSize, config.getMaxMessageSize())
        @Assert(frameSize, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithMegabyteValues(): Unit {
        let messageSize = 1024 * 1024 // 1MB
        let frameSize = 2048 * 1024 // 2MB

        let config = TConfiguration(messageSize, frameSize)
        @Assert(messageSize, config.getMaxMessageSize())
        @Assert(frameSize, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithGigabyteValues(): Unit {
        let messageSize = 1024 * 1024 * 1024 // 1GB
        let frameSize = 512 * 1024 * 1024 // 512MB

        let config = TConfiguration(messageSize, frameSize)
        @Assert(messageSize, config.getMaxMessageSize())
        @Assert(frameSize, config.getMaxFrameSize())
    }

    // NEW TESTS USING TBINARYPROTOCOL AND TBYTEARRAYTRANSPORT

    @TestCase
    public func testConfigurationWithBinaryProtocol(): Unit {
        // Test that TConfiguration can be used with protocol operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(1024 * 1024, 2048 * 1024)

        // Verify configuration values
        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(2048 * 1024, config.getMaxFrameSize())

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, Int64(transport.getSize()))
    }

    @TestCase
    public func testConfigurationWithTransport(): Unit {
        // Test configuration in transport context
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(512 * 1024, 1024 * 1024)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, Int64(transport.getSize()))

        // Test configuration properties
        @Assert(512 * 1024, config.getMaxMessageSize())
        @Assert(1024 * 1024, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithProtocolOperations(): Unit {
        // Test configuration during protocol operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(1024 * 1024, 2048 * 1024)

        // Test that configuration doesn't interfere with protocol operations
        let testData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        protocol.writeBinary(testData)

        // Verify data was written
        @Assert(testData.size + 4, Int64(transport.getSize())) // +4 for length prefix

        // Verify configuration unchanged
        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(2048 * 1024, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithLargeData(): Unit {
        // Test configuration with large data operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(100 * 1024 * 1024, 200 * 1024 * 1024)

        // Create large data
        let largeData: Data = Data(1000000) {i => UInt8(i % 256)}

        // Write large data
        protocol.writeBinary(largeData)

        // Verify data was written
        @Assert(largeData.size + 4, Int64(transport.getSize())) // +4 for length prefix

        // Verify configuration unchanged
        @Assert(100 * 1024 * 1024, config.getMaxMessageSize())
        @Assert(200 * 1024 * 1024, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithMultipleProtocols(): Unit {
        // Test configuration with multiple protocol instances
        let transport1 = TByteArrayTransport()
        let protocol1 = TBinaryProtocol(transport1)

        let transport2 = TByteArrayTransport()
        let protocol2 = TBinaryProtocol(transport2)

        let config1 = TConfiguration(1024 * 1024, 2048 * 1024)
        let config2 = TConfiguration(2048 * 1024, 4096 * 1024)

        // Verify different configurations
        @Assert(1024 * 1024, config1.getMaxMessageSize())
        @Assert(2048 * 1024, config1.getMaxFrameSize())
        @Assert(2048 * 1024, config2.getMaxMessageSize())
        @Assert(4096 * 1024, config2.getMaxFrameSize())

        // Verify transports are independent
        @Assert(true, transport1.isOpen())
        @Assert(true, transport2.isOpen())
        @Assert(0, transport1.getSize())
        @Assert(0, transport2.getSize())
    }

    @TestCase
    public func testConfigurationWithDataSizeValidation(): Unit {
        // Test configuration with data size validation
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(1024, 2048)

        // Test with data within limits
        let smallData: Data = Data(1u8, 2u8, 3u8)
        protocol.writeBinary(smallData)

        // Verify data was written
        @Assert(smallData.size + 4, Int64(transport.getSize())) // +4 for length prefix

        // Verify configuration unchanged
        @Assert(1024, config.getMaxMessageSize())
        @Assert(2048, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithFrameSizeValidation(): Unit {
        // Test configuration with frame size validation
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(1024, 512)

        // Test with frame within limits
        let frameData: Data = Data(1u8, 2u8, 3u8, 4u8)
        protocol.writeBinary(frameData)

        // Verify data was written
        @Assert(frameData.size + 4, Int64(transport.getSize())) // +4 for length prefix

        // Verify configuration unchanged
        @Assert(1024, config.getMaxMessageSize())
        @Assert(512, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithMixedDataTypes(): Unit {
        // Test configuration with mixed data types in protocol
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(1024 * 1024, 2048 * 1024)

        // Write mixed data types
        protocol.writeString("test string")
        protocol.writeInt32(42)
        protocol.writeBool(true)

        let binaryData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        protocol.writeBinary(binaryData)

        // Verify data was written
        @Assert(true, transport.getSize() > 0)

        // Verify configuration unchanged
        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(2048 * 1024, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithTransportStateChanges(): Unit {
        // Test configuration with transport state changes
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(1024 * 1024, 2048 * 1024)

        // Test initial state
        @Assert(true, transport.isOpen())
        @Assert(0, Int64(transport.getSize()))

        // Verify configuration
        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(2048 * 1024, config.getMaxFrameSize())

        // Write some data
        let testData: Data = Data(10u8, 20u8, 30u8)
        protocol.writeBinary(testData)

        // Verify transport state changed
        @Assert(true, transport.isOpen())
        @Assert(testData.size + 4, Int64(transport.getSize())) // +4 for length prefix

        // Verify configuration unchanged
        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(2048 * 1024, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithProtocolReset(): Unit {
        // Test configuration with protocol reset operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(1024 * 1024, 2048 * 1024)

        // Write initial data
        let initialData: Data = Data(1u8, 2u8, 3u8)
        protocol.writeBinary(initialData)

        // Verify initial state
        @Assert(initialData.size + 4, Int64(transport.getSize())) // +4 for length prefix

        // Reset transport
        transport.clear()

        // Verify transport reset
        @Assert(0, Int64(transport.getSize()))

        // Verify configuration unchanged
        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(2048 * 1024, config.getMaxFrameSize())

        // Write new data
        let newData: Data = Data(10u8, 20u8, 30u8, 40u8)
        protocol.writeBinary(newData)

        // Verify new state
        @Assert(newData.size + 4, Int64(transport.getSize())) // +4 for length prefix
    }

    @TestCase
    public func testConfigurationWithLargeProtocolOperations(): Unit {
        // Test configuration with large protocol operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(100 * 1024 * 1024, 200 * 1024 * 1024)

        // Create large data
        let largeData: Data = Data(100_000) {i => UInt8(i % 256)}

        // Write large data
        protocol.writeBinary(largeData)

        // Verify data was written
        @Assert(largeData.size + 4, Int64(transport.getSize())) // +4 for length prefix

        // Verify configuration unchanged
        @Assert(100 * 1024 * 1024, config.getMaxMessageSize())
        @Assert(200 * 1024 * 1024, config.getMaxFrameSize())

        // Read data back
        let readData = protocol.readBinary()

        // Verify data integrity
        @Assert(largeData.size, readData.size)
        for (i in 0..largeData.size) {
            @Assert(largeData[i], readData[i])
        }
    }

    @TestCase
    public func testConfigurationWithMultipleDataWrites(): Unit {
        // Test configuration with multiple data writes
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(1024 * 1024, 2048 * 1024)

        // Write multiple data chunks
        let data1: Data = Data(1u8, 2u8, 3u8)
        let data2: Data = Data(4u8, 5u8, 6u8, 7u8)
        let data3: Data = Data(8u8, 9u8)

        protocol.writeBinary(data1)
        protocol.writeBinary(data2)
        protocol.writeBinary(data3)

        // Verify total data written
        let totalSize = data1.size + data2.size + data3.size + 12 // +12 for 3 length prefixes
        @Assert(totalSize, Int64(transport.getSize()))

        // Verify configuration unchanged
        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(2048 * 1024, config.getMaxFrameSize())
    }

    @TestCase
    public func testConfigurationWithProtocolErrorHandling(): Unit {
        // Test configuration with protocol error handling
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let config = TConfiguration(1024 * 1024, 2048 * 1024)

        // Test that configuration doesn't interfere with error handling
        let testData: Data = Data(1u8, 2u8, 3u8)
        protocol.writeBinary(testData)

        // Verify data was written
        @Assert(testData.size + 4, Int64(transport.getSize())) // +4 for length prefix

        // Verify configuration unchanged
        @Assert(1024 * 1024, config.getMaxMessageSize())
        @Assert(2048 * 1024, config.getMaxFrameSize())

        // Test that configuration can be modified after protocol operations
        config.setMaxMessageSize(2048 * 1024)
        config.setMaxFrameSize(4096 * 1024)

        @Assert(2048 * 1024, config.getMaxMessageSize())
        @Assert(4096 * 1024, config.getMaxFrameSize())
    }
}
