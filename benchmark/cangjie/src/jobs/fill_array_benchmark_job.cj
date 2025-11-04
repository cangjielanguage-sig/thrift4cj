package thrift_benchmark_cangjie.jobs

public class FillArrayBenchmarkJob <: BenchmarkJob {
    private let arrayBuffer: Array<Byte>

    public init(numberOfBatches: Int64) {
        arrayBuffer = Array<Byte>(numberOfBatches, repeat: 0)
    }

    public func runIteration(): Unit {
        var value = 2000000020_u64 // cjlint-ignore !G.VAR.02 - Prefer variable to follow the principle of minimizing scope
        for (i in 0..arrayBuffer.size) {
            value++
            arrayBuffer[i] = UInt8((value & 0x7F_u64) | 0x80_u64)
        }
    }

    public func getBenchmarkName(): String {
        "Fill Array using [] operator"
    }
}
