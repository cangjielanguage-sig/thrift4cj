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
        let enum1 = TestEnum(42)
        let enum2 = TestEnum(42)
        let enum3 = TestEnum(100)
        @Assert(enum1.hashCode(), enum2.hashCode())
        @Assert(enum1.hashCode() != enum3.hashCode(), true)
    }

    @TestCase
    func testWrite(): Unit {
        let testEnum = TestEnum(123)
        this.transport.clear()
        testEnum.write(this.protocol)
        let readValue = this.protocol.readInt32()
        @Assert(123, readValue)
    }

    @TestCase
    func testWriteAndReadRoundtrip(): Unit {
        let testEnum = TestEnum(456)
        this.transport.clear()
        testEnum.write(this.protocol)
        let readValue = this.protocol.readInt32()
        @Assert(456, readValue)
    }

    @TestCase
    func testMultipleEnumValues(): Unit {
        let enum1 = TestEnum(1)
        let enum2 = TestEnum(2)
        let enum3 = TestEnum(3)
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
    func testZeroValue(): Unit {
        let zeroEnum = TestEnum(0)
        this.transport.clear()
        zeroEnum.write(this.protocol)
        let readValue = this.protocol.readInt32()
        @Assert(0, readValue)
    }

    @TestCase
    func testNegativeValue(): Unit {
        let negativeEnum = TestEnum(-42)
        this.transport.clear()
        negativeEnum.write(this.protocol)
        let readValue = this.protocol.readInt32()
        @Assert(-42, readValue)
    }

    @TestCase
    func testLargeValue(): Unit {
        let largeEnum = TestEnum(Int32.Max)
        this.transport.clear()
        largeEnum.write(this.protocol)
        let readValue = this.protocol.readInt32()
        @Assert(Int32.Max, readValue)
    }

    @TestCase
    func testSmallValue(): Unit {
        let smallEnum = TestEnum(Int32.Min)
        this.transport.clear()
        smallEnum.write(this.protocol)
        let readValue = this.protocol.readInt32()
        @Assert(Int32.Min, readValue)
    }

    @TestCase
    func testBoundaryValues(): Unit {
        let boundaryValues: Array<Int32> = [0, 1, -1, Int32.Max, Int32.Min]
        this.transport.clear()
        for (value in boundaryValues) {
            let enumValue = TestEnum(value)
            enumValue.write(this.protocol)
        }
        for (expectedValue in boundaryValues) {
            let readValue = this.protocol.readInt32()
            @Assert(expectedValue, readValue)
        }
    }

    @TestCase
    func testPowerOfTwoValues(): Unit {
        let powerOfTwoValues: Array<Int32> = [1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384,
            32768, 65536, 131072, 262144, 524288, 1048576, 2097152, 4194304, 8388608, 16777216, 33554432, 67108864,
            134217728, 268435456, 536870912, 1073741824]
        this.transport.clear()
        for (value in powerOfTwoValues) {
            let enumValue = TestEnum(value)
            enumValue.write(this.protocol)
        }
        for (expectedValue in powerOfTwoValues) {
            let readValue = this.protocol.readInt32()
            @Assert(expectedValue, readValue)
        }
    }

    @TestCase
    func testPrimeValues(): Unit {
        let primeValues: Array<Int32> = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73,
            79, 83, 89, 97, 101, 103, 107, 109, 113, 127, 131, 137, 139, 149, 151, 157, 163, 167, 173, 179, 181, 191,
            193, 197, 199, 211, 223, 227, 229, 233, 239, 241, 251, 257, 263, 269, 271, 277, 281, 283, 293, 307, 311, 313,
            317, 331, 337, 347, 349, 353, 359, 367, 373, 379, 383, 389, 397, 401, 409, 419, 421, 431, 433, 439, 443, 449,
            457, 461, 463, 467, 479, 487, 491, 499, 503, 509, 521, 523, 541, 547, 557, 563, 569, 571, 577, 587, 593, 599,
            601, 607, 613, 617, 619, 631, 641, 643, 647, 653, 659, 661, 673, 677, 683, 691, 701, 709, 719, 727, 733, 739,
            743, 751, 757, 761, 769, 773, 787, 797, 809, 811, 821, 823, 827, 829, 839, 853, 857, 859, 863, 877, 881, 883,
            887, 907, 911, 919, 929, 937, 941, 947, 953, 967, 971, 977, 983, 991, 997]
        this.transport.clear()
        for (value in primeValues) {
            let enumValue = TestEnum(value)
            enumValue.write(this.protocol)
        }
        for (expectedValue in primeValues) {
            let readValue = this.protocol.readInt32()
            @Assert(expectedValue, readValue)
        }
    }

    @TestCase
    func testMixedValues(): Unit {
        let mixedValues: Array<Int32> = [0, 1, -1, 42, -42, 100, -100, 1000, -1000, 9999, -9999]
        this.transport.clear()
        for (value in mixedValues) {
            let enumValue = TestEnum(value)
            enumValue.write(this.protocol)
        }
        for (expectedValue in mixedValues) {
            let readValue = this.protocol.readInt32()
            @Assert(expectedValue, readValue)
        }
    }

    @TestCase
    func testEqualValues(): Unit {
        let enum1 = TestEnum(42)
        let enum2 = TestEnum(42)
        let enum3 = TestEnum(42)
        @Assert(enum1.hashCode(), enum2.hashCode())
        @Assert(enum2.hashCode(), enum3.hashCode())
        @Assert(enum1.hashCode(), enum3.hashCode())
    }

    @TestCase
    func testDifferentValues(): Unit {
        let enum1 = TestEnum(1)
        let enum2 = TestEnum(2)
        let enum3 = TestEnum(3)
        @Assert(enum1.hashCode() != enum2.hashCode(), true)
        @Assert(enum2.hashCode() != enum3.hashCode(), true)
        @Assert(enum1.hashCode() != enum3.hashCode(), true)
    }

    @TestCase
    func testHashCodeConsistency(): Unit {
        let enum1 = TestEnum(12345)
        let hash1 = enum1.hashCode()
        let hash2 = enum1.hashCode()
        let hash3 = enum1.hashCode()
        @Assert(hash1, hash2)
        @Assert(hash2, hash3)
        @Assert(hash1, hash3)
    }

    @TestCase
    func testLargeTransportOperations(): Unit {
        let largeCount = 1000
        this.transport.clear()
        for (i in 0..largeCount) {
            let enumValue = TestEnum(Int32(i))
            enumValue.write(this.protocol)
        }
        @Assert(true, this.transport.getSize() > 0)
        for (i in 0..largeCount) {
            let readValue = this.protocol.readInt32()
            @Assert(Int32(i), readValue)
        }
    }

    @TestCase
    func testProtocolStateConsistency(): Unit {
        let testEnum = TestEnum(999)
        this.transport.clear()
        testEnum.write(this.protocol)
        @Assert(true, this.transport.getSize() > 0)
        let readValue = this.protocol.readInt32()
        @Assert(999, readValue)
        @Assert(false, this.transport.hasMoreData())
    }

    @TestCase
    func testTransportOperations(): Unit {
        let enum1 = TestEnum(111)
        let enum2 = TestEnum(222)
        this.transport.clear()
        enum1.write(this.protocol)
        @Assert(true, this.transport.getSize() > 0)
        enum2.write(this.protocol)
        @Assert(true, this.transport.getSize() > 0)
        let read1 = this.protocol.readInt32()
        let read2 = this.protocol.readInt32()
        @Assert(111, read1)
        @Assert(222, read2)
    }

    @TestCase
    func testEnumWithTSerializable(): Unit {
        let testEnum = TestEnum(777)
        this.transport.clear()
        testEnum.write(this.protocol)
        @Assert(TType.I32, TestEnum.thriftType())
        @Assert(true, testEnum.hashCode() != 0)
    }

    @TestCase
    func testEnumWithHashable(): Unit {
        let testEnum = TestEnum(888)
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
        this.protocol.writeInt32(42)
        let readEnum = TestEnum.read(this.protocol)
        @Assert(42, readEnum.rawValue)
    }

    @TestCase
    func testStaticReadMethodZero(): Unit {
        // Test reading zero value
        this.transport.clear()
        this.protocol.writeInt32(0)
        let readEnum = TestEnum.read(this.protocol)
        @Assert(0, readEnum.rawValue)
    }

    @TestCase
    func testStaticReadMethodNegative(): Unit {
        // Test reading negative value
        this.transport.clear()
        this.protocol.writeInt32(-123)
        let readEnum = TestEnum.read(this.protocol)
        @Assert(-123, readEnum.rawValue)
    }

    @TestCase
    func testStaticReadMethodLargeValue(): Unit {
        // Test reading large value
        this.transport.clear()
        this.protocol.writeInt32(Int32.Max)
        let readEnum = TestEnum.read(this.protocol)
        @Assert(Int32.Max, readEnum.rawValue)
    }

    @TestCase
    func testStaticReadMethodSmallValue(): Unit {
        // Test reading small value
        this.transport.clear()
        this.protocol.writeInt32(Int32.Min)
        let readEnum = TestEnum.read(this.protocol)
        @Assert(Int32.Min, readEnum.rawValue)
    }

    @TestCase
    func testStaticReadMethodMultipleValues(): Unit {
        // Test reading multiple values sequentially
        this.transport.clear()
        this.protocol.writeInt32(10)
        this.protocol.writeInt32(20)
        this.protocol.writeInt32(30)

        let readEnum1 = TestEnum.read(this.protocol)
        let readEnum2 = TestEnum.read(this.protocol)
        let readEnum3 = TestEnum.read(this.protocol)

        @Assert(10, readEnum1.rawValue)
        @Assert(20, readEnum2.rawValue)
        @Assert(30, readEnum3.rawValue)
    }

    @TestCase
    func testStaticReadMethodRoundtrip(): Unit {
        // Test complete write -> read roundtrip using static methods
        this.transport.clear()
        let originalEnum = TestEnum(999)
        originalEnum.write(this.protocol)

        let readEnum = TestEnum.read(this.protocol)
        @Assert(originalEnum.rawValue, readEnum.rawValue)
        @Assert(999, readEnum.rawValue)
    }

    @TestCase
    func testStaticReadMethodBoundaryValues(): Unit {
        // Test reading boundary values
        let boundaryValues: Array<Int32> = [0, 1, -1, Int32.Max, Int32.Min]
        this.transport.clear()

        // Write all boundary values
        for (value in boundaryValues) {
            this.protocol.writeInt32(value)
        }

        // Read all boundary values using static read method
        for (expectedValue in boundaryValues) {
            let readEnum = TestEnum.read(this.protocol)
            @Assert(expectedValue, readEnum.rawValue)
        }
    }

    @TestCase
    func testStaticReadMethodPowerOfTwo(): Unit {
        // Test reading power of two values
        let powerOfTwoValues: Array<Int32> = [1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024]
        this.transport.clear()

        // Write all power of two values
        for (value in powerOfTwoValues) {
            this.protocol.writeInt32(value)
        }

        // Read all power of two values using static read method
        for (expectedValue in powerOfTwoValues) {
            let readEnum = TestEnum.read(this.protocol)
            @Assert(expectedValue, readEnum.rawValue)
        }
    }

    @TestCase
    func testStaticReadMethodPrimeNumbers(): Unit {
        // Test reading prime number values
        let primeValues: Array<Int32> = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47]
        this.transport.clear()

        // Write all prime values
        for (value in primeValues) {
            this.protocol.writeInt32(value)
        }

        // Read all prime values using static read method
        for (expectedValue in primeValues) {
            let readEnum = TestEnum.read(this.protocol)
            @Assert(expectedValue, readEnum.rawValue)
        }
    }

    @TestCase
    func testStaticReadMethodMixedValues(): Unit {
        // Test reading mixed positive, negative, and zero values
        let mixedValues: Array<Int32> = [0, 1, -1, 42, -42, 100, -100, 1000, -1000, 9999, -9999]
        this.transport.clear()

        // Write all mixed values
        for (value in mixedValues) {
            this.protocol.writeInt32(value)
        }

        // Read all mixed values using static read method
        for (expectedValue in mixedValues) {
            let readEnum = TestEnum.read(this.protocol)
            @Assert(expectedValue, readEnum.rawValue)
        }
    }

    @TestCase
    func testStaticReadMethodLargeCount(): Unit {
        // Test reading a large number of values
        let largeCount = 100
        this.transport.clear()

        // Write many values
        for (i in 0..largeCount) {
            this.protocol.writeInt32(Int32(i))
        }

        // Read all values using static read method
        for (i in 0..largeCount) {
            let readEnum = TestEnum.read(this.protocol)
            @Assert(Int32(i), readEnum.rawValue)
        }
    }

    @TestCase
    func testStaticReadMethodReturnType(): Unit {
        // Test that the static read method returns the correct type
        this.transport.clear()
        this.protocol.writeInt32(123)

        let readEnum = TestEnum.read(this.protocol)

        // Verify it's a TEnum (can be assigned to TEnum variable)
        let enumVar: TEnum<TestEnum> = readEnum
        @Assert(123, enumVar.rawValue)

        // Verify it has the correct methods
        @Assert(TType.I32, TestEnum.thriftType())
        @Assert(true, enumVar.hashCode() != 0)
    }
}

/**
 * Test implementation of TEnum interface
 */
class TestEnum <: TEnum<TestEnum> {
    private var value: Int32

    init(value: Int32) {
        this.value = value
    }

    public override prop rawValue: Int32 {
        get() {
            this.value
        }
    }

    public static func thriftType(): TType {
        TType.I32
    }

    public override func hashCode(): Int64 {
        this.value.hashCode()
    }

    public override func write(proto: TProtocol): Unit {
        proto.writeInt32(this.value)
    }

    public static func read(proto: TProtocol): TEnum<TestEnum> {
        let value = proto.readInt32()
        TestEnum(value)
    }
}
