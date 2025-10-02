package gen_test

import thrift4cj.* // cjlint-ignore !G.PKG.01 Avoid using the wildcard '*' in the import declaration
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.failExpect
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.HashMap
import gen_test.thrift_test.* // cjlint-ignore !G.PKG.01 // Avoid using the wildcard '*' in the import declaration 'gen_test.consts'.

@Test
class TUnionTest {
    @TestCase
    public func testDefaultConstructor(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setStringThing(String.empty)
        @Assert("Thrift_SomeUnion", union.getStructName())
        @Assert(String.empty, union.getStringThing())
        @Assert(TType.STRING, union.getCurrentField().fieldType)
        @Assert(2, union.getCurrentField().id)
    }

    @TestCase
    public func testParameterizedConstructor(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setStringThing("testValue")
        @Assert("testValue", union.getStringThing())
        @Assert(TType.STRING, union.getCurrentField().fieldType)
        @Assert(2, union.getCurrentField().id)
    }

    @TestCase
    public func testParameterizedConstructorWithIntValue(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setI32Thing(42i32)
        @Assert(42i32, union.getI32Thing())
    }

    @TestCase
    public func testEqualitySameInstance(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        @Assert(union == union)
    }

    @TestCase
    public func testEqualitySameValues(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        union1.setStringThing("test")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")
        union2.setStringThing("test")
        @Assert(union1 == union2)
    }

    @TestCase
    public func testEqualityDifferentValues(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        union1.setStringThing("test")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")
        union2.setStringThing("t")
        @Assert(union1 != union2)
    }

    @TestCase
    public func testEqualityDifferentFields(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        union1.setStringThing("test")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")
        union2.setI32Thing(42i32)
        @Assert(union1 != union2)
    }

    @TestCase
    public func testHashCodeConsistency(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        union1.setStringThing("test")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")
        union2.setStringThing("test")

        let hash1 = union1.hashCode()
        let hash2 = union2.hashCode()

        @Assert(hash1, hash2)
    }

    @TestCase
    public func testHashCodeDifferentValues(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        union1.setStringThing("test")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")
        union2.setStringThing("t")

        let hash1 = union1.hashCode()
        let hash2 = union2.hashCode()

        @Assert(hash1 != hash2)
    }

    @TestCase
    public func testWriteStringValue(): Unit {
        let union = Thrift_SomeUnion("StringUnion")
        union.setStringThing("hello")

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteIntValue(): Unit {
        let union = Thrift_SomeUnion("IntUnion")
        union.setI32Thing(42i32)

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testCompareSameValues(): Unit {
        let union1 = Thrift_SomeUnion("Test")
        let union2 = Thrift_SomeUnion("Test")
        union1.setStringThing("test")
        union2.setStringThing("test")
        @Assert(Ordering.EQ, union1.compare(union2))
    }

    @TestCase
    public func testCompareDifferentValues(): Unit {
        let union1 = Thrift_SomeUnion("Test")
        let union2 = Thrift_SomeUnion("Test")
        union1.setStringThing("a")
        union2.setStringThing("b")

        @Assert(Ordering.LT, union1.compare(union2))
    }

    @TestCase
    public func testCompareDifferentFields(): Unit {
        let union1 = Thrift_SomeUnion("Test")
        union1.setStringThing("a")
        let union2 = Thrift_SomeUnion("Test")
        union2.setI32Thing(42i32)

        @Assert(Ordering.LT, union1.compare(union2))
    }

    @TestCase
    public func testGetFieldMap(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        let fieldMap = union.getFieldMap()

        @Assert(5, fieldMap.size)
        @Assert(true, fieldMap.contains(1))
        @Assert(true, fieldMap.contains(2))
        @Assert(true, fieldMap.contains(3))
        @Assert(true, fieldMap.contains(4))
        @Assert(true, fieldMap.contains(5))

        let mapField = fieldMap.get(1).getOrThrow()
        @Assert("map_thing", mapField.name)
        @Assert(TType.MAP, mapField.fieldType)
        @Assert(1, mapField.id)

        let stringField = fieldMap.get(2).getOrThrow()
        @Assert("string_thing", stringField.name)
        @Assert(TType.STRING, stringField.fieldType)
        @Assert(2, stringField.id)
    }

    @TestCase
    public func testSetAndGetStringThing(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setStringThing("hello world")

        @Assert("hello world", union.getStringThing())
        @Assert(2, union.getCurrentField().id)
        @Assert("string_thing", union.getCurrentField().name)
        @Assert(TType.STRING, union.getCurrentField().fieldType)
    }

    @TestCase
    public func testSetAndGetI32Thing(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setI32Thing(42i32)

        @Assert(42i32, union.getI32Thing())
        @Assert(3, union.getCurrentField().id)
        @Assert("i32_thing", union.getCurrentField().name)
        @Assert(TType.I32, union.getCurrentField().fieldType)
    }

    @TestCase
    public func testSetAndGetMapThing(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        let map = TMap<Thrift_Numberz, Int64>()
        map.add(Thrift_Numberz.ONE, 100i64)
        map.add(Thrift_Numberz.TWO, 200i64)
        union.setMapThing(map)

        let retrievedMap = union.getMapThing()
        @Assert(2, retrievedMap.size)
        @Assert(100i64, retrievedMap.get(Thrift_Numberz.ONE).getOrThrow())
        @Assert(200i64, retrievedMap.get(Thrift_Numberz.TWO).getOrThrow())
        @Assert(1, union.getCurrentField().id)
        @Assert("map_thing", union.getCurrentField().name)
        @Assert(TType.MAP, union.getCurrentField().fieldType)
    }

    @TestCase
    public func testSetAndGetXtructThing(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        let xtruct = Thrift_Xtruct3("test", 42i32, 123i32, 456i64)
        union.setXtructThing(xtruct)

        let retrievedXtruct = union.getXtructThing()
        @Assert("test", retrievedXtruct.getStringThing())
        @Assert(42i32, retrievedXtruct.getChanged())
        @Assert(123i32, retrievedXtruct.getI32Thing())
        @Assert(456i64, retrievedXtruct.getI64Thing())
        @Assert(4, union.getCurrentField().id)
        @Assert("xtruct_thing", union.getCurrentField().name)
        @Assert(TType.STRUCT, union.getCurrentField().fieldType)
    }

    @TestCase
    public func testSetAndGetInsanityThing(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        let map = TMap<Thrift_Numberz, Int64>()
        map.add(Thrift_Numberz.ONE, 100i64)
        let xtructs = TList<Thrift_Xtruct>()
        xtructs.add(Thrift_Xtruct("test", 42i8, 123i32, 456i64))
        let insanity = Thrift_Insanity(map, xtructs)
        union.setInsanityThing(insanity)

        let retrievedInsanity = union.getInsanityThing()
        @Assert(1, retrievedInsanity.getUserMap().getOrThrow().size)
        @Assert(1, retrievedInsanity.getXtructs().getOrThrow().size)
        @Assert(5, union.getCurrentField().id)
        @Assert("insanity_thing", union.getCurrentField().name)
        @Assert(TType.STRUCT, union.getCurrentField().fieldType)
    }

    @TestCase
    public func testGetWrongFieldThrowsException(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setStringThing("hello")

        let e = @ExpectThrows[TException]({ union.getMapThing() })
        @Assert(e.getOrThrow().message.contains("can not get map_thing field currently holding string_thing"))
    }

    @TestCase
    public func testEqualityWithSameFieldValues(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")

        union1.setStringThing("hello")
        union2.setStringThing("hello")

        @Assert(union1 == union2)
    }

    @TestCase
    public func testEqualityWithDifferentFieldValues(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")

        union1.setStringThing("hello")
        union2.setStringThing("world")

        @Assert(union1 != union2)
    }

    @TestCase
    public func testEqualityWithDifferentFieldTypes(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")

        union1.setStringThing("hello")
        union2.setI32Thing(42i32)

        @Assert(union1 != union2)
    }

    @TestCase
    public func testCompareWithSameFieldValues(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")

        union1.setStringThing("hello")
        union2.setStringThing("hello")

        @Assert(Ordering.EQ, union1.compare(union2))
    }

    @TestCase
    public func testCompareWithDifferentFieldValues(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")

        union1.setStringThing("a")
        union2.setStringThing("b")

        @Assert(Ordering.LT, union1.compare(union2))
    }

    @TestCase
    public func testCompareWithDifferentFieldTypes(): Unit {
        let union1 = Thrift_SomeUnion("Thrift_SomeUnion")
        let union2 = Thrift_SomeUnion("Thrift_SomeUnion")

        union1.setStringThing("hello") // field id 2
        union2.setI32Thing(42i32) // field id 3

        @Assert(Ordering.LT, union1.compare(union2)) // field id 2 < field id 3
    }

    @TestCase
    public func testWriteStringThing(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setStringThing("hello world")

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteI32Thing(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setI32Thing(42i32)

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteMapThing(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        let map = TMap<Thrift_Numberz, Int64>()
        map.add(Thrift_Numberz.ONE, 100i64)
        union.setMapThing(map)

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteXtructThing(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        let xtruct = Thrift_Xtruct3("test", 42i32, 123i32, 456i64)
        union.setXtructThing(xtruct)

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteInsanityThing(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        let map = TMap<Thrift_Numberz, Int64>()
        map.add(Thrift_Numberz.ONE, 100i64)
        let xtructs = TList<Thrift_Xtruct>()
        xtructs.add(Thrift_Xtruct("test", 42i8, 123i32, 456i64))
        let insanity = Thrift_Insanity(map, xtructs)
        union.setInsanityThing(insanity)

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithEmptyString(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setStringThing("")

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithZeroInt(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setI32Thing(0i32)

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithNegativeInt(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setI32Thing(-42i32)

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithLargeString(): Unit {
        let largeString = "a" * 1000
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setStringThing(largeString)

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithMaxInt32(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setI32Thing(2147483647i32)

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithMinInt32(): Unit {
        let union = Thrift_SomeUnion("Thrift_SomeUnion")
        union.setI32Thing(-2147483648i32)

        // This should not throw an exception
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
    }

    @TestCase
    public func testWriteAndReadStringThing(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        originalUnion.setStringThing("hello world")

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert("hello world", readUnion.getStringThing())
        @Assert(2, readUnion.getCurrentField().id)
        @Assert("string_thing", readUnion.getCurrentField().name)
        @Assert(TType.STRING, readUnion.getCurrentField().fieldType)
    }

    @TestCase
    public func testWriteAndReadI32Thing(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        originalUnion.setI32Thing(42i32)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(42i32, readUnion.getI32Thing())
        @Assert(3, readUnion.getCurrentField().id)
        @Assert(TType.I32, readUnion.getCurrentField().fieldType)
    }

    @TestCase
    public func testWriteAndReadMapThing(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        let map = TMap<Thrift_Numberz, Int64>()
        map.add(Thrift_Numberz.ONE, 100i64)
        map.add(Thrift_Numberz.TWO, 200i64)
        map.add(Thrift_Numberz.THREE, 300i64)
        originalUnion.setMapThing(map)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(1, readUnion.getCurrentField().id)
        @Assert("map_thing", readUnion.getCurrentField().name)
        @Assert(TType.MAP, readUnion.getCurrentField().fieldType)

        let readMap = readUnion.getMapThing()
        @Assert(3, readMap.size)
        @Assert(100i64, readMap.get(Thrift_Numberz.ONE).getOrThrow())
        @Assert(200i64, readMap.get(Thrift_Numberz.TWO).getOrThrow())
        @Assert(300i64, readMap.get(Thrift_Numberz.THREE).getOrThrow())
    }

    @TestCase
    public func testWriteAndReadXtructThing(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        let xtruct = Thrift_Xtruct3("test string", 42i32, 123i32, 456i64)
        originalUnion.setXtructThing(xtruct)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(4, readUnion.getCurrentField().id)
        @Assert("xtruct_thing", readUnion.getCurrentField().name)
        @Assert(TType.STRUCT, readUnion.getCurrentField().fieldType)

        let readXtruct = readUnion.getXtructThing()
        @Assert("test string", readXtruct.getStringThing())
        @Assert(42i32, readXtruct.getChanged())
        @Assert(123i32, readXtruct.getI32Thing())
        @Assert(456i64, readXtruct.getI64Thing())
    }

    @TestCase
    public func testWriteAndReadInsanityThing(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        let map = TMap<Thrift_Numberz, Int64>()
        map.add(Thrift_Numberz.ONE, 100i64)
        map.add(Thrift_Numberz.FIVE, 500i64)
        let xtructs = TList<Thrift_Xtruct>()
        xtructs.add(Thrift_Xtruct("first", 1i8, 10i32, 100i64))
        xtructs.add(Thrift_Xtruct("second", 2i8, 20i32, 200i64))
        let insanity = Thrift_Insanity(map, xtructs)
        originalUnion.setInsanityThing(insanity)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(5, readUnion.getCurrentField().id)
        @Assert("insanity_thing", readUnion.getCurrentField().name)
        @Assert(TType.STRUCT, readUnion.getCurrentField().fieldType)

        let readInsanity = readUnion.getInsanityThing()
        @Assert(2, readInsanity.getUserMap().getOrThrow().size)
        @Assert(2, readInsanity.getXtructs().getOrThrow().size)
        @Assert(100i64, readInsanity.getUserMap()?.get(Thrift_Numberz.ONE).getOrThrow())
        @Assert(500i64, readInsanity.getUserMap()?.get(Thrift_Numberz.FIVE).getOrThrow())
    }

    @TestCase
    public func testWriteAndReadEmptyString(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        originalUnion.setStringThing("")

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert("", readUnion.getStringThing())
        @Assert(2, readUnion.getCurrentField().id)
        @Assert("string_thing", readUnion.getCurrentField().name)
        @Assert(TType.STRING, readUnion.getCurrentField().fieldType)
    }

    @TestCase
    public func testWriteAndReadZeroInt(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        originalUnion.setI32Thing(0i32)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(0i32, readUnion.getI32Thing())
        @Assert(3, readUnion.getCurrentField().id)
        @Assert(TType.I32, readUnion.getCurrentField().fieldType)
    }

    @TestCase
    public func testWriteAndReadNegativeInt(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        originalUnion.setI32Thing(-42i32)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(-42i32, readUnion.getI32Thing())
        @Assert(3, readUnion.getCurrentField().id)
        @Assert(TType.I32, readUnion.getCurrentField().fieldType)
    }

    @TestCase
    public func testWriteAndReadMaxInt32(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        originalUnion.setI32Thing(2147483647i32)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(2147483647i32, readUnion.getI32Thing())
        @Assert(3, readUnion.getCurrentField().id)
        @Assert(TType.I32, readUnion.getCurrentField().fieldType)
    }

    @TestCase
    public func testWriteAndReadMinInt32(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        originalUnion.setI32Thing(-2147483648i32)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(-2147483648i32, readUnion.getI32Thing())
        @Assert(3, readUnion.getCurrentField().id)
        @Assert(TType.I32, readUnion.getCurrentField().fieldType)
    }

    @TestCase
    public func testWriteAndReadLargeString(): Unit {
        let largeString = "a" * 1000
        let originalUnion = Thrift_SomeUnion("TestUnion")
        originalUnion.setStringThing(largeString)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(largeString, readUnion.getStringThing())
        @Assert(2, readUnion.getCurrentField().id)
        @Assert("string_thing", readUnion.getCurrentField().name)
        @Assert(TType.STRING, readUnion.getCurrentField().fieldType)
    }

    @TestCase
    public func testWriteAndReadEmptyMap(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        let map = TMap<Thrift_Numberz, Int64>()
        originalUnion.setMapThing(map)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(1, readUnion.getCurrentField().id)
        @Assert("map_thing", readUnion.getCurrentField().name)
        @Assert(TType.MAP, readUnion.getCurrentField().fieldType)

        let readMap = readUnion.getMapThing()
        @Assert(0, readMap.size)
    }

    @TestCase
    public func testWriteAndReadEmptyXtruct(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        let xtruct = Thrift_Xtruct3()
        originalUnion.setXtructThing(xtruct)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(4, readUnion.getCurrentField().id)
        @Assert("xtruct_thing", readUnion.getCurrentField().name)
        @Assert(TType.STRUCT, readUnion.getCurrentField().fieldType)

        let readXtruct = readUnion.getXtructThing()
        @Assert(true, readXtruct.getStringThing().isNone())
        @Assert(true, readXtruct.getChanged().isNone())
        @Assert(true, readXtruct.getI32Thing().isNone())
        @Assert(true, readXtruct.getI64Thing().isNone())
    }

    @TestCase
    public func testWriteAndReadEmptyInsanity(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        let map = TMap<Thrift_Numberz, Int64>()
        let xtructs = TList<Thrift_Xtruct>()
        let insanity = Thrift_Insanity(map, xtructs)
        originalUnion.setInsanityThing(insanity)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(5, readUnion.getCurrentField().id)
        @Assert("insanity_thing", readUnion.getCurrentField().name)
        @Assert(TType.STRUCT, readUnion.getCurrentField().fieldType)

        let readInsanity = readUnion.getInsanityThing()
        @Assert(0, readInsanity.getUserMap().getOrThrow().size)
        @Assert(0, readInsanity.getXtructs().getOrThrow().size)
    }

    @TestCase
    public func testWriteAndReadRoundTripEquality(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        originalUnion.setStringThing("round trip test")

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        // Test equality
        @Assert(originalUnion == readUnion)
        @Assert(Ordering.EQ, originalUnion.compare(readUnion))
        @Assert(originalUnion.hashCode(), readUnion.hashCode())
    }

    @TestCase
    public func testUnionOnlyKeepsLastSetField(): Unit {
        let union = Thrift_SomeUnion("TestUnion")

        // Set string field first
        union.setStringThing("first value")
        @Assert("first value", union.getStringThing())
        @Assert(2, union.getCurrentField().id)
        @Assert("string_thing", union.getCurrentField().name)

        // Set int field - should replace string field
        union.setI32Thing(42i32)
        @Assert(42i32, union.getI32Thing())
        @Assert(3, union.getCurrentField().id)
        @Assert("i32_thing", union.getCurrentField().name)

        // Try to get string field - should throw exception
        @ExpectThrows[TException]({ union.getStringThing() })

        // Set map field - should replace int field
        let map = TMap<Thrift_Numberz, Int64>()
        map.add(Thrift_Numberz.ONE, 100i64)
        union.setMapThing(map)
        @Assert(1, union.getCurrentField().id)
        @Assert("map_thing", union.getCurrentField().name)

        // Try to get int field - should throw exception
        @ExpectThrows[TException]({ union.getI32Thing() })
    }

    @TestCase
    public func testWriteAndReadMultipleFieldsSequentially(): Unit {
        // Test string field
        let stringUnion = Thrift_SomeUnion("TestUnion")
        stringUnion.setStringThing("test string")
        let protocol = TBinaryProtocol(TByteArrayTransport())
        stringUnion.write(protocol)

        let readStringUnion = Thrift_SomeUnion.read(protocol)
        @Assert("test string", readStringUnion.getStringThing())

        // Reset transport for next test
        let transport2 = TByteArrayTransport()
        let protocol2 = TBinaryProtocol(transport2)

        // Test int field
        let intUnion = Thrift_SomeUnion("TestUnion")
        intUnion.setI32Thing(123i32)
        intUnion.write(protocol2)

        let readIntUnion = Thrift_SomeUnion.read(protocol2)
        @Assert(123i32, readIntUnion.getI32Thing())
    }

    @TestCase
    public func testWriteAndReadComplexNestedStructures(): Unit {
        let originalUnion = Thrift_SomeUnion("TestUnion")
        let map = TMap<Thrift_Numberz, Int64>()
        map.add(Thrift_Numberz.ONE, 1i64)
        map.add(Thrift_Numberz.TWO, 2i64)
        map.add(Thrift_Numberz.THREE, 3i64)
        map.add(Thrift_Numberz.FIVE, 5i64)
        map.add(Thrift_Numberz.SIX, 6i64)
        map.add(Thrift_Numberz.EIGHT, 8i64)

        let xtructs = TList<Thrift_Xtruct>()
        xtructs.add(Thrift_Xtruct("first", 1i8, 10i32, 100i64))
        xtructs.add(Thrift_Xtruct("second", 2i8, 20i32, 200i64))
        xtructs.add(Thrift_Xtruct("third", 3i8, 30i32, 300i64))

        let insanity = Thrift_Insanity(map, xtructs)
        originalUnion.setInsanityThing(insanity)

        // Write to protocol
        let protocol = TBinaryProtocol(TByteArrayTransport())
        originalUnion.write(protocol)

        // Read from protocol
        let readUnion = Thrift_SomeUnion.read(protocol)

        @Assert(String.empty, readUnion.getStructName())
        @Assert(5, readUnion.getCurrentField().id)
        @Assert("insanity_thing", readUnion.getCurrentField().name)
        @Assert(TType.STRUCT, readUnion.getCurrentField().fieldType)

        let readInsanity = readUnion.getInsanityThing()
        @Assert(6, readInsanity.getUserMap().getOrThrow().size)
        @Assert(3, readInsanity.getXtructs().getOrThrow().size)

        // Verify map contents
        @Assert(1i64, readInsanity.getUserMap()?.get(Thrift_Numberz.ONE).getOrThrow())
        @Assert(2i64, readInsanity.getUserMap()?.get(Thrift_Numberz.TWO).getOrThrow())
        @Assert(3i64, readInsanity.getUserMap()?.get(Thrift_Numberz.THREE).getOrThrow())
        @Assert(5i64, readInsanity.getUserMap()?.get(Thrift_Numberz.FIVE).getOrThrow())
        @Assert(6i64, readInsanity.getUserMap()?.get(Thrift_Numberz.SIX).getOrThrow())
        @Assert(8i64, readInsanity.getUserMap()?.get(Thrift_Numberz.EIGHT).getOrThrow())

        // Verify xtructs contents
        let readXtructs = readInsanity.getXtructs()
        @Assert(3, readXtructs?.size)
    }

    @TestCase
    public func testUnionFieldReplacementWithProtocol(): Unit {
        let union = Thrift_SomeUnion("TestUnion")

        // Set string field and write/read
        union.setStringThing("initial string")
        let protocol = TBinaryProtocol(TByteArrayTransport())
        union.write(protocol)
        let readUnion1 = Thrift_SomeUnion.read(protocol)
        @Assert("initial string", readUnion1.getStringThing())
        @Assert(2, readUnion1.getCurrentField().id)

        // Reset transport
        let transport2 = TByteArrayTransport()
        let protocol2 = TBinaryProtocol(transport2)

        // Set int field and write/read
        union.setI32Thing(42i32)
        union.write(protocol2)
        let readUnion2 = Thrift_SomeUnion.read(protocol2)
        @Assert(42i32, readUnion2.getI32Thing())
        @Assert(3, readUnion2.getCurrentField().id)

        // Verify that string field is no longer accessible
        @ExpectThrows[TException]({ readUnion2.getStringThing() })
    }

    @TestCase
    public func testUnionFieldReplacementSequence(): Unit {
        let union = Thrift_SomeUnion("TestUnion")

        // Test sequence: string -> int -> map -> struct -> complex struct
        union.setStringThing("step 1")
        @Assert("step 1", union.getStringThing())
        @Assert(2, union.getCurrentField().id)

        union.setI32Thing(123i32)
        @Assert(123i32, union.getI32Thing())
        @Assert(3, union.getCurrentField().id)
        @ExpectThrows[TException]({ union.getStringThing() })

        let map = TMap<Thrift_Numberz, Int64>()
        map.add(Thrift_Numberz.ONE, 1i64)
        union.setMapThing(map)
        @Assert(1, union.getCurrentField().id)
        @Assert("map_thing", union.getCurrentField().name)
        @ExpectThrows[TException]({ union.getI32Thing() })

        let xtruct = Thrift_Xtruct3("test", 42i32, 123i32, 456i64)
        union.setXtructThing(xtruct)
        @Assert(4, union.getCurrentField().id)
        @Assert("xtruct_thing", union.getCurrentField().name)
        @ExpectThrows[TException]({ union.getMapThing() })

        let insanity = Thrift_Insanity(TMap<Thrift_Numberz, Int64>(), TList<Thrift_Xtruct>())
        union.setInsanityThing(insanity)
        @Assert(5, union.getCurrentField().id)
        @Assert("insanity_thing", union.getCurrentField().name)
        @ExpectThrows[TException]({ union.getXtructThing() })
    }

    @TestCase
    public func testUnionEqualityAfterFieldReplacement(): Unit {
        let union1 = Thrift_SomeUnion("TestUnion")
        let union2 = Thrift_SomeUnion("TestUnion")

        // Set same field in both unions
        union1.setStringThing("test")
        union2.setStringThing("test")
        @Assert(union1 == union2)

        // Replace field in union1 with different value
        union1.setStringThing("different")
        @Assert(union1 != union2)

        // Replace field in union2 with same value as union1
        union2.setStringThing("different")
        @Assert(union1 == union2)

        // Replace field in union1 with different field type
        union1.setI32Thing(42i32)
        @Assert(union1 != union2)

        // Replace field in union2 with same field type and value
        union2.setI32Thing(42i32)
        @Assert(union1 == union2)
    }

    @TestCase
    public func testUnionHashCodeAfterFieldReplacement(): Unit {
        let union1 = Thrift_SomeUnion("TestUnion")
        let union2 = Thrift_SomeUnion("TestUnion")

        // Set same field in both unions
        union1.setStringThing("test")
        union2.setStringThing("test")
        @Assert(union1.hashCode(), union2.hashCode())

        // Replace field in union1 with different value
        union1.setStringThing("different")
        @Assert(union1.hashCode() != union2.hashCode())

        // Replace field in union2 with same value as union1
        union2.setStringThing("different")
        @Assert(union1.hashCode(), union2.hashCode())

        // Replace field in union1 with different field type
        union1.setI32Thing(42i32)
        @Assert(union1.hashCode() != union2.hashCode())

        // Replace field in union2 with same field type and value
        union2.setI32Thing(42i32)
        @Assert(union1.hashCode(), union2.hashCode())
    }
}
