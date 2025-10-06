package thrift4cj

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.AssertException
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Matchers
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

@Test
class TProcessorTest {
    @TestCase
    public func testTProcessor(): Unit {
        let tprocessor = TProcessorImpl()
        let tprotocolIn = mock<TProtocol>()
        let tprotocolOut = mock<TProtocol>()
        tprocessor.process(tprotocolIn, tprotocolOut)
    }
}

class TProcessorImpl <: TProcessor {

    // cjlint-ignore -start !G.FUN.02
    // cjlint-ignore -start !G.ITF.04
    public func process(input: TProtocol, output: TProtocol): Unit {
    }
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.ITF.04
}
