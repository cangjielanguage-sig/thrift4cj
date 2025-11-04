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

class MicroBenchmarkRunner {
    let config: Config

    public init(config: Config) {
        this.config = config
    }

    public func run(jobs: ArrayList<BenchmarkJob>): Unit {
        let columns = getColumns(jobs)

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

        for (job in jobs) {
            var result = BenchmarkRunner.run(job, config.numberOfWarmupIterations, config.numberOfIterations)

            print("| ${TypeInfo.of(job).name.padStart(colWidths[0])} ")
            print("| ${result.numberOfIterations.toString().padStart(colWidths[1])} ")
            print("| ${result.total.toMicroseconds().toString().padStart(colWidths[2])} ")
            print("| ${result.mean.format(".2").padStart(colWidths[3])} ")
            print("| ${result.stdDev.format(".2").padStart(colWidths[4])} ")
            print("| ${result.stdDevPercent.format(".2").padStart(colWidths[5])} ")
            print("| ${result.median.format(".2").padStart(colWidths[6])} ")
            print("| ${result.p90.format(".2").padStart(colWidths[7])} ")
            print("| ${result.p95.format(".2").padStart(colWidths[8])} ")
            print("| ${result.p99.format(".2").padStart(colWidths[9])} ")
            println("|")

            gc()
        }
    }

    private static func getColumns(jobs: ArrayList<BenchmarkJob>): ArrayList<String> {
        let columns = ArrayList<String>()

        columns.add(" " + "Job".padEnd(getMaxJobNameLength(jobs)) + " ")
        columns.add(" N      ")
        columns.add(" Total(us)  ")
        columns.add(" Mean(ns)   ")
        columns.add(" Err(ns)    ")
        columns.add(" Err%       ")
        columns.add(" Median(ns) ")
        columns.add(" P90 (ns)   ")
        columns.add(" P95 (ns)   ")
        columns.add(" P99 (ns)   ")

        return columns
    }

    private static func getMaxJobNameLength(jobs: ArrayList<BenchmarkJob>): Int64 {
        var maxJobNameLength: Int64 = 0
        for (job in jobs) {
            let nameLength = TypeInfo.of(job).name.size
            if (nameLength > maxJobNameLength) { // cjlint-ignore !G.EXP.07 - 'nameLength' is constant, please put it on the right of comparison operators
                maxJobNameLength = nameLength
            }
        }

        return maxJobNameLength
    }
}
