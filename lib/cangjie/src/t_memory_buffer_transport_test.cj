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
        let buf = [1_u8, 2_u8, 3_u8, 4_u8, 5_u8].toData()
        let t = TMemoryBufferTransport(buf)

        @Assert(5_i32, t.bytesRemainingInBuffer)

        let r1 = t.read(2_i32)
        @Expect([1_u8, 2_u8].toData(), r1)
        @Assert(2_i32, t.position)
        @Assert(3_i32, t.bytesRemainingInBuffer)

        let r2 = t.read(10_i32)
        @Expect([3_u8, 4_u8, 5_u8].toData(), r2)
        @Assert(5_i32, t.position)
        @Assert(0_i32, t.bytesRemainingInBuffer)

        // further reads yield empty
        let r3 = t.read(1_i32)
        @Assert(0, r3.size)
        @Assert(5_i32, t.position)
    }

    @TestCase
    func consumeBufferSkipsBytes(): Unit {
        let buf = [9_u8, 8_u8, 7_u8].toData()
        let t = TMemoryBufferTransport(buf)

        t.consumeBuffer(1_i32)
        @Assert(1_i32, t.position)
        @Assert(2_i32, t.bytesRemainingInBuffer)

        let r = t.read(2_i32)
        @Expect([8_u8, 7_u8].toData(), r)
        @Assert(3_i32, t.position)
        @Assert(0_i32, t.bytesRemainingInBuffer)
    }

    @TestCase
    func consumeBufferDoesNotOverrun(): Unit {
        let t = TMemoryBufferTransport([1_u8, 2_u8].toData())
        // request to consume more than available should clamp to remaining (2)
        t.consumeBuffer(5_i32)
        @Assert(2_i32, t.position)
        @Assert(0_i32, t.bytesRemainingInBuffer)
        let r = t.read(1_i32)
        @Assert(0, r.size)
    }

    @TestCase
    func writeAccumulatesAndFlushInvokesHandler(): Unit {
        let handler = {_: TMemoryBufferTransport, _: Data => handlerException("flushed")}

        let t = TMemoryBufferTransport(Data(), flushHandler: handler)
        t.write([10_u8, 11_u8].toData())
        t.write([12_u8].toData())

        // Before flush, writeBuffer has all bytes
        @Expect([10_u8, 11_u8, 12_u8].toData(), t.writeBuffer)

        let e = @ExpectThrows[TTransportException]({ t.flush() })
        @Assert("flushed", e.getOrThrow().message)

        // flush does not clear by design
        @Expect([10_u8, 11_u8, 12_u8].toData(), t.writeBuffer)
    }

    @TestCase
    func constructorWithFlushHandlerOnly(): Unit {
        let handler = {_: TMemoryBufferTransport, _: Data => handlerException("flush-only-ctor")}
        let t = TMemoryBufferTransport(flushHandler: handler)
        @Assert(0, t.readBuffer.size)
        t.write([1_u8].toData())
        let e = @ExpectThrows[TTransportException]({ t.flush() })
        @Assert("flush-only-ctor", e.getOrThrow().message)
    }

    @TestCase
    func clearResetsBuffers(): Unit {
        let t = TMemoryBufferTransport([1_u8, 2_u8, 3_u8].toData())
        t.write([4_u8, 5_u8].toData())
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
        let t = TMemoryBufferTransport([1_u8, 2_u8, 3_u8].toData())
        _ = t.read(2_i32) // position -> 2
        @Assert(2_i32, t.position)

        t.reset(readBuffer: [7_u8, 8_u8].toData(), writeBuffer: [9_u8].toData())
        @Assert(1, t.writeBuffer.size)
        @Expect([9_u8].toData(), t.writeBuffer) // replaced, not appended
        @Assert(2, t.readBuffer.size)
        @Expect([7_u8, 8_u8].toData(), t.readBuffer)
        // position unchanged
        @Assert(2_i32, t.position)

        // bytesRemaining may be negative; read should return empty
        let r = t.read(1_i32)
        @Assert(0, r.size)
    }

    @TestCase
    func bytesRemainingClampedAfterResetSmaller(): Unit {
        let t = TMemoryBufferTransport([1_u8, 2_u8, 3_u8].toData())
        _ = t.read(3_i32) // position -> 3

        // now shrink read buffer so remain would be negative without clamp
        t.reset(readBuffer: [9_u8].toData())
        @Assert(0_i32, t.bytesRemainingInBuffer)
        let r = t.read(1_i32)
        @Assert(0, r.size)
    }

    @TestCase
    func writeIgnoresEmptyData(): Unit {
        let t = TMemoryBufferTransport(Data(), flushHandler: None)
        t.write([42_u8].toData())
        @Expect([42_u8].toData(), t.writeBuffer)

        // write empty should be a no-op (covers early return)
        t.write(Data())
        @Expect([42_u8].toData(), t.writeBuffer)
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
        t.write([1_u8, 2_u8, 3_u8].toData())
        t.flush()
        @Assert(1, calls.value)
        @Assert(3, lastSize.value)
        // buffer intact
        @Expect([1_u8, 2_u8, 3_u8].toData(), t.writeBuffer)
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
        let largeData: Data = Data(maxSize) {i => UInt8(i % 256)}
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
        let handler = {_: TMemoryBufferTransport, _: Data => handlerException("test-handler")}

        let transport = TMemoryBufferTransport(config, flushHandler: handler)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 1000)
        @Assert(transport.readBuffer.size, 0)
        @Assert(transport.writeBuffer.size, 0)

        // Test that flush handler is properly set
        transport.write([1u8, 2u8].toData())
        let exception = @ExpectThrows[TTransportException]({ transport.flush() })
        @Assert(exception.getOrThrow().message, "test-handler")
    }

    @TestCase
    func testConstructorWithReadBufferConfigurationAndFlushHandler(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(750)
        let testData: Data = Data(10u8, 20u8, 30u8)

        let transport = TMemoryBufferTransport(config, testData, flushHandler: {_: TMemoryBufferTransport, _: Data =>})
        @Assert(transport.getConfiguration().getMaxMessageSize(), 750)
        @Assert(transport.readBuffer, testData)
        @Assert(transport.writeBuffer.size, 0)
        @Assert(transport.position, 0)
    }

    /**
     * @throws TTransportException
     */
    private static func handlerException(msg: String): Unit {
        throw TTransportException(msg)
    }
}
