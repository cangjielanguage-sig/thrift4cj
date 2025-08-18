package thrift4cj

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class TTransportErrorTest {
    @TestCase
    func errorCodeNumericMapping(): Unit {
        @Assert(0_i32, ErrorCode.Unknown.thriftErrorCode)
        @Assert(1_i32, ErrorCode.NotOpen.thriftErrorCode)
        @Assert(2_i32, ErrorCode.AlreadyOpen.thriftErrorCode)
        @Assert(3_i32, ErrorCode.TimedOut.thriftErrorCode)
        @Assert(4_i32, ErrorCode.EndOfFile.thriftErrorCode)
        @Assert(5_i32, ErrorCode.NegativeSize.thriftErrorCode)
        @Assert(6_i32, ErrorCode.SizeLimit(128_i32, 256_i32).thriftErrorCode)
    }

    @TestCase
    func errorCodeDescriptions(): Unit {
        @Assert("Unknown TTransportError", ErrorCode.Unknown.description)
        @Assert("Not Open", ErrorCode.NotOpen.description)
        @Assert("Already Open", ErrorCode.AlreadyOpen.description)
        @Assert("Timed Out", ErrorCode.TimedOut.description)
        @Assert("End Of File", ErrorCode.EndOfFile.description)
        @Assert("Negative Size", ErrorCode.NegativeSize.description)
        @Assert("Message exceeds size limit of 10 (received 12)", ErrorCode.SizeLimit(10_i32, 12_i32).description)
    }

    @TestCase
    func httpErrorDescriptionsAndCode(): Unit {
        @Assert("Invalid HTTP Response", HTTPErrorCode.InvalidResponse.description)
        @Assert("Invalid HTTP Status Code 404", HTTPErrorCode.InvalidStatus(404_i32).description)
        @Assert("Authentication Error", HTTPErrorCode.Authentication.description)
        @Assert(0_i32, HTTPErrorCode.InvalidResponse.thriftErrorCode)
    }

    @TestCase
    func ttransportErrorInitAndProperty(): Unit {
        let e = TTransportError(errorCode: ErrorCode.TimedOut, message: Some("timeout"))
        @Expect(e.errorCode.thriftErrorCode, ErrorCode.TimedOut.thriftErrorCode)
        @Assert("timeout", e.message)
        e.errorCode = ErrorCode.EndOfFile
        @Expect(e.errorCode.thriftErrorCode, ErrorCode.EndOfFile.thriftErrorCode)
    }

    @TestCase
    func thttpTransportErrorInitAndSetter(): Unit {
        let e = THTTPTransportError(errorCode: HTTPErrorCode.InvalidResponse, message: None)
        @Expect(e.errorCode.thriftErrorCode, HTTPErrorCode.InvalidResponse.thriftErrorCode)
        @Assert(String.empty, e.message)
        e.errorCode = HTTPErrorCode.Authentication
        @Expect(e.errorCode.thriftErrorCode, HTTPErrorCode.Authentication.thriftErrorCode)
    }
}
