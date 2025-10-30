package thrift_benchmark_cangjie

import std.time.MonoTime
import thrift_benchmark_cangjie.jobs.BenchmarkJob
import thrift_benchmark_cangjie.jobs.Config

class BenchmarkRunner {
    public static func run(benchmarkJob: BenchmarkJob, numberOfWarmupIterations: Int64, numberOfIterations: Int64): BenchmarkResult {
        let firstIterationDuration = measure(benchmarkJob.runIteration)

        // Warmup iterations are used to avoid cold start effects.
        let warmupDuration = measure(
            {
                => for (i in 1..numberOfWarmupIterations) {
                    if (Config.getInstance().printDetails) {
                        println("Executing warmup iteration ${i} of ${numberOfWarmupIterations}")
                    }

                    benchmarkJob.runIteration()
                }
            })

        let benchmarkDuration = measure(
            {
                => for (i in 1..numberOfIterations) {
                    if (Config.getInstance().printDetails) {
                        println("Executing iteration ${i} of ${numberOfIterations}")
                    }

                    benchmarkJob.runIteration()
                }
            })

        return BenchmarkResult(numberOfIterations, firstIterationDuration, warmupDuration, benchmarkDuration)
    }

    private static func measure(action: () -> Unit): Duration {
        let begin = MonoTime.now()
        action()
        return MonoTime.now() - begin
    }
}
