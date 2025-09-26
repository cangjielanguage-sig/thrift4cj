package thrift_benchmark_cangjie.jobs

public class CompactProtocolBenchmark6Job <: BenchmarkJob {
    private let arrayBuffer = Array<Byte>(16, repeat: 0)
    private let value = 2000000000_u64

    public override func runIteration(): Unit {
        for (i in 0..arrayBuffer.size) {
            arrayBuffer[i] = UInt8((value & 0x7F_u64) | 0x80_u64)
        }
    }
}
