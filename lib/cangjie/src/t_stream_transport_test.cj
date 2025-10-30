package thrift4cj

import std.collection.ArrayList
import std.io.InputStream
import std.io.OutputStream
import std.io.ByteBuffer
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
        let inp = FakeInputStream("abcdef".toData())
        let t = TStreamTransport(inputStream: inp)

        let r1 = Array(3, repeat: 0_u8)
        let bytesRead = t.read(r1, 0, 3)
        @Expect(3_i64, bytesRead)
        @Assert(3, r1.size)
        @Expect("abc".toData(), Data(r1.slice(0, bytesRead)))

        let r2 = Array(10, repeat: 0_u8)
        let bytesRead2 = t.read(r2, 0, 10)
        @Expect(3_i64, bytesRead2)
        @Expect("def".toData(), Data(r2.slice(0, bytesRead2)))

        let r3 = Array(1, repeat: 0_u8)
        let bytesRead3 = t.read(r3, 0, 1)
        @Expect(0_i64, bytesRead3)
    }

    @TestCase
    func readWithoutInputThrowsNotOpen(): Unit {
        let t = TStreamTransport()
        let e = @ExpectThrows[TTransportException]({ let read = Array(1, repeat: 0_u8)
            t.read(read, 0, 1)
        })
        @Assert(TTransportException.NOT_OPEN, e.getOrThrow().getType())
    }

    @TestCase
    func writeAccumulatedAndFlushFlag(): Unit {
        let out = FakeOutputStream()
        let t = TStreamTransport(outputStream: out)

        t.write("hello".toData())
        t.write(Data()) // no-op
        t.write(", world".toData())
        @Expect("hello, world".toData(), out.written)

        @Assert(false, out.flushed)
        t.flush()
        @Assert(true, out.flushed)
    }

    @TestCase
    func writeWithoutOutputThrowsNotOpen(): Unit {
        let t = TStreamTransport()
        let e = @ExpectThrows[TTransportException]({ t.write("x".toData()) })
        @Assert(TTransportException.NOT_OPEN, e.getOrThrow().getType())
    }

    @TestCase
    func isOpenReflectsStreamsAndCloseClears(): Unit {
        let t = TStreamTransport()
        @Assert(false, t.isOpen())

        t.inputStream = FakeInputStream("a".toData())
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
        let r = Array(0, repeat: 0_u8)
        let zeroBytesRead = t.read(r, 0, 0)
        @Expect(0_i64, zeroBytesRead)
    }

    @TestCase
    func testMaxMessageSize(): Unit {
        // Test with custom configuration
        let config = TConfiguration()
        config.setMaxMessageSize(1000)
        let buffer = ByteBuffer(1100)
        buffer.write(Array<UInt8>(1100) {i => UInt8(i % 256)})
        let transport = TStreamTransport(config, inputStream: buffer)
        let maxSize = transport.getConfiguration().getMaxMessageSize()
        @Assert(maxSize, 1000)

        // Test that reading beyond max size throws exception
        let exception = @ExpectThrows[TTransportException]({ 
            let read = Array(maxSize + 1, repeat: 0_u8)
            transport.read(read, 0, maxSize + 1)
        })
        @Assert(exception.getOrThrow().getType(), TTransportException.MESSAGE_SIZE_LIMIT)
        transport.close()
    }

    @TestCase
    func testConstructorWithConfiguration(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(500)
        config.setMaxFrameSize(100)

        let transport = TStreamTransport(config)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 500)
        @Assert(transport.getConfiguration().getMaxFrameSize(), 100)
        @Assert(transport.isOpen(), false)
        @Assert(transport.inputStream.isNone(), true)
        @Assert(transport.outputStream.isNone(), true)
    }

    @TestCase
    func testConstructorWithConfigurationAndStreams(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(1000)
        let input = FakeInputStream("test".toData())
        let output = FakeOutputStream()

        let transport = TStreamTransport(config, inputStream: input, outputStream: output)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 1000)
        @Assert(transport.isOpen(), true)
        @Assert(transport.inputStream.isSome(), true)
        @Assert(transport.outputStream.isSome(), true)
    }

    @TestCase
    func testConstructorWithConfigurationAndInputStreamOnly(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(750)
        let input = FakeInputStream("hello".toData())

        let transport = TStreamTransport(config, inputStream: input)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 750)
        @Assert(transport.isOpen(), true)
        @Assert(transport.inputStream.isSome(), true)
        @Assert(transport.outputStream.isNone(), true)
    }
}

// Simple in-memory InputStream for tests
private class FakeInputStream <: InputStream {
    private var data: Data
    private var pos: Int64 = 0

    public init(bytes: Data) {
        this.data = bytes
    }

    public func read(buf: Array<Byte>): Int64 {
        if (pos >= data.size) {
            return 0
        }
        let toCopy = min(buf.size, data.size - pos)
        data.copyTo(Data(buf), pos, 0, toCopy)
        pos += toCopy
        toCopy
    }
}

// Simple in-memory OutputStream for tests
private class FakeOutputStream <: OutputStream {
    public var written: Data = Data()
    public var flushed: Bool = false

    public func write(buf: Array<Byte>): Unit {
        if (buf.size == 0) {
            return
        }
        written = written.concat(buf)
    }

    public func flush(): Unit {
        flushed = true
    }
}
