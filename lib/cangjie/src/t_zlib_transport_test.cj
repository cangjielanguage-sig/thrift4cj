package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import stdx.compress.zlib.CompressLevel

/**
 * Tests for TZlibTransport implementation with Binary protocol
 */
@Test
@Skip[true]
class TZlibTransportTest {
    @TestCase
    func testBasicWriteAndRead(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(TConfiguration.DEFAULT, underlying, CompressLevel.DefaultCompression)
        let protocol = TBinaryProtocol(zlibTransport)

        let testData = Data(1u8, 2u8, 3u8, 4u8, 5u8)
        zlibTransport.write(testData)
        zlibTransport.flush()

        // Verify data was written to underlying transport
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport
        let readData = zlibTransport.read(5)
        @Assert(testData.size, readData.size)
        @Assert(testData[0], readData[0])
        @Assert(testData[4], readData[4])
    }

    @TestCase
    func testTransportState(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)

        @Assert(zlibTransport.isOpen(), true)

        zlibTransport.open()
        @Assert(zlibTransport.isOpen(), true)

        zlibTransport.close()
        // close does not change state for byte array transport
        @Assert(zlibTransport.isOpen(), true)
    }

    @TestCase
    func testLargeDataHandling(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)

        // Create large data set
        let largeData = Data(1000) {i => UInt8(i % 256)}
        zlibTransport.write(largeData)
        zlibTransport.flush()

        // Verify data was written
        @Assert(underlying.getSize() > 0, true)

        // Read back in chunks
        let chunk1 = zlibTransport.read(500)
        let chunk2 = zlibTransport.read(500)

        @Assert(chunk1.size + chunk2.size, largeData.size)
    }

    @TestCase
    func testEmptyDataHandling(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)

        // Write empty data
        zlibTransport.write(Data())
        zlibTransport.flush()

        // Should not write anything to underlying transport
        @Assert(underlying.getSize(), 0)

        // Read empty data
        let readData = zlibTransport.read(1)
        @Assert(readData.size, 0)
    }

    @TestCase
    func testMultipleWritesBeforeFlush(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)

        // Multiple writes before flush
        zlibTransport.write(Data(1u8, 2u8))
        zlibTransport.write(Data(3u8, 4u8))
        zlibTransport.write(Data(5u8))
        zlibTransport.flush()

        // Verify data was written
        @Assert(underlying.getSize() > 0, true)

        // Read back
        let readData = zlibTransport.read(5)
        @Assert(readData.size, 5)
        @Assert(readData[0], 1u8)
        @Assert(readData[4], 5u8)
    }

    @TestCase
    func testStructSerializationWithJSON(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Create a test struct
        let testStruct = TestStruct("hello", 42, true, 3.14)

        // Write struct through zlib transport using JSON protocol
        testStruct.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readStruct = TestStruct.read(protocol)

        // Verify struct fields match
        @Assert(testStruct.stringField, readStruct.stringField)
        @Assert(testStruct.intField, readStruct.intField)
        @Assert(testStruct.boolField, readStruct.boolField)
        @Assert(testStruct.doubleField, readStruct.doubleField)
    }

    @TestCase
    func testListSerializationWithJSON(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Create a list of integers
        let intList = TList<Int32>()
        intList.add(1)
        intList.add(2)
        intList.add(3)
        intList.add(4)
        intList.add(5)

        // Write list through zlib transport using JSON protocol
        intList.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readList = TList<Int32>.read(protocol)

        // Verify list size matches
        @Assert(intList.size, readList.size)
    }

    @TestCase
    func testMapSerializationWithJSON(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Create a map of string to int
        let stringIntMap = TMap<String, Int32>()
        stringIntMap.add("key1", 100)
        stringIntMap.add("key2", 200)
        stringIntMap.add("key3", 300)

        // Write map through zlib transport using JSON protocol
        stringIntMap.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readMap = TMap<String, Int32>.read(protocol)

        // Verify map size matches
        @Assert(stringIntMap.size, readMap.size)
    }

    @TestCase
    func testUnionSerializationWithJSON(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Create a union with string field
        let stringUnion = SomeUnion("TestUnion")
        stringUnion.setStringThing("test string value")

        // Write union through zlib transport using JSON protocol
        stringUnion.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readUnion = SomeUnion.read(protocol)

        // Verify union field matches
        @Assert(stringUnion.getStringThing(), readUnion.getStringThing())
        @Assert(stringUnion.getCurrentField().id, readUnion.getCurrentField().id)
    }

    @TestCase
    func testUnionWithIntField(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Create a union with int field
        let intUnion = SomeUnion("TestUnion")
        intUnion.setI32Thing(123)

        // Write union through zlib transport using JSON protocol
        intUnion.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readUnion = SomeUnion.read(protocol)

        // Verify union field matches
        @Assert(intUnion.getI32Thing(), readUnion.getI32Thing())
        @Assert(intUnion.getCurrentField().id, readUnion.getCurrentField().id)
    }

    @TestCase
    func testUnionWithMapField(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Create a union with map field
        let mapUnion = SomeUnion("TestUnion")
        let map = TMap<Numberz, Int64>()
        map.add(Numberz.ONE, 100i64)
        map.add(Numberz.TWO, 200i64)
        mapUnion.setMapThing(map)

        // Write union through zlib transport using JSON protocol
        mapUnion.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readUnion = SomeUnion.read(protocol)

        // Verify union field matches
        @Assert(mapUnion.getMapThing().size, readUnion.getMapThing().size)
        @Assert(mapUnion.getCurrentField().id, readUnion.getCurrentField().id)
    }

    @TestCase
    func testUnionWithStructField(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Create a union with struct field
        let structUnion = SomeUnion("TestUnion")
        let xtruct = Xtruct("test", 42i8, 123i32, 456i64)
        structUnion.setXtructThing(xtruct)

        // Write union through zlib transport using JSON protocol
        structUnion.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readUnion = SomeUnion.read(protocol)

        // Verify union field matches
        let readXtruct = readUnion.getXtructThing()
        @Assert(xtruct.string_thing, readXtruct.string_thing)
        @Assert(xtruct.i32_thing, readXtruct.i32_thing)
        @Assert(structUnion.getCurrentField().id, readUnion.getCurrentField().id)
    }

    @TestCase
    func testNestedStructSerializationWithJSON(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Create nested structs
        let innerStruct1 = TestStruct("inner1", 10, true, 1.1)
        let innerStruct2 = TestStruct("inner2", 20, false, 2.2)
        let outerStruct = TestStruct("outer", 100, true, 10.0)

        // Write multiple structs through zlib transport using JSON protocol
        innerStruct1.write(protocol)
        innerStruct2.write(protocol)
        outerStruct.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readInner1 = TestStruct.read(protocol)
        let readInner2 = TestStruct.read(protocol)
        let readOuter = TestStruct.read(protocol)

        // Verify struct fields match
        @Assert(innerStruct1.stringField, readInner1.stringField)
        @Assert(innerStruct1.intField, readInner1.intField)
        @Assert(innerStruct2.stringField, readInner2.stringField)
        @Assert(innerStruct2.intField, readInner2.intField)
        @Assert(outerStruct.stringField, readOuter.stringField)
        @Assert(outerStruct.intField, readOuter.intField)
    }

    @TestCase
    func testMixedDataTypesWithJSON(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Write different data types in sequence
        let testStruct = TestStruct("test", 42, true, 3.14)
        let intList = TList<Int32>()
        intList.add(1)
        intList.add(2)
        intList.add(3)
        let stringMap = TMap<String, String>()
        stringMap.add("hello", "world")
        stringMap.add("foo", "bar")
        let stringUnion = SomeUnion("TestUnion")
        stringUnion.setStringThing("union value")

        // Write all through zlib transport using JSON protocol
        testStruct.write(protocol)
        intList.write(protocol)
        stringMap.write(protocol)
        stringUnion.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readStruct = TestStruct.read(protocol)
        let readList = TList<Int32>.read(protocol)
        let readMap = TMap<String, String>.read(protocol)
        let readUnion = SomeUnion.read(protocol)

        // Verify data matches
        @Assert(testStruct.stringField, readStruct.stringField)
        @Assert(testStruct.intField, readStruct.intField)
        @Assert(intList.size, readList.size)
        @Assert(stringMap.size, readMap.size)
        @Assert(stringUnion.getStringThing(), readUnion.getStringThing())
    }

    @TestCase
    func testConcurrentOperationsWithJSON(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Write multiple data sets
        let struct1 = TestStruct("first", 1, true, 1.1)
        let struct2 = TestStruct("second", 2, false, 2.2)
        let struct3 = TestStruct("third", 3, true, 3.3)

        struct1.write(protocol)
        zlibTransport.flush()
        let readStruct1 = TestStruct.read(protocol)

        struct2.write(protocol)
        zlibTransport.flush()
        let readStruct2 = TestStruct.read(protocol)

        struct3.write(protocol)
        zlibTransport.flush()

        // Verify multiple writes occurred
        @Assert(underlying.getSize() > 0, true)

        // Read back
        let readStruct3 = TestStruct.read(protocol)

        @Assert(struct1.stringField, readStruct1.stringField)
        @Assert(struct1.intField, readStruct1.intField)
        @Assert(struct2.stringField, readStruct2.stringField)
        @Assert(struct2.intField, readStruct2.intField)
        @Assert(struct3.stringField, readStruct3.stringField)
        @Assert(struct3.intField, readStruct3.intField)
    }

    @TestCase
    func testLargeStructSerialization(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Create a struct with large string field
        let largeString = "x" * 1000 // 1000 character string
        let largeStruct = TestStruct(largeString, 999, true, 99.99)

        // Write struct through zlib transport using JSON protocol
        largeStruct.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readStruct = TestStruct.read(protocol)

        // Verify struct fields match
        @Assert(largeStruct.stringField, readStruct.stringField)
        @Assert(largeStruct.intField, readStruct.intField)
        @Assert(largeStruct.boolField, readStruct.boolField)
        @Assert(largeStruct.doubleField, readStruct.doubleField)
    }

    @TestCase
    func testSpecialCharactersInStruct(): Unit {
        let underlying = TByteArrayTransport()
        let zlibTransport = TZlibTransport(underlying)
        let protocol = TJSONProtocol(zlibTransport)

        // Create struct with special characters
        let specialString = "Hello, 世界! 🌍\n\t\r"
        let specialStruct = TestStruct(specialString, -42, true, -3.14)

        // Write struct through zlib transport using JSON protocol
        specialStruct.write(protocol)
        zlibTransport.flush()

        // Verify frame was written
        @Assert(underlying.getSize() > 0, true)

        // Read back through zlib transport using JSON protocol
        let readStruct = TestStruct.read(protocol)

        // Verify struct fields match
        @Assert(specialStruct.stringField, readStruct.stringField)
        @Assert(specialStruct.intField, readStruct.intField)
        @Assert(specialStruct.boolField, readStruct.boolField)
        @Assert(specialStruct.doubleField, readStruct.doubleField)
    }
}
