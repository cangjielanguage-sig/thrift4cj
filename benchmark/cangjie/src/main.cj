package thrift_benchmark_cangjie

import thrift_benchmark_cangjie.jobs.*
import thrift4cj.TByteArrayTransport
import thrift4cj.TPagedByteArrayTransport

// Benchmarks can be executed in two different ways:
//
// 1. cjpm run
//    - Executes the "main" function and prints total execution time and average iteration time.
//
// 2. cjpm bench
//    - Executes tests from this project and prints a detailed table with:
//      - Median latency
//      - Confidence interval
//      - Coefficient of variation of the median
//      - Mean latency
//

func runBenchmarkJob(jobName: String, job: BenchmarkJob) {
    println("====================")
    var result = BenchmarkRunner.run(job, Config.numberOfWarmupIterations, Config.numberOfIterations)
    BenchmarkRunner.printResult(jobName, result)
}

main(): Unit {
    runBenchmarkJob("BinaryProtocol with PagedByteArrayTransport",
        BinaryProtocolBenchmarkJob(TPagedByteArrayTransport(Config.pageSize, Config.numberOfPagesToPreAllocate),
            Config.numberOfBatches, Config.numberOfRecordsToWrite, Config.numberOfRecordsToRead))

    // runBenchmarkJob("BinaryProtocol with ByteArrayTransport",
    //     BinaryProtocolBenchmarkJob(TByteArrayTransport(Config.pageSize * Config.numberOfPagesToPreAllocate),
    //         Config.numberOfBatches, Config.numberOfRecordsToWrite, Config.numberOfRecordsToRead))

    // runBenchmarkJob("JsonProtocol with PagedByteArrayTransport",
    //     JsonProtocolBenchmarkJob(TPagedByteArrayTransport(Config.pageSize, Config.numberOfPagesToPreAllocate),
    //         Config.numberOfBatches, Config.numberOfRecordsToWrite, Config.numberOfRecordsToRead))

    // runBenchmarkJob("JsonProtocol with ByteArrayTransport",
    //     JsonProtocolBenchmarkJob(TByteArrayTransport(Config.pageSize * Config.numberOfPagesToPreAllocate),
    //         Config.numberOfBatches, Config.numberOfRecordsToWrite, Config.numberOfRecordsToRead))

    // println("====================")
    // BenchmarkRunner.printResult("Byte Write to Binary Protocol",
    //     BenchmarkRunner.run(BinaryProtocolByteWriteBenchmarkJob(), 1000, 2000))

    // println("====================")
    // BenchmarkRunner.printResult("Write to Compact Protocol (full)",
    //     BenchmarkRunner.run(CompactProtocolBenchmarkJob(), 1000, 5000))

    // println("====================")
    // BenchmarkRunner.printResult("Write to Compact Protocol: writeStruct",
    //     BenchmarkRunner.run(CompactProtocolBenchmark1Job(), 1000, 5000))

    // println("====================")
    // BenchmarkRunner.printResult("Write to Compact Protocol: writeInt64",
    //     BenchmarkRunner.run(CompactProtocolBenchmark2Job(), 1000, 5000))

    // println("====================")
    // BenchmarkRunner.printResult("Write to Compact Protocol: writeString",
    //     BenchmarkRunner.run(CompactProtocolBenchmark3Job(), 1000, 5000))

    // println("====================")
    // BenchmarkRunner.printResult("Write to Compact Protocol (4): Int64 conversion (light)",
    //     BenchmarkRunner.run(CompactProtocolBenchmark4Job(), 1000, 5000))

    // println("====================")
    // BenchmarkRunner.printResult("Write to Compact Protocol (5): Int64 conversion (full)",
    //     BenchmarkRunner.run(CompactProtocolBenchmark5Job(), 1000, 5000))

    // println("====================")
    // BenchmarkRunner.printResult("Write to Compact Protocol (6): fill Array",
    //     BenchmarkRunner.run(CompactProtocolBenchmark6Job(), 1000, 5000))

    // println("====================")
    // BenchmarkRunner.printResult("Write to Compact Protocol (7): fill ArrayList",
    //     BenchmarkRunner.run(CompactProtocolBenchmark7Job(), 1000, 5000))

    // println("====================")
    // BenchmarkRunner.printResult("Write to Compact Protocol (8): i64ToZigZag",
    //     BenchmarkRunner.run(CompactProtocolBenchmark8Job(), 1000, 5000))
}
