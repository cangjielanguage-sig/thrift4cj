package thrift4cj

import std.collection.ArrayList
import std.io.InputStream
import std.io.OutputStream
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.failExpect
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class TStreamTransportTest {
    @TestCase
    func readAtMostAndEOF(): Unit {
        let inp = FakeInputStream("abcdef".toArray())
        let t = TStreamTransport(inputStream: inp)

        let r1 = t.read(3_i32)
        @Assert(3, r1.size)
        @Expect("abc".toArray(), r1)

        let r2 = t.read(10_i32)
        @Expect("def".toArray(), r2)

        let r3 = t.read(1_i32)
        @Assert(0, r3.size)
    }

    @TestCase
    func readWithoutInputThrowsNotOpen(): Unit {
        let t = TStreamTransport()
        let e = @ExpectThrows[TTransportError]({ _ = t.read(1_i32) })
        @Assert(ErrorCode.NotOpen.thriftErrorCode, e.getOrThrow().errorCode.thriftErrorCode)
    }

    @TestCase
    func writeAccumulatedAndFlushFlag(): Unit {
        let out = FakeOutputStream()
        let t = TStreamTransport(outputStream: out)

        t.write("hello".toArray())
        t.write(Data()) // no-op
        t.write(", world".toArray())
        @Expect("hello, world".toArray(), out.written)

        @Assert(false, out.flushed)
        t.flush()
        @Assert(true, out.flushed)
    }

    @TestCase
    func writeWithoutOutputThrowsNotOpen(): Unit {
        let t = TStreamTransport()
        let e = @ExpectThrows[TTransportError]({ t.write("x".toArray()) })
        @Assert(ErrorCode.NotOpen.thriftErrorCode, e.getOrThrow().errorCode.thriftErrorCode)
    }

    @TestCase
    func isOpenReflectsStreamsAndCloseClears(): Unit {
        let t = TStreamTransport()
        @Assert(false, t.isOpen())

        t.inputStream = FakeInputStream("a".toArray())
        @Assert(true, t.isOpen())

        t.close()
        @Assert(false, t.isOpen())

        t.outputStream = FakeOutputStream()
        @Assert(true, t.isOpen())
        t.close()
        @Assert(false, t.isOpen())
    }

    @TestCase
    func readZeroSizeReturnsEmpty(): Unit {
        // Covers early return in read(size <= 0)
        let t = TStreamTransport()
        let r = t.read(0_i32)
        @Assert(0, r.size)
    }
}

// Simple in-memory InputStream for tests
private class FakeInputStream <: InputStream {
    private var data: Data
    private var pos: Int64 = 0

    public init(bytes: Data) {
        this.data = bytes
    }

    public func read(buf: Data): Int64 {
        if (pos >= data.size) {
            return 0
        }
        let toCopy = min(buf.size, data.size - pos)
        data.copyTo(buf, pos, 0, toCopy)
        pos += toCopy
        toCopy
    }
}

// Simple in-memory OutputStream for tests
private class FakeOutputStream <: OutputStream {
    public var written: Data = Data()
    public var flushed: Bool = false

    public func write(buf: Data): Unit {
        if (buf.size == 0) {
            return
        }
        written = written.concat(buf)
    }

    public func flush(): Unit {
        flushed = true
    }
}
