package thrift4cj

import std.unittest.mock.*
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
