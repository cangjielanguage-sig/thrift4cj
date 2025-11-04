package thrift_benchmark_cangjie

import std.runtime.gc
import std.convert.Formattable
import std.reflect.TypeInfo
import std.collection.max
import std.collection.ArrayList
import thrift_benchmark_cangjie.jobs.BenchmarkJob
import thrift_benchmark_cangjie.jobs.ProtocolBasedBenchmarkJob
import thrift_benchmark_cangjie.jobs.ProtocolWriteReadBenchmarkJob
import thrift_benchmark_cangjie.jobs.ProtocolWriteByteBenchmarkJob
import thrift_benchmark_cangjie.jobs.ProtocolWriteInt64BenchmarkJob
import thrift_benchmark_cangjie.jobs.ProtocolWriteEmptyStructBenchmarkJob
import thrift_benchmark_cangjie.jobs.CompactProtocolInt64ToZigZagBenchmarkJob
import thrift_benchmark_cangjie.jobs.EncodeInt64ToCompactFormBenchmarkJob
import thrift_benchmark_cangjie.jobs.EncodeInt64ToCompactFormInArrayBenchmarkJob
import thrift_benchmark_cangjie.jobs.ProtocolWriteStringBenchmarkJob
import thrift_benchmark_cangjie.jobs.FillArrayBenchmarkJob
import thrift_benchmark_cangjie.jobs.FillArrayListBenchmarkJob
import thrift4cj.TTransport

// Benchmarks can be executed in two different ways:
//
// 1.1 "cjpm run" without arguments (then the field "platform" in the JSON report will be "unknown_platform" value)
//    - Executes the "main" function and prints total execution time and average iteration time.
// 1.2 cjpm run --run-args="--platform _some_platform_name_", where _some_platform_name_ is "Linux_x64" or "Darwing" or "Win_x64" or "Linux_ARM"
//
// 2. cjpm bench
//    - Executes tests from this project and prints a detailed table with:
//      - Median latency
//      - Confidence interval
//      - Coefficient of variation of the median
//      - Mean latency
//

main(args: Array<String>): Unit {
    let config = Config.createInstance(args)
    let consolePrinter = BenchmarkDisplayResultConsolePrinter()
    let jsonSaver = BenchmarkDisplayResultJsonFileOutput("../_benchmark_reports", config)

    runProtocolBasedBenchmarkJobs(config)
    runMicroBenchmarkJobs(config)

    // TODO: write to json report
    // jsonSaver.handle(
    // jsonSaver.saveToFile()
}

func runProtocolBasedBenchmarkJobs(config: Config) {
    println("")
    println("Write/Read geo structure")
    runProtocolBasedBenchmarkJobs({
        transportType: TransportType, protocolType: ProtocolType, transport: TTransport, config: Config => return ProtocolWriteReadBenchmarkJob(
            createProtocol(protocolType, transport), createProtocol(protocolType, transport), config.numberOfBatches,
            config.numberOfRecordsToWrite, config.numberOfRecordsToRead, config.printDetails)
    }, config)

    println("")
    println("Write single byte")
    runProtocolBasedBenchmarkJobs({
        transportType: TransportType, protocolType: ProtocolType, transport: TTransport, config: Config => return ProtocolWriteByteBenchmarkJob(
            createProtocol(protocolType, transport), config.numberOfBatches)
    }, config)

    println("")
    println("Write empty structure")
    runProtocolBasedBenchmarkJobs({
        transportType: TransportType, protocolType: ProtocolType, transport: TTransport, config: Config => return ProtocolWriteEmptyStructBenchmarkJob(
            createProtocol(protocolType, transport), config.numberOfBatches)
    }, config)

    println("")
    println("Write Int64")
    runProtocolBasedBenchmarkJobs({
        transportType: TransportType, protocolType: ProtocolType, transport: TTransport, config: Config => return ProtocolWriteInt64BenchmarkJob(
            createProtocol(protocolType, transport), config.numberOfBatches)
    }, config)

    println("")
    println("Write string")
    runProtocolBasedBenchmarkJobs({
        transportType: TransportType, protocolType: ProtocolType, transport: TTransport, config: Config => return ProtocolWriteStringBenchmarkJob(
            createProtocol(protocolType, transport), config.numberOfBatches)
    }, config)
}

func runProtocolBasedBenchmarkJobs(
    createJob: (TransportType, ProtocolType, TTransport, Config) -> ProtocolBasedBenchmarkJob, config: Config) {
    let columns = ArrayList<String>()
    columns.add(" Transport      ")
    columns.add(" Protocol ")
    columns.add(" N      ")
    columns.add(" Total(us)  ")
    columns.add(" Mean(ns)   ")
    columns.add(" Err(ns)    ")
    columns.add(" Err%       ")
    columns.add(" Median(ns) ")
    columns.add(" P90 (ns)   ")
    columns.add(" P95 (ns)   ")
    columns.add(" P99 (ns)   ")

    let headerRow = "|" + String.join(columns.toArray(), delimiter: "|") + "|"
    println(headerRow)

    let separators = ArrayList<String>()
    for (column in columns) {
        separators.add("-" * column.size)
    }
    let separatorRow = "|" + String.join(separators.toArray(), delimiter: "|") + "|"
    println(separatorRow)

    // Calculate column widths (excluding leading and trailing spaces)
    let colWidths = columns.toArray().map {col => col.size - 2} // cjlint-ignore !G.VAR.02 - Prefer variable to follow the principle of minimizing scope

    for (transportType in config.transportTypes) {
        for (protocolType in config.protocolTypes) {
            let transport = createTransport(transportType, config)
            let job = createJob(transportType, protocolType, transport, config)
            var result = BenchmarkRunner.run(job, config.numberOfWarmupIterations, config.numberOfIterations)
            print("| ${transportType.toString().padEnd(colWidths[0])} ")
            print("| ${protocolType.toString().padEnd(colWidths[1])} ")
            print("| ${result.numberOfIterations.toString().padStart(colWidths[2])} ")
            print("| ${result.total.toMicroseconds().toString().padStart(colWidths[3])} ")
            print("| ${result.mean.format(".2").padStart(colWidths[4])} ")
            print("| ${result.stdDev.format(".2").padStart(colWidths[5])} ")
            print("| ${result.stdDevPercent.format(".2").padStart(colWidths[6])} ")
            print("| ${result.median.format(".2").padStart(colWidths[7])} ")
            print("| ${result.p90.format(".2").padStart(colWidths[8])} ")
            print("| ${result.p95.format(".2").padStart(colWidths[9])} ")
            print("| ${result.p99.format(".2").padStart(colWidths[10])} ")
            println("|")

            gc()
        }
    }
}

func runMicroBenchmarkJobs(config: Config) {
    let jobs = ArrayList<BenchmarkJob>()
    jobs.add(CompactProtocolInt64ToZigZagBenchmarkJob(config.numberOfBatches))
    jobs.add(EncodeInt64ToCompactFormBenchmarkJob())
    jobs.add(EncodeInt64ToCompactFormInArrayBenchmarkJob())
    jobs.add(FillArrayBenchmarkJob(config.numberOfBatches))
    jobs.add(FillArrayListBenchmarkJob(config.numberOfBatches))

    let runner = MicroBenchmarkRunner(config)
    runner.run(jobs)
}
