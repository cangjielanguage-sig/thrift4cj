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

        let first = Array(2, repeat: 0_u8)
        var bytesRead = ft.read(first, 0, 2)
        @Expect(2_i64, bytesRead)
        @Expect(bytes([1, 2]), Data(first.slice(0, bytesRead)))

        let second = Array(2, repeat: 0_u8)
        bytesRead = ft.read(second, 0, 2)
        @Expect(1_i64, bytesRead)
        @Expect(bytes([3]), Data(second.slice(0, bytesRead)))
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

        let first = Array(10, repeat: 0_u8)
        var bytesRead = ft.read(first, 0, 10)
        @Expect(2_i64, bytesRead)
        @Expect(bytes([104, 105]), Data(first.slice(0, bytesRead)))

        let second = Array(10, repeat: 0_u8)
        bytesRead = ft.read(second, 0, 10)
        @Expect(3_i64, bytesRead)
        @Expect(bytes([97, 98, 99]), Data(second.slice(0, bytesRead)))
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

        let got = Array(10, repeat: 0_u8)
        var bytesRead = ft.read(got, 0, 10)
        @Expect(3_i64, bytesRead)
        @Expect(bytes([97, 98, 99]), Data(got.slice(0, bytesRead)))
    }

    @TestCase
    func readHeaderExceedsLimitThrowsAndCloses(): Unit {
        // Header says 100, limit is 50 -> should throw and close underlying
        let src = bytes([0, 0, 0, 100])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying, maxSize: 50_i32)

        @AssertThrows[TTransportException]({
            var buffer: Array<Byte> = Array(1, repeat: 0_u8)
            ft.read(buffer, 0, 1)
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
            var buffer: Array<Byte> = Array(1, repeat: 0_u8)
            ft.read(buffer, 0, 1)
        })
    }

    @TestCase
    func readPayloadEOFThrows(): Unit {
        // header says 5, but only 3 payload bytes present -> EOF while reading payload
        let src = bytes([0, 0, 0, 5, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        @AssertThrows[TTransportException]({
            var buffer: Array<Byte> = Array(5, repeat: 0_u8)
            ft.read(buffer, 0, 5)
        })
    }

    @TestCase
    func readZeroSizeReturnsEmpty(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying)

        let bytesRead = ft.read(Array(0, repeat: 0_u8), 0, 0)
        @Expect(0_i64, bytesRead)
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

    @TestCase
    func readBufferSingleFrameInChunks(): Unit {
        // one frame: "abc"
        let src = bytes([0, 0, 0, 3, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer1: Array<Byte> = Array(2, repeat: 0_u8)
        let bytesRead1 = ft.read(buffer1, 0, 2)
        @Assert(2_i64, bytesRead1)
        @Assert(1_u8, buffer1[0])
        @Assert(2_u8, buffer1[1])

        var buffer2: Array<Byte> = Array(2, repeat: 0_u8)
        let bytesRead2 = ft.read(buffer2, 0, 2)
        @Assert(1_i64, bytesRead2)
        @Assert(3_u8, buffer2[0])
        @Assert(0_u8, buffer2[1]) // unchanged
    }

    @TestCase
    func readBufferMultipleFramesSequentially(): Unit {
        // two frames: "hi", "abc"
        let src = bytes([
            // "hi"
            0, 0, 0, 2, 104, 105,
            // "abc"
            0, 0, 0, 3, 97, 98, 99])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer1: Array<Byte> = Array(10, repeat: 0_u8)
        let bytesRead1 = ft.read(buffer1, 0, 10)
        @Assert(2_i64, bytesRead1)
        @Assert(104_u8, buffer1[0])
        @Assert(105_u8, buffer1[1])

        var buffer2: Array<Byte> = Array(10, repeat: 0_u8)
        let bytesRead2 = ft.read(buffer2, 0, 10)
        @Assert(3_i64, bytesRead2)
        @Assert(97_u8, buffer2[0])
        @Assert(98_u8, buffer2[1])
        @Assert(99_u8, buffer2[2])
    }

    @TestCase
    func readBufferWithOffset(): Unit {
        let src = bytes([0, 0, 0, 4, 1, 2, 3, 4])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(6, repeat: 0_u8)
        let bytesRead = ft.read(buffer, 2, 2)
        @Assert(2_i64, bytesRead)
        @Assert(0_u8, buffer[0]) // offset area unchanged
        @Assert(0_u8, buffer[1]) // offset area unchanged
        @Assert(1_u8, buffer[2]) // data starts at offset
        @Assert(2_u8, buffer[3]) // data continues
        @Assert(0_u8, buffer[4]) // beyond read area unchanged
        @Assert(0_u8, buffer[5]) // beyond read area unchanged
    }

    @TestCase
    func readBufferZeroLengthReturnsZero(): Unit {
        let src = bytes([0, 0, 0, 3, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        let bytesRead = ft.read(buffer, 0, 0)
        @Assert(0_i64, bytesRead)
    }

    @TestCase
    func readBufferSkipsZeroLengthFrames(): Unit {
        // two frames: "", "abc"
        let src = bytes([
            // ""
            0, 0, 0, 0,
            // "abc"
            0, 0, 0, 3, 97, 98, 99])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(10, repeat: 0_u8)
        let bytesRead = ft.read(buffer, 0, 10)
        @Assert(3_i64, bytesRead)
        @Assert(97_u8, buffer[0])
        @Assert(98_u8, buffer[1])
        @Assert(99_u8, buffer[2])
    }

    @TestCase
    func readBufferHeaderExceedsLimitThrowsAndCloses(): Unit {
        // Header says 100, limit is 50 -> should throw and close underlying
        let src = bytes([0, 0, 0, 100])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying, maxSize: 50_i32)

        var buffer: Array<Byte> = Array(1, repeat: 0_u8)
        @AssertThrows[TTransportException]({
            ft.read(buffer, 0, 1)
        })
        @Assert(true, underlying.closed)
    }

    @TestCase
    func readBufferHeaderEOFThrows(): Unit {
        // only 3 bytes available, header requires 4 -> EOF while reading header
        let src = bytes([1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(1, repeat: 0_u8)
        @AssertThrows[TTransportException]({
            ft.read(buffer, 0, 1)
        })
    }

    @TestCase
    func readBufferPayloadEOFThrows(): Unit {
        // header says 5, but only 3 payload bytes present -> EOF while reading payload
        let src = bytes([0, 0, 0, 5, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(5, repeat: 0_u8)
        @AssertThrows[TTransportException]({
            ft.read(buffer, 0, 5)
        })
    }

    @TestCase
    func readAllBufferSingleFrame(): Unit {
        let src = bytes([0, 0, 0, 3, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        let bytesRead = ft.readAll(buffer, 0, 3)
        @Assert(3_i64, bytesRead)
        @Assert(1_u8, buffer[0])
        @Assert(2_u8, buffer[1])
        @Assert(3_u8, buffer[2])
    }

    @TestCase
    func readAllBufferMultipleFrames(): Unit {
        // two frames: "hi", "abc"
        let src = bytes([
            // "hi"
            0, 0, 0, 2, 104, 105,
            // "abc"
            0, 0, 0, 3, 97, 98, 99])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer1: Array<Byte> = Array(2, repeat: 0_u8)
        let bytesRead1 = ft.readAll(buffer1, 0, 2)
        @Assert(2_i64, bytesRead1)
        @Assert(104_u8, buffer1[0])
        @Assert(105_u8, buffer1[1])

        var buffer2: Array<Byte> = Array(3, repeat: 0_u8)
        let bytesRead2 = ft.readAll(buffer2, 0, 3)
        @Assert(3_i64, bytesRead2)
        @Assert(97_u8, buffer2[0])
        @Assert(98_u8, buffer2[1])
        @Assert(99_u8, buffer2[2])
    }

    @TestCase
    func readAllBufferWithOffset(): Unit {
        let src = bytes([0, 0, 0, 4, 1, 2, 3, 4])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(6, repeat: 0_u8)
        let bytesRead = ft.readAll(buffer, 2, 2)
        @Assert(2_i64, bytesRead)
        @Assert(0_u8, buffer[0]) // offset area unchanged
        @Assert(0_u8, buffer[1]) // offset area unchanged
        @Assert(1_u8, buffer[2]) // data starts at offset
        @Assert(2_u8, buffer[3]) // data continues
        @Assert(0_u8, buffer[4]) // beyond read area unchanged
        @Assert(0_u8, buffer[5]) // beyond read area unchanged
    }

    @TestCase
    func readAllBufferZeroLengthReturnsZero(): Unit {
        let src = bytes([0, 0, 0, 3, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        let bytesRead = ft.readAll(buffer, 0, 0)
        @Assert(0_i64, bytesRead)
    }

    @TestCase
    func readAllBufferConvenienceMethod(): Unit {
        let src = bytes([0, 0, 0, 3, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        let bytesRead = ft.readAll(buffer)
        @Assert(3_i64, bytesRead)
        @Assert(1_u8, buffer[0])
        @Assert(2_u8, buffer[1])
        @Assert(3_u8, buffer[2])
    }

    @TestCase
    func encodeFrameSizeZero(): Unit {
        let encoded: Array<Byte> = Array(4, repeat: 0_u8)
        TFramedTransport.encodeFrameSize(0, encoded)
        @Expect(bytes([0, 0, 0, 0]), Data(encoded))
    }

    @TestCase
    func encodeFrameSizeSmall(): Unit {
        let encoded: Array<Byte> = Array(4, repeat: 0_u8)
        TFramedTransport.encodeFrameSize(5, encoded)
        @Expect(bytes([0, 0, 0, 5]), Data(encoded))
    }

    @TestCase
    func encodeFrameSizeLarge(): Unit {
        let encoded: Array<Byte> = Array(4, repeat: 0_u8)
        TFramedTransport.encodeFrameSize(0x12345678, encoded)
        @Expect(bytes([0x12, 0x34, 0x56, 0x78]), Data(encoded))
    }

    @TestCase
    func encodeFrameSizeMaxInt32(): Unit {
        let encoded: Array<Byte> = Array(4, repeat: 0_u8)
        TFramedTransport.encodeFrameSize(0x7FFFFFFF, encoded)
        @Expect(bytes([0x7F, 0xFF, 0xFF, 0xFF]), Data(encoded))
    }

    @TestCase
    func decodeFrameSizeZero(): Unit {
        let decoded = TFramedTransport.decodeFrameSize(bytes([0, 0, 0, 0]).getStorage())
        @Assert(0_i32, decoded)
    }

    @TestCase
    func decodeFrameSizeSmall(): Unit {
        let decoded = TFramedTransport.decodeFrameSize(bytes([0, 0, 0, 5]).getStorage())
        @Assert(5_i32, decoded)
    }

    @TestCase
    func decodeFrameSizeLarge(): Unit {
        let decoded = TFramedTransport.decodeFrameSize(bytes([0x12, 0x34, 0x56, 0x78]).getStorage())
        @Assert(0x12345678_i32, decoded)
    }

    @TestCase
    func decodeFrameSizeMaxInt32(): Unit {
        let decoded = TFramedTransport.decodeFrameSize(bytes([0x7F, 0xFF, 0xFF, 0xFF]).getStorage())
        @Assert(0x7FFFFFFF_i32, decoded)
    }

    @TestCase
    func multipleWriteOperationsBeforeFlush(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying)

        ft.write(bytes([1, 2]))
        ft.write(bytes([3, 4]))
        ft.write(bytes([5]))
        ft.flush()

        let expected = concat(bytes([0, 0, 0, 5]), bytes([1, 2, 3, 4, 5]))
        @Expect(expected, underlying.written())
        @Assert(1_i32, underlying.flushCount)
    }

    @TestCase
    func multipleWriteOperationsWithEmptyData(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying)

        ft.write(Data())
        ft.write(bytes([1, 2]))
        ft.write(Data())
        ft.write(bytes([3, 4]))
        ft.write(Data())
        ft.flush()

        let expected = concat(bytes([0, 0, 0, 4]), bytes([1, 2, 3, 4]))
        @Expect(expected, underlying.written())
    }

    @TestCase
    func constructorWithDefaultMaxSize(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying)

        // Should use DEFAULT_MAX_FRAME_SIZE
        let largePayload = Data(Int64(TFramedTransport.DEFAULT_MAX_FRAME_SIZE), repeat: 1_u8)
        ft.write(largePayload)
        ft.flush() // Should not throw
    }

    @TestCase
    func constructorWithCustomMaxSize(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying, maxSize: 10_i32)

        let largePayload = Data(11, repeat: 1_u8)
        ft.write(largePayload)
        @AssertThrows[TTransportException]({
            ft.flush()
        })
    }

    @TestCase
    func flushEmptyBufferMultipleTimes(): Unit {
        let underlying = CapturingTransport()
        let ft = TFramedTransport(transport: underlying)

        ft.flush()
        ft.flush()
        ft.flush()

        let expected = concat(concat(bytes([0, 0, 0, 0]), bytes([0, 0, 0, 0])), bytes([0, 0, 0, 0]))
        @Expect(expected, underlying.written())
        @Assert(3_i32, underlying.flushCount)
    }

    @TestCase
    func readBufferExceedsFrameSize(): Unit {
        let src = bytes([0, 0, 0, 3, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(5, repeat: 0_u8)
        let bytesRead = ft.read(buffer, 0, 5) // Request 5, but frame only has 3
        @Assert(3_i64, bytesRead) // Should only read what's available
        @Assert(1_u8, buffer[0])
        @Assert(2_u8, buffer[1])
        @Assert(3_u8, buffer[2])
        @Assert(0_u8, buffer[3]) // unchanged
        @Assert(0_u8, buffer[4]) // unchanged
    }

    @TestCase
    func readAllBufferExceedsFrameSizeThrows(): Unit {
        let src = bytes([0, 0, 0, 3, 1, 2, 3])
        let underlying = CapturingTransport(source: src)
        let ft = TFramedTransport(transport: underlying)

        var buffer: Array<Byte> = Array(5, repeat: 0_u8)
        @AssertThrows[TTransportException]({
            ft.readAll(buffer, 0, 5) // Request 5, but frame only has 3
        })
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

    public override func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        if (len <= 0) {
            return 0
        }

        if (_offset >= Int32(_source.size)) {
            return 0
        }

        let toRead = min(Int32(len), Int32(_source.size) - _offset)
        let dataToRead = _source[Int64(_offset)..(Int64(_offset) + Int64(toRead))]

        // Copy the data to the destination buffer
        let dataArray = dataToRead.toArray()
        dataArray.copyTo(buffer, 0, offset, dataArray.size)

        _offset += toRead
        dataArray.size
    }

    public override func write(data: Data): Unit {
        if (data.size == 0) {
            return
        }
        _written = _written.concat(data)
    }

    public override func flush(): Unit {
        flushCount += 1
    }

    public override func isOpen(): Bool {
        _open
    }

    public override func open(): Unit {
        _open = true
    }

    public override func close(): Unit {
        _open = false
        closed = true
    }

    public func written(): Data {
        _written
    }
}
