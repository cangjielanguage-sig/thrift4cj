package thrift_benchmark_cangjie.jobs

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

@Configure[
    warmup: 5,
    minDuration: Duration.second,
    minBatches: 5,
    batchSize: 1,
    explicitGC: ExplicitGcType.Disabled
]
@Test
class BinaryProtocolBenchmarkTest {
    let jobWithByteArrayTransport = BinaryProtocolBenchmarkJob(
        TByteArrayTransport(Config.getPageSize() * Config.getNumberOfPagesToPreAllocate()), Config.getNumberOfBatches(),
        Config.getNumberOfRecordsToWrite(), Config.getNumberOfRecordsToRead())

    let jobWithPagedByteArrayTransport = BinaryProtocolBenchmarkJob(
        TPagedByteArrayTransport(Config.getPageSize(), Config.getNumberOfPagesToPreAllocate()),
        Config.getNumberOfBatches(), Config.getNumberOfRecordsToWrite(), Config.getNumberOfRecordsToRead())

    @Bench
    func binaryProtocolWithByteArrayTransport() {
        jobWithByteArrayTransport.runIteration()
    }

    @Bench
    func binaryProtocolWithPagedByteArrayTransport() {
        jobWithPagedByteArrayTransport.runIteration()
    }
}
