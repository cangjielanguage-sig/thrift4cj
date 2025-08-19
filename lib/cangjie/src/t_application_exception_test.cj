package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

@Test
class TApplicationExceptionTest {
    @TestCase
    public func testDefaultConstructor(): Unit {
        let exception = TApplicationException()
        @Assert(TApplicationException.UNKNOWN, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testConstructorWithExceptionType(): Unit {
        let exception = TApplicationException(TApplicationException.BAD_SEQUENCE_ID)
        @Assert(TApplicationException.BAD_SEQUENCE_ID, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testConstructorWithExceptionTypeAndMessage(): Unit {
        let exception = TApplicationException(TApplicationException.INTERNAL_ERROR, "Internal server error")
        @Assert(TApplicationException.INTERNAL_ERROR, exception.getType())
        @Assert("Internal server error", exception.message)
    }

    @TestCase
    public func testConstructorWithMessageOnly(): Unit {
        let exception = TApplicationException("Custom error message")
        @Assert(TApplicationException.UNKNOWN, exception.getType())
        @Assert("Custom error message", exception.message)
    }

    @TestCase
    public func testAllExceptionTypeConstants(): Unit {
        @Assert(0, TApplicationException.UNKNOWN)
        @Assert(1, TApplicationException.UNKNOWN_METHOD)
        @Assert(2, TApplicationException.INVALID_MESSAGE_TYPE)
        @Assert(3, TApplicationException.WRONG_METHOD_NAME)
        @Assert(4, TApplicationException.BAD_SEQUENCE_ID)
        @Assert(5, TApplicationException.MISSING_RESULT)
        @Assert(6, TApplicationException.INTERNAL_ERROR)
        @Assert(7, TApplicationException.PROTOCOL_ERROR)
        @Assert(8, TApplicationException.INVALID_TRANSFORM)
        @Assert(9, TApplicationException.INVALID_PROTOCOL)
        @Assert(10, TApplicationException.UNSUPPORTED_CLIENT_TYPE)
    }

    @TestCase
    public func testGetTypeMethod(): Unit {
        let exception1 = TApplicationException(TApplicationException.PROTOCOL_ERROR, "Protocol error")
        @Assert(TApplicationException.PROTOCOL_ERROR, exception1.getType())

        let exception2 = TApplicationException(TApplicationException.MISSING_RESULT)
        @Assert(TApplicationException.MISSING_RESULT, exception2.getType())

        let exception3 = TApplicationException()
        @Assert(TApplicationException.UNKNOWN, exception3.getType())
    }

    @TestCase
    public func testThriftTypeMethod(): Unit {
        let thriftType = TApplicationException.thriftType()
        @Assert(TType.STRUCT, thriftType)
    }

    @TestCase
    public func testInheritanceFromTException(): Unit {
        let exception = TApplicationException("Test exception")
        // Should be able to access the message property from TException
        @Assert("Test exception", exception.message)
    }

    @TestCase
    public func testInheritanceFromTSerializable(): Unit {
        let exception = TApplicationException()
        // Should implement TSerializable interface
        // This is verified by the fact that we can call thriftType() and write()
        @Assert(TType.STRUCT, TApplicationException.thriftType())
    }

    @TestCase
    public func testExceptionTypeAssignment(): Unit {
        let exception = TApplicationException()
        @Assert(TApplicationException.UNKNOWN, exception.getType())

        // Test that the exception type is properly assigned
        let exception2 = TApplicationException(TApplicationException.INVALID_MESSAGE_TYPE, "Invalid message")
        @Assert(TApplicationException.INVALID_MESSAGE_TYPE, exception2.getType())
    }

    @TestCase
    public func testMessageInheritance(): Unit {
        let exception1 = TApplicationException("Custom message")
        @Assert("Custom message", exception1.message)

        let exception2 = TApplicationException(TApplicationException.BAD_SEQUENCE_ID, "Sequence error")
        @Assert("Sequence error", exception2.message)

        let exception3 = TApplicationException()
        @Assert("", exception3.message)
    }

    @TestCase
    public func testExceptionTypeRange(): Unit {
        // Test that all exception types are within reasonable range
        let types = [
            TApplicationException.UNKNOWN,
            TApplicationException.UNKNOWN_METHOD,
            TApplicationException.INVALID_MESSAGE_TYPE,
            TApplicationException.WRONG_METHOD_NAME,
            TApplicationException.BAD_SEQUENCE_ID,
            TApplicationException.MISSING_RESULT,
            TApplicationException.INTERNAL_ERROR,
            TApplicationException.PROTOCOL_ERROR,
            TApplicationException.INVALID_TRANSFORM,
            TApplicationException.INVALID_PROTOCOL,
            TApplicationException.UNSUPPORTED_CLIENT_TYPE
        ]

        for (exceptionType in types) {
            @Assert(exceptionType >= 0)
            @Assert(exceptionType <= 10)
        }
    }

    @TestCase
    public func testConstructorChaining(): Unit {
        let exception1 = TApplicationException()
        let exception2 = TApplicationException(TApplicationException.UNKNOWN)
        let exception3 = TApplicationException(TApplicationException.UNKNOWN, "")

        // All three should be equivalent
        @Assert(exception1.getType(), exception2.getType())
        @Assert(exception2.getType(), exception3.getType())
        @Assert(exception1.message, exception2.message)
        @Assert(exception2.message, exception3.message)
    }

    @TestCase
    public func testMessageEmptyString(): Unit {
        let exception = TApplicationException("")
        @Assert("", exception.message)
        @Assert(TApplicationException.UNKNOWN, exception.getType())
    }

    @TestCase
    public func testMessageWithSpecialCharacters(): Unit {
        let exception = TApplicationException("Error with special chars: !@#$%^&*()")
        @Assert("Error with special chars: !@#$%^&*()", exception.message)
        @Assert(TApplicationException.UNKNOWN, exception.getType())
    }

    @TestCase
    public func testMessageWithUnicode(): Unit {
        let exception = TApplicationException("错误消息 with unicode")
        @Assert("错误消息 with unicode", exception.message)
        @Assert(TApplicationException.UNKNOWN, exception.getType())
    }

    @TestCase
    public func testExceptionTypeZero(): Unit {
        let exception = TApplicationException(0)
        @Assert(0, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testExceptionTypeMaxValue(): Unit {
        let exception = TApplicationException(10)
        @Assert(10, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testExceptionTypeNegativeValue(): Unit {
        let exception = TApplicationException(-1, "Negative type")
        @Assert(-1, exception.getType())
        @Assert("Negative type", exception.message)
    }

    @TestCase
    public func testExceptionTypeLargeValue(): Unit {
        let exception = TApplicationException(100, "Large type value")
        @Assert(100, exception.getType())
        @Assert("Large type value", exception.message)
    }

    @TestCase
    public func testMessageInheritanceChain(): Unit {
        // Test that message inheritance works properly through the chain
        let exception = TApplicationException(TApplicationException.INTERNAL_ERROR, "Internal error occurred")

        // The message should be accessible through the inherited property
        @Assert("Internal error occurred", exception.message)

        // The type should be accessible through the local property
        @Assert(TApplicationException.INTERNAL_ERROR, exception.getType())
    }

    @TestCase
    public func testStaticMethodAccess(): Unit {
        // Test that static methods can be accessed without instantiation
        let thriftType = TApplicationException.thriftType()
        @Assert(TType.STRUCT, thriftType)

        // Test that constants can be accessed without instantiation
        @Assert(0, TApplicationException.UNKNOWN)
        @Assert(4, TApplicationException.BAD_SEQUENCE_ID)
        @Assert(10, TApplicationException.UNSUPPORTED_CLIENT_TYPE)
    }

    @TestCase
    public func testExceptionBehavior(): Unit {
        // Test that the exception behaves like a proper exception
        let exception = TApplicationException(TApplicationException.PROTOCOL_ERROR, "Protocol violation")

        // Should have the correct type
        @Assert(TApplicationException.PROTOCOL_ERROR, exception.getType())

        // Should have the correct message
        @Assert("Protocol violation", exception.message)

        // Should be able to access inherited properties
        @Assert("Protocol violation", exception.message)
    }

    @TestCase
    public func testWriteAndReadWithProtocol(): Unit {
        // Test basic write and read functionality
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalException = TApplicationException(TApplicationException.INTERNAL_ERROR, "Test error message")
        originalException.write(protocol)

        let readException = TApplicationException.read(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
    }

    @TestCase
    public func testWriteAndReadEmptyMessage(): Unit {
        // Test exception with empty message
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalException = TApplicationException(TApplicationException.UNKNOWN_METHOD)
        originalException.write(protocol)

        let readException = TApplicationException.read(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
        @Assert(String.empty, readException.message)
    }

    @TestCase
    public func testWriteAndReadAllExceptionTypes(): Unit {
        // Test all exception types with serialization
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exceptionTypes = [
            TApplicationException.UNKNOWN,
            TApplicationException.UNKNOWN_METHOD,
            TApplicationException.INVALID_MESSAGE_TYPE,
            TApplicationException.WRONG_METHOD_NAME,
            TApplicationException.BAD_SEQUENCE_ID,
            TApplicationException.MISSING_RESULT,
            TApplicationException.INTERNAL_ERROR,
            TApplicationException.PROTOCOL_ERROR,
            TApplicationException.INVALID_TRANSFORM,
            TApplicationException.INVALID_PROTOCOL,
            TApplicationException.UNSUPPORTED_CLIENT_TYPE
        ]

        for (exceptionType in exceptionTypes) {
            let originalException = TApplicationException(exceptionType, "Error type ${exceptionType}")
            originalException.write(protocol)

            let readException = TApplicationException.read(protocol)
            @Assert(originalException.getType(), readException.getType())
            @Assert(originalException.message, readException.message)
        }
    }

    @TestCase
    public func testWriteAndReadLongMessage(): Unit {
        // Test exception with very long message
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let longMessage = String(Array<Rune>(1000) {i => Rune((i % 26) + 97)}) // 1000 character message
        let originalException = TApplicationException(TApplicationException.INTERNAL_ERROR, longMessage)
        originalException.write(protocol)

        let readException = TApplicationException.read(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
        @Assert(1000, readException.message.size)
    }

    @TestCase
    public func testWriteAndReadSpecialCharacters(): Unit {
        // Test exception with special characters in message
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let specialMessage = "Error with special chars: !@#$%^&*()_+-=[]{}|;':\",./<>?"
        let originalException = TApplicationException(TApplicationException.PROTOCOL_ERROR, specialMessage)
        originalException.write(protocol)

        let readException = TApplicationException.read(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
    }

    @TestCase
    public func testWriteAndReadUnicodeMessage(): Unit {
        // Test exception with unicode characters
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let unicodeMessage = "错误消息 with unicode: 🚀🌟💻🎯"
        let originalException = TApplicationException(TApplicationException.INVALID_PROTOCOL, unicodeMessage)
        originalException.write(protocol)

        let readException = TApplicationException.read(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
    }

    @TestCase
    public func testWriteAndReadNegativeExceptionType(): Unit {
        // Test exception with negative type
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalException = TApplicationException(-5, "Negative exception type")
        originalException.write(protocol)

        let readException = TApplicationException.read(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
        @Assert(-5, readException.getType())
    }

    @TestCase
    public func testWriteAndReadLargeExceptionType(): Unit {
        // Test exception with large type value
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalException = TApplicationException(999, "Large exception type")
        originalException.write(protocol)

        let readException = TApplicationException.read(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
        @Assert(999, readException.getType())
    }

    @TestCase
    public func testReadFromMethod(): Unit {
        // Test the readFrom convenience method
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalException = TApplicationException(TApplicationException.MISSING_RESULT, "Missing result error")
        originalException.write(protocol)

        let readException = TApplicationException.readFrom(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
    }

    @TestCase
    public func testMultipleExceptionsInSequence(): Unit {
        // Test writing and reading multiple exceptions in sequence
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exceptions = [
            TApplicationException(TApplicationException.UNKNOWN, "First error"),
            TApplicationException(TApplicationException.INTERNAL_ERROR, "Second error"),
            TApplicationException(TApplicationException.PROTOCOL_ERROR, "Third error")
        ]

        // Write all exceptions
        for (exception in exceptions) {
            exception.write(protocol)
        }

        // Read all exceptions
        for (originalException in exceptions) {
            let readException = TApplicationException.read(protocol)
            @Assert(originalException.getType(), readException.getType())
            @Assert(originalException.message, readException.message)
        }
    }

    @TestCase
    public func testExceptionWithZeroMessage(): Unit {
        // Test exception with zero-length message
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalException = TApplicationException(TApplicationException.BAD_SEQUENCE_ID, "")
        originalException.write(protocol)

        let readException = TApplicationException.read(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
        @Assert("", readException.message)
    }

    @TestCase
    public func testExceptionWithOnlyTypeField(): Unit {
        // Test exception with only type field (no message field)
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalException = TApplicationException(TApplicationException.UNKNOWN_METHOD)
        originalException.write(protocol)

        let readException = TApplicationException.read(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
        @Assert(TApplicationException.UNKNOWN_METHOD, readException.getType())
        @Assert("", readException.message)
    }

    @TestCase
    public func testExceptionWithOnlyMessageField(): Unit {
        // Test exception with only message field (type defaults to UNKNOWN)
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let originalException = TApplicationException("Only message provided")
        originalException.write(protocol)

        let readException = TApplicationException.read(protocol)
        @Assert(originalException.getType(), readException.getType())
        @Assert(originalException.message, readException.message)
        @Assert(TApplicationException.UNKNOWN, readException.getType())
        @Assert("Only message provided", readException.message)
    }

    @TestCase
    public func testExceptionSerializationConsistency(): Unit {
        // Test that multiple serializations of the same exception produce identical results
        let transport1 = TByteArrayTransport()
        let protocol1 = TBinaryProtocol(transport1)

        let transport2 = TByteArrayTransport()
        let protocol2 = TBinaryProtocol(transport2)

        let exception = TApplicationException(TApplicationException.INTERNAL_ERROR, "Consistency test")

        // Write to both protocols
        exception.write(protocol1)
        exception.write(protocol2)

        // Compare the serialized data
        let data1 = transport1.getBuffer()
        let data2 = transport2.getBuffer()

        @Assert(data1.size, data2.size)

        // Verify the data is identical
        for (i in 0..data1.size) {
            @Assert(data1[i], data2[i])
        }
    }
}
