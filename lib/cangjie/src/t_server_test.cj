package thrift4cj

import std.unittest.mock.ConfigureMock
import std.unittest.mock.StubMode
import std.unittest.mock.mock
import std.unittest.mock.ValueListener
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.mock.Matchers
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import std.unittest.mock.spy
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.failExpect
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.expectCaughtUnexpectedE
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase

@Test
class TServerTest {
    @TestCase
    public func testInit1(): Unit {
        let serverArgs = getServerArgs()
        let transportMock = mock<TTransport>(StubMode.ReturnsDefaults)
        let e1 = @ExpectThrows[TApplicationException]({ serverArgs.processor(transportMock) })
        @Assert(e1.getOrThrow().message.contains("No processor configured"))
    }

    @TestCase
    public func testInit2(): Unit {
        let serverArgs = getServerArgs()
        let transportMock = mock<TTransport>(StubMode.ReturnsDefaults)
        let e = @ExpectThrows[TProtocolException]({ serverArgs.inputProtocol(transportMock) })
        @Assert(e.getOrThrow().message.contains("No input protocol configured"))
    }

    @TestCase
    public func testInit3(): Unit {
        let serverArgs = getServerArgs()
        let transportMock = mock<TTransport>(StubMode.ReturnsDefaults)
        let e = @ExpectThrows[TProtocolException]({ serverArgs.outputProtocol(transportMock) })
        @Assert(e.getOrThrow().message.contains("No output protocol configured"))
    }

    // cjlint-ignore -start !G.FUN.02
    // cjlint-ignore -start !G.ITF.04
    public func transportFunc(ttransport: TTransport): TTransport {
        mock<TTransport>()
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02

    @TestCase
    public func testSetTransport(): Unit {
        let serverArgs = getServerArgs()
        let retValue = serverArgs.setTransport(transportFunc)
        @Assert(true, refEq(retValue, serverArgs))
    }

    @TestCase
    public func testSetInputTransport(): Unit {
        let serverArgs = getServerArgs()
        let retValue = serverArgs.setInputTransport(transportFunc)
        @Assert(true, refEq(retValue, serverArgs))
    }

    @TestCase
    public func testSetOutputTransport(): Unit {
        let serverArgs = getServerArgs()
        let retValue = serverArgs.setOutputTransport(transportFunc)
        @Assert(true, refEq(retValue, serverArgs))
    }

    // cjlint-ignore -start !G.FUN.02
    // cjlint-ignore -start !G.ITF.04
    public func transport2ProtocolFunc(ttransport: TTransport): TProtocol {
        mock<TProtocol>()
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02

    @TestCase
    public func testSetInputProtocol(): Unit {
        let serverArgs = getServerArgs()
        let retValue = serverArgs.setInputProtocol(transport2ProtocolFunc)
        @Assert(true, refEq(retValue, serverArgs))
    }

    @TestCase
    public func testSetOutputProtocol(): Unit {
        let serverArgs = getServerArgs()
        let retValue = serverArgs.setOutputProtocol(transport2ProtocolFunc)
        @Assert(true, refEq(retValue, serverArgs))
    }

    private func getServerArgs(): ServerArgs {
        let serverTransportMock = mock<TServerTransport>(StubMode.ReturnsDefaults)
        ServerArgs(serverTransportMock)
    }
}
