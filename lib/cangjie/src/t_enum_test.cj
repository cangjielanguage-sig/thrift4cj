package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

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
        let enum1 = TestEnum.TEST_ONE
        let enum2 = TestEnum.TEST_ONE
        let enum3 = TestEnum.TEST_TWO
        @Assert(enum1.hashCode(), enum2.hashCode())
        @Assert(enum1.hashCode() != enum3.hashCode(), true)
    }

    @TestCase
    func testWrite(): Unit {
        let testEnum = TestEnum.TEST_ONE
        this.transport.clear()
        testEnum.write(this.protocol)
        let readValue = this.protocol.readInt32()
        @Assert(1, readValue)
    }

    @TestCase
    func testWriteAndReadRoundtrip(): Unit {
        let testEnum = TestEnum.TEST_TWO
        this.transport.clear()
        testEnum.write(this.protocol)
        let readValue = this.protocol.readInt32()
        @Assert(2, readValue)
    }

    @TestCase
    func testMultipleEnumValues(): Unit {
        let enum1 = TestEnum.TEST_ONE
        let enum2 = TestEnum.TEST_TWO
        let enum3 = TestEnum.TEST_THREE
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
        let enum1 = TestEnum.TEST_ONE
        let enum2 = TestEnum.TEST_ONE
        let enum3 = TestEnum.TEST_ONE
        @Assert(enum1.hashCode(), enum2.hashCode())
        @Assert(enum2.hashCode(), enum3.hashCode())
        @Assert(enum1.hashCode(), enum3.hashCode())
    }

    @TestCase
    func testDifferentValues(): Unit {
        let enum1 = TestEnum.TEST_ONE
        let enum2 = TestEnum.TEST_TWO
        let enum3 = TestEnum.TEST_THREE
        @Assert(enum1.hashCode() != enum2.hashCode(), true)
        @Assert(enum2.hashCode() != enum3.hashCode(), true)
        @Assert(enum1.hashCode() != enum3.hashCode(), true)
    }

    @TestCase
    func testLargeTransportOperations(): Unit {
        let largeCount = 1000
        this.transport.clear()
        for (i in 0..largeCount) {
            let enumValue = TestEnum.TEST_ONE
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
        let testEnum = TestEnum.TEST_THREE
        this.transport.clear()
        testEnum.write(this.protocol)
        @Assert(true, this.transport.getSize() > 0)
        let readValue = this.protocol.readInt32()
        @Assert(3, readValue)
        @Assert(false, this.transport.hasMoreData())
    }

    @TestCase
    func testTransportOperations(): Unit {
        let enum1 = TestEnum.TEST_THREE
        let enum2 = TestEnum.TEST_ONE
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
        let testEnum = TestEnum.TEST_THREE
        this.transport.clear()
        testEnum.write(this.protocol)
        @Assert(TType.I32, TestEnum.thriftType())
        @Assert(true, testEnum.hashCode() != 0)
    }

    @TestCase
    func testEnumWithHashable(): Unit {
        let testEnum = TestEnum.TEST_THREE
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
        let originalEnum = TestEnum.TEST_ONE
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
    TEST_ONE | TEST_TWO | TEST_THREE

    public override prop rawValue: Int32 {
        get() {
            match (this) {
                case TEST_ONE => 1
                case TEST_TWO => 2
                case TEST_THREE => 3
            }
        }
    }

    public static func thriftType(): TType {
        TType.I32
    }

    public override func hashCode(): Int64 {
        this.rawValue.hashCode()
    }

    public override func write(proto: TProtocol): Unit {
        proto.writeInt32(this.rawValue)
    }

    public static func read(proto: TProtocol): TestEnum {
        let value = proto.readInt32()
        match (value) {
            case 1 => TEST_ONE
            case 2 => TEST_TWO
            case 3 => TEST_THREE
            case _ => throw TProtocolException("Invalid value for TestEnum: ${value}")
        }
    }
}
