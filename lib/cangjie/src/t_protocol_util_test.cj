package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

@Test
class TProtocolUtilTest {
    @TestCase
    public func testDefaultMaxSkipDepth(): Unit {
        let maxDepth: Int32 = TProtocolUtil.getMaxSkipDepth()
        @Assert(Int32.Max, maxDepth)
    }

    @TestCase
    public func testSetMaxSkipDepth(): Unit {
        let newDepth: Int32 = 10
        TProtocolUtil.setMaxSkipDepth(newDepth)
        @Assert(newDepth, TProtocolUtil.getMaxSkipDepth())

        // Reset to default
        TProtocolUtil.setMaxSkipDepth(Int32.Max)
        @Assert(Int32.Max, TProtocolUtil.getMaxSkipDepth())
    }

    @TestCase
    public func testSetMaxSkipDepthWithZero(): Unit {
        TProtocolUtil.setMaxSkipDepth(0)
        @Assert(0, TProtocolUtil.getMaxSkipDepth())

        // Reset to default
        TProtocolUtil.setMaxSkipDepth(Int32.Max)
        @Assert(Int32.Max, TProtocolUtil.getMaxSkipDepth())
    }

    @TestCase
    public func testSetMaxSkipDepthWithNegative(): Unit {
        TProtocolUtil.setMaxSkipDepth(-5)
        @Assert(-5, TProtocolUtil.getMaxSkipDepth())

        // Reset to default
        TProtocolUtil.setMaxSkipDepth(Int32.Max)
        @Assert(Int32.Max, TProtocolUtil.getMaxSkipDepth())
    }

    @TestCase
    public func testSetMaxSkipDepthWithLargeValue(): Unit {
        let largeDepth: Int32 = 1000000
        TProtocolUtil.setMaxSkipDepth(largeDepth)
        @Assert(largeDepth, TProtocolUtil.getMaxSkipDepth())

        // Reset to default
        TProtocolUtil.setMaxSkipDepth(Int32.Max)
        @Assert(Int32.Max, TProtocolUtil.getMaxSkipDepth())
    }

    @TestCase
    public func testSkipBool(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a boolean value
        protocol.writeBool(true)

        // Skip the boolean value
        TProtocolUtil.skip(protocol, TType.BOOL.toByte())

        // Verify transport is at end
        @Assert(1, transport.getReadPosition())
    }

    @TestCase
    public func testSkipByte(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a byte value
        protocol.writeByte(42u8)

        // Skip the byte value
        TProtocolUtil.skip(protocol, TType.BYTE.toByte())

        // Verify transport is at end
        @Assert(1, transport.getReadPosition())
    }

    @TestCase
    public func testSkipInt16(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write an Int16 value
        protocol.writeInt16(1234i16)

        // Skip the Int16 value
        TProtocolUtil.skip(protocol, TType.I16.toByte())

        // Verify transport is at end
        @Assert(2, transport.getReadPosition())
    }

    @TestCase
    public func testSkipInt32(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write an Int32 value
        protocol.writeInt32(123456789i32)

        // Skip the Int32 value
        TProtocolUtil.skip(protocol, TType.I32.toByte())

        // Verify transport is at end
        @Assert(4, transport.getReadPosition())
    }

    @TestCase
    public func testSkipInt64(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write an Int64 value
        protocol.writeInt64(1234567890123456789i64)

        // Skip the Int64 value
        TProtocolUtil.skip(protocol, TType.I64.toByte())

        // Verify transport is at end
        @Assert(8, transport.getReadPosition())
    }

    @TestCase
    public func testSkipFloat64(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a Float64 value
        protocol.writeFloat64(3.14159)

        // Skip the Float64 value
        TProtocolUtil.skip(protocol, TType.DOUBLE.toByte())

        // Verify transport is at end
        @Assert(8, transport.getReadPosition())
    }

    @TestCase
    public func testSkipString(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a string value
        protocol.writeString("Hello, World!")

        // Skip the string value
        TProtocolUtil.skip(protocol, TType.STRING.toByte())

        // Verify transport is at end
        @Assert(17, transport.getReadPosition())
    }

    @TestCase
    public func testSkipBinary(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write binary data
        let binaryData: Data = [1u8, 2u8, 3u8, 4u8, 5u8]
        protocol.writeBinary(binaryData)

        // Skip the binary data
        TProtocolUtil.skip(protocol, TType.STRING.toByte())

        // Verify transport is at end
        @Assert(9, transport.getReadPosition())
    }

    @TestCase
    public func testSkipEmptyStruct(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write an empty struct
        protocol.writeStructBegin("EmptyStruct")
        protocol.writeFieldStop()
        protocol.writeStructEnd()

        // Skip the struct
        TProtocolUtil.skip(protocol, TType.STRUCT.toByte())

        // Verify transport is at end
        @Assert(1, transport.getReadPosition())
    }

    @TestCase
    public func testSkipStructWithFields(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a struct with fields
        protocol.writeStructBegin("TestStruct")
        protocol.writeFieldBegin(TField("field1", TType.I32, 1))
        protocol.writeInt32(42)
        protocol.writeFieldEnd()
        protocol.writeFieldBegin(TField("field2", TType.STRING, 2))
        protocol.writeString("test")
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()

        // Skip the struct
        TProtocolUtil.skip(protocol, TType.STRUCT.toByte())

        // Verify transport is at end
        @Assert(19, transport.getReadPosition())
    }

    @TestCase
    public func testSkipMap(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a map
        protocol.writeMapBegin(TType.I32, TType.STRING, 2)
        protocol.writeInt32(1)
        protocol.writeString("one")
        protocol.writeInt32(2)
        protocol.writeString("two")
        protocol.writeMapEnd()

        // Skip the map
        TProtocolUtil.skip(protocol, TType.MAP.toByte())

        // Verify transport is at end
        @Assert(28, transport.getReadPosition())
    }

    @TestCase
    public func testSkipSet(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a set
        protocol.writeSetBegin(TType.I32, 3)
        protocol.writeInt32(1)
        protocol.writeInt32(2)
        protocol.writeInt32(3)
        protocol.writeSetEnd()

        // Skip the set
        TProtocolUtil.skip(protocol, TType.SET.toByte())

        // Verify transport is at end
        @Assert(17, transport.getReadPosition())
    }

    @TestCase
    public func testSkipList(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a list
        protocol.writeListBegin(TType.STRING, 2)
        protocol.writeString("item1")
        protocol.writeString("item2")
        protocol.writeListEnd()

        // Skip the list
        TProtocolUtil.skip(protocol, TType.LIST.toByte())

        // Verify transport is at end
        @Assert(23, transport.getReadPosition())
    }

    @TestCase
    public func testSkipWithCustomDepth(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a struct with nested struct
        protocol.writeStructBegin("OuterStruct")
        protocol.writeFieldBegin(TField("nested", TType.STRUCT, 1))
        protocol.writeStructBegin("NestedStruct")
        protocol.writeFieldBegin(TField("value", TType.I32, 1))
        protocol.writeInt32(42)
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()

        TProtocolUtil.skip(protocol, TType.STRUCT.toByte(), 3)

        // Verify transport is at end
        @Assert(12, transport.getReadPosition())
    }

    @TestCase
    public func testSkipWithZeroDepth(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a simple value
        protocol.writeInt32(42)

        // Skip with depth 0 (should throw exception)
        try {
            TProtocolUtil.skip(protocol, TType.I32.toByte(), 0)
            @Assert(false, true) // Should not reach here
        } catch (e: TException) {
            @Assert("Maximum skip depth exceeded", e.message)
        }
    }

    @TestCase
    public func testSkipWithNegativeDepth(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a simple value
        protocol.writeInt32(42)

        // Skip with negative depth (should throw exception)
        try {
            TProtocolUtil.skip(protocol, TType.I32.toByte(), -1)
            @Assert(false, true) // Should not reach here
        } catch (e: TException) {
            @Assert("Maximum skip depth exceeded", e.message)
        }
    }

    @TestCase
    public func testSkipWithLargeDepth(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write a simple value
        protocol.writeInt32(42)

        // Skip with large depth
        TProtocolUtil.skip(protocol, TType.I32.toByte(), 1000000)

        // Verify transport is at end
        @Assert(4, transport.getReadPosition())
    }

    @TestCase
    public func testSkipUnrecognizedType(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Try to skip unrecognized type
        try {
            TProtocolUtil.skip(protocol, 99u8) // Invalid type
            @Assert(false, true) // Should not reach here
        } catch (e: TProtocolException) {
            @Assert(TProtocolException.INVALID_DATA, e.getType())
            @Assert("Unrecognized type 99", e.message)
        }
    }

    @TestCase
    public func testSkipMultipleValues(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write multiple values
        protocol.writeInt32(42)
        protocol.writeString("test")
        protocol.writeBool(true)
        protocol.writeFloat64(3.14)

        // Skip all values
        TProtocolUtil.skip(protocol, TType.I32.toByte())
        TProtocolUtil.skip(protocol, TType.STRING.toByte())
        TProtocolUtil.skip(protocol, TType.BOOL.toByte())
        TProtocolUtil.skip(protocol, TType.DOUBLE.toByte())

        // Verify transport is at end
        @Assert(21, transport.getReadPosition())
    }

    @TestCase
    public func testSkipNestedStructures(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write nested structures
        protocol.writeStructBegin("OuterStruct")
        protocol.writeFieldBegin(TField("map", TType.MAP, 1))
        protocol.writeMapBegin(TType.I32, TType.STRING, 1)
        protocol.writeInt32(1)
        protocol.writeString("value")
        protocol.writeMapEnd()
        protocol.writeFieldEnd()
        protocol.writeFieldBegin(TField("list", TType.LIST, 2))
        protocol.writeListBegin(TType.I32, 2)
        protocol.writeInt32(10)
        protocol.writeInt32(20)
        protocol.writeListEnd()
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()

        // Skip the nested structure
        TProtocolUtil.skip(protocol, TType.STRUCT.toByte())

        // Verify transport is at end
        @Assert(39, transport.getReadPosition())
    }

    @TestCase
    public func testSkipWithDepthLimit(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write deeply nested structure
        protocol.writeStructBegin("Level1")
        protocol.writeFieldBegin(TField("level2", TType.STRUCT, 1))
        protocol.writeStructBegin("Level2")
        protocol.writeFieldBegin(TField("level3", TType.STRUCT, 1))
        protocol.writeStructBegin("Level3")
        protocol.writeFieldBegin(TField("value", TType.I32, 1))
        protocol.writeInt32(42)
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()

        TProtocolUtil.skip(protocol, TType.STRUCT.toByte(), 4)

        // Verify transport is at end
        @Assert(16, transport.getReadPosition())
    }

    @TestCase
    public func testSkipComplexNestedStructure(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write complex nested structure
        protocol.writeStructBegin("ComplexStruct")
        protocol.writeFieldBegin(TField("map", TType.MAP, 1))
        protocol.writeMapBegin(TType.STRING, TType.STRUCT, 1)
        protocol.writeString("nested")
        protocol.writeStructBegin("NestedStruct")
        protocol.writeFieldBegin(TField("set", TType.SET, 1))
        protocol.writeSetBegin(TType.I32, 2)
        protocol.writeInt32(1)
        protocol.writeInt32(2)
        protocol.writeSetEnd()
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()
        protocol.writeMapEnd()
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()

        // Skip the complex structure
        TProtocolUtil.skip(protocol, TType.STRUCT.toByte())

        // Verify transport is at end
        @Assert(37, transport.getReadPosition())
    }

    @TestCase
    public func testSkipWithProtocolState(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write data
        protocol.writeInt32(42)
        protocol.writeString("test")

        // Skip first value
        TProtocolUtil.skip(protocol, TType.I32.toByte())

        // Verify transport still has data
        @Assert(true, Int64(transport.getSize()) > 0)

        // Skip second value
        TProtocolUtil.skip(protocol, TType.STRING.toByte())

        // Verify transport is now empty
        @Assert(12, transport.getReadPosition())
    }

    @TestCase
    public func testSkipWithTransportOperations(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write data
        protocol.writeInt32(42)
        protocol.writeString("test")
        protocol.writeBool(true)

        // Skip values one by one
        TProtocolUtil.skip(protocol, TType.I32.toByte())
        @Assert(true, Int64(transport.getSize()) > 0)

        TProtocolUtil.skip(protocol, TType.STRING.toByte())
        @Assert(true, Int64(transport.getSize()) > 0)

        TProtocolUtil.skip(protocol, TType.BOOL.toByte())
        @Assert(13, transport.getReadPosition())
    }

    @TestCase
    public func testSkipWithLargeData(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write large data
        let largeString = String(Array<Rune>(10000) {i => Rune((i % 26) + 97)})
        protocol.writeString(largeString)

        // Skip the large string
        TProtocolUtil.skip(protocol, TType.STRING.toByte())

        // Verify transport is at end
        @Assert(10004, transport.getReadPosition())
    }

    @TestCase
    public func testSkipWithBinaryData(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write binary data
        let binaryData = Array<Byte>(1000) {_ => UInt8(0x03)}
        protocol.writeBinary(binaryData)

        // Skip the binary data
        TProtocolUtil.skip(protocol, TType.STRING.toByte())

        // Verify transport is at end
        @Assert(1004, transport.getReadPosition())
    }

    @TestCase
    public func testSkipWithMixedTypes(): Unit {
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Write mixed types
        protocol.writeBool(false)
        protocol.writeByte(255u8)
        protocol.writeInt16(-32768i16)
        protocol.writeInt32(2147483647i32)
        protocol.writeInt64(9223372036854775807i64)
        protocol.writeFloat64(2.718281828459045)
        protocol.writeString("mixed types test")

        // Skip all types
        TProtocolUtil.skip(protocol, TType.BOOL.toByte())
        TProtocolUtil.skip(protocol, TType.BYTE.toByte())
        TProtocolUtil.skip(protocol, TType.I16.toByte())
        TProtocolUtil.skip(protocol, TType.I32.toByte())
        TProtocolUtil.skip(protocol, TType.I64.toByte())
        TProtocolUtil.skip(protocol, TType.DOUBLE.toByte())
        TProtocolUtil.skip(protocol, TType.STRING.toByte())

        // Verify transport is at end
        @Assert(44, transport.getReadPosition())
    }
}
