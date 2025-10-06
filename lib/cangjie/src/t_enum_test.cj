package thrift4cj

import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.failExpect
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.ExpectThrows

/**
 * Test class for TEnum interface
 */
@Test
class TEnumTest {
    private var transport: TByteArrayTransport
    private var protocol: TBinaryProtocol

    init() {
        this.transport = TByteArrayTransport()
        this.protocol = TBinaryProtocol(this.transport)
    }

    @TestCase
    func testThriftType(): Unit {
        @Assert(TType.I32, TestEnum.thriftType())
    }

    @TestCase
    func testHashCode(): Unit {
        let enum1 = TestEnum.TestOne
        let enum2 = TestEnum.TestOne
        let enum3 = TestEnum.TestTwo
        @Assert(enum1.hashCode(), enum2.hashCode())
        @Assert(enum1.hashCode() != enum3.hashCode(), true)
    }

    @TestCase
    func testWrite(): Unit {
        let testEnum = TestEnum.TestOne
        this.transport.clear()
        testEnum.write(this.protocol)
        let readValue = this.protocol.readInt32()
        @Assert(1, readValue)
    }

    @TestCase
    func testWriteAndReadRoundtrip(): Unit {
        let testEnum = TestEnum.TestTwo
        this.transport.clear()
        testEnum.write(this.protocol)
        let readValue = this.protocol.readInt32()
        @Assert(2, readValue)
    }

    @TestCase
    func testMultipleEnumValues(): Unit {
        let enum1 = TestEnum.TestOne
        let enum2 = TestEnum.TestTwo
        let enum3 = TestEnum.TestThree
        this.transport.clear()
        enum1.write(this.protocol)
        enum2.write(this.protocol)
        enum3.write(this.protocol)
        let read1 = this.protocol.readInt32()
        let read2 = this.protocol.readInt32()
        let read3 = this.protocol.readInt32()
        @Assert(1, read1)
        @Assert(2, read2)
        @Assert(3, read3)
    }

    @TestCase
    func testEqualValues(): Unit {
        let enum1 = TestEnum.TestOne
        let enum2 = TestEnum.TestOne
        let enum3 = TestEnum.TestOne
        @Assert(enum1.hashCode(), enum2.hashCode())
        @Assert(enum2.hashCode(), enum3.hashCode())
        @Assert(enum1.hashCode(), enum3.hashCode())
    }

    @TestCase
    func testDifferentValues(): Unit {
        let enum1 = TestEnum.TestOne
        let enum2 = TestEnum.TestTwo
        let enum3 = TestEnum.TestThree
        @Assert(enum1.hashCode() != enum2.hashCode(), true)
        @Assert(enum2.hashCode() != enum3.hashCode(), true)
        @Assert(enum1.hashCode() != enum3.hashCode(), true)
    }

    @TestCase
    func testLargeTransportOperations(): Unit {
        let largeCount = 1000
        this.transport.clear()
        for (i in 0..largeCount) {
            let enumValue = TestEnum.TestOne
            enumValue.write(this.protocol)
        }
        @Assert(true, this.transport.getSize() > 0)
        for (i in 0..largeCount) {
            let readValue = this.protocol.readInt32()
            @Assert(1, readValue)
        }
    }

    @TestCase
    func testProtocolStateConsistency(): Unit {
        let testEnum = TestEnum.TestThree
        this.transport.clear()
        testEnum.write(this.protocol)
        @Assert(true, this.transport.getSize() > 0)
        let readValue = this.protocol.readInt32()
        @Assert(3, readValue)
        @Assert(false, this.transport.hasMoreData())
    }

    @TestCase
    func testTransportOperations(): Unit {
        let enum1 = TestEnum.TestThree
        let enum2 = TestEnum.TestOne
        this.transport.clear()
        enum1.write(this.protocol)
        @Assert(true, this.transport.getSize() > 0)
        enum2.write(this.protocol)
        @Assert(true, this.transport.getSize() > 0)
        let read1 = this.protocol.readInt32()
        let read2 = this.protocol.readInt32()
        @Assert(3, read1)
        @Assert(1, read2)
    }

    @TestCase
    func testEnumWithTSerializable(): Unit {
        let testEnum = TestEnum.TestThree
        this.transport.clear()
        testEnum.write(this.protocol)
        @Assert(TType.I32, TestEnum.thriftType())
        @Assert(true, testEnum.hashCode() != 0)
    }

    @TestCase
    func testEnumWithHashable(): Unit {
        let testEnum = TestEnum.TestThree
        this.transport.clear()
        let hash1 = testEnum.hashCode()
        let hash2 = testEnum.hashCode()
        @Assert(hash1, hash2)
        @Assert(true, hash1 != 0)
    }

    @TestCase
    func testStaticReadMethod(): Unit {
        // Test reading a simple value
        this.transport.clear()
        this.protocol.writeInt32(1)
        let readEnum = TestEnum.read(this.protocol)
        @Assert(1, readEnum.rawValue)
    }

    @TestCase
    func testStaticReadMethodInvalidValue(): Unit {
        // Test reading small value
        this.transport.clear()
        this.protocol.writeInt32(Int32.Min)

        let exception = @ExpectThrows[TProtocolException]({ TestEnum.read(this.protocol) })
        @Assert(exception.getOrThrow().message.contains(Int32.Min.toString()), true)
    }

    @TestCase
    func testStaticReadMethodRoundtrip(): Unit {
        // Test complete write -> read roundtrip using static methods
        this.transport.clear()
        let originalEnum = TestEnum.TestOne
        originalEnum.write(this.protocol)

        let readEnum = TestEnum.read(this.protocol)
        @Assert(originalEnum.rawValue, readEnum.rawValue)
        @Assert(1, readEnum.rawValue)
    }
}

/**
 * Test implementation of TEnum interface
 */
enum TestEnum <: TEnum<TestEnum> {
    TestOne | TestTwo | TestThree

    public override prop rawValue: Int32 {
        get() {
            match (this) {
                case TestOne => 1
                case TestTwo => 2
                case TestThree => 3
            }
        }
    }

    public static func findByValue(value: Int32): ?TestEnum {
        match (value) {
            case 1 => Some(TestOne)
            case 2 => Some(TestTwo)
            case 3 => Some(TestThree)
            case _ => None
        }
    }

    // toString method for debugging
    public func toString(): String {
        match (this) {
            case TestOne => "TEST_ONE"
            case TestTwo => "TEST_TWO"
            case TestThree => "TEST_THREE"
        }
    }
}
