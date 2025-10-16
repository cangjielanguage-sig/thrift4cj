package thrift_benchmark_cangjie_proto

import std.core.Duration
import std.unittest.Configuration
import std.unittest.DataStrategyProcessor
import std.unittest.ExplicitGcType
import std.unittest.KeyBatchSize
import std.unittest.KeyMinBatches
import std.unittest.KeyExplicitGC
import std.unittest.KeyMeasurementInfo
import std.unittest.KeyMinDuration
import std.unittest.KeyWarmup
import std.unittest.Measurement
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.TimeNow
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Bench
import std.unittest.testmacro.Configure
import std.unittest.testmacro.Test
import thrift4cj.Data
import thrift4cj.TBinaryProtocol
import thrift4cj.TByteArrayTransport
import thrift4cj.TField
import thrift4cj.TMessageType
import thrift4cj.TType
import thrift4cj.TWrappedProtocol
import thrift4cj.UUID

@Configure[
    warmup: 3,
    minDuration: Duration.second,
    minBatches: 3,
    batchSize: 1,
    explicitGC: ExplicitGcType.Disabled
]
@Test
class TWrappedProtocolBench {
    private let transport = TByteArrayTransport()
    private let inner = TBinaryProtocol(TByteArrayTransport())
    private let proto = TWrappedProtocol(inner)

    private func reset() {
        transport.reset()
    }
    private func clear() {
        transport.clear()
    }

    @Bench
    func writeMessageBegin() {
        let innerNoop = TBinaryProtocol(TByteArrayTransport())
        let p = TWrappedProtocol(innerNoop)
        let iters: Int32 = 100000
        var i: Int32 = 0
        while (i < iters) {
            p.writeMessageBegin("wrapped", TMessageType.CALL, i);
            i = i + 1
        }
    }

    @Bench
    func writeMessageEnd() {
        let p = TWrappedProtocol(TBinaryProtocol(TByteArrayTransport()))
        let iters: Int32 = 300000
        var i: Int32 = 0
        while (i < iters) {
            p.writeMessageEnd();
            i = i + 1
        }
    }

    @Bench
    func writePrimitives() {
        clear()
        let iters: Int32 = 200000
        var i: Int32 = 0
        let u = UUID("12345678-1234-5678-1234-567812345678")
        let bin = Data(16, repeat: 0xAB_u8)
        while (i < iters) {
            proto.writeBool((i & 1_i32) == 0_i32)
            proto.writeByte(UInt8(i & 0xFF_i32))
            proto.writeInt16(Int16(i & 0x7FFF_i32))
            proto.writeInt32(i)
            proto.writeInt64(Int64(i) * 17_i64)
            proto.writeFloat64(Float64(i) * 1.001)
            if ((i & 1023_i32) == 0_i32) {
                proto.writeString("abc")
            }
            proto.writeBinary(bin)
            proto.writeUuid(u)
            i = i + 1
        }
    }

    @Bench
    func readPrimitives() {
        clear()
        let iters: Int32 = 200000
        var i: Int32 = 0
        let u = UUID("12345678-1234-5678-1234-567812345678")
        let bin = Data(16, repeat: 0xAB_u8)
        while (i < iters) {
            proto.writeBool((i & 1_i32) == 0_i32)
            proto.writeByte(UInt8(i & 0xFF_i32))
            proto.writeInt16(Int16(i & 0x7FFF_i32))
            proto.writeInt32(i)
            proto.writeInt64(Int64(i) * 17_i64)
            proto.writeFloat64(Float64(i) * 1.001)
            if ((i & 1023_i32) == 0_i32) {
                proto.writeString("abc")
            }
            proto.writeBinary(bin)
            proto.writeUuid(u)
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            acc = acc + (if (proto.readBool()) {
                1_i64
            } else {
                0_i64
            })
            acc = acc + Int64(proto.readByte())
            acc = acc + Int64(proto.readInt16())
            acc = acc + Int64(proto.readInt32())
            acc = acc + proto.readInt64()
            acc = acc + Int64(proto.readFloat64().toBits() & 0xFF_u64)
            if ((i & 1023_i32) == 0_i32) {
                let _ = proto.readString()
            }
            acc = acc + Int64(proto.readBinary().size)
            let _ = proto.readUuid();
            acc = acc + 1_i64
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func comboAll() {
        clear()
        proto.writeMessageBegin("svc", TMessageType.CALL, 1)
        proto.writeStructBegin("Args")
        proto.writeFieldBegin(TField("id", TType.I64, 1))
        proto.writeInt64(777)
        proto.writeFieldEnd()
        proto.writeFieldBegin(TField("name", TType.STRING, 2))
        proto.writeString("Alice")
        proto.writeFieldEnd()
        proto.writeFieldStop()
        proto.writeStructEnd()
        proto.writeMessageEnd()

        reset()
        let _ = proto.readMessageBegin()
        let _ = proto.readStructBegin()
        var f = proto.readFieldBegin()
        while (f.fieldType != TType.STOP) {
            if (f.fieldType == TType.I64) {
                let _ = proto.readInt64()
            } else if (f.fieldType == TType.STRING) {
                let _ = proto.readString()
            }
            proto.readFieldEnd()
            f = proto.readFieldBegin()
        }
        proto.readStructEnd()
        proto.readMessageEnd()
    }
}
