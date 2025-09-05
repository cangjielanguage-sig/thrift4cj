package thrift4cj

import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.assertCaughtUnexpectedE
import std.unittest.failExpect
import std.unittest.expectEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Expect
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class TFramedTransportTest {
    @TestCase
    func flushWritesHeaderAndPayload(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying)

        let payload = bytes([97, 98, 99, 100, 101])
        ft.write(payload)
        ft.flush()

        let expected = concat(bytes([0, 0, 0, 5]), payload)
        @Expect(expected, underlying.written())
        @Assert(1_i32, underlying.flushCount)
    }

    @TestCase
    func flushEmptyWritesZeroHeader(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying)

        ft.flush()

        @Assert(4_i32, Int32(underlying.written().size))
        @Expect(bytes([0, 0, 0, 0]), underlying.written())
        @Assert(1_i32, underlying.flushCount)
    }

    @TestCase
    func flushExceedsLimitThrows(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying, maxSize: 2_i32)

        let payload = bytes([1, 2, 3])
        ft.write(payload)
        @AssertThrows[TTransportException]({
            ft.flush()
        })
        // No writes performed on error
        @Assert(0_i32, Int32(underlying.written().size))
    }

    @TestCase
    func flushAtExactLimitAllowed(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying, maxSize: 3_i32)

        let payload = bytes([10, 20, 30])
        ft.write(payload)
        ft.flush()

        let expected = concat(bytes([0, 0, 0, 3]), payload)
        @Expect(expected, underlying.written())
    }

    @TestCase
    func readSingleFrameInChunks(): Unit {
        // one frame: "abc"
        let src = bytes([0, 0, 0, 3, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        let first = ft.read(2)
        @Expect(bytes([1, 2]), first)

        let second = ft.read(2)
        @Expect(bytes([3]), second)
    }

    @TestCase
    func readMultipleFramesSequentially(): Unit {
        // two frames: "hi", "abc"
        let src = bytes([
            // "hi"
            0, 0, 0, 2, 104, 105,
            // "abc"
            0, 0, 0, 3, 97, 98, 99])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        let first = ft.read(10)
        @Expect(bytes([104, 105]), first)

        let second = ft.read(10)
        @Expect(bytes([97, 98, 99]), second)
    }

    @TestCase
    func readSkipsZeroLengthFrames(): Unit {
        // two frames: "", "abc"
        let src = bytes([
            // ""
            0, 0, 0, 0,
            // "abc"
            0, 0, 0, 3, 97, 98, 99])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        let got = ft.read(10)
        @Expect(bytes([97, 98, 99]), got)
    }

    @TestCase
    func readHeaderExceedsLimitThrowsAndCloses(): Unit {
        // Header says 100, limit is 50 -> should throw and close underlying
        let src = bytes([0, 0, 0, 100])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying, maxSize: 50_i32)

        @AssertThrows[TTransportException]({
            ft.read(1)
        })
        @Assert(true, underlying.closed)
    }

    @TestCase
    func readHeaderEOFThrows(): Unit {
        // only 3 bytes available, header requires 4 -> EOF while reading header
        let src = bytes([1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        @AssertThrows[TTransportException]({
            ft.read(1)
        })
    }

    @TestCase
    func readPayloadEOFThrows(): Unit {
        // header says 5, but only 3 payload bytes present -> EOF while reading payload
        let src = bytes([0, 0, 0, 5, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        @AssertThrows[TTransportException]({
            ft.read(5)
        })
    }

    @TestCase
    func readZeroSizeReturnsEmpty(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying)

        let out = ft.read(0)
        @Assert(0_i32, Int32(out.size))
    }

    @TestCase
    func writeIgnoresEmptyData(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying)

        ft.write(Data())
        ft.write(bytes([7]))
        ft.flush()

        let expected = concat(bytes([0, 0, 0, 1]), bytes([7]))
        @Expect(expected, underlying.written())
    }

    @TestCase
    func openCloseDelegateToUnderlying(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying)

        @Assert(true, ft.isOpen())
        ft.open()
        @Assert(true, ft.isOpen())
        ft.close()
        @Assert(false, ft.isOpen())
    }

    private func concat(a: Data, b: Data): Data {
        a.concat(b)
    }

    private func bytes(values: Array<Int32>): Data {
        let n = Int64(values.size)
        var d: Data = Data(n, repeat: 0)
        var i = 0
        for (v in values) {
            d[i] = UInt8(v)
            i += 1
        }
        d
    }
}

class CapturingTransport <: TTransport {
    private var _source: Data
    private var _offset: Int32 = 0
    private var _written: Data = Data()
    public var flushCount: Int32 = 0
    private var _open: Bool = true
    public var closed: Bool = false

    public init(source!: Data = Data()) {
        _source = source
    }

    public func read(size: Int32): Data {
        if (_offset >= Int32(_source.size) || size <= 0) {
            return Data()
        }
        let toRead = min(size, Int32(_source.size) - _offset)
        let res = _source[Int64(_offset)..(Int64(_offset) + Int64(toRead))]
        _offset += Int32(res.size)
        res
    }

    public func write(data: Data): Unit {
        if (data.size == 0) {
            return
        }
        _written = _written.concat(data)
    }

    public func flush(): Unit {
        flushCount += 1
    }

    public func isOpen(): Bool {
        _open
    }

    public func open(): Unit {
        _open = true
    }

    public func close(): Unit {
        _open = false
        closed = true
    }

    public func written(): Data {
        _written
    }
}
