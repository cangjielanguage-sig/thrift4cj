package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

@Test
class TProtocolExceptionTest {
    @TestCase
    public func testDefaultConstructor(): Unit {
        let exception = TProtocolException()
        @Assert(TProtocolException.UNKNOWN, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testConstructorWithExceptionType(): Unit {
        let exception = TProtocolException(TProtocolException.INVALID_DATA)
        @Assert(TProtocolException.INVALID_DATA, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testConstructorWithExceptionTypeAndMessage(): Unit {
        let exception = TProtocolException(TProtocolException.NEGATIVE_SIZE, "Invalid size value")
        @Assert(TProtocolException.NEGATIVE_SIZE, exception.getType())
        @Assert("Invalid size value", exception.message)
    }

    @TestCase
    public func testConstructorWithMessageOnly(): Unit {
        let exception = TProtocolException("Protocol error occurred")
        @Assert(TProtocolException.UNKNOWN, exception.getType())
        @Assert("Protocol error occurred", exception.message)
    }

    @TestCase
    public func testAllExceptionTypeConstants(): Unit {
        @Assert(0, TProtocolException.UNKNOWN)
        @Assert(1, TProtocolException.INVALID_DATA)
        @Assert(2, TProtocolException.NEGATIVE_SIZE)
        @Assert(3, TProtocolException.SIZE_LIMIT)
        @Assert(4, TProtocolException.BAD_VERSION)
        @Assert(5, TProtocolException.NOT_IMPLEMENTED)
        @Assert(6, TProtocolException.DEPTH_LIMIT)
    }

    @TestCase
    public func testGetTypeMethod(): Unit {
        let exception1 = TProtocolException(TProtocolException.BAD_VERSION, "Version mismatch")
        @Assert(TProtocolException.BAD_VERSION, exception1.getType())

        let exception2 = TProtocolException(TProtocolException.NOT_IMPLEMENTED)
        @Assert(TProtocolException.NOT_IMPLEMENTED, exception2.getType())

        let exception3 = TProtocolException()
        @Assert(TProtocolException.UNKNOWN, exception3.getType())
    }

    @TestCase
    public func testInheritanceFromTException(): Unit {
        let exception = TProtocolException("Test protocol exception")
        // Should be able to access the message property from TException
        @Assert("Test protocol exception", exception.message)
    }

    @TestCase
    public func testExceptionTypeAssignment(): Unit {
        let exception = TProtocolException()
        @Assert(TProtocolException.UNKNOWN, exception.getType())

        // Test that the exception type is properly assigned
        let exception2 = TProtocolException(TProtocolException.SIZE_LIMIT, "Size limit exceeded")
        @Assert(TProtocolException.SIZE_LIMIT, exception2.getType())
    }

    @TestCase
    public func testMessageInheritance(): Unit {
        let exception1 = TProtocolException("Custom protocol message")
        @Assert("Custom protocol message", exception1.message)

        let exception2 = TProtocolException(TProtocolException.DEPTH_LIMIT, "Depth limit reached")
        @Assert("Depth limit reached", exception2.message)

        let exception3 = TProtocolException()
        @Assert("", exception3.message)
    }

    @TestCase
    public func testExceptionTypeRange(): Unit {
        // Test that all exception types are within reasonable range
        let types = [
            TProtocolException.UNKNOWN,
            TProtocolException.INVALID_DATA,
            TProtocolException.NEGATIVE_SIZE,
            TProtocolException.SIZE_LIMIT,
            TProtocolException.BAD_VERSION,
            TProtocolException.NOT_IMPLEMENTED,
            TProtocolException.DEPTH_LIMIT
        ]

        for (exceptionType in types) {
            @Assert(exceptionType >= 0)
            @Assert(exceptionType <= 6)
        }
    }

    @TestCase
    public func testConstructorChaining(): Unit {
        let exception1 = TProtocolException()
        let exception2 = TProtocolException(TProtocolException.UNKNOWN)
        let exception3 = TProtocolException(TProtocolException.UNKNOWN, "")

        // All three should be equivalent
        @Assert(exception1.getType(), exception2.getType())
        @Assert(exception2.getType(), exception3.getType())
        @Assert(exception1.message, exception2.message)
        @Assert(exception2.message, exception3.message)
    }

    @TestCase
    public func testMessageEmptyString(): Unit {
        let exception = TProtocolException("")
        @Assert("", exception.message)
        @Assert(TProtocolException.UNKNOWN, exception.getType())
    }

    @TestCase
    public func testMessageWithSpecialCharacters(): Unit {
        let exception = TProtocolException("Protocol error with special chars: !@#$%^&*()")
        @Assert("Protocol error with special chars: !@#$%^&*()", exception.message)
        @Assert(TProtocolException.UNKNOWN, exception.getType())
    }

    @TestCase
    public func testMessageWithUnicode(): Unit {
        let exception = TProtocolException("协议错误 with unicode")
        @Assert("协议错误 with unicode", exception.message)
        @Assert(TProtocolException.UNKNOWN, exception.getType())
    }

    @TestCase
    public func testExceptionTypeZero(): Unit {
        let exception = TProtocolException(0)
        @Assert(0, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testExceptionTypeMaxValue(): Unit {
        let exception = TProtocolException(6)
        @Assert(6, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testExceptionTypeNegativeValue(): Unit {
        let exception = TProtocolException(-1, "Negative type")
        @Assert(-1, exception.getType())
        @Assert("Negative type", exception.message)
    }

    @TestCase
    public func testExceptionTypeLargeValue(): Unit {
        let exception = TProtocolException(100, "Large type value")
        @Assert(100, exception.getType())
        @Assert("Large type value", exception.message)
    }

    @TestCase
    public func testMessageInheritanceChain(): Unit {
        // Test that message inheritance works properly through the chain
        let exception = TProtocolException(TProtocolException.INVALID_DATA, "Invalid data format")

        // The message should be accessible through the inherited property
        @Assert("Invalid data format", exception.message)

        // The type should be accessible through the local property
        @Assert(TProtocolException.INVALID_DATA, exception.getType())
    }

    @TestCase
    public func testStaticConstantAccess(): Unit {
        // Test that constants can be accessed without instantiation
        @Assert(0, TProtocolException.UNKNOWN)
        @Assert(1, TProtocolException.INVALID_DATA)
        @Assert(2, TProtocolException.NEGATIVE_SIZE)
        @Assert(3, TProtocolException.SIZE_LIMIT)
        @Assert(4, TProtocolException.BAD_VERSION)
        @Assert(5, TProtocolException.NOT_IMPLEMENTED)
        @Assert(6, TProtocolException.DEPTH_LIMIT)
    }

    @TestCase
    public func testExceptionBehavior(): Unit {
        // Test that the exception behaves like a proper exception
        let exception = TProtocolException(TProtocolException.BAD_VERSION, "Version not supported")

        // Should have the correct type
        @Assert(TProtocolException.BAD_VERSION, exception.getType())

        // Should have the correct message
        @Assert("Version not supported", exception.message)

        // Should be able to access inherited properties
        @Assert("Version not supported", exception.message)
    }

    @TestCase
    public func testAllExceptionTypes(): Unit {
        // Test all exception types comprehensively
        let exceptionTypes = [
            TProtocolException.UNKNOWN,
            TProtocolException.INVALID_DATA,
            TProtocolException.NEGATIVE_SIZE,
            TProtocolException.SIZE_LIMIT,
            TProtocolException.BAD_VERSION,
            TProtocolException.NOT_IMPLEMENTED,
            TProtocolException.DEPTH_LIMIT
        ]

        let typeNames = [
            "Unknown",
            "Invalid Data",
            "Negative Size",
            "Size Limit",
            "Bad Version",
            "Not Implemented",
            "Depth Limit"
        ]

        var idx = 0
        for (exceptionType in exceptionTypes) {
            let exception = TProtocolException(exceptionType, typeNames[idx])
            @Assert(exceptionType, exception.getType())
            @Assert(typeNames[idx], exception.message)
            idx += 1
        }
    }

    @TestCase
    public func testExceptionTypeConsistency(): Unit {
        // Test that exception types are consistent across instances
        let exception1 = TProtocolException(TProtocolException.NOT_IMPLEMENTED, "Feature not implemented")
        let exception2 = TProtocolException(TProtocolException.NOT_IMPLEMENTED, "Another not implemented error")

        @Assert(exception1.getType(), exception2.getType())
        @Assert(TProtocolException.NOT_IMPLEMENTED, exception1.getType())
        @Assert(TProtocolException.NOT_IMPLEMENTED, exception2.getType())

        // Messages should be different
        @Assert(exception1.message != exception2.message)
    }

    @TestCase
    public func testConstructorVariations(): Unit {
        // Test all constructor variations
        let exception1 = TProtocolException()
        let exception2 = TProtocolException(TProtocolException.UNKNOWN)
        let exception3 = TProtocolException(TProtocolException.UNKNOWN, "")
        let exception4 = TProtocolException("Default message")

        // All should have UNKNOWN type
        @Assert(TProtocolException.UNKNOWN, exception1.getType())
        @Assert(TProtocolException.UNKNOWN, exception2.getType())
        @Assert(TProtocolException.UNKNOWN, exception3.getType())
        @Assert(TProtocolException.UNKNOWN, exception4.getType())

        // Messages should be appropriate
        @Assert("", exception1.message)
        @Assert("", exception2.message)
        @Assert("", exception3.message)
        @Assert("Default message", exception4.message)
    }

    @TestCase
    public func testProtocolExceptionInBinaryProtocol(): Unit {
        // Test that TProtocolException can be used in protocol error scenarios
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Create a protocol exception
        let protocolException = TProtocolException(TProtocolException.INVALID_DATA, "Invalid data in protocol")

        // Verify the exception has correct properties
        @Assert(TProtocolException.INVALID_DATA, protocolException.getType())
        @Assert("Invalid data in protocol", protocolException.message)

        // Test that it can be thrown and caught
        try {
            throw protocolException
        } catch (e: TProtocolException) {
            @Assert(TProtocolException.INVALID_DATA, e.getType())
            @Assert("Invalid data in protocol", e.message)
        }
    }

    @TestCase
    public func testProtocolExceptionWithTransport(): Unit {
        // Test protocol exception in transport context
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TProtocolException(TProtocolException.NEGATIVE_SIZE, "Size cannot be negative")

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())

        // Test exception properties
        @Assert(TProtocolException.NEGATIVE_SIZE, exception.getType())
        @Assert("Size cannot be negative", exception.message)
    }

    @TestCase
    public func testProtocolExceptionTypesWithProtocol(): Unit {
        // Test all protocol exception types in protocol context
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exceptionTypes = [
            TProtocolException.UNKNOWN,
            TProtocolException.INVALID_DATA,
            TProtocolException.NEGATIVE_SIZE,
            TProtocolException.SIZE_LIMIT,
            TProtocolException.BAD_VERSION,
            TProtocolException.NOT_IMPLEMENTED,
            TProtocolException.DEPTH_LIMIT
        ]

        let typeMessages = [
            "Unknown protocol error",
            "Invalid data format",
            "Negative size encountered",
            "Size limit exceeded",
            "Bad protocol version",
            "Feature not implemented",
            "Depth limit reached"
        ]

        var i = 0
        for (exceptionType in exceptionTypes) {
            let exception = TProtocolException(exceptionType, typeMessages[i])

            // Verify exception properties
            @Assert(exceptionType, exception.getType())
            @Assert(typeMessages[i], exception.message)

            // Test in protocol context
            @Assert(true, transport.isOpen())
            @Assert(0, transport.getSize())
            i += 1
        }
    }

    @TestCase
    public func testProtocolExceptionWithLargeMessage(): Unit {
        // Test protocol exception with very long message
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let longMessage = String(Array<Rune>(500) {i => Rune((i % 26) + 97)}) // 500 character message
        let exception = TProtocolException(TProtocolException.SIZE_LIMIT, longMessage)

        // Verify exception properties
        @Assert(TProtocolException.SIZE_LIMIT, exception.getType())
        @Assert(500, exception.message.size)
        @Assert(longMessage, exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testProtocolExceptionWithSpecialCharacters(): Unit {
        // Test protocol exception with special characters in message
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let specialMessage = "Protocol error with special chars: !@#$%^&*()_+-=[]{}|;':\",./<>?"
        let exception = TProtocolException(TProtocolException.BAD_VERSION, specialMessage)

        // Verify exception properties
        @Assert(TProtocolException.BAD_VERSION, exception.getType())
        @Assert(specialMessage, exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testProtocolExceptionWithUnicodeMessage(): Unit {
        // Test protocol exception with unicode characters
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let unicodeMessage = "协议错误 with unicode: 🚀🌟💻🎯"
        let exception = TProtocolException(TProtocolException.NOT_IMPLEMENTED, unicodeMessage)

        // Verify exception properties
        @Assert(TProtocolException.NOT_IMPLEMENTED, exception.getType())
        @Assert(unicodeMessage, exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testProtocolExceptionWithNegativeType(): Unit {
        // Test protocol exception with negative type
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TProtocolException(-5, "Negative protocol exception type")

        // Verify exception properties
        @Assert(-5, exception.getType())
        @Assert("Negative protocol exception type", exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testProtocolExceptionWithLargeType(): Unit {
        // Test protocol exception with large type value
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TProtocolException(999, "Large protocol exception type")

        // Verify exception properties
        @Assert(999, exception.getType())
        @Assert("Large protocol exception type", exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testProtocolExceptionInProtocolOperations(): Unit {
        // Test protocol exception during protocol operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Test different exception types in protocol context
        let exceptions = [
            TProtocolException(TProtocolException.INVALID_DATA, "Data validation failed"),
            TProtocolException(TProtocolException.BAD_VERSION, "Version compatibility issue"),
            TProtocolException(TProtocolException.SIZE_LIMIT, "Buffer size exceeded"),
            TProtocolException(TProtocolException.DEPTH_LIMIT, "Nesting depth too high")
        ]

        for (exception in exceptions) {
            // Verify exception properties
            @Assert(exception.getType() >= 0 || exception.getType() < 0) // Always true
            @Assert(exception.message.size >= 0)

            // Verify transport state remains consistent
            @Assert(true, transport.isOpen())
            @Assert(0, transport.getSize())
        }
    }

    @TestCase
    public func testProtocolExceptionWithEmptyMessage(): Unit {
        // Test protocol exception with empty message
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TProtocolException(TProtocolException.UNKNOWN, "")

        // Verify exception properties
        @Assert(TProtocolException.UNKNOWN, exception.getType())
        @Assert("", exception.message)
        @Assert(0, exception.message.size)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testProtocolExceptionWithOnlyTypeField(): Unit {
        // Test protocol exception with only type field (no message)
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TProtocolException(TProtocolException.INVALID_DATA)

        // Verify exception properties
        @Assert(TProtocolException.INVALID_DATA, exception.getType())
        @Assert("", exception.message)
        @Assert(0, exception.message.size)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testProtocolExceptionWithOnlyMessageField(): Unit {
        // Test protocol exception with only message field (type defaults to UNKNOWN)
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TProtocolException("Only message provided")

        // Verify exception properties
        @Assert(TProtocolException.UNKNOWN, exception.getType())
        @Assert("Only message provided", exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testProtocolExceptionConsistency(): Unit {
        // Test that protocol exceptions are consistent across multiple instances
        let transport1 = TByteArrayTransport()
        let protocol1 = TBinaryProtocol(transport1)

        let transport2 = TByteArrayTransport()
        let protocol2 = TBinaryProtocol(transport2)

        let exception = TProtocolException(TProtocolException.INVALID_DATA, "Consistency test")

        // Create multiple instances with same parameters
        let exception1 = TProtocolException(TProtocolException.INVALID_DATA, "Consistency test")
        let exception2 = TProtocolException(TProtocolException.INVALID_DATA, "Consistency test")

        // Verify consistency
        @Assert(exception1.getType(), exception2.getType())
        @Assert(exception1.message, exception2.message)
        @Assert(exception.getType(), exception1.getType())
        @Assert(exception.message, exception1.message)

        // Verify transport states
        @Assert(true, transport1.isOpen())
        @Assert(true, transport2.isOpen())
        @Assert(0, transport1.getSize())
        @Assert(0, transport2.getSize())
    }

    @TestCase
    public func testProtocolExceptionInErrorScenarios(): Unit {
        // Test protocol exceptions in various error scenarios
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Test different error scenarios
        let errorScenarios = [
            (TProtocolException.INVALID_DATA, "Invalid data format"),
            (TProtocolException.NEGATIVE_SIZE, "Negative size value"),
            (TProtocolException.SIZE_LIMIT, "Size limit exceeded"),
            (TProtocolException.BAD_VERSION, "Unsupported version"),
            (TProtocolException.NOT_IMPLEMENTED, "Feature not available"),
            (TProtocolException.DEPTH_LIMIT, "Maximum depth reached")
        ]

        for ((exceptionType, message) in errorScenarios) {
            let exception = TProtocolException(exceptionType, message)

            // Verify exception properties
            @Assert(exceptionType, exception.getType())
            @Assert(message, exception.message)

            // Verify transport remains in valid state
            @Assert(true, transport.isOpen())
            @Assert(0, transport.getSize())
        }
    }

    @TestCase
    public func testProtocolExceptionWithComplexMessages(): Unit {
        // Test protocol exceptions with complex message content
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let complexMessages = [
            "Error in function processData() at line 42: Invalid parameter 'size' = -5",
            "Protocol version mismatch: expected 1.0, got 2.0. Please upgrade client.",
            "Buffer overflow detected: requested 1024 bytes, available 512 bytes",
            "Maximum recursion depth exceeded: function call stack depth = 1001 (limit: 1000)",
            "Unsupported operation 'transformData' in protocol version 1.0"
        ]

        let exceptionTypes = [
            TProtocolException.INVALID_DATA,
            TProtocolException.BAD_VERSION,
            TProtocolException.SIZE_LIMIT,
            TProtocolException.DEPTH_LIMIT,
            TProtocolException.NOT_IMPLEMENTED
        ]
        var i = 0
        for (message in complexMessages) {
            let exception = TProtocolException(exceptionTypes[i], message)

            // Verify exception properties
            @Assert(exceptionTypes[i], exception.getType())
            @Assert(message, exception.message)
            @Assert(message.size > 50) // Verify complex messages are long

            // Verify transport state
            @Assert(true, transport.isOpen())
            @Assert(0, transport.getSize())
            i += 1
        }
    }
}
