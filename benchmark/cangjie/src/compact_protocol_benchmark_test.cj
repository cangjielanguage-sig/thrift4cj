package thrift_benchmark_cangjie

import std.core.Duration
import std.unittest.Configuration
import std.unittest.DataStrategyProcessor
import std.unittest.ExplicitGcType
import std.unittest.KeyMeasurementInfo
import std.unittest.KeyWarmup
import std.unittest.KeyMinDuration
import std.unittest.KeyMinBatches
import std.unittest.KeyBatchSize
import std.unittest.KeyExplicitGC
import std.unittest.Measurement
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.TimeNow
import std.unittest.UnitTestCase
import std.unittest.testmacro.Bench
import std.unittest.testmacro.Configure
import std.unittest.testmacro.Test
import thrift4cj.TByteArrayTransport
import thrift4cj.TPagedByteArrayTransport
import thrift_benchmark_cangjie.jobs.BenchmarkJob
import thrift_benchmark_cangjie.jobs.ProtocolWriteReadBenchmarkJob
import thrift_benchmark_cangjie.jobs.Config

@Configure[
    warmup: 5,
    minDuration: Duration.second,
    minBatches: 5,
    batchSize: 1,
    explicitGC: ExplicitGcType.Disabled
]
@Test
class CompactProtocolBenchmarkTest {
    let jobWithByteArrayTransport: BenchmarkJob
    let jobWithPagedByteArrayTransport: BenchmarkJob
    let jobWithNullTransport: BenchmarkJob

    public init() {
        let config = Config.createInstance([])
        var transport = createTransport(TransportType.BYTE_ARRAY_TRANSPORT, config)
        jobWithByteArrayTransport = ProtocolWriteReadBenchmarkJob(
            createProtocol(ProtocolType.COMPACT_PROTOCOL, transport),
            createProtocol(ProtocolType.COMPACT_PROTOCOL, transport), config)

        transport = createTransport(TransportType.PAGED_BYTE_ARRAY_TRANSPORT, config)
        jobWithPagedByteArrayTransport = ProtocolWriteReadBenchmarkJob(
            createProtocol(ProtocolType.COMPACT_PROTOCOL, transport),
            createProtocol(ProtocolType.COMPACT_PROTOCOL, transport), config)

        transport = createTransport(TransportType.NULL_TRANSPORT, config)
        jobWithNullTransport = ProtocolWriteReadBenchmarkJob(createProtocol(ProtocolType.COMPACT_PROTOCOL, transport),
            createProtocol(ProtocolType.COMPACT_PROTOCOL, transport), config)
    }

    @Bench
    func compactProtocolWithByteArrayTransport() {
        jobWithByteArrayTransport.runIteration()
    }

    @Bench
    func compactProtocolWithPagedByteArrayTransport() {
        jobWithPagedByteArrayTransport.runIteration()
    }

    @Bench
    func compactProtocolWithNullTransport() {
        jobWithNullTransport.runIteration()
    }
}
