package thrift_benchmark_cangjie

import std.time.MonoTime
import thrift_benchmark_cangjie.jobs.BenchmarkJob
import thrift_benchmark_cangjie.jobs.Config

class BenchmarkRunner {
    public static func run(benchmarkJob: BenchmarkJob, numberOfWarmupIterations: Int64, numberOfIterations: Int64): BenchmarkResult {
        let firstIterationDuration = measure(benchmarkJob.runIteration)

        // Warmup iterations are used to avoid cold start effects.
        let warmupDuration = measure({
            => for (i in 1..numberOfWarmupIterations) {
                if (Config.printDetails) {
                    println("Executing warmup iteration ${i} of ${numberOfWarmupIterations}")
                }

                benchmarkJob.runIteration()
            }
        })

        let benchmarkDuration = measure({
            => for (i in 1..numberOfIterations) {
                if (Config.printDetails) {
                    println("Executing iteration ${i} of ${numberOfIterations}")
                }

                benchmarkJob.runIteration()
            }
        })

        return BenchmarkResult(numberOfIterations, firstIterationDuration, warmupDuration, benchmarkDuration)
    }

    public static func printResult(benchmarkName: String, benchmarkResult: BenchmarkResult): Unit {
        let avgIterationDurationMili = Float64(benchmarkResult.benchmarkDuration.toMilliseconds()) / (Float64(benchmarkResult
            .numberOfIterations))
        let avgIterationDurationMicro = Float64(benchmarkResult.benchmarkDuration.toMicroseconds()) / (Float64(benchmarkResult
            .numberOfIterations))

        println(benchmarkName)
        println("    # of Iterations: ${benchmarkResult.numberOfIterations}")
        println("         Total time: ${benchmarkResult.benchmarkDuration.toMilliseconds()} ms")
        println("                   : ${benchmarkResult.benchmarkDuration.toMicroseconds()} us")
        println("    First iteration: ${benchmarkResult.firstIterationDuration.toMilliseconds()} ms")
        println("                   : ${benchmarkResult.firstIterationDuration.toMicroseconds()} us")
        println("  Average iteration: ${avgIterationDurationMili} ms")
        println("                   : ${avgIterationDurationMicro} us")
    }

    private static func measure(action: () -> Unit): Duration {
        let begin = MonoTime.now()
        action()
        return MonoTime.now() - begin
    }
}
