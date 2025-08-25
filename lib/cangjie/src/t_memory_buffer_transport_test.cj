package thrift4cj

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
class TMemoryBufferTransportTest {
    @TestCase
    func initialStateAndBasicRead(): Unit {
        let t = TMemoryBufferTransport(Data(), flushHandler: None)
        @Assert(0_i32, t.position)
        @Assert(0_i32, t.bytesRemainingInBuffer)

        // empty read returns empty Data
        let r0 = t.read(10_i32)
        @Assert(0, r0.size)
        @Assert(0_i32, t.position)
    }

    @TestCase
    func readAdvancesPositionAndBounds(): Unit {
        let buf = dataOf([1, 2, 3, 4, 5])
        let t = TMemoryBufferTransport(buf)

        @Assert(5_i32, t.bytesRemainingInBuffer)

        let r1 = t.read(2_i32)
        @Expect(dataOf([1, 2]), r1)
        @Assert(2_i32, t.position)
        @Assert(3_i32, t.bytesRemainingInBuffer)

        let r2 = t.read(10_i32)
        @Expect(dataOf([3, 4, 5]), r2)
        @Assert(5_i32, t.position)
        @Assert(0_i32, t.bytesRemainingInBuffer)

        // further reads yield empty
        let r3 = t.read(1_i32)
        @Assert(0, r3.size)
        @Assert(5_i32, t.position)
    }

    @TestCase
    func consumeBufferSkipsBytes(): Unit {
        let buf = dataOf([9, 8, 7])
        let t = TMemoryBufferTransport(buf)

        t.consumeBuffer(1_i32)
        @Assert(1_i32, t.position)
        @Assert(2_i32, t.bytesRemainingInBuffer)

        let r = t.read(2_i32)
        @Expect(dataOf([8, 7]), r)
        @Assert(3_i32, t.position)
        @Assert(0_i32, t.bytesRemainingInBuffer)
    }

    @TestCase
    func consumeBufferDoesNotOverrun(): Unit {
        let t = TMemoryBufferTransport(dataOf([1, 2]))
        // request to consume more than available should clamp to remaining (2)
        t.consumeBuffer(5_i32)
        @Assert(2_i32, t.position)
        @Assert(0_i32, t.bytesRemainingInBuffer)
        let r = t.read(1_i32)
        @Assert(0, r.size)
    }

    @TestCase
    func writeAccumulatesAndFlushInvokesHandler(): Unit {
        let handler = {_: TMemoryBufferTransport, _: Data => throw TTransportException("flushed")}

        let t = TMemoryBufferTransport(Data(), flushHandler: handler)
        t.write(dataOf([10, 11]))
        t.write(dataOf([12]))

        // Before flush, writeBuffer has all bytes
        @Expect(dataOf([10, 11, 12]), t.writeBuffer)

        let e = @ExpectThrows[TTransportException]({ t.flush() })
        @Assert("flushed", e.getOrThrow().message)

        // flush does not clear by design
        @Expect(dataOf([10, 11, 12]), t.writeBuffer)
    }

    @TestCase
    func constructorWithFlushHandlerOnly(): Unit {
        let handler: ?(TMemoryBufferTransport, Data) -> Unit = {_, _ => throw TTransportException("flush-only-ctor")}
        let t = TMemoryBufferTransport(flushHandler: handler)
        @Assert(0, t.readBuffer.size)
        t.write(dataOf([1]))
        let e = @ExpectThrows[TTransportException]({ t.flush() })
        @Assert("flush-only-ctor", e.getOrThrow().message)
    }

    @TestCase
    func clearResetsBuffers(): Unit {
        let t = TMemoryBufferTransport(dataOf([1, 2, 3]))
        t.write(dataOf([4, 5]))
        @Assert(3, t.readBuffer.size)
        @Assert(2, t.writeBuffer.size)

        t.clear()
        @Assert(0, t.readBuffer.size)
        @Assert(0, t.writeBuffer.size)
        // position remains unchanged (0 here)
        @Assert(0_i32, t.position)
    }

    @TestCase
    func resetReplacesBuffersKeepsPosition(): Unit {
        let t = TMemoryBufferTransport(dataOf([1, 2, 3]))
        _ = t.read(2_i32) // position -> 2
        @Assert(2_i32, t.position)

        t.reset(readBuffer: dataOf([7, 8]), writeBuffer: dataOf([9]))
        @Assert(1, t.writeBuffer.size)
        @Expect(dataOf([9]), t.writeBuffer) // replaced, not appended
        @Assert(2, t.readBuffer.size)
        @Expect(dataOf([7, 8]), t.readBuffer)
        // position unchanged
        @Assert(2_i32, t.position)

        // bytesRemaining may be negative; read should return empty
        let r = t.read(1_i32)
        @Assert(0, r.size)
    }

    @TestCase
    func bytesRemainingClampedAfterResetSmaller(): Unit {
        let t = TMemoryBufferTransport(dataOf([1, 2, 3]))
        _ = t.read(3_i32) // position -> 3

        // now shrink read buffer so remain would be negative without clamp
        t.reset(readBuffer: dataOf([9]))
        @Assert(0_i32, t.bytesRemainingInBuffer)
        let r = t.read(1_i32)
        @Assert(0, r.size)
    }

    @TestCase
    func writeIgnoresEmptyData(): Unit {
        let t = TMemoryBufferTransport(Data(), flushHandler: None)
        t.write(dataOf([42]))
        @Expect(dataOf([42]), t.writeBuffer)

        // write empty should be a no-op (covers early return)
        t.write(Data())
        @Expect(dataOf([42]), t.writeBuffer)
    }

    @TestCase
    func flushInvokesBoxedHandler(): Unit {
        let calls = Box<Int>(0)
        let lastSize = Box<Int>(-1)
        let handler = {
            _: TMemoryBufferTransport, d: Data =>
            calls.value = calls.value + 1
            lastSize.value = d.size
        }
        let t = TMemoryBufferTransport(Data(), flushHandler: handler)
        t.write(dataOf([1, 2, 3]))
        t.flush()
        @Assert(1, calls.value)
        @Assert(3, lastSize.value)
        // buffer intact
        @Expect(dataOf([1, 2, 3]), t.writeBuffer)
    }

    private func dataOf(values: Array<Int32>): Data {
        let n = Int64(values.size)
        var d = Data(n, repeat: 0)
        var i = 0
        for (v in values) {
            d[i] = UInt8(v)
            i += 1
        }
        d
    }

    @TestCase
    func testMaxMessageSize(): Unit {
        // Test with custom configuration
        let config = TConfiguration()
        config.setMaxMessageSize(1000)
        let transport = TMemoryBufferTransport(config)
        let maxSize = transport.getConfiguration().getMaxMessageSize()
        @Assert(maxSize, 1000)

        // Test that we can write data up to max size
        let largeData = Array<UInt8>(maxSize) {i => UInt8(i % 256)}
        transport.write(largeData)

        // Test that reading beyond max size throws exception
        let exception = @ExpectThrows[TTransportException]({ 
            transport.read(Int32(maxSize + 1)) 
        })
        @Assert(exception.getOrThrow().getType(), TTransportException.MESSAGE_SIZE_LIMIT)
    }

    @TestCase
    func testConstructorWithConfiguration(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(500)
        config.setMaxFrameSize(100)

        let transport = TMemoryBufferTransport(config)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 500)
        @Assert(transport.getConfiguration().getMaxFrameSize(), 100)
        @Assert(transport.readBuffer.size, 0)
        @Assert(transport.writeBuffer.size, 0)
        @Assert(transport.position, 0)
    }

    @TestCase
    func testConstructorWithConfigurationAndFlushHandler(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(1000)
        let handler: ?(TMemoryBufferTransport, Data) -> Unit = {_, _ => throw TTransportException("test-handler")}

        let transport = TMemoryBufferTransport(config, flushHandler: handler)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 1000)
        @Assert(transport.readBuffer.size, 0)
        @Assert(transport.writeBuffer.size, 0)

        // Test that flush handler is properly set
        transport.write([1u8, 2u8])
        let exception = @ExpectThrows[TTransportException]({ transport.flush() })
        @Assert(exception.getOrThrow().message, "test-handler")
    }

    @TestCase
    func testConstructorWithReadBufferConfigurationAndFlushHandler(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(750)
        let testData = [10u8, 20u8, 30u8]
        let handler: ?(TMemoryBufferTransport, Data) -> Unit = {_, _ =>}

        let transport = TMemoryBufferTransport(config, testData, flushHandler: handler)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 750)
        @Assert(transport.readBuffer, testData)
        @Assert(transport.writeBuffer.size, 0)
        @Assert(transport.position, 0)
    }
}
