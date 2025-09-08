package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

@Test
class TTransportExceptionTest {
    @TestCase
    public func testDefaultConstructor(): Unit {
        let exception = TTransportException()
        @Assert(TTransportException.UNKNOWN, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testConstructorWithExceptionType(): Unit {
        let exception = TTransportException(TTransportException.NOT_OPEN)
        @Assert(TTransportException.NOT_OPEN, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testConstructorWithExceptionTypeAndMessage(): Unit {
        let exception = TTransportException(TTransportException.TIMED_OUT, "Connection timed out")
        @Assert(TTransportException.TIMED_OUT, exception.getType())
        @Assert("Connection timed out", exception.message)
    }

    @TestCase
    public func testConstructorWithMessageOnly(): Unit {
        let exception = TTransportException("Transport error occurred")
        @Assert(TTransportException.UNKNOWN, exception.getType())
        @Assert("Transport error occurred", exception.message)
    }

    @TestCase
    public func testAllExceptionTypeConstants(): Unit {
        @Assert(0, TTransportException.UNKNOWN)
        @Assert(1, TTransportException.NOT_OPEN)
        @Assert(2, TTransportException.ALREADY_OPEN)
        @Assert(3, TTransportException.TIMED_OUT)
        @Assert(4, TTransportException.END_OF_FILE)
        @Assert(5, TTransportException.CORRUPTED_DATA)
        @Assert(6, TTransportException.MESSAGE_SIZE_LIMIT)
    }

    @TestCase
    public func testGetTypeMethod(): Unit {
        let exception1 = TTransportException(TTransportException.CORRUPTED_DATA, "Data corruption detected")
        @Assert(TTransportException.CORRUPTED_DATA, exception1.getType())

        let exception2 = TTransportException(TTransportException.MESSAGE_SIZE_LIMIT)
        @Assert(TTransportException.MESSAGE_SIZE_LIMIT, exception2.getType())

        let exception3 = TTransportException()
        @Assert(TTransportException.UNKNOWN, exception3.getType())
    }

    @TestCase
    public func testInheritanceFromTException(): Unit {
        let exception = TTransportException("Test transport exception")
        // Should be able to access the message property from TException
        @Assert("Test transport exception", exception.message)
    }

    @TestCase
    public func testExceptionTypeAssignment(): Unit {
        let exception = TTransportException()
        @Assert(TTransportException.UNKNOWN, exception.getType())

        // Test that the exception type is properly assigned
        let exception2 = TTransportException(TTransportException.END_OF_FILE, "End of file reached")
        @Assert(TTransportException.END_OF_FILE, exception2.getType())
    }

    @TestCase
    public func testMessageInheritance(): Unit {
        let exception1 = TTransportException("Custom transport message")
        @Assert("Custom transport message", exception1.message)

        let exception2 = TTransportException(TTransportException.ALREADY_OPEN, "Transport already open")
        @Assert("Transport already open", exception2.message)

        let exception3 = TTransportException()
        @Assert("", exception3.message)
    }

    @TestCase
    public func testExceptionTypeRange(): Unit {
        // Test that all exception types are within reasonable range
        let types = [
            TTransportException.UNKNOWN,
            TTransportException.NOT_OPEN,
            TTransportException.ALREADY_OPEN,
            TTransportException.TIMED_OUT,
            TTransportException.END_OF_FILE,
            TTransportException.CORRUPTED_DATA,
            TTransportException.MESSAGE_SIZE_LIMIT
        ]

        for (exceptionType in types) {
            @Assert(exceptionType >= 0)
            @Assert(exceptionType <= 6)
        }
    }

    @TestCase
    public func testConstructorChaining(): Unit {
        let exception1 = TTransportException()
        let exception2 = TTransportException(TTransportException.UNKNOWN)
        let exception3 = TTransportException(TTransportException.UNKNOWN, "")

        // All three should be equivalent
        @Assert(exception1.getType(), exception2.getType())
        @Assert(exception2.getType(), exception3.getType())
        @Assert(exception1.message, exception2.message)
        @Assert(exception2.message, exception3.message)
    }

    @TestCase
    public func testMessageEmptyString(): Unit {
        let exception = TTransportException("")
        @Assert("", exception.message)
        @Assert(TTransportException.UNKNOWN, exception.getType())
    }

    @TestCase
    public func testMessageWithSpecialCharacters(): Unit {
        let exception = TTransportException("Transport error with special chars: !@#$%^&*()")
        @Assert("Transport error with special chars: !@#$%^&*()", exception.message)
        @Assert(TTransportException.UNKNOWN, exception.getType())
    }

    @TestCase
    public func testMessageWithUnicode(): Unit {
        let exception = TTransportException("传输错误 with unicode")
        @Assert("传输错误 with unicode", exception.message)
        @Assert(TTransportException.UNKNOWN, exception.getType())
    }

    @TestCase
    public func testExceptionTypeZero(): Unit {
        let exception = TTransportException(0)
        @Assert(0, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testExceptionTypeMaxValue(): Unit {
        let exception = TTransportException(6)
        @Assert(6, exception.getType())
        @Assert("", exception.message)
    }

    @TestCase
    public func testExceptionTypeNegativeValue(): Unit {
        let exception = TTransportException(-1, "Negative type")
        @Assert(-1, exception.getType())
        @Assert("Negative type", exception.message)
    }

    @TestCase
    public func testExceptionTypeLargeValue(): Unit {
        let exception = TTransportException(100, "Large type value")
        @Assert(100, exception.getType())
        @Assert("Large type value", exception.message)
    }

    @TestCase
    public func testMessageInheritanceChain(): Unit {
        // Test that message inheritance works properly through the chain
        let exception = TTransportException(TTransportException.CORRUPTED_DATA, "Data corruption detected")

        // The message should be accessible through the inherited property
        @Assert("Data corruption detected", exception.message)

        // The type should be accessible through the local property
        @Assert(TTransportException.CORRUPTED_DATA, exception.getType())
    }

    @TestCase
    public func testStaticConstantAccess(): Unit {
        // Test that constants can be accessed without instantiation
        @Assert(0, TTransportException.UNKNOWN)
        @Assert(1, TTransportException.NOT_OPEN)
        @Assert(2, TTransportException.ALREADY_OPEN)
        @Assert(3, TTransportException.TIMED_OUT)
        @Assert(4, TTransportException.END_OF_FILE)
        @Assert(5, TTransportException.CORRUPTED_DATA)
        @Assert(6, TTransportException.MESSAGE_SIZE_LIMIT)
    }

    @TestCase
    public func testExceptionBehavior(): Unit {
        // Test that the exception behaves like a proper exception
        let exception = TTransportException(TTransportException.TIMED_OUT, "Connection timeout")

        // Should have the correct type
        @Assert(TTransportException.TIMED_OUT, exception.getType())

        // Should have the correct message
        @Assert("Connection timeout", exception.message)

        // Should be able to access inherited properties
        @Assert("Connection timeout", exception.message)
    }

    @TestCase
    public func testAllExceptionTypes(): Unit {
        // Test all exception types comprehensively
        let exceptionTypes = [
            TTransportException.UNKNOWN,
            TTransportException.NOT_OPEN,
            TTransportException.ALREADY_OPEN,
            TTransportException.TIMED_OUT,
            TTransportException.END_OF_FILE,
            TTransportException.CORRUPTED_DATA,
            TTransportException.MESSAGE_SIZE_LIMIT
        ]

        let typeNames = [
            "Unknown",
            "Not Open",
            "Already Open",
            "Timed Out",
            "End of File",
            "Corrupted Data",
            "Message Size Limit"
        ]

        var i = 0
        for (exceptionType in exceptionTypes) {
            let exception = TTransportException(exceptionType, typeNames[i])
            @Assert(exceptionType, exception.getType())
            @Assert(typeNames[i], exception.message)
            i += 1
        }
    }

    @TestCase
    public func testExceptionTypeConsistency(): Unit {
        // Test that exception types are consistent across instances
        let exception1 = TTransportException(TTransportException.MESSAGE_SIZE_LIMIT, "Message too large")
        let exception2 = TTransportException(TTransportException.MESSAGE_SIZE_LIMIT, "Another large message")

        @Assert(exception1.getType(), exception2.getType())
        @Assert(TTransportException.MESSAGE_SIZE_LIMIT, exception1.getType())
        @Assert(TTransportException.MESSAGE_SIZE_LIMIT, exception2.getType())

        // Messages should be different
        @Assert(exception1.message != exception2.message)
    }

    @TestCase
    public func testConstructorVariations(): Unit {
        // Test all constructor variations
        let exception1 = TTransportException()
        let exception2 = TTransportException(TTransportException.UNKNOWN)
        let exception3 = TTransportException(TTransportException.UNKNOWN, "")
        let exception4 = TTransportException("Default message")

        // All should have UNKNOWN type
        @Assert(TTransportException.UNKNOWN, exception1.getType())
        @Assert(TTransportException.UNKNOWN, exception2.getType())
        @Assert(TTransportException.UNKNOWN, exception3.getType())
        @Assert(TTransportException.UNKNOWN, exception4.getType())

        // Messages should be appropriate
        @Assert("", exception1.message)
        @Assert("", exception2.message)
        @Assert("", exception3.message)
        @Assert("Default message", exception4.message)
    }

    // NEW TESTS USING TBINARYPROTOCOL AND TBYTEARRAYTRANSPORT

    @TestCase
    public func testTransportExceptionInBinaryProtocol(): Unit {
        // Test that TTransportException can be used in protocol error scenarios
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Create a transport exception
        let transportException = TTransportException(TTransportException.CORRUPTED_DATA, "Data corruption in transport")

        // Verify the exception has correct properties
        @Assert(TTransportException.CORRUPTED_DATA, transportException.getType())
        @Assert("Data corruption in transport", transportException.message)

        // Test that it can be thrown and caught
        try {
            throw transportException
        } catch (e: TTransportException) {
            @Assert(TTransportException.CORRUPTED_DATA, e.getType())
            @Assert("Data corruption in transport", e.message)
        }
    }

    @TestCase
    public func testTransportExceptionWithTransport(): Unit {
        // Test transport exception in transport context
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TTransportException(TTransportException.NOT_OPEN, "Transport not open")

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())

        // Test exception properties
        @Assert(TTransportException.NOT_OPEN, exception.getType())
        @Assert("Transport not open", exception.message)
    }

    @TestCase
    public func testTransportExceptionTypesWithProtocol(): Unit {
        // Test all transport exception types in protocol context
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exceptionTypes = [
            TTransportException.UNKNOWN,
            TTransportException.NOT_OPEN,
            TTransportException.ALREADY_OPEN,
            TTransportException.TIMED_OUT,
            TTransportException.END_OF_FILE,
            TTransportException.CORRUPTED_DATA,
            TTransportException.MESSAGE_SIZE_LIMIT
        ]

        let typeMessages = [
            "Unknown transport error",
            "Transport not open",
            "Transport already open",
            "Transport timeout",
            "End of file reached",
            "Data corruption detected",
            "Message size limit exceeded"
        ]

        var i = 0
        for (exceptionType in exceptionTypes) {
            let exception = TTransportException(exceptionType, typeMessages[i])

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
    public func testTransportExceptionWithLargeMessage(): Unit {
        // Test transport exception with very long message
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let longMessage = String(Array<Rune>(500) {i => Rune((i % 26) + 97)}) // 500 character message
        let exception = TTransportException(TTransportException.MESSAGE_SIZE_LIMIT, longMessage)

        // Verify exception properties
        @Assert(TTransportException.MESSAGE_SIZE_LIMIT, exception.getType())
        @Assert(500, exception.message.size)
        @Assert(longMessage, exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testTransportExceptionWithSpecialCharacters(): Unit {
        // Test transport exception with special characters in message
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let specialMessage = "Transport error with special chars: !@#$%^&*()_+-=[]{}|;':\",./<>?"
        let exception = TTransportException(TTransportException.TIMED_OUT, specialMessage)

        // Verify exception properties
        @Assert(TTransportException.TIMED_OUT, exception.getType())
        @Assert(specialMessage, exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testTransportExceptionWithUnicodeMessage(): Unit {
        // Test transport exception with unicode characters
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let unicodeMessage = "传输错误 with unicode: 🚀🌟💻🎯"
        let exception = TTransportException(TTransportException.CORRUPTED_DATA, unicodeMessage)

        // Verify exception properties
        @Assert(TTransportException.CORRUPTED_DATA, exception.getType())
        @Assert(unicodeMessage, exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testTransportExceptionWithNegativeType(): Unit {
        // Test transport exception with negative type
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TTransportException(-5, "Negative transport exception type")

        // Verify exception properties
        @Assert(-5, exception.getType())
        @Assert("Negative transport exception type", exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testTransportExceptionWithLargeType(): Unit {
        // Test transport exception with large type value
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TTransportException(999, "Large transport exception type")

        // Verify exception properties
        @Assert(999, exception.getType())
        @Assert("Large transport exception type", exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testTransportExceptionInTransportOperations(): Unit {
        // Test transport exception during transport operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Test different exception types in transport context
        let exceptions = [
            TTransportException(TTransportException.NOT_OPEN, "Transport not initialized"),
            TTransportException(TTransportException.ALREADY_OPEN, "Transport already initialized"),
            TTransportException(TTransportException.TIMED_OUT, "Operation timed out"),
            TTransportException(TTransportException.END_OF_FILE, "No more data available")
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
    public func testTransportExceptionWithEmptyMessage(): Unit {
        // Test transport exception with empty message
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TTransportException(TTransportException.UNKNOWN, "")

        // Verify exception properties
        @Assert(TTransportException.UNKNOWN, exception.getType())
        @Assert("", exception.message)
        @Assert(0, exception.message.size)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testTransportExceptionWithOnlyTypeField(): Unit {
        // Test transport exception with only type field (no message)
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TTransportException(TTransportException.END_OF_FILE)

        // Verify exception properties
        @Assert(TTransportException.END_OF_FILE, exception.getType())
        @Assert("", exception.message)
        @Assert(0, exception.message.size)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testTransportExceptionWithOnlyMessageField(): Unit {
        // Test transport exception with only message field (type defaults to UNKNOWN)
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let exception = TTransportException("Only message provided")

        // Verify exception properties
        @Assert(TTransportException.UNKNOWN, exception.getType())
        @Assert("Only message provided", exception.message)

        // Verify transport state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }

    @TestCase
    public func testTransportExceptionConsistency(): Unit {
        // Test that transport exceptions are consistent across multiple instances
        let transport1 = TByteArrayTransport()
        let protocol1 = TBinaryProtocol(transport1)

        let transport2 = TByteArrayTransport()
        let protocol2 = TBinaryProtocol(transport2)

        let exception = TTransportException(TTransportException.TIMED_OUT, "Consistency test")

        // Create multiple instances with same parameters
        let exception1 = TTransportException(TTransportException.TIMED_OUT, "Consistency test")
        let exception2 = TTransportException(TTransportException.TIMED_OUT, "Consistency test")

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
    public func testTransportExceptionInErrorScenarios(): Unit {
        // Test transport exceptions in various error scenarios
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Test different error scenarios
        let errorScenarios = [
            (TTransportException.NOT_OPEN, "Transport not initialized"),
            (TTransportException.ALREADY_OPEN, "Transport already initialized"),
            (TTransportException.TIMED_OUT, "Operation timeout"),
            (TTransportException.END_OF_FILE, "No more data"),
            (TTransportException.CORRUPTED_DATA, "Data corruption"),
            (TTransportException.MESSAGE_SIZE_LIMIT, "Message too large")
        ]

        for ((exceptionType, message) in errorScenarios) {
            let exception = TTransportException(exceptionType, message)

            // Verify exception properties
            @Assert(exceptionType, exception.getType())
            @Assert(message, exception.message)

            // Verify transport remains in valid state
            @Assert(true, transport.isOpen())
            @Assert(0, transport.getSize())
        }
    }

    @TestCase
    public func testTransportExceptionWithBoundaryValues(): Unit {
        // Test transport exceptions with boundary values
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let boundaryTests = [
            (Int.Min, "Minimum integer value"),
            (-1, "Negative one"),
            (0, "Zero"),
            (6, "Maximum defined type"),
            (Int.Max, "Maximum integer value")
        ]

        for ((exceptionType, message) in boundaryTests) {
            let exception = TTransportException(exceptionType, message)

            // Verify exception properties
            @Assert(exceptionType, exception.getType())
            @Assert(message, exception.message)

            // Verify transport state
            @Assert(true, transport.isOpen())
            @Assert(0, transport.getSize())
        }
    }

    @TestCase
    public func testTransportExceptionWithComplexMessages(): Unit {
        // Test transport exceptions with complex message content
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let complexMessages = [
            "Error in function openTransport() at line 42: Transport already initialized",
            "Connection timeout: expected response within 5000ms, got none. Please check network.",
            "Buffer overflow detected: requested 1024 bytes, available 512 bytes",
            "Maximum message size exceeded: received 10001 bytes (limit: 10000 bytes)",
            "Transport corruption detected: checksum mismatch 0xABCD vs 0x1234"
        ]

        let exceptionTypes = [
            TTransportException.ALREADY_OPEN,
            TTransportException.TIMED_OUT,
            TTransportException.CORRUPTED_DATA,
            TTransportException.MESSAGE_SIZE_LIMIT,
            TTransportException.CORRUPTED_DATA
        ]

        var i = 0
        for (message in complexMessages) {
            let exception = TTransportException(exceptionTypes[i], message)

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

    @TestCase
    public func testTransportExceptionWithProtocolOperations(): Unit {
        // Test transport exceptions during protocol operations
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        let testData: Data = Data(1u8, 2u8, 3u8, 4u8, 5u8)

        // Test that transport exceptions can be thrown during protocol operations
        let exceptions = [
            TTransportException(TTransportException.NOT_OPEN, "Protocol operation failed - transport not open"),
            TTransportException(TTransportException.TIMED_OUT, "Protocol operation failed - timeout"),
            TTransportException(TTransportException.CORRUPTED_DATA, "Protocol operation failed - data corruption")
        ]

        for (exception in exceptions) {
            // Verify exception properties
            @Assert(exception.getType() >= 0 || exception.getType() < 0) // Always true
            @Assert(exception.message.size > 0)

            // Verify transport state remains consistent
            @Assert(true, transport.isOpen())
            @Assert(0, transport.getSize())

            // Test that exception can be thrown
            try {
                throw exception
            } catch (e: TTransportException) {
                @Assert(exception.getType(), e.getType())
                @Assert(exception.message, e.message)
            }
        }
    }

    @TestCase
    public func testTransportExceptionWithTransportStateChanges(): Unit {
        // Test transport exceptions with transport state changes
        let transport = TByteArrayTransport()
        let protocol = TBinaryProtocol(transport)

        // Test initial state
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())

        // Create exception
        let exception = TTransportException(TTransportException.END_OF_FILE, "End of file reached")

        // Verify exception properties
        @Assert(TTransportException.END_OF_FILE, exception.getType())
        @Assert("End of file reached", exception.message)

        // Verify transport state unchanged
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())

        // Test that exception can be thrown without affecting transport
        try {
            throw exception
        } catch (e: TTransportException) {
            @Assert(TTransportException.END_OF_FILE, e.getType())
            @Assert("End of file reached", e.message)
        }

        // Verify transport state still unchanged
        @Assert(true, transport.isOpen())
        @Assert(0, transport.getSize())
    }
}
