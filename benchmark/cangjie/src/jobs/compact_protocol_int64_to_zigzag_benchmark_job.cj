package thrift_benchmark_cangjie.jobs

import thrift4cj.TCompactProtocol

public class CompactProtocolInt64ToZigZagBenchmarkJob <: BenchmarkJob {
    private let numberOfBatches: Int64
    private let value = 2000000020_i64
    private var result: UInt64 = 0

    public init(numberOfBatches: Int64) {
        this.numberOfBatches = numberOfBatches
    }

    public func runIteration(): Unit {
        for (i in 0..numberOfBatches) {
            result = TCompactProtocol.i64ToZigZag(value)
        }
    }

    public func getBenchmarkName(): String {
        "i64ToZigZag conversion (used in TCompactProtocol)"
    }
}
