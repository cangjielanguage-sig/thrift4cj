package thrift_benchmark_cangjie

import stdx.serialization.serialization.field
import stdx.serialization.serialization.DataModel
import stdx.serialization.serialization.DataModelStruct
import stdx.serialization.serialization.Serializable
import thrift_benchmark_cangjie.results.BenchmarkResult

struct BenchmarkResultView <: Serializable<BenchmarkResultView> {
    let testName: String
    let protocol: String
    let transport: String
    let platformName: String
    let benchmarkResult: BenchmarkResult

    public init(testName: String, protocol: String, transport: String, platformName: String,
        benchmarkResult: BenchmarkResult) {
        this.testName = testName
        this.protocol = protocol
        this.transport = transport
        this.platformName = platformName
        this.benchmarkResult = benchmarkResult
    }

    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field<String>("Test Name", testName))
            .add(field<String>("Protocol", protocol))
            .add(field<String>("Transport", transport))
            .add(field<String>("Platform", platformName))
            .add(field<String>("Language", "Cangjie"))
            .add(field<Int64>("Number of iterations", this.benchmarkResult.numberOfIterations))
            //.add(field<Int64>("Total duration time, ms", this.benchmarkResult.totalDuration.toMilliseconds()))
            .add(field<Int64>("Total (ns)", this.benchmarkResult.total.toNanoseconds()))
            .add(field<Float64>("Min (ns)", this.benchmarkResult.min))
            .add(field<Float64>("Max (ns)", this.benchmarkResult.max))
            .add(field<Float64>("Mean (ns)", this.benchmarkResult.mean))
            .add(field<Float64>("Err (ns)", this.benchmarkResult.stdDev))
            .add(field<Float64>("Err%", this.benchmarkResult.stdDevPercent))
            .add(field<Float64>("Median (ns)", this.benchmarkResult.median))
            .add(field<Float64>("P90 (ns)", this.benchmarkResult.p90))
            .add(field<Float64>("P95 (ns)", this.benchmarkResult.p95))
            .add(field<Float64>("P99 (ns)", this.benchmarkResult.p99))
    }

    public static func deserialize(_: DataModel): BenchmarkResultView {
        throw UnsupportedException("Deserialization is not implemented") // cjlint-ignore !G.ERR.01 - The exception types that may be thrown should be described in the API comments
    }
}
