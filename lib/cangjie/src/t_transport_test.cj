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
        let src = bytes([97, 98, 99, 100, 101, 102])
        var plan = Data(3, repeat: 0)
        plan[0] = 1
        plan[1] = 2
        plan[2] = 3
        let tr = StubTransport(source: src, plan: plan)
        let out = tr.readAll(6)
        @Expect(src, out)
    }

    @TestCase
    func readAllThrowsOnEOF(): Unit {
        let src = bytes([1, 2, 3])
        var plan = Data(2, repeat: 0)
        plan[0] = 2
        plan[1] = 2
        let tr = StubTransport(source: src, plan: plan)
        @AssertThrows[TTransportError]({
            tr.readAll(4)
        })
    }

    @TestCase
    func readAllZeroSizeReturnsEmpty(): Unit {
        let src = bytes([10, 20, 30])
        let tr = StubTransport(source: src)
        let out = tr.readAll(0)
        @Assert(0, out.size)
    }

    @TestCase
    func defaultIsOpenOpenCloseNoop(): Unit {
        let tr = StubTransport(source: bytes(1, 2))
        @Expect(true, tr.isOpen())
        tr.open()
        tr.close()
        tr.flush()
    }

    private func bytes(data: Data): Data {
        data.clone()
    }
}

class StubTransport <: TTransport {
    private var source: Data
    private var offset: Int64 = 0
    private var plan: Data
    private var planIndex: Int64 = 0

    public init(source!: Data, plan!: Data = Data()) {
        this.source = source
        this.plan = plan
    }

    public func read(size: Int): Data {
        if (offset >= source.size) {
            return Data()
        }
        var toRead: Int64 = min(source.size - offset, Int64(size))
        if (plan.size > planIndex) {
            let planned: Int64 = Int64(plan[planIndex])
            planIndex += 1
            toRead = min(toRead, planned)
        }
        let res = source[offset..(offset + toRead)]
        offset += res.size
        res
    }

    public func write(_: Data): Unit {}
    public func flush(): Unit {}
}
