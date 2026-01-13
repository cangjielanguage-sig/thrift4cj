package thrift_benchmark_cangjie

import std.unittest.Configuration
import std.unittest.DataStrategyProcessor
import std.unittest.ExplicitGcType
import std.unittest.KeyBatchSize
import std.unittest.KeyExplicitGC
import std.unittest.KeyMeasurementInfo
import std.unittest.KeyMinBatches
import std.unittest.KeyMinDuration
import std.unittest.KeyWarmup
import std.unittest.Measurement
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.TimeNow
import std.unittest.testmacro.Bench
import std.unittest.testmacro.Configure
import std.unittest.testmacro.Test
import thrift_benchmark_cangjie.jobs.BenchmarkJob
import thrift_benchmark_cangjie.jobs.Config
import thrift_benchmark_cangjie.jobs.ProtocolWriteReadBenchmarkJob
import thrift_benchmark_cangjie.jobs.NullTransport

@Configure[
    warmup: Duration.second * 1,
    minDuration: Duration.second * 4,
    minBatches: 5,
    explicitGC: ExplicitGcType.Heavy
]
@Test
class CjBenchmarkTest {
    let binaryWithNullTransport: BenchmarkJob

    let compactWithNullTransport: BenchmarkJob

    let jsonWithNullTransport: BenchmarkJob

    public init() {
        let config = Config.createInstance([])

        binaryWithNullTransport = createWriteReadBenchmarkJob(ProtocolType.BINARY_PROTOCOL, config)

        compactWithNullTransport = createWriteReadBenchmarkJob(ProtocolType.COMPACT_PROTOCOL, config)

        jsonWithNullTransport = createWriteReadBenchmarkJob(ProtocolType.JSON_PROTOCOL, config)
    }

    @Bench
    func binaryProtocolWithNullTransport() {
        binaryWithNullTransport.runIteration()
    }

    @Bench
    func compactProtocolWithNullTransport() {
        compactWithNullTransport.runIteration()
    }

    @Bench
    func jsonProtocolWithNullTransport() {
        jsonWithNullTransport.runIteration()
    }

    private static func createWriteReadBenchmarkJob(protocolType: ProtocolType, config: Config): BenchmarkJob {
        let transport = NullTransport(config)
        let protocol = createProtocol(protocolType, transport)
        ProtocolWriteReadBenchmarkJob(protocol, protocol, config)
    }
}
