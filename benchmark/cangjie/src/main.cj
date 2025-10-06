package thrift_benchmark_cangjie

import thrift_benchmark_cangjie.jobs.*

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
main(): Unit {
    println("====================")
    println("==================== Read/Write Protocol tests:")
    println("====================")
    BenchmarkRunner.printResult("Write/Read to JSON Protocol", BenchmarkRunner.run(JsonProtocolBenchmarkJob(), 20, 100))

    println("====================")
    BenchmarkRunner.printResult("Write/Read to Binary Protocol",
        BenchmarkRunner.run(BinaryProtocolBenchmarkJob(), 20, 100))

    println("====================")
    BenchmarkRunner.printResult("Write/Read to Compact Protocol",
        BenchmarkRunner.run(CompactProtocolBenchmarkJob(), 20, 100))

    println("====================")
    println("==================== Micro-operations tests: ")
    println("====================")
    BenchmarkRunner.printResult("Byte Write to Binary Protocol",
        BenchmarkRunner.run(BinaryProtocolByteWriteBenchmarkJob(), 1000, 2000))

    println("====================")
    BenchmarkRunner.printResult("Write to Compact Protocol (1): writeStruct",
        BenchmarkRunner.run(CompactProtocolBenchmark1Job(), 1000, 2000))

    println("====================")
    BenchmarkRunner.printResult("Write to Compact Protocol (2): writeInt64",
        BenchmarkRunner.run(CompactProtocolBenchmark2Job(), 1000, 2000))

    println("====================")
    BenchmarkRunner.printResult("Write to Compact Protocol (3): writeString",
        BenchmarkRunner.run(CompactProtocolBenchmark3Job(), 1000, 2000))

    println("====================")
    BenchmarkRunner.printResult("Write to Compact Protocol (4): Int64 conversion (light)",
        BenchmarkRunner.run(CompactProtocolBenchmark4Job(), 1000, 2000))

    println("====================")
    BenchmarkRunner.printResult("Write to Compact Protocol (5): Int64 conversion (full)",
        BenchmarkRunner.run(CompactProtocolBenchmark5Job(), 1000, 2000))

    println("====================")
    BenchmarkRunner.printResult("Write to Compact Protocol (6): fill Array",
        BenchmarkRunner.run(CompactProtocolBenchmark6Job(), 1000, 2000))

    println("====================")
    BenchmarkRunner.printResult("Write to Compact Protocol (7): fill ArrayList",
        BenchmarkRunner.run(CompactProtocolBenchmark7Job(), 1000, 2000))

    println("====================")
    BenchmarkRunner.printResult("Write to Compact Protocol (8): i64ToZigZag",
        BenchmarkRunner.run(CompactProtocolBenchmark8Job(), 1000, 2000))
}
