package thrift4cj

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

@Test
class TMessageTypeTest {
    @TestCase
    public func testEnumValues(): Unit {
        // Test that all enum values exist and are accessible
        let call = TMessageType.CALL
        let reply = TMessageType.REPLY
        let exception = TMessageType.EXCEPTION
        let oneway = TMessageType.ONEWAY

        // Verify all values are distinct
        @Assert(call != reply)
        @Assert(call != exception)
        @Assert(call != oneway)
        @Assert(reply != exception)
        @Assert(reply != oneway)
        @Assert(exception != oneway)
    }

    @TestCase
    public func testToInt32Method(): Unit {
        // Test conversion to Int32 values
        @Assert(1, TMessageType.CALL.toInt32())
        @Assert(2, TMessageType.REPLY.toInt32())
        @Assert(3, TMessageType.EXCEPTION.toInt32())
        @Assert(4, TMessageType.ONEWAY.toInt32())
    }

    @TestCase
    public func testToInt32Consistency(): Unit {
        // Test that toInt32() returns consistent values
        let call1 = TMessageType.CALL
        let call2 = TMessageType.CALL

        @Assert(call1.toInt32(), call2.toInt32())
        @Assert(1, call1.toInt32())
        @Assert(1, call2.toInt32())
    }

    @TestCase
    public func testEqualityOperator(): Unit {
        // Test equality operator for same values
        @Assert(TMessageType.CALL == TMessageType.CALL)
        @Assert(TMessageType.REPLY == TMessageType.REPLY)
        @Assert(TMessageType.EXCEPTION == TMessageType.EXCEPTION)
        @Assert(TMessageType.ONEWAY == TMessageType.ONEWAY)
    }

    @TestCase
    public func testInequalityOperator(): Unit {
        // Test inequality for different values
        @Assert(TMessageType.CALL != TMessageType.REPLY)
        @Assert(TMessageType.CALL != TMessageType.EXCEPTION)
        @Assert(TMessageType.CALL != TMessageType.ONEWAY)
        @Assert(TMessageType.REPLY != TMessageType.EXCEPTION)
        @Assert(TMessageType.REPLY != TMessageType.ONEWAY)
        @Assert(TMessageType.EXCEPTION != TMessageType.ONEWAY)
    }

    @TestCase
    public func testEqualityReflexivity(): Unit {
        // Test that equality is reflexive (a == a)
        @Assert(TMessageType.CALL == TMessageType.CALL)
        @Assert(TMessageType.REPLY == TMessageType.REPLY)
        @Assert(TMessageType.EXCEPTION == TMessageType.EXCEPTION)
        @Assert(TMessageType.ONEWAY == TMessageType.ONEWAY)
    }

    @TestCase
    public func testEqualitySymmetry(): Unit {
        // Test that equality is symmetric (a == b implies b == a)
        let call1 = TMessageType.CALL
        let call2 = TMessageType.CALL

        @Assert(call1 == call2)
        @Assert(call2 == call1)

        let reply1 = TMessageType.REPLY
        let reply2 = TMessageType.REPLY

        @Assert(reply1 == reply2)
        @Assert(reply2 == reply1)
    }

    @TestCase
    public func testEqualityTransitivity(): Unit {
        // Test that equality is transitive (a == b and b == c implies a == c)
        let call1 = TMessageType.CALL
        let call2 = TMessageType.CALL
        let call3 = TMessageType.CALL

        @Assert(call1 == call2)
        @Assert(call2 == call3)
        @Assert(call1 == call3)
    }

    @TestCase
    public func testInt32ValueRange(): Unit {
        // Test that all Int32 values are within expected range
        let values = [
            TMessageType.CALL.toInt32(),
            TMessageType.REPLY.toInt32(),
            TMessageType.EXCEPTION.toInt32(),
            TMessageType.ONEWAY.toInt32()
        ]

        for (value in values) {
            @Assert(value >= 1)
            @Assert(value <= 4)
        }
    }

    @TestCase
    public func testInt32ValueUniqueness(): Unit {
        // Test that all Int32 values are unique
        let callValue = TMessageType.CALL.toInt32()
        let replyValue = TMessageType.REPLY.toInt32()
        let exceptionValue = TMessageType.EXCEPTION.toInt32()
        let onewayValue = TMessageType.ONEWAY.toInt32()

        @Assert(callValue != replyValue)
        @Assert(callValue != exceptionValue)
        @Assert(callValue != onewayValue)
        @Assert(replyValue != exceptionValue)
        @Assert(replyValue != onewayValue)
        @Assert(exceptionValue != onewayValue)
    }

    @TestCase
    public func testEnumValueCount(): Unit {
        // Test that we have exactly 4 enum values
        // This is implicit in the enum definition, but we can verify the behavior
        let call = TMessageType.CALL
        let reply = TMessageType.REPLY
        let exception = TMessageType.EXCEPTION
        let oneway = TMessageType.ONEWAY

        // All should be distinct
        @Assert(call != reply)
        @Assert(call != exception)
        @Assert(call != oneway)
        @Assert(reply != exception)
        @Assert(reply != oneway)
        @Assert(exception != oneway)
    }

    @TestCase
    public func testToInt32Mapping(): Unit {
        // Test the specific mapping of enum values to integers
        let mappings = [
            (TMessageType.CALL, 1),
            (TMessageType.REPLY, 2),
            (TMessageType.EXCEPTION, 3),
            (TMessageType.ONEWAY, 4)
        ]

        for ((enumValue, expectedInt) in mappings) {
            @Assert(Int32(expectedInt), enumValue.toInt32())
        }
    }

    @TestCase
    public func testEqualityWithDifferentInstances(): Unit {
        // Test equality with different variable instances
        let call1 = TMessageType.CALL
        let call2 = TMessageType.CALL
        let reply1 = TMessageType.REPLY
        let reply2 = TMessageType.REPLY

        @Assert(call1 == call2)
        @Assert(reply1 == reply2)
        @Assert(call1 != reply1)
        @Assert(call2 != reply2)
    }

    @TestCase
    public func testInt32ValueConsistency(): Unit {
        // Test that toInt32() always returns the same value for the same enum
        let call = TMessageType.CALL
        let reply = TMessageType.REPLY
        let exception = TMessageType.EXCEPTION
        let oneway = TMessageType.ONEWAY

        // Multiple calls should return the same value
        @Assert(1, call.toInt32())
        @Assert(1, call.toInt32())
        @Assert(1, call.toInt32())

        @Assert(2, reply.toInt32())
        @Assert(2, reply.toInt32())
        @Assert(2, reply.toInt32())

        @Assert(3, exception.toInt32())
        @Assert(3, exception.toInt32())
        @Assert(3, exception.toInt32())

        @Assert(4, oneway.toInt32())
        @Assert(4, oneway.toInt32())
        @Assert(4, oneway.toInt32())
    }

    @TestCase
    public func testEnumValueBehavior(): Unit {
        // Test that enum values behave as expected
        let call = TMessageType.CALL
        let reply = TMessageType.REPLY

        // Test equality behavior
        @Assert(call == call)
        @Assert(reply == reply)
        @Assert(call != reply)

        // Test toInt32 behavior
        @Assert(1, call.toInt32())
        @Assert(2, reply.toInt32())

        // Test that the same enum value always equals itself
        @Assert(call == TMessageType.CALL)
        @Assert(reply == TMessageType.REPLY)
    }
    @TestCase
    public func testAllEnumValues(): Unit {
        // Test all enum values comprehensively
        let values = [TMessageType.CALL, TMessageType.REPLY, TMessageType.EXCEPTION, TMessageType.ONEWAY]
        let expectedInts = [1, 2, 3, 4]

        var idx = 0
        for (enumValue in values) {
            let expectedInt = expectedInts[idx]
            @Assert(Int32(expectedInt), enumValue.toInt32())
            idx += 1
        }
    }
}
