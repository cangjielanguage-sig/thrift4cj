package thrift4cj

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Matchers
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Fail

@Test
class TMultiplexedProtocolTest {
    @TestCase
    public func testPrefixesServiceOnCall(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.writeMessageBegin(eq("svc:foo"), any(), eq(1_i32))).returns()

        let mp = TMultiplexedProtocol(proto)
        mp.serviceName = "svc"
        mp.writeMessageBegin("foo", TMessageType.CALL, 1_i32)

        Verify.that(@Called(proto.writeMessageBegin(eq("svc:foo"), any(), eq(1_i32))).once())
    }

    @TestCase
    public func testPrefixesServiceOnOneway(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.writeMessageBegin(eq("svc:op"), any(), eq(2_i32))).returns()

        let mp = TMultiplexedProtocol(proto)
        mp.serviceName = "svc"
        mp.writeMessageBegin("op", TMessageType.ONEWAY, 2_i32)

        Verify.that(@Called(proto.writeMessageBegin(eq("svc:op"), any(), eq(2_i32))).once())
    }

    @TestCase
    public func testNoPrefixWhenServiceEmpty(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.writeMessageBegin(eq("bar"), any(), eq(3_i32))).returns()

        let mp = TMultiplexedProtocol(proto) // serviceName = ""
        mp.writeMessageBegin("bar", TMessageType.CALL, 3_i32)

        Verify.that(@Called(proto.writeMessageBegin(eq("bar"), any(), eq(3_i32))).once())
    }

    @TestCase
    public func testNoPrefixOnReply(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.writeMessageBegin(eq("baz"), any(), eq(4_i32))).returns()

        let mp = TMultiplexedProtocol(proto)
        mp.serviceName = "svc"
        mp.writeMessageBegin("baz", TMessageType.REPLY, 4_i32)

        Verify.that(@Called(proto.writeMessageBegin(eq("baz"), any(), eq(4_i32))).once())
    }

    @TestCase
    public func testNoPrefixOnException(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.writeMessageBegin(eq("err"), any(), eq(5_i32))).returns()

        let mp = TMultiplexedProtocol(proto)
        mp.serviceName = "svc"
        mp.writeMessageBegin("err", TMessageType.EXCEPTION, 5_i32)

        Verify.that(@Called(proto.writeMessageBegin(eq("err"), any(), eq(5_i32))).once())
    }

    @TestCase
    public func testDelegatesWriteMessageEnd(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.writeMessageEnd()).returns()

        let mp = TMultiplexedProtocol(proto)
        mp.serviceName = "svc"
        mp.writeMessageEnd()

        Verify.that(@Called(proto.writeMessageEnd()).once())
    }

    @TestCase
    public func testDelegatesReadMessageBegin(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readMessageBegin()).returns(("nm", TMessageType.REPLY, 7_i32))

        let mp = TMultiplexedProtocol(proto, "svc")
        let (n, mt, sid) = mp.readMessageBegin()
        @Expect("nm", n)
        @Assert(7_i32, sid)

        Verify.that(@Called(proto.readMessageBegin()).once())
    }

    @TestCase
    public func testConstructorsSetServiceName(): Unit {
        let proto = mock<TProtocol>()
        let mp1 = TMultiplexedProtocol(proto)
        @Expect("", mp1.serviceName)
        mp1.serviceName = "svc"
        @Expect("svc", mp1.serviceName)

        let mp2 = TMultiplexedProtocol(proto)
        @Expect("", mp2.serviceName)
    }
}
