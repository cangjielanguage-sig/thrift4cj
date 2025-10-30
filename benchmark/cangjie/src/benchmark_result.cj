package thrift_benchmark_cangjie

import stdx.serialization.serialization.*
import thrift_benchmark_cangjie.jobs.Config

struct BenchmarkResult {
    let numberOfIterations: Int64
    let firstIterationDuration: Duration
    let warmupDuration: Duration
    let benchmarkDuration: Duration

    public init(
        numberOfIterations: Int64,
        firstIterationDuration: Duration,
        warmupDuration: Duration,
        benchmarkDuration: Duration
    ) {
        this.numberOfIterations = numberOfIterations
        this.firstIterationDuration = firstIterationDuration
        this.warmupDuration = warmupDuration
        this.benchmarkDuration = benchmarkDuration
    }
}

struct BenchmarkDisplayResult <: Serializable<BenchmarkDisplayResult> {
    let testName: String
    let protocol: String
    let transport: String

    let platformName: String

    let numberOfIterations: Int64

    let totalTimeMs: Int64
    let totalTimeUs: Int64

    let firstIterTimeMs: Int64
    let firstIterTimeUs: Int64

    let avgIterTimeMs: Float64
    let avgIterTimeUs: Float64

    public init(testName: String, protocol: String, transport: String, benchmarkResult: BenchmarkResult, config: Config) {
        this.testName = testName
        this.protocol = protocol
        this.transport = transport

        this.numberOfIterations = benchmarkResult.numberOfIterations

        totalTimeMs = benchmarkResult.benchmarkDuration.toMilliseconds()
        totalTimeUs = benchmarkResult.benchmarkDuration.toMicroseconds()

        firstIterTimeMs = benchmarkResult.firstIterationDuration.toMilliseconds()
        firstIterTimeUs = benchmarkResult.firstIterationDuration.toMicroseconds()

        avgIterTimeMs = Float64(totalTimeMs) / Float64(numberOfIterations)
        avgIterTimeUs = Float64(totalTimeUs) / Float64(numberOfIterations)

        this.platformName = config.plaftformName
    }

    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field<String>("Test Name", testName))
            .add(field<String>("Protocol", protocol))
            .add(field<String>("Transport", transport))
            .add(field<String>("Platform", platformName))
            .add(field<String>("Language", "Cangjie"))
            .add(field<Int64>("Number of iterations", numberOfIterations))
            .add(field<Int64>("Total time, ms", totalTimeMs))
            .add(field<Int64>("Total time, us", totalTimeUs))
            .add(field<Int64>("First iteration time, ms", firstIterTimeMs))
            .add(field<Int64>("First iteration time, us", firstIterTimeUs))
            .add(field<Float64>("Average iteration time, ms", avgIterTimeMs))
            .add(field<Float64>("Average iteration time, us", avgIterTimeUs))
    }

    public static func deserialize(_: DataModel): BenchmarkDisplayResult {
        throw UnsupportedException("Deserialization is not implemented")
    }
}
