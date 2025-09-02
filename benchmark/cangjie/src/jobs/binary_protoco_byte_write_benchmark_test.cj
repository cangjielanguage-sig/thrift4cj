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

@Configure[
    warmup: 5,
    minDuration: Duration.second,
    minBatches: 5,
    batchSize: 1,
    explicitGC: ExplicitGcType.Disabled
]
@Test
class BinaryProtocolByteWriteBenchmarkTest {
    let job = BinaryProtocolByteWriteBenchmarkJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
