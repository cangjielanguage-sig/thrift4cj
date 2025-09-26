package thrift_benchmark_cangjie.jobs

import thrift4cj.TCompactProtocol

public class CompactProtocolBenchmark8Job <: BenchmarkJob {
    private let value = 2000000000_i64

    private var result: UInt64 = 0

    public override func runIteration(): Unit {
        result = TCompactProtocol.i64ToZigZag(value)
    }
}
