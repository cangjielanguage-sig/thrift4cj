package thrift4cj

import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class ReusableDataTest {
    @TestCase
    public func testDataTypeDefinition(): Unit {
        // Test that Data is properly defined as Array<Byte>
        let data: ReusableData = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)
        @Assert(5, data.size)
        @Assert(1u8, data[0])
        @Assert(5u8, data[4])
    }

    @TestCase
    public func testThriftType(): Unit {
        // Test that Data has correct Thrift type
        let thriftType = ReusableData.thriftType()
        @Assert(TType.STRING, thriftType)
    }

    @TestCase
    public func testBasicWriteAndRead(): Unit {
        // Test basic write and read functionality
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(10u8, 20u8, 30u8, 40u8, 50u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(originalReusableData.size, readReusableData.size)
        for (i in 0..originalReusableData.size) {
            @Assert(originalReusableData[i], readReusableData[i])
        }
    }

    @TestCase
    public func testEmptyReusableData(): Unit {
        // Test empty Data array
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData()
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(0, readReusableData.size)
        @Assert(originalReusableData.size, readReusableData.size)
    }

    @TestCase
    public func testSingleByteReusableData(): Unit {
        // Test Data with single byte
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(255u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(1, readReusableData.size)
        @Assert(255u8, readReusableData[0])
    }

    @TestCase
    public func testLargeReusableData(): Unit {
        // Test Data with large array
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(1000) {i => UInt8(i % 256)}
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(1000, readReusableData.size)
        for (i in 0..1000) {
            @Assert(UInt8(i % 256), readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithSpecialBytes(): Unit {
        // Test Data with special byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(0u8, 255u8, 128u8, 1u8, 254u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(5, readReusableData.size)
        @Assert(0u8, readReusableData[0])
        @Assert(255u8, readReusableData[1])
        @Assert(128u8, readReusableData[2])
        @Assert(1u8, readReusableData[3])
        @Assert(254u8, readReusableData[4])
    }

    @TestCase
    public func testDataWithZeroBytes(): Unit {
        // Test Data with many zero bytes
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(100, repeat: 0u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(100, readReusableData.size)
        for (i in 0..100) {
            @Assert(0u8, readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithMaxBytes(): Unit {
        // Test Data with maximum byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(50, repeat: 255u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(50, readReusableData.size)
        for (i in 0..50) {
            @Assert(255u8, readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithPattern(): Unit {
        // Test Data with repeating pattern
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let pattern: ReusableData = ReusableData(1u8, 2u8, 3u8, 4u8)
        let originalReusableData: ReusableData = ReusableData(200) {i => pattern[i % 4]}
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(200, readReusableData.size)
        for (i in 0..200) {
            @Assert(pattern[i % 4], readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithRandomBytes(): Unit {
        // Test Data with random-like byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(73u8, 142u8, 29u8, 198u8, 55u8, 164u8, 91u8, 233u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(8, readReusableData.size)
        for (i in 0..8) {
            @Assert(originalReusableData[i], readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithBoundaryValues(): Unit {
        // Test Data with boundary byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(0u8, 1u8, 127u8, 128u8, 254u8, 255u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(6, readReusableData.size)
        @Assert(0u8, readReusableData[0])
        @Assert(1u8, readReusableData[1])
        @Assert(127u8, readReusableData[2])
        @Assert(128u8, readReusableData[3])
        @Assert(254u8, readReusableData[4])
        @Assert(255u8, readReusableData[5])
    }

    @TestCase
    public func testMultipleDataWriteAndRead(): Unit {
        // Test multiple Data arrays in sequence
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let dataArrays: Array<Data> = [
            ReusableData(1u8, 2u8, 3u8),
            ReusableData(10u8, 20u8, 30u8, 40u8),
            ReusableData(100u8, 200u8),
            ReusableData(255u8)
        ]

        // Write all arrays
        for (data in dataArrays) {
            data.write(protocol)
        }

        // Read all arrays
        for (originalReusableData in dataArrays) {
            let readReusableData = ReusableData.read(protocol)
            @Assert(originalReusableData.size, readReusableData.size)
            for (i in 0..originalReusableData.size) {
                @Assert(originalReusableData[i], readReusableData[i])
            }
        }
    }

    @TestCase
    public func testDataWithMixedValues(): Unit {
        // Test Data with mixed byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(0u8, 255u8, 1u8, 254u8, 128u8, 127u8, 64u8, 192u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(8, readReusableData.size)
        for (i in 0..8) {
            @Assert(originalReusableData[i], readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithSequentialValues(): Unit {
        // Test Data with sequential byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(256) {i => UInt8(i)}
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(256, readReusableData.size)
        for (i in 0..256) {
            @Assert(UInt8(i), readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithReverseSequentialValues(): Unit {
        // Test Data with reverse sequential byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(100) {i => UInt8(255 - i)}
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(100, readReusableData.size)
        for (i in 0..100) {
            @Assert(UInt8(255 - i),  readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithAlternatingValues(): Unit {
        // Test Data with alternating byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(200) {
            i => if (i % 2 == 0) {
                0u8
            } else {
                255u8
            }
        }
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(200, readReusableData.size)
        for (i in 0..200) {
            let expected = if (i % 2 == 0) {
                0u8
            } else {
                255u8
            }
            @Assert(expected, readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithPowerOfTwoValues(): Unit {
        // Test Data with power of two byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(1u8, 2u8, 4u8, 8u8, 16u8, 32u8, 64u8, 128u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(8, readReusableData.size)
        for (i in 0..8) {
            @Assert(originalReusableData[i], readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithPrimeValues(): Unit {
        // Test Data with prime number byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(2u8, 3u8, 5u8, 7u8, 11u8, 13u8, 17u8, 19u8, 23u8, 29u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(10, readReusableData.size)
        for (i in 0..10) {
            @Assert(originalReusableData[i], readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithFibonacciValues(): Unit {
        // Test Data with Fibonacci sequence byte values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(1u8, 1u8, 2u8, 3u8, 5u8, 8u8, 13u8, 21u8, 34u8, 55u8, 89u8,
            144u8, 233u8)
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(13, readReusableData.size)
        for (i in 0..13) {
            @Assert(originalReusableData[i], readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithRepeatingPattern(): Unit {
        // Test Data with repeating pattern
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let pattern: ReusableData = ReusableData(0u8, 255u8, 128u8, 64u8, 192u8)
        let originalReusableData: ReusableData = ReusableData(500) {i => pattern[i % 5]}
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(500, readReusableData.size)
        for (i in 0..500) {
            @Assert(pattern[i % 5], readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithRandomDistribution(): Unit {
        // Test Data with pseudo-random distribution
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalReusableData: ReusableData = ReusableData(1000) {i => UInt8((i * 7 + 13) % 256)}
        originalReusableData.write(protocol)

        let readReusableData = ReusableData.read(protocol)
        @Assert(1000, readReusableData.size)
        for (i in 0..1000) {
            @Assert(UInt8((i * 7 + 13) % 256), readReusableData[i])
        }
    }

    @TestCase
    public func testDataConsistency(): Unit {
        // Test that Data serialization is consistent
        let transport1 = TByteArrayTransport()
        let protocol1 = TBinaryProtocol(transport1)

        let transport2 = TByteArrayTransport()
        let protocol2 = TBinaryProtocol(transport2)

        let data: ReusableData = ReusableData(42u8, 73u8, 128u8, 255u8, 0u8, 1u8)

        // Write to both protocols
        data.write(protocol1)
        data.write(protocol2)

        // Compare the serialized data
        let data1 = transport1.getBuffer()
        let data2 = transport2.getBuffer()

        @Assert(data1.size, data2.size)

        // Verify the data is identical
        for (i in 0..data1.size) {
            @Assert(data1[i], data2[i])
        }
    }

    @TestCase
    public func testDataWithTransportOperations(): Unit {
        // Test Data with various transport operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let testReusableData: ReusableData = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)

        // Test transport state before operations
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())

        // Write data
        testReusableData.write(protocol)

        // Test transport state after write
        @Assert(true, transport.isOpen())
        @Assert(testReusableData.size + 4, Int64(transport.getSize())) // +4 for length prefix

        // Read data back
        let readReusableData = ReusableData.read(protocol)

        // Verify data integrity
        @Assert(testReusableData.size, readReusableData.size)
        for (i in 0..testReusableData.size) {
            @Assert(testReusableData[i], readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithProtocolMethods(): Unit {
        // Test Data with protocol method calls
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let data: ReusableData = ReusableData(100u8, 200u8, 150u8, 250u8)

        // Test writeBinary method directly
        protocol.writeBinary(data)

        // Test readBinary method directly
        let readReusableData = protocol.readBinary()

        // Verify data integrity
        @Assert(data.size, readReusableData.size)
        for (i in 0..data.size) {
            @Assert(data[i], readReusableData[i])
        }
    }

    @TestCase
    public func testDataWithLargeTransport(): Unit {
        // Test Data with large transport operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let largeReusableData = ReusableData(10000) {i => UInt8(i % 256)}

        // Write large data
        largeReusableData.write(protocol)

        // Read large data
        let readReusableData = ReusableData.read(protocol)

        // Verify data integrity
        @Assert(10000, readReusableData.size)
        for (i in 0..10000) {
            @Assert(UInt8(i % 256), readReusableData[i])
        }

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(10004, transport.getSize()) // +4 for length prefix
    }

    @TestCase
    public func testDataWithMixedProtocolOperations(): Unit {
        // Test Data with mixed protocol operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let data1: ReusableData = ReusableData(1u8, 2u8, 3u8)
        let data2: ReusableData = ReusableData(10u8, 20u8, 30u8, 40u8)

        // Write mixed data types
        protocol.writeString("test")
        data1.write(protocol)
        protocol.writeInt32(42)
        data2.write(protocol)
        protocol.writeBool(true)

        // Read back in order
        let readString = protocol.readString()
        let readData1 = ReusableData.read(protocol)
        let readInt = protocol.readInt32()
        let readData2 = ReusableData.read(protocol)
        let readBool = protocol.readBool()

        // Verify all data
        @Assert("test", readString)
        @Assert(data1.size, readData1.size)
        for (i in 0..data1.size) {
            @Assert(data1[i], readData1[i])
        }
        @Assert(42, readInt)
        @Assert(data2.size, readData2.size)
        for (i in 0..data2.size) {
            @Assert(data2[i], readData2[i])
        }
        @Assert(true, readBool)
    }

    @TestCase
    public func testEqality(): Unit {
        var data1 = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)
        var data2 = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)
        @Assert(data1, data2)

        data1 = ReusableData(1u8, 2u8, 3u8, 9u8, 5u8)
        data2 = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)
        @Assert(true, data1 != data2)

        data1 = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)
        data2 = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8, 6u8)
        @Assert(true, data1 != data2)

        let data3 = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        @Assert(true, data1 != data3)
    }

    @TestCase
    public func testRange(): Unit {
        var data = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)
        let rangedData = data[1..3]

        @Assert(rangedData, ReusableData(data.toArray()[1..3]))
    }

    @TestCase
    public func testConcat1(): Unit {
        var data1 = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)
        var data2 = ReusableData(6u8, 7u8)
        var data3 = data1.concat(data2)

        @Assert(data3, ReusableData(data1.toArray().concat(data2.toArray())))
    }

    @TestCase
    public func testConcat2(): Unit {
        var data1 = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)
        var dataArray2 = [6u8, 7u8]
        var data3 = data1.concat(dataArray2)

        @Assert(data3, ReusableData(data1.toArray().concat(dataArray2)))
    }

    @TestCase
    public func testSlice(): Unit {
        var data1 = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)
        var data2 = data1.slice(1, 2)

        @Assert(data2, ReusableData(data1.toArray().slice(1, 2)))
    }

    @TestCase
    public func testClone(): Unit {
        var data1 = ReusableData(1u8, 2u8, 3u8, 4u8, 5u8)
        var data2 = data1.clone()

        @Assert(data2, ReusableData(data1.toArray()))
    }
}
