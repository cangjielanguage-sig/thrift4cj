package thrift_benchmark_cangjie

import std.collection.ArrayList
import std.fs.*
import std.time.DateTime
import stdx.encoding.json.*
import stdx.serialization.serialization.*
import thrift4cj.TBinaryProtocol
import thrift4cj.TCompactProtocol
import thrift4cj.TJSONProtocol
import thrift4cj.TProtocol
import thrift4cj.TTransport
import thrift4cj.TByteArrayTransport
import thrift4cj.TPagedByteArrayTransport
import thrift_benchmark_cangjie.jobs.*

func createTransport(transportType: TransportType, config: Config): TTransport {
    match (transportType) {
        case PAGED_BYTE_ARRAY_TRANSPORT => TPagedByteArrayTransport(config.pageSize, config.numberOfPagesToPreAllocate)
        case BYTE_ARRAY_TRANSPORT => TByteArrayTransport(config.pageSize * config.numberOfPagesToPreAllocate)
        case NULL_TRANSPORT => NullTransport(config)
    }
}

func createProtocol(protocolType: ProtocolType, transport: TTransport): TProtocol {
    match (protocolType) {
        case BINARY_PROTOCOL => TBinaryProtocol(transport)
        case COMPACT_PROTOCOL => TCompactProtocol(transport)
        case JSON_PROTOCOL => TJSONProtocol(transport)
    }
}

func runBenchmarkJob(job: BenchmarkJob, config: Config): BenchmarkDisplayResult {
    var result = BenchmarkRunner.run(job, config.numberOfWarmupIterations, config.numberOfIterations)
    return BenchmarkDisplayResult(job.getBenchmarkName(), job.getProtocolName(), job.getTransportName(), result, config)
}

interface BenchmarkDisplayResultHandler {
    func handle(benchmarkDisplayResult: BenchmarkDisplayResult): BenchmarkDisplayResult
}

class BenchmarkDisplayResultConsolePrinter <: BenchmarkDisplayResultHandler {
    public func handle(benchmarkDisplayResult: BenchmarkDisplayResult): BenchmarkDisplayResult {
        var protocolAndTransportName = ""
        if (!benchmarkDisplayResult.protocol.isEmpty()) {
            protocolAndTransportName = " [${benchmarkDisplayResult.protocol} + ${benchmarkDisplayResult.transport}]"
        }
        let fullJobName = "${benchmarkDisplayResult.testName}${protocolAndTransportName}"

        println("\n======================================================================")

        println(fullJobName)
        println("====================")
        println("    # of Iterations: ${benchmarkDisplayResult.numberOfIterations}")
        println("         Total time: ${benchmarkDisplayResult.totalTimeMs} ms")
        println("                   : ${benchmarkDisplayResult.totalTimeUs} us")
        println("    First iteration: ${benchmarkDisplayResult.firstIterTimeMs} ms")
        println("                   : ${benchmarkDisplayResult.firstIterTimeUs} us")
        println("  Average iteration: ${benchmarkDisplayResult.avgIterTimeMs} ms")
        println("                   : ${benchmarkDisplayResult.avgIterTimeUs} us")

        return benchmarkDisplayResult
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

    public func handle(benchmarkDisplayResult: BenchmarkDisplayResult): BenchmarkDisplayResult {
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
