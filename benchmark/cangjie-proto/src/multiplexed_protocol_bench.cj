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
import thrift4cj.TMultiplexedProtocol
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
class TMultiplexedProtocolBench {
    private let transport = TByteArrayTransport()
    private let inner = TBinaryProtocol(TByteArrayTransport())
    private let proto = TMultiplexedProtocol(inner, "svc")

    private func reset() {
        transport.reset()
    }
    private func clear() {
        transport.clear()
    }

    @Bench
    func writeMessageBeginCall() {
        let p = TMultiplexedProtocol(TBinaryProtocol(TByteArrayTransport()), "svc")
        let iters: Int32 = 80000
        var i: Int32 = 0
        while (i < iters) {
            p.writeMessageBegin("method", TMessageType.CALL, i);
            i = i + 1
        }
    }

    @Bench
    func writeMessageBeginReply() {
        let p = TMultiplexedProtocol(TBinaryProtocol(TByteArrayTransport()), "svc")
        let iters: Int32 = 80000
        var i: Int32 = 0
        while (i < iters) {
            p.writeMessageBegin("method", TMessageType.REPLY, i);
            i = i + 1
        }
    }

    @Bench
    func writeMessageEnd() {
        let p = TMultiplexedProtocol(TBinaryProtocol(TByteArrayTransport()), "svc")
        let iters: Int32 = 200000
        var i: Int32 = 0
        while (i < iters) {
            p.writeMessageEnd();
            i = i + 1
        }
    }

    @Bench
    func comboAll() {
        clear()
        proto.writeMessageBegin("echo", TMessageType.CALL, 7)
        proto.writeStructBegin("Args")
        proto.writeFieldBegin(TField("msg", TType.STRING, 1))
        proto.writeString("hi")
        proto.writeFieldEnd()
        proto.writeFieldStop()
        proto.writeStructEnd()
        proto.writeMessageEnd()

        reset()
        let _ = proto.readMessageBegin()
        let _ = proto.readStructBegin()
        let f = proto.readFieldBegin()
        if (f.fieldType == TType.STRING) {
            let _ = proto.readString()
        }
        proto.readFieldEnd()
        let _ = proto.readFieldBegin() // should be STOP
        proto.readStructEnd()
        proto.readMessageEnd()
    }
}
