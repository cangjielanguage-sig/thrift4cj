package thrift_benchmark_cangjie.jobs

public class FillArrayBenchmarkJob <: BenchmarkJob {
    private let arrayBuffer: Array<Byte>

    public init(config: Config) {
        arrayBuffer = Array<Byte>(config.numberOfBatches, repeat: 0)
    }

    public func runIteration(): Unit {
        var value = 2000000020_u64
        for (i in 0..arrayBuffer.size) {
            value++
            arrayBuffer[i] = UInt8((value & 0x7F_u64) | 0x80_u64)
        }
    }

    public func getBenchmarkName(): String {
        "Fill Array using [] operator"
    }
}
