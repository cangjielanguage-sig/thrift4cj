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
import thrift4cj.UUID

@Configure[
    warmup: 3,
    minDuration: Duration.second,
    minBatches: 3,
    batchSize: 1,
    explicitGC: ExplicitGcType.Disabled
]
@Test
class TBinaryProtocolBench {
    private let transport = TByteArrayTransport()
    private var proto = TBinaryProtocol(transport)

    private func reset() {
        transport.reset()
    }

    private func clear() {
        transport.clear()
        proto = TBinaryProtocol(transport)
    }

    // Constructors
    @Bench
    func newDefault() {
        let _ = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
    }

    @Bench
    func newCustomFlags() {
        let _ = TBinaryProtocol(TByteArrayTransport(1024 * 1024), true, true)
    }

    // Message begin/end
    @Bench
    func writeMessageBegin() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
        let iters: Int32 = 200000
        var i: Int32 = 0
        while (i < iters) {
            p.writeMessageBegin("m", TMessageType.CALL, i);
            i = i + 1
        }
    }

    @Bench
    func writeMessageEnd() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            p.writeMessageEnd();
            i = i + 1
        }
    }

    @Bench
    func readMessageBegin() {
        clear()
        let iters: Int32 = 200000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeMessageBegin("m", TMessageType.CALL, i)
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            let (name, mt, sid) = proto.readMessageBegin()
            acc = acc + Int64(name.size) + Int64(mt.toInt32()) + Int64(sid)
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func readMessageEnd() {
        clear()
        let iters: Int32 = 200000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeMessageBegin("m", TMessageType.CALL, i)
            i = i + 1
        }
        reset()
        i = 0
        while (i < iters) {
            let _ = proto.readMessageBegin()
            proto.readMessageEnd()
            i = i + 1
        }
    }

    // Struct begin/end
    @Bench
    func writeStructBegin() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
        let iters: Int32 = 2000000
        var i: Int32 = 0
        while (i < iters) {
            p.writeStructBegin("S");
            i = i + 1
        }
    }

    @Bench
    func writeStructEnd() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
        let iters: Int32 = 2000000
        var i: Int32 = 0
        while (i < iters) {
            p.writeStructEnd();
            i = i + 1
        }
    }

    @Bench
    func readStructBegin() {
        clear()
        // No bytes consumed in binary; just loop reads
        let iters: Int32 = 1000000
        var i: Int32 = 0
        var acc: Int32 = 0
        while (i < iters) {
            let s = proto.readStructBegin()
            acc = acc + Int32(s.size)
            i = i + 1
        }
        @Assert(acc >= 0_i32, true)
    }

    @Bench
    func readStructEnd() {
        clear()
        // No bytes consumed; just loop calls
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            proto.readStructEnd()
            i = i + 1
        }
    }

    // Field begin/end/stop
    @Bench
    func writeFieldBegin() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 500000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeFieldBegin(TField("f", TType.I32, 1));
            i = i + 1
        }
    }

    @Bench
    func writeFieldEnd() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 1000000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeFieldEnd();
            i = i + 1
        }
    }

    @Bench
    func writeFieldStop() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 1000000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeFieldStop();
            i = i + 1
        }
    }

    @Bench
    func readFieldBegin() {
        clear()
        let iters: Int32 = 500000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeFieldBegin(TField("f", TType.I32, 1))
            i = i + 1
        }
        reset()
        i = 0
        var t: Int32 = 0
        while (i < iters) {
            let f = proto.readFieldBegin()
            t = t + Int32(f.id)
            i = i + 1
        }
        @Assert(t >= 0_i32, true)
    }

    @Bench
    func readFieldEnd() {
        clear()
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            proto.readFieldEnd()
            i = i + 1
        }
    }

    // Map begin/end
    @Bench
    func writeMapBegin() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
        let iters: Int32 = 250000
        var i: Int32 = 0
        while (i < iters) {
            p.writeMapBegin(TType.I32, TType.I64, 2);
            i = i + 1
        }
    }

    @Bench
    func writeMapEnd() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            p.writeMapEnd();
            i = i + 1
        }
    }

    @Bench
    func readMapBegin() {
        clear()
        let iters: Int32 = 250000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeMapBegin(TType.I32, TType.I64, 2);
            i = i + 1
        }
        reset()
        i = 0
        var s: Int32 = 0
        while (i < iters) {
            let (_, _, n) = proto.readMapBegin()
            s = s + n
            i = i + 1
        }
        @Assert(s >= 0_i32, true)
    }

    @Bench
    func readMapEnd() {
        clear()
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            proto.readMapEnd();
            i = i + 1
        }
    }

    // Set begin/end
    @Bench
    func writeSetBegin() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
        let iters: Int32 = 400000
        var i: Int32 = 0
        while (i < iters) {
            p.writeSetBegin(TType.I32, 4);
            i = i + 1
        }
    }

    @Bench
    func writeSetEnd() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            p.writeSetEnd();
            i = i + 1
        }
    }

    @Bench
    func readSetBegin() {
        clear()
        let iters: Int32 = 400000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeSetBegin(TType.I32, 4);
            i = i + 1
        }
        reset()
        i = 0
        var s: Int32 = 0
        while (i < iters) {
            let (_, n) = proto.readSetBegin();
            s = s + n
            i = i + 1
        }
        @Assert(s >= 0_i32, true)
    }

    @Bench
    func readSetEnd() {
        clear()
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            proto.readSetEnd();
            i = i + 1
        }
    }

    // List begin/end
    @Bench
    func writeListBegin() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
        let iters: Int32 = 400000
        var i: Int32 = 0
        while (i < iters) {
            p.writeListBegin(TType.I64, 8);
            i = i + 1
        }
    }

    @Bench
    func writeListEnd() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024))
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            p.writeListEnd();
            i = i + 1
        }
    }

    @Bench
    func readListBegin() {
        clear()
        let iters: Int32 = 400000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeListBegin(TType.I64, 8);
            i = i + 1
        }
        reset()
        i = 0
        var s: Int32 = 0
        while (i < iters) {
            let (_, n) = proto.readListBegin();
            s = s + n
            i = i + 1
        }
        @Assert(s >= 0_i32, true)
    }

    @Bench
    func readListEnd() {
        clear()
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            proto.readListEnd();
            i = i + 1
        }
    }

    // Transport getter
    @Bench
    func getTransport() {
        let _ = TBinaryProtocol(TByteArrayTransport()).getTransport()
    }

    // Primitives read/write
    @Bench
    func writeBool() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 1000000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeBool((i & 1_i32) == 0_i32);
            i = i + 1
        }
    }

    @Bench
    func readBool() {
        clear()
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeBool((i & 1_i32) == 0_i32);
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
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func writeByte() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 1000000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeByte(UInt8(i & 0xFF_i32));
            i = i + 1
        }
    }

    @Bench
    func readByte() {
        clear()
        let iters: Int32 = 1000000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeByte(UInt8(i & 0xFF_i32));
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            acc = acc + Int64(proto.readByte())
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func writeInt16() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 800000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeInt16(Int16(i & 0x7FFF_i32));
            i = i + 1
        }
    }

    @Bench
    func readInt16() {
        clear()
        let iters: Int32 = 800000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeInt16(Int16(i & 0x7FFF_i32));
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            acc = acc + Int64(proto.readInt16())
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func writeInt32() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 500000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeInt32(i);
            i = i + 1
        }
    }

    @Bench
    func readInt32() {
        clear()
        let iters: Int32 = 500000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeInt32(i);
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            acc = acc + Int64(proto.readInt32())
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func writeInt64() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 400000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeInt64(Int64(i) * 17_i64);
            i = i + 1
        }
    }

    @Bench
    func readInt64() {
        clear()
        let iters: Int32 = 400000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeInt64(Int64(i) * 17_i64);
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            acc = acc + proto.readInt64()
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func writeFloat64() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 400000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeFloat64(Float64(i) * 1.001);
            i = i + 1
        }
    }

    @Bench
    func readFloat64() {
        clear()
        let iters: Int32 = 400000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeFloat64(Float64(i) * 1.001);
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            acc = acc + Int64(proto.readFloat64().toBits() & 0xFF_u64)
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func writeString() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 150000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeString("hello world");
            i = i + 1
        }
    }

    @Bench
    func writeStringAsciiLong() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let ascii = String.fromUtf8(Data(8192, repeat: 0x41_u8).toArray()); // 8KB 'A'
        let iters: Int32 = 10000;
        var i: Int32 = 0;
        while (i < iters) {
            p.writeString(ascii);
            i = i + 1
        }
    }

    @Bench
    func readString() {
        clear()
        let iters: Int32 = 150000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeString("hello world");
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int32 = 0
        while (i < iters) {
            let s = proto.readString();
            acc = acc + Int32(s.size)
            i = i + 1
        }
        @Assert(acc >= 0_i32, true)
    }

    @Bench
    func readStringAsciiLong() {
        clear()
        let ascii = String.fromUtf8(Data(8192, repeat: 0x41_u8).toArray());
        let iters: Int32 = 10000;
        var i: Int32 = 0;
        while (i < iters) {
            proto.writeString(ascii);
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            acc = acc + Int64(proto.readString().size)
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func writeBinary() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 250000;
        var i: Int32 = 0;
        let payload = Data(16, repeat: 0xAB_u8);
        while (i < iters) {
            p.writeBinary(payload);
            i = i + 1
        }
    }

    @Bench
    func writeBinaryLarge() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 20000;
        var i: Int32 = 0;
        let payload = Data(65536, repeat: 0xAB_u8);
        while (i < iters) {
            p.writeBinary(payload);
            i = i + 1
        }
    }

    @Bench
    func readBinary() {
        clear()
        let iters: Int32 = 250000
        var i: Int32 = 0
        let payload = Data(16, repeat: 0xAB_u8)
        while (i < iters) {
            proto.writeBinary(payload);
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int32 = 0
        while (i < iters) {
            let d = proto.readBinary();
            acc = acc + Int32(d.size)
            i = i + 1
        }
        @Assert(acc >= 0_i32, true)
    }

    @Bench
    func readBinaryLarge() {
        clear()
        let iters: Int32 = 20000
        var i: Int32 = 0
        let payload = Data(65536, repeat: 0xAB_u8)
        while (i < iters) {
            proto.writeBinary(payload);
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            acc = acc + Int64(proto.readBinary().size)
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func readMessageType() {
        clear()
        let iters: Int32 = 400000
        var i: Int32 = 0
        while (i < iters) {
            proto.writeByte(TMessageType.CALL.toByte());
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            acc = acc + Int64(proto.readMessageType().toInt32())
            i = i + 1
        }
        @Assert(acc >= 0_i64, true)
    }

    @Bench
    func writeUuid() {
        let p = TBinaryProtocol(TByteArrayTransport(1024 * 1024));
        let iters: Int32 = 100000;
        var i: Int32 = 0;
        let u = UUID("12345678-1234-5678-1234-567812345678");
        while (i < iters) {
            p.writeUuid(u);
            i = i + 1
        }
    }

    @Bench
    func readUuid() {
        clear()
        let iters: Int32 = 100000
        var i: Int32 = 0
        let u = UUID("12345678-1234-5678-1234-567812345678")
        while (i < iters) {
            proto.writeUuid(u);
            i = i + 1
        }
        reset()
        i = 0
        var acc: Int64 = 0
        while (i < iters) {
            let _ = proto.readUuid();
            acc = acc + 1_i64
            i = i + 1
        }
        @Assert(acc > 0_i64, true)
    }

    @Bench
    func getMinSerializedSize() {
        let _ = proto.getMinSerializedSize(TType.I64)
    }

    // Combined scenario exercising many methods together
    @Bench
    func comboAll() {
        clear()
        // Message
        proto.writeMessageBegin("svc:method", TMessageType.CALL, 42)
        // Struct with fields
        proto.writeStructBegin("Args")
        proto.writeFieldBegin(TField("id", TType.I64, 1))
        proto.writeInt64(777)
        proto.writeFieldEnd()
        proto.writeFieldBegin(TField("name", TType.STRING, 2))
        proto.writeString("Alice")
        proto.writeFieldEnd()
        proto.writeFieldBegin(TField("pts", TType.LIST, 3))
        proto.writeListBegin(TType.I32, 3)
        proto.writeInt32(1)
        proto.writeInt32(2)
        proto.writeInt32(3)
        proto.writeListEnd()
        proto.writeFieldEnd()
        proto.writeFieldStop()
        proto.writeStructEnd()
        proto.writeMessageEnd()

        // Read back
        reset()
        let _ = proto.readMessageBegin()
        let _ = proto.readStructBegin()
        var f = proto.readFieldBegin()
        while (f.fieldType != TType.STOP) {
            if (f.fieldType == TType.I64) {
                let _ = proto.readInt64()
            } else if (f.fieldType == TType.STRING) {
                let _ = proto.readString()
            } else if (f.fieldType == TType.LIST) {
                let (_t, n) = proto.readListBegin()
                for (_ in 0..n) {
                    let _ = proto.readInt32()
                }
                proto.readListEnd()
            }
            proto.readFieldEnd()
            f = proto.readFieldBegin()
        }
        proto.readStructEnd()
        proto.readMessageEnd()
    }
}
