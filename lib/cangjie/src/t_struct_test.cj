package thrift4cj

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

// Test implementation of TStruct
class TestStruct <: TStruct<TestStruct> {
    public var stringField: String
    public var intField: Int32
    public var boolField: Bool
    public var doubleField: Float64

    public init() {
        this.stringField = ""
        this.intField = 0
        this.boolField = false
        this.doubleField = 0.0
    }

    public init(stringField: String, intField: Int32, boolField: Bool, doubleField: Float64) {
        this.stringField = stringField
        this.intField = intField
        this.boolField = boolField
        this.doubleField = doubleField
    }

    public init(other: TestStruct) {
        this.stringField = other.stringField
        this.intField = other.intField
        this.boolField = other.boolField
        this.doubleField = other.doubleField
    }

    public func deepCopy(): TestStruct {
        TestStruct(this)
    }

    public static func read(protocol: TProtocol): TestStruct { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        var stringField: ?String = None
        var intField: ?Int32 = None
        var boolField: ?Bool = None
        var doubleField: ?Float64 = None

        protocol.readStructBegin()
        while (true) {
            let field = protocol.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }

            match (field.id) {
                case 1 =>
                    if (field.fieldType == TType.STRING) {
                        stringField = protocol.readString()
                    } else {
                        TProtocolUtil.skip(protocol, field.fieldType)
                    }
                case 2 =>
                    if (field.fieldType == TType.I32) {
                        intField = protocol.readInt32()
                    } else {
                        TProtocolUtil.skip(protocol, field.fieldType)
                    }
                case 3 =>
                    if (field.fieldType == TType.BOOL) {
                        boolField = protocol.readBool()
                    } else {
                        TProtocolUtil.skip(protocol, field.fieldType)
                    }
                case 4 =>
                    if (field.fieldType == TType.DOUBLE) {
                        doubleField = protocol.readFloat64()
                    } else {
                        TProtocolUtil.skip(protocol, field.fieldType)
                    }
                case _ => TProtocolUtil.skip(protocol, field.fieldType)
            }
            protocol.readFieldEnd()
        }
        protocol.readStructEnd()

        TestStruct(
            stringField ?? String.empty,
            intField ?? 0,
            boolField ?? false,
            doubleField ?? 0.0
        )
    }

    public func write(protocol: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        protocol.writeStructBegin("TestStruct")
        protocol.writeFieldString(1, "stringField", stringField)
        protocol.writeFieldInt32(2, "intField", intField)
        protocol.writeFieldBool(3, "boolField", boolField)
        protocol.writeFieldFloat64(4, "doubleField", doubleField)
        protocol.writeFieldStop()
        protocol.writeStructEnd()
    }

    /**
     * @throws TException - String field too long, Int field out of range
     */
    public func validate(): Unit {
        // Basic validation - can be extended as needed
        if (stringField.size > 1000) {
            throw TException("String field too long")
        }
        if (intField < -1000000 || intField > 1000000) {
            throw TException("Int field out of range")
        }
    }

    public operator func ==(other: TestStruct): Bool {
        if (refEq(this, other)) {
            return true
        }
        return stringField == other.stringField && intField == other.intField && boolField == other.boolField &&
            doubleField.compare(other.doubleField) == Ordering.EQ
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(stringField.hashCode())
        hasher.write(intField.hashCode())
        hasher.write(boolField.hashCode())
        hasher.write(doubleField.hashCode())
        hasher.finish()
    }

    public func compare(other: TestStruct): Ordering {
        if (refEq(this, other)) {
            return Ordering.EQ
        }

        var result = compare(stringField, other.stringField)
        if (result != Ordering.EQ) {
            return result
        }

        result = compare(intField, other.intField)
        if (result != Ordering.EQ) {
            return result
        }

        result = compare(boolField, other.boolField)
        if (result != Ordering.EQ) {
            return result
        }

        result = compare(doubleField, other.doubleField)
        if (result != Ordering.EQ) {
            return result
        }

        Ordering.EQ
    }

    public func toString(): String {
        "TestStruct(stringField='${stringField}', intField=${intField}, boolField=${boolField}, doubleField=${doubleField})"
    }
}

@Test
public class TStructTest {
    private let protocol: TBinaryProtocol

    public init() {
        let transport = TByteArrayTransport()
        this.protocol = TBinaryProtocol(transport)
    }

    @TestCase
    public func testDefaultContestStructor(): Unit {
        let testStruct = TestStruct()
        @Assert("", testStruct.stringField)
        @Assert(0, testStruct.intField)
        @Assert(false, testStruct.boolField)
        @Assert(0.0, testStruct.doubleField)
    }

    @TestCase
    public func testParameterizedContestStructor(): Unit {
        let testStruct = TestStruct("hello", 42, true, 3.14)
        @Assert("hello", testStruct.stringField)
        @Assert(42, testStruct.intField)
        @Assert(true, testStruct.boolField)
        @Assert(3.14, testStruct.doubleField)
    }

    @TestCase
    public func testCopyContestStructor(): Unit {
        let original = TestStruct("test", 123, true, 2.5)
        let copy = TestStruct(original)

        @Assert(original.stringField, copy.stringField)
        @Assert(original.intField, copy.intField)
        @Assert(original.boolField, copy.boolField)
        @Assert(original.doubleField, copy.doubleField)
        @Assert(original == copy)
    }

    @TestCase
    public func testDeepCopy(): Unit {
        let original = TestStruct("deep copy test", 456, false, 1.23)
        let copy = original.deepCopy()

        @Assert(original.stringField, copy.stringField)
        @Assert(original.intField, copy.intField)
        @Assert(original.boolField, copy.boolField)
        @Assert(original.doubleField, copy.doubleField)
        @Assert(original == copy)
    }

    @TestCase
    public func testStaticThriftType(): Unit {
        @Assert(TType.STRUCT, TestStruct.thriftType())
    }

    @TestCase
    public func testEqualitySameInstance(): Unit {
        let testStruct = TestStruct("test", 42, true, 3.14)
        @Assert(testStruct == testStruct)
    }

    @TestCase
    public func testEqualitySameValues(): Unit {
        let testStruct1 = TestStruct("test", 42, true, 3.14)
        let testStruct2 = TestStruct("test", 42, true, 3.14)
        @Assert(testStruct1 == testStruct2)
    }

    @TestCase
    public func testEqualityDifferentStringField(): Unit {
        let testStruct1 = TestStruct("test1", 42, true, 3.14)
        let testStruct2 = TestStruct("test2", 42, true, 3.14)
        @Assert(testStruct1 != testStruct2)
    }

    @TestCase
    public func testEqualityDifferentIntField(): Unit {
        let testStruct1 = TestStruct("test", 42, true, 3.14)
        let testStruct2 = TestStruct("test", 43, true, 3.14)
        @Assert(testStruct1 != testStruct2)
    }

    @TestCase
    public func testEqualityDifferentBoolField(): Unit {
        let testStruct1 = TestStruct("test", 42, true, 3.14)
        let testStruct2 = TestStruct("test", 42, false, 3.14)
        @Assert(testStruct1 != testStruct2)
    }

    @TestCase
    public func testEqualityDifferentDoubleField(): Unit {
        let testStruct1 = TestStruct("test", 42, true, 3.14)
        let testStruct2 = TestStruct("test", 42, true, 3.15)
        @Assert(testStruct1 != testStruct2)
    }

    @TestCase
    public func testInequalityOperator(): Unit {
        let testStruct1 = TestStruct("test1", 42, true, 3.14)
        let testStruct2 = TestStruct("test2", 42, true, 3.14)
        @Assert(testStruct1 != testStruct2)
    }

    @TestCase
    public func testHashCodeConsistency(): Unit {
        let testStruct1 = TestStruct("test", 42, true, 3.14)
        let testStruct2 = TestStruct("test", 42, true, 3.14)

        let hash1 = testStruct1.hashCode()
        let hash2 = testStruct2.hashCode()

        @Assert(hash1, hash2)
    }

    @TestCase
    public func testHashCodeDifferentValues(): Unit {
        let testStruct1 = TestStruct("test1", 42, true, 3.14)
        let testStruct2 = TestStruct("test2", 42, true, 3.14)

        let hash1 = testStruct1.hashCode()
        let hash2 = testStruct2.hashCode()

        @Assert(hash1 != hash2)
    }

    @TestCase
    public func testCompareSameValues(): Unit {
        let testStruct1 = TestStruct("test", 42, true, 3.14)
        let testStruct2 = TestStruct("test", 42, true, 3.14)

        @Assert(Ordering.EQ, testStruct1.compare(testStruct2))
    }

    @TestCase
    public func testCompareDifferentStringField(): Unit {
        let testStruct1 = TestStruct("a", 42, true, 3.14)
        let testStruct2 = TestStruct("b", 42, true, 3.14)

        @Assert(Ordering.LT, testStruct1.compare(testStruct2))
        @Assert(Ordering.GT, testStruct2.compare(testStruct1))
    }

    @TestCase
    public func testCompareDifferentIntField(): Unit {
        let testStruct1 = TestStruct("test", 10, true, 3.14)
        let testStruct2 = TestStruct("test", 20, true, 3.14)

        @Assert(Ordering.LT, testStruct1.compare(testStruct2))
        @Assert(Ordering.GT, testStruct2.compare(testStruct1))
    }

    @TestCase
    public func testCompareDifferentBoolField(): Unit {
        let testStruct1 = TestStruct("test", 42, false, 3.14)
        let testStruct2 = TestStruct("test", 42, true, 3.14)

        @Assert(Ordering.LT, testStruct1.compare(testStruct2))
        @Assert(Ordering.GT, testStruct2.compare(testStruct1))
    }

    @TestCase
    public func testCompareDifferentDoubleField(): Unit {
        let testStruct1 = TestStruct("test", 42, true, 1.0)
        let testStruct2 = TestStruct("test", 42, true, 2.0)

        @Assert(Ordering.LT, testStruct1.compare(testStruct2))
        @Assert(Ordering.GT, testStruct2.compare(testStruct1))
    }

    @TestCase
    public func testComparePriorityOrder(): Unit {
        // String field should be compared first
        let testStruct1 = TestStruct("a", 100, true, 10.0)
        let testStruct2 = TestStruct("b", 1, false, 1.0)

        @Assert(Ordering.LT, testStruct1.compare(testStruct2))
    }

    @TestCase
    public func testValidateSuccess(): Unit {
        let testStruct = TestStruct("valid", 100, true, 1.5)

        // This should not throw an exception
        testStruct.validate()
    }

    @TestCase
    public func testValidateStringTooLong(): Unit {
        let longString = "a" * 1001
        let testStruct = TestStruct(longString, 100, true, 1.5)

        @ExpectThrows[TException]({ testStruct.validate() })
    }

    @TestCase
    public func testValidateIntOutOfRange(): Unit {
        let testStruct = TestStruct("valid", 2000000, true, 1.5)

        @ExpectThrows[TException]({ testStruct.validate() })
    }

    @TestCase
    public func testValidateIntNegativeOutOfRange(): Unit {
        let testStruct = TestStruct("valid", -2000000, true, 1.5)

        @ExpectThrows[TException]({ testStruct.validate() })
    }

    @TestCase
    public func testWriteAndReadBasic(): Unit {
        let transport = TByteArrayTransport()
        let proto = TBinaryProtocol(transport)

        let originalStruct = TestStruct("hello", 42, true, 3.14)

        // Write to protocol
        originalStruct.write(proto)

        // Read from protocol
        let readStruct = TestStruct.read(proto)

        @Assert(originalStruct.stringField, readStruct.stringField)
        @Assert(originalStruct.intField, readStruct.intField)
        @Assert(originalStruct.boolField, readStruct.boolField)
        @Assert(originalStruct.doubleField, readStruct.doubleField)
        @Assert(originalStruct == readStruct)
    }

    @TestCase
    public func testWriteAndReadEmptyString(): Unit {
        let transport = TByteArrayTransport()
        let proto = TBinaryProtocol(transport)

        let originalStruct = TestStruct("", 0, false, 0.0)

        // Write to protocol
        originalStruct.write(proto)

        // Read from protocol
        let readStruct = TestStruct.read(proto)

        @Assert("", readStruct.stringField)
        @Assert(0, readStruct.intField)
        @Assert(false, readStruct.boolField)
        @Assert(0.0, readStruct.doubleField)
    }

    @TestCase
    public func testWriteAndReadNegativeValues(): Unit {
        let transport = TByteArrayTransport()
        let proto = TBinaryProtocol(transport)

        let originalStruct = TestStruct("negative", -42, false, -3.14)

        // Write to protocol
        originalStruct.write(proto)

        // Read from protocol
        let readStruct = TestStruct.read(proto)

        @Assert("negative", readStruct.stringField)
        @Assert(-42, readStruct.intField)
        @Assert(false, readStruct.boolField)
        @Assert(-3.14, readStruct.doubleField)
    }

    @TestCase
    public func testWriteAndReadMaxValues(): Unit {
        let transport = TByteArrayTransport()
        let proto = TBinaryProtocol(transport)

        let originalStruct = TestStruct("max", 2147483647, true, 1.7976931348623157e308)

        // Write to protocol
        originalStruct.write(proto)

        // Read from protocol
        let readStruct = TestStruct.read(proto)

        @Assert("max", readStruct.stringField)
        @Assert(2147483647, readStruct.intField)
        @Assert(true, readStruct.boolField)
        @Assert(1.7976931348623157e308, readStruct.doubleField)
    }

    @TestCase
    public func testWriteAndReadMinValues(): Unit {
        let transport = TByteArrayTransport()
        let proto = TBinaryProtocol(transport)

        let originalStruct = TestStruct("min", -2147483648, false, -1.7976931348623157e308)

        // Write to protocol
        originalStruct.write(proto)

        // Read from protocol
        let readStruct = TestStruct.read(proto)

        @Assert("min", readStruct.stringField)
        @Assert(-2147483648, readStruct.intField)
        @Assert(false, readStruct.boolField)
        @Assert(-1.7976931348623157e308, readStruct.doubleField)
    }

    @TestCase
    public func testWriteAndReadLargeString(): Unit {
        let transport = TByteArrayTransport()
        let proto = TBinaryProtocol(transport)

        let largeString = "a" * 500
        let originalStruct = TestStruct(largeString, 100, true, 1.5)

        // Write to protocol
        originalStruct.write(proto)

        // Read from protocol
        let readStruct = TestStruct.read(proto)

        @Assert(largeString, readStruct.stringField)
        @Assert(100, readStruct.intField)
        @Assert(true, readStruct.boolField)
        @Assert(1.5, readStruct.doubleField)
    }

    @TestCase
    public func testWriteAndReadSpecialCharacters(): Unit {
        let transport = TByteArrayTransport()
        let proto = TBinaryProtocol(transport)

        let specialString = "Hello, 世界! 🌍\n\t\r\0"
        let originalStruct = TestStruct(specialString, 42, true, 3.14)

        // Write to protocol
        originalStruct.write(proto)

        // Read from protocol
        let readStruct = TestStruct.read(proto)

        @Assert(specialString, readStruct.stringField)
        @Assert(42, readStruct.intField)
        @Assert(true, readStruct.boolField)
        @Assert(3.14, readStruct.doubleField)
    }

    @TestCase
    public func testWriteAndReadPrecisionDoubles(): Unit {
        let transport = TByteArrayTransport()
        let proto = TBinaryProtocol(transport)

        let originalStruct = TestStruct("precision", 42, true, 3.141592653589793)

        // Write to protocol
        originalStruct.write(proto)

        // Read from protocol
        let readStruct = TestStruct.read(proto)

        @Assert("precision", readStruct.stringField)
        @Assert(42, readStruct.intField)
        @Assert(true, readStruct.boolField)
        @Assert(3.141592653589793, readStruct.doubleField)
    }

    @TestCase
    public func testWriteAndReadRoundTripEquality(): Unit {
        let transport = TByteArrayTransport()
        let proto = TBinaryProtocol(transport)

        let originalStruct = TestStruct("round trip", 123, true, 2.718)

        // Write to protocol
        originalStruct.write(proto)

        // Read from protocol
        let readStruct = TestStruct.read(proto)

        // Test equality
        @Assert(originalStruct == readStruct)
        @Assert(Ordering.EQ, originalStruct.compare(readStruct))
        @Assert(originalStruct.hashCode(), readStruct.hashCode())
    }

    @TestCase
    public func testWriteAndReadMultipleInstances(): Unit {
        let transport = TByteArrayTransport()
        let proto = TBinaryProtocol(transport)

        // Write multiple instances
        let testStruct1 = TestStruct("first", 1, true, 1.1)
        let testStruct2 = TestStruct("second", 2, false, 2.2)
        let testStruct3 = TestStruct("third", 3, true, 3.3)

        testStruct1.write(proto)
        testStruct2.write(proto)
        testStruct3.write(proto)

        // Read multiple instances
        let readStruct1 = TestStruct.read(proto)
        let readStruct2 = TestStruct.read(proto)
        let readStruct3 = TestStruct.read(proto)

        @Assert(testStruct1 == readStruct1)
        @Assert(testStruct2 == readStruct2)
        @Assert(testStruct3 == readStruct3)
    }

    @TestCase
    public func testToString(): Unit {
        let testStruct = TestStruct("test", 42, true, 3.14)
        let str = testStruct.toString()

        @Assert(true, str.contains("TestStruct"))
        @Assert(true, str.contains("test"))
        @Assert(true, str.contains("42"))
        @Assert(true, str.contains("true"))
        @Assert(true, str.contains("3.14"))
    }

    @TestCase
    public func testToStringEmptyValues(): Unit {
        let testStruct = TestStruct("", 0, false, 0.0)
        let str = testStruct.toString()

        @Assert(true, str.contains("TestStruct"))
        @Assert(true, str.contains("''"))
        @Assert(true, str.contains("0"))
        @Assert(true, str.contains("false"))
        @Assert(true, str.contains("0.0"))
    }

    @TestCase
    public func testInterfaceMethods(): Unit {
        let testStruct = TestStruct("interface test", 100, true, 1.5)

        // Test TSerializable methods
        @Assert(TType.STRUCT, TestStruct.thriftType())

        // Test Equatable methods
        @Assert(testStruct == testStruct)
        @Assert(false, testStruct != testStruct)

        // Test Comparable methods
        @Assert(Ordering.EQ, testStruct.compare(testStruct))

        // Test Hashable methods
        let hash = testStruct.hashCode()
        @Assert(true, hash != 0)

        // Test TStruct specific methods
        testStruct.validate() // Should not throw
    }

    @TestCase
    public func testInterfaceInequalityOperator(): Unit {
        let testStruct1 = TestStruct("test1", 42, true, 3.14)
        let testStruct2 = TestStruct("test2", 42, true, 3.14)

        @Assert(true, testStruct1 != testStruct2)
        @Assert(false, testStruct1 == testStruct2)
    }
}
