package thrift4cj

import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertCaughtUnexpectedE
import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Expect
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class TTransportTest {
    @TestCase
    func readAllSuccessWithPartialChunks(): Unit {
        // src: "abcdef"
        let src: Data = Data(97_u8, 98_u8, 99_u8, 100_u8, 101_u8, 102_u8)
        var plan: Data = Data(3, repeat: 0)
        plan[0] = 1
        plan[1] = 2
        plan[2] = 3
        let tr = StubTransport(source: src, plan: plan)
        let out = tr.readAll(6)
        @Expect(src, out)
    }

    @TestCase
    func readAllThrowsOnEOF(): Unit {
        let src: Data = Data(1_u8, 2_u8, 3_u8)
        var plan: Data = Data(2, repeat: 0)
        plan[0] = 2
        plan[1] = 2
        let tr = StubTransport(source: src, plan: plan)
        @AssertThrows[TTransportException]({
            tr.readAll(4)
        })
    }

    @TestCase
    func readAllZeroSizeReturnsEmpty(): Unit {
        let src: Data = Data(10_u8, 20_u8, 30_u8)
        let tr = StubTransport(source: src)
        let out = tr.readAll(0)
        @Assert(0, out.size)
    }

    @TestCase
    func defaultIsOpenOpenCloseNoop(): Unit {
        let tr = StubTransport(source: Data(1_u8, 2_u8))
        @Expect(true, tr.isOpen())
        tr.open()
        tr.close()
        tr.flush()
    }
}

class StubTransport <: TTransport {
    private var source: Data
    private var offset: Int32 = 0
    private var plan: Data
    private var planIndex: Int32 = 0

    public init(source!: Data, plan!: Data = Data()) {
        this.source = source
        this.plan = plan
    }

    public func read(size: Int32): Data {
        if (offset >= Int32(source.size)) {
            return Data()
        }
        var toRead = min(Int32(source.size) - offset, size)
        if (Int32(plan.size) > planIndex) {
            let planned = Int32(plan[Int64(planIndex)])
            planIndex += 1
            toRead = min(toRead, planned)
        }
        let res = source[Int64(offset)..(Int64(offset) + Int64(toRead))]
        offset += Int32(res.size)
        res
    }

    public func write(_: Data): Unit {}
    public func flush(): Unit {}
}
