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
        let out = Array(6, repeat: 0_u8)
        let bytesRead = tr.readAll(out, 0, 6)
        @Expect(6_i64, bytesRead)
        @Expect(src, Data(out.slice(0, bytesRead)))
    }

    @TestCase
    func readAllThrowsOnEOF(): Unit {
        let src: Data = Data(1_u8, 2_u8, 3_u8)
        var plan: Data = Data(2, repeat: 0)
        plan[0] = 2
        plan[1] = 2
        let tr = StubTransport(source: src, plan: plan)
        @AssertThrows[TTransportException]({
            let out = Array(4, repeat: 0_u8)
            tr.readAll(out, 0, 4)
        })
    }

    @TestCase
    func readAllZeroSizeReturnsEmpty(): Unit {
        let src: Data = Data(10_u8, 20_u8, 30_u8)
        let tr = StubTransport(source: src)

        let out = Array(0, repeat: 0_u8)
        let bytesRead3 = tr.readAll(out, 0, 0)
        @Assert(0_i64, bytesRead3)
    }

    @TestCase
    func defaultIsOpenOpenCloseNoop(): Unit {
        let tr = StubTransport(source: Data(1_u8, 2_u8))
        @Expect(true, tr.isOpen())
        tr.open()
        tr.close()
        tr.flush()
    }

    @TestCase
    func readBufferWithOffset(): Unit {
        let src: Data = Data(1_u8, 2_u8, 3_u8, 4_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(6, repeat: 0_u8)
        let bytesRead2 = tr.read(buffer, 2, 2)

        @Assert(2_i64, bytesRead2)
        @Assert(0_u8, buffer[0]) // offset area should be unchanged
        @Assert(0_u8, buffer[1]) // offset area should be unchanged
        @Assert(1_u8, buffer[2]) // data starts at offset
        @Assert(2_u8, buffer[3]) // data continues
        @Assert(0_u8, buffer[4]) // beyond read area should be unchanged
        @Assert(0_u8, buffer[5]) // beyond read area should be unchanged
    }

    @TestCase
    func readBufferZeroLengthReturnsZero(): Unit {
        let src: Data = Data(1_u8, 2_u8, 3_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        let zeroBytesRead = tr.read(buffer, 0, 0)

        @Assert(0_i64, zeroBytesRead)
    }

    @TestCase
    func readBufferEOFReturnsZero(): Unit {
        let src: Data = Data(1_u8, 2_u8)
        let tr = StubTransport(source: src)

        // Read all available data first
        var buffer1: Array<Byte> = Array(2, repeat: 0_u8)
        let bytesRead1 = tr.read(buffer1, 0, 2)
        @Assert(2_i64, bytesRead1)

        // Try to read more - should return 0
        var buffer2: Array<Byte> = Array(1, repeat: 0_u8)
        let bytesRead2 = tr.read(buffer2, 0, 1)
        @Assert(0_i64, bytesRead2)
    }

    @TestCase
    func readBufferConvenienceMethod(): Unit {
        let src: Data = Data(1_u8, 2_u8, 3_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        let threeBytesRead = tr.read(buffer)

        @Assert(3_i64, threeBytesRead)
        @Assert(1_u8, buffer[0])
        @Assert(2_u8, buffer[1])
        @Assert(3_u8, buffer[2])
    }

    @TestCase
    func readAllBufferSuccessWithPartialChunks(): Unit {
        // src: "abcdef"
        let src: Data = Data(97_u8, 98_u8, 99_u8, 100_u8, 101_u8, 102_u8)
        var plan: Data = Data(3, repeat: 0)
        plan[0] = 1
        plan[1] = 2
        plan[2] = 3
        let tr = StubTransport(source: src, plan: plan)

        var buffer: Array<Byte> = Array(6, repeat: 0_u8)
        let sixBytesRead = tr.readAll(buffer, 0, 6)

        @Assert(6_i64, sixBytesRead)
        @Assert(97_u8, buffer[0])
        @Assert(98_u8, buffer[1])
        @Assert(99_u8, buffer[2])
        @Assert(100_u8, buffer[3])
        @Assert(101_u8, buffer[4])
        @Assert(102_u8, buffer[5])
    }

    @TestCase
    func readAllBufferWithOffset(): Unit {
        let src: Data = Data(1_u8, 2_u8, 3_u8, 4_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(6, repeat: 0_u8)
        let twoBytesRead = tr.readAll(buffer, 2, 2)

        @Assert(2_i64, twoBytesRead)
        @Assert(0_u8, buffer[0]) // offset area should be unchanged
        @Assert(0_u8, buffer[1]) // offset area should be unchanged
        @Assert(1_u8, buffer[2]) // data starts at offset
        @Assert(2_u8, buffer[3]) // data continues
        @Assert(0_u8, buffer[4]) // beyond read area should be unchanged
        @Assert(0_u8, buffer[5]) // beyond read area should be unchanged
    }

    @TestCase
    func readAllBufferZeroLengthReturnsZero(): Unit {
        let src: Data = Data(1_u8, 2_u8, 3_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        let zeroBytes = tr.readAll(buffer, 0, 0)

        @Assert(0_i64, zeroBytes)
    }

    @TestCase
    func readAllBufferThrowsOnEOF(): Unit {
        let src: Data = Data(1_u8, 2_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        @AssertThrows[TTransportException]({
            tr.readAll(buffer, 0, 3)
        })
    }

    @TestCase
    func readAllBufferConvenienceMethod(): Unit {
        let src: Data = Data(1_u8, 2_u8, 3_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        let threeBytes = tr.readAll(buffer)

        @Assert(3_i64, threeBytes)
        @Assert(1_u8, buffer[0])
        @Assert(2_u8, buffer[1])
        @Assert(3_u8, buffer[2])
    }

    @TestCase
    func writeMethodNoop(): Unit {
        let tr = StubTransport(source: Data())
        // Should not throw
        tr.write(Data(1_u8, 2_u8, 3_u8))
        tr.write(Data())
    }

    @TestCase
    func flushMethodNoop(): Unit {
        let tr = StubTransport(source: Data())
        // Should not throw
        tr.flush()
    }

    @TestCase
    func isOpenReturnsTrueByDefault(): Unit {
        let tr = StubTransport(source: Data())
        @Expect(true, tr.isOpen())
    }

    @TestCase
    func isClosedReturnsFalseWhenOpen(): Unit {
        let tr = StubTransport(source: Data())
        @Expect(false, tr.isClosed())
    }

    @TestCase
    func openMethodNoop(): Unit {
        let tr = StubTransport(source: Data())
        // Should not throw
        tr.open()
        @Expect(true, tr.isOpen())
    }

    @TestCase
    func closeMethodNoop(): Unit {
        let tr = StubTransport(source: Data())
        // Should not throw
        tr.close()
        @Expect(true, tr.isOpen()) // Still open after close (noop)
    }

    @TestCase
    func ensureReadBytesAvailableNoop(): Unit {
        let tr = StubTransport(source: Data())
        // Should not throw
        tr.ensureReadBytesAvailable(100)
    }

    @TestCase
    func readBufferNegativeLengthReturnsZero(): Unit {
        let src: Data = Data(1_u8, 2_u8, 3_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        let emptyRead = tr.read(buffer, 0, -1)

        @Assert(0_i64, emptyRead)
    }

    @TestCase
    func readAllBufferNegativeLengthReturnsZero(): Unit {
        let src: Data = Data(1_u8, 2_u8, 3_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(3, repeat: 0_u8)
        let noBytes = tr.readAll(buffer, 0, -1)

        @Assert(0_i64, noBytes)
    }

    @TestCase
    func readBufferExceedsAvailableData(): Unit {
        let src: Data = Data(1_u8, 2_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(5, repeat: 0_u8)
        let twoBytes = tr.read(buffer, 0, 5)

        @Assert(2_i64, twoBytes) // Only 2 bytes available
        @Assert(1_u8, buffer[0])
        @Assert(2_u8, buffer[1])
        @Assert(0_u8, buffer[2]) // Rest unchanged
        @Assert(0_u8, buffer[3]) // Rest unchanged
        @Assert(0_u8, buffer[4]) // Rest unchanged
    }

    @TestCase
    func readAllBufferExceedsAvailableDataThrows(): Unit {
        let src: Data = Data(1_u8, 2_u8)
        let tr = StubTransport(source: src)

        var buffer: Array<Byte> = Array(5, repeat: 0_u8)
        @AssertThrows[TTransportException]({
            tr.readAll(buffer, 0, 5)
        })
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

    public override func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        if (len <= 0) {
            return 0
        }

        if (this.offset >= Int32(source.size)) {
            return 0
        }

        var toRead = min(Int32(source.size) - this.offset, Int32(len))
        if (Int32(plan.size) > planIndex) {
            let planned = Int32(plan[Int64(planIndex)])
            planIndex += 1
            toRead = min(toRead, planned)
        }

        let dataToRead = source[Int64(this.offset)..(Int64(this.offset) + Int64(toRead))]

        // Copy the data to the destination buffer
        let dataArray = dataToRead.toArray()
        dataArray.copyTo(buffer, 0, offset, dataArray.size)

        this.offset += toRead
        dataArray.size
    }

    public override func write(_: Data): Unit {}
    public override func flush(): Unit {}
}
