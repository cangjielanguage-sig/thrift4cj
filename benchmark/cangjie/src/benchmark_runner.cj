package thrift_benchmark_cangjie

import std.time.MonoTime
import std.collection.ArrayList
import thrift_benchmark_cangjie.jobs.BenchmarkJob
import thrift_benchmark_cangjie.results.BenchmarkResult

class BenchmarkRunner {
    public static func run(benchmarkJob: BenchmarkJob, numberOfWarmupIterations: Int64, numberOfIterations: Int64): BenchmarkResult { // cjlint-ignore !G.ITF.04 - The type of parameter 'benchmarkJob' is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter
        // Warmup iterations are used to avoid cold start effects.
        for (i in 0..numberOfWarmupIterations) {
            if (Config.getInstance().printDetails) {
                println("Executing warmup iteration ${i} of ${numberOfWarmupIterations}")
            }

            benchmarkJob.runIteration()
        }

        let durations = ArrayList<Duration>()
        for (i in 0..numberOfIterations) {
            if (Config.getInstance().printDetails) {
                println("Executing iteration ${i} of ${numberOfIterations}")
            }

            let duration = measure({=> benchmarkJob.runIteration()})
            durations.add(duration)
        }

        return BenchmarkResult(durations)
    }

    private static func measure(action: () -> Unit): Duration {
        let begin = MonoTime.now()
        action()
        return MonoTime.now() - begin
    }
}
