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

/**
 * Tests for TJSONProtocol Base64 functionality
 */
@Test
class TJSONProtocolBase64Test {
    private var transport: TByteArrayTransport
    private var protocol: TJSONProtocol

    init() {
        this.transport = TByteArrayTransport()
        this.protocol = TJSONProtocol(this.transport)
    }

    @TestCase
    public func testWriteAndReadBase64(): Unit {
        // Test basic Base64 write and read
        let originalData: Data = Data(0x41u8, 0x42u8, 0x43u8) // "ABC"

        // Write the data
        this.protocol.writeBinary(originalData)

        // Read it back
        let readData = this.protocol.readBinary()

        // Verify round trip
        @Assert(originalData.size, readData.size)
        for (i in 0..originalData.size) {
            @Assert(originalData[i], readData[i])
        }
    }

    @TestCase
    public func testWriteAndReadEmptyBase64(): Unit {
        // Test empty Base64 data
        let originalData: Data = Data()

        this.protocol.writeBinary(originalData)
        let readData = this.protocol.readBinary()

        @Assert(0, readData.size)
    }

    @TestCase
    public func testWriteAndReadSingleByteBase64(): Unit {
        // Test single byte Base64
        let originalData: Data = Data(0x41u8) // "A"

        this.protocol.writeBinary(originalData)
        let readData = this.protocol.readBinary()

        @Assert(1, readData.size)
        @Assert(0x41u8, readData[0])
    }

    @TestCase
    public func testWriteAndReadTwoByteBase64(): Unit {
        // Test two byte Base64
        let originalData: Data = Data(0x41u8, 0x42u8) // "AB"

        this.protocol.writeBinary(originalData)
        let readData = this.protocol.readBinary()

        @Assert(2, readData.size)
        @Assert(0x41u8, readData[0])
        @Assert(0x42u8, readData[1])
    }

    @TestCase
    public func testWriteAndReadLargeBase64(): Unit {
        // Test larger Base64 data
        let originalData: Data = Data(100) {i => UInt8(i % 256)}

        this.protocol.writeBinary(originalData)
        let readData = this.protocol.readBinary()

        @Assert(originalData.size, readData.size)
        for (i in 0..originalData.size) {
            @Assert(originalData[i], readData[i])
        }
    }

    @TestCase
    public func testWriteAndReadBase64WithPadding(): Unit {
        // Test Base64 with padding (1 byte input -> 2 chars + 2 padding)
        let originalData: Data = Data(0x4Du8) // "M"

        this.protocol.writeBinary(originalData)
        let readData = this.protocol.readBinary()

        @Assert(1, readData.size)
        @Assert(0x4Du8, readData[0])
    }

    @TestCase
    public func testWriteAndReadBase64WithTwoBytePadding(): Unit {
        // Test Base64 with two-byte padding (2 bytes input -> 3 chars + 1 padding)
        let originalData: Data = Data(0x4Du8, 0x61u8) // "Ma"

        this.protocol.writeBinary(originalData)
        let readData = this.protocol.readBinary()

        @Assert(2, readData.size)
        @Assert(0x4Du8, readData[0])
        @Assert(0x61u8, readData[1])
    }
}
