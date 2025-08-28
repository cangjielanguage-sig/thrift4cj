package thrift4cj_cangjie_benchmarks

import thrift4cj_cangjie_benchmarks.jobs.BinaryProtocolBenchmarkJob
import thrift4cj_cangjie_benchmarks.jobs.JsonProtocolBenchmarkJob
import thrift4cj_cangjie_benchmarks.jobs.CompactProtocolBenchmarkJob
import thrift4cj_cangjie_benchmarks.jobs.BinaryProtocolByteWriteBenchmarkJob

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
    BenchmarkRunner.printResult("Write to JSON Protocol", BenchmarkRunner.run(JsonProtocolBenchmarkJob(), 1000, 2000))
    println("====================")
    BenchmarkRunner.printResult("Write to binary Protocol", BenchmarkRunner.run(BinaryProtocolBenchmarkJob(), 1000, 2000))
    println("====================")
    BenchmarkRunner.printResult("Write to Compact Protocol",
        BenchmarkRunner.run(CompactProtocolBenchmarkJob(), 1000, 2000))
    println("====================")
    BenchmarkRunner.printResult("Byte Write to Binary Protocol",
        BenchmarkRunner.run(BinaryProtocolByteWriteBenchmarkJob(), 1000, 2000))
    println("====================")
}
