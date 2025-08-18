package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

@Test
class TFieldTest {
    @TestCase
    public func testDefaultConstructor(): Unit {
        let field = TField()
        @Assert(String.empty, field.name)
        @Assert(TType.STOP, field.fieldType)
        @Assert(0, field.id)
    }

    @TestCase
    public func testParameterizedConstructor(): Unit {
        let field = TField("testField", TType.STRING, 42)
        @Assert("testField", field.name)
        @Assert(TType.STRING, field.fieldType)
        @Assert(42, field.id)
    }

    @TestCase
    public func testToStringDefaultField(): Unit {
        let field = TField()
        let result = field.toString()
        @Assert("<TField name:'' type:STOP field-id:0>", result)
    }

    @TestCase
    public func testToStringCustomField(): Unit {
        let field = TField("userName", TType.STRING, 15)
        let result = field.toString()
        @Assert("<TField name:'userName' type:STRING field-id:15>", result)
    }

    @TestCase
    public func testHashCodeConsistency(): Unit {
        let field1 = TField("test", TType.STRING, 10)
        let field2 = TField("test", TType.STRING, 10)

        let hash1 = field1.hashCode()
        let hash2 = field2.hashCode()

        @Assert(hash1, hash2)
    }

    @TestCase
    public func testEqualitySameInstance(): Unit {
        let field = TField("test", TType.BOOL, 5)
        @Assert(field == field)
    }

    @TestCase
    public func testEqualitySameValues(): Unit {
        let field1 = TField("test", TType.BOOL, 5)
        let field2 = TField("test", TType.BOOL, 5)
        @Assert(field1 == field2)
    }

    @TestCase
    public func testEqualityDifferentTypes(): Unit {
        let field1 = TField("sameName", TType.STRING, 10)
        let field2 = TField("sameName", TType.I32, 10)
        @Assert(field1 != field2)
    }

    @TestCase
    public func testEqualityDifferentIds(): Unit {
        let field1 = TField("sameName", TType.STRING, 10)
        let field2 = TField("sameName", TType.STRING, 20)
        @Assert(field1 != field2)
    }
}
