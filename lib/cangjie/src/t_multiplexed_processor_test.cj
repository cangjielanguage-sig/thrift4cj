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
class TMultiplexedProcessorTest {
    @TestCase
    public func testDispatchesToRegisteredService(): Unit {
        let inProto = mock<TProtocol>()
        let outProto = mock<TProtocol>()
        let svcProc = mock<TProcessor>()
        @On(inProto.readMessageBegin()).returns(("svc:foo", TMessageType.CALL, 1_i32))
        @On(svcProc.process(any(), any())).returns()

        let mp = TMultiplexedProcessor()
        mp.register(svcProc, "svc")

        mp.process(inProto, outProto)

        Verify.that(@Called(svcProc.process(any(), any())).once())
    }

    @TestCase
    public func testThrowsOnIncompatibleMessageType(): Unit {
        let inProto = mock<TProtocol>()
        let outProto = mock<TProtocol>()
        @On(inProto.readMessageBegin()).returns(("svc:foo", TMessageType.REPLY, 2_i32))

        let mp = TMultiplexedProcessor()

        let e = @ExpectThrows[TException]({ mp.process(inProto, outProto) })
        @Assert("Incompatible message type", e.getOrThrow().message)
    }

    @TestCase
    public func testThrowsWhenMissingServiceProcessor(): Unit {
        let inProto = mock<TProtocol>()
        let outProto = mock<TProtocol>()
        @On(inProto.readMessageBegin()).returns(("svc:bar", TMessageType.CALL, 3_i32))

        let mp = TMultiplexedProcessor()

        let e = @ExpectThrows[TException]({ mp.process(inProto, outProto) })
        @Assert("Missing processor for service 'svc'", e.getOrThrow().message)
    }

    @TestCase
    public func testUsesDefaultProcessorWhenNoServicePrefix(): Unit {
        let inProto = mock<TProtocol>()
        let outProto = mock<TProtocol>()
        let defProc = mock<TProcessor>()
        @On(inProto.readMessageBegin()).returns(("foo", TMessageType.CALL, 4_i32))
        @On(defProc.process(any(), any())).returns()

        let mp = TMultiplexedProcessor(defaultProcessor: Some(defProc))

        mp.process(inProto, outProto)

        Verify.that(@Called(defProc.process(any(), any())).once())
    }

    @TestCase
    public func testThrowsWhenNoDefaultProcessorAndNoPrefix(): Unit {
        let inProto = mock<TProtocol>()
        let outProto = mock<TProtocol>()
        @On(inProto.readMessageBegin()).returns(("foo", TMessageType.CALL, 5_i32))

        let mp = TMultiplexedProcessor()

        let e = @ExpectThrows[TException]({ mp.process(inProto, outProto) })
        @Assert("Missing default processor", e.getOrThrow().message)
    }
}
