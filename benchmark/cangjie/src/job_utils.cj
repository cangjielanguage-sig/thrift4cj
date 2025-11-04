package thrift_benchmark_cangjie

import std.collection.ArrayList
import std.fs.Path
import std.fs.File
import std.fs.Directory
import std.fs.OpenMode
import std.fs.exists
import std.fs.removeIfExists
import std.time.DateTime
import stdx.encoding.json.ToJson
import stdx.serialization.serialization.field
import stdx.serialization.serialization.Field
import stdx.serialization.serialization.DataModel
import stdx.serialization.serialization.DataModelSeq
import stdx.serialization.serialization.DataModelStruct
import thrift4cj.TBinaryProtocol
import thrift4cj.TCompactProtocol
import thrift4cj.TJSONProtocol
import thrift4cj.TProtocol
import thrift4cj.TTransport
import thrift4cj.TByteArrayTransport
import thrift4cj.TPagedByteArrayTransport
import thrift_benchmark_cangjie.jobs.BenchmarkJob
import thrift_benchmark_cangjie.results.BenchmarkResult
import thrift_benchmark_cangjie.transports.NullTransport

func createTransport(transportType: TransportType, config: Config): TTransport {
    match (transportType) {
        case PagedByteArray => TPagedByteArrayTransport(config.pageSize, config.numberOfPagesToPreAllocate)
        case ByteArray => TByteArrayTransport(config.pageSize * config.numberOfPagesToPreAllocate)
        case Nullable => NullTransport(config.printDetails)
    }
}

func createProtocol(protocolType: ProtocolType, transport: TTransport): TProtocol {
    match (protocolType) {
        case Binary => TBinaryProtocol(transport)
        case Compact => TCompactProtocol(transport)
        case Json => TJSONProtocol(transport)
    }
}

func runBenchmarkJob(job: BenchmarkJob, config: Config): BenchmarkResultView { // cjlint-ignore !G.ITF.04 - The type of parameter 'job' is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter
    var result = BenchmarkRunner.run(job, config.numberOfWarmupIterations, config.numberOfIterations)
    return BenchmarkResultView(job.getBenchmarkName(), job.getProtocolName(), job.getTransportName(),
        config.plaftformName, result)
}

func runBenchmarkJobs(jobs: ArrayList<BenchmarkJob>, config: Config): ArrayList<BenchmarkResult> {
    let results = ArrayList<BenchmarkResult>()
    for (job in jobs) {
        var result = BenchmarkRunner.run(job, config.numberOfWarmupIterations, config.numberOfIterations)
        results.add(result)
    }
    return results
}

interface BenchmarkDisplayResultHandler {
    func handle(benchmarkDisplayResult: BenchmarkResultView): BenchmarkResultView
}

class BenchmarkDisplayResultConsolePrinter <: BenchmarkDisplayResultHandler {
    public func handle(view: BenchmarkResultView): BenchmarkResultView {
        return view
    }
}

class BenchmarkDisplayResultJsonFileOutput <: BenchmarkDisplayResultHandler {
    private static const REPORT_BASE_FILENAME = "Thrift4cj-cangjie-benchmark"
    private let jsonReportFilePath: Path

    private let results = ArrayList<DataModel>()

    public init(parentDirName: String, config: Config) {
        let parentDirPath = Path(parentDirName).normalize()
        if (!exists(parentDirPath)) {
            Directory.create(parentDirPath)
        }
        let reportFilename = if (config.isPlaftformUnknown) {
            "${REPORT_BASE_FILENAME}.json"
        } else {
            "${REPORT_BASE_FILENAME}_${config.plaftformName}.json"
        }

        jsonReportFilePath = parentDirPath.join(reportFilename)
    }

    public func handle(benchmarkDisplayResult: BenchmarkResultView): BenchmarkResultView {
        results.add(benchmarkDisplayResult.serialize())
        return benchmarkDisplayResult
    }

    public func saveToFile(): Unit {
        removeIfExists(jsonReportFilePath)
        var jsonReportFile: File = File(jsonReportFilePath, OpenMode.Write)
        let dm = DataModelStruct()
            .add(field<String>("Creation time", DateTime.nowUTC().toString()))
            .add(Field("Benchmark results", DataModelSeq(results)))
        jsonReportFile.write(dm.toJson().asObject().toJsonString().toArray())
        jsonReportFile.close()
        results.clear()
    }
}
