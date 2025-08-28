package exception_example

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import thrift4cj.UUID
import thrift4cj.TSet
import thrift4cj.TMap
import thrift4cj.TList

@Test
class ExceptionTest {
    @TestCase
    public func testDefaultConstructorForExceptionWithPrimitiveFields(): Unit {
        let ex = ExceptionWithPrimitiveFields()
        @Expect(42, ex.ErrorCode)
        @Expect(UUID("00000000-4444-CCCC-ffff-0123456789ab"), ex.CorrelationId)
    }

    @TestCase
    public func testConstructorForExceptionWithPrimitiveFields(): Unit {
        let ex = ExceptionWithPrimitiveFields(43, UUID("43000000-4444-CCCC-ffff-0123456789ab"))
        @Expect(43, ex.ErrorCode)
        @Expect(UUID("43000000-4444-CCCC-ffff-0123456789ab"), ex.CorrelationId)
    }

    @TestCase
    public func testConstructorWithEmptyCollections(): Unit {
        let ex = ExceptionWithCollections(42, "test", TSet<String>(), TMap<String, Int32>(), TList<Int64>())
        @Expect(42, ex.intField)
        @Expect("test", ex.stringField)
        @Expect(0, ex.setField.size)
        @Expect(0, ex.mapField.size)
        @Expect(0, ex.listField.size)
    }

    @TestCase
    public func testCollectionManipulation(): Unit {
        let ex = ExceptionWithCollections(7, "hello", TSet<String>(), TMap<String, Int32>(), TList<Int64>())

        // Add elements to collections
        ex.setField.add("a")
        ex.setField.add("b")
        ex.mapField.add("k1", 1)
        ex.mapField.add("k2", 2)
        ex.listField.add(100)
        ex.listField.add(200)

        // Verify sizes
        @Expect(2, ex.setField.size)
        @Expect(2, ex.mapField.size)
        @Expect(2, ex.listField.size)

        // Verify contents
        @Assert(ex.setField.contains("a"))
        @Assert(ex.setField.contains("b"))
        @Assert(ex.mapField.contains("k1"))
        @Assert(ex.mapField.contains("k2"))
        @Expect(1, ex.mapField.get("k1").getOrThrow())
        @Expect(2, ex.mapField.get("k2").getOrThrow())
        @Assert(ex.listField.contains(100))
        @Assert(ex.listField.contains(200))
    }

    @TestCase
    public func testEqualsAndHashCodeForCollections(): Unit {
        let ex1 = ExceptionWithCollections(7, "hello", TSet<String>(), TMap<String, Int32>(), TList<Int64>())
        let ex2 = ExceptionWithCollections(7, "hello", TSet<String>(), TMap<String, Int32>(), TList<Int64>())

        // Initially equal (empty collections)
        @Assert(ex1 == ex2)
        @Expect(ex1.hashCode(), ex2.hashCode())

        // Add same elements to both
        ex1.setField.add("test")
        ex1.mapField.add("key", 42)
        ex1.listField.add(123)

        ex2.setField.add("test")
        ex2.mapField.add("key", 42)
        ex2.listField.add(123)

        // Still equal
        @Assert(ex1 == ex2)
        @Expect(ex1.hashCode(), ex2.hashCode())

        // Add different element to ex2
        ex2.listField.add(456)

        // Now different
        @Assert(!(ex1 == ex2))
    }

    @TestCase
    public func testDifferentCollectionContents(): Unit {
        let ex1 = ExceptionWithCollections(1, "a", TSet<String>(), TMap<String, Int32>(), TList<Int64>())
        let ex2 = ExceptionWithCollections(1, "a", TSet<String>(), TMap<String, Int32>(), TList<Int64>())

        ex1.setField.add("x")
        ex2.setField.add("y")

        @Assert(!(ex1 == ex2))
    }
}
