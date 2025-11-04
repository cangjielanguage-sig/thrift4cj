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
        var transport = createTransport(TransportType.ByteArray, config)
        jobWithByteArrayTransport = ProtocolWriteReadBenchmarkJob(createProtocol(ProtocolType.Compact, transport),
            createProtocol(ProtocolType.Compact, transport), config.numberOfBatches, config.numberOfRecordsToWrite,
            config.numberOfRecordsToRead, config.printDetails)

        transport = createTransport(TransportType.PagedByteArray, config)
        jobWithPagedByteArrayTransport = ProtocolWriteReadBenchmarkJob(createProtocol(ProtocolType.Compact, transport),
            createProtocol(ProtocolType.Compact, transport), config.numberOfBatches, config.numberOfRecordsToWrite,
            config.numberOfRecordsToRead, config.printDetails)

        transport = createTransport(TransportType.Nullable, config)
        jobWithNullTransport = ProtocolWriteReadBenchmarkJob(createProtocol(ProtocolType.Compact, transport),
            createProtocol(ProtocolType.Compact, transport), config.numberOfBatches, config.numberOfRecordsToWrite,
            config.numberOfRecordsToRead, config.printDetails)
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
