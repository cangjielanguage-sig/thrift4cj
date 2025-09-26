package thrift_benchmark_cangjie.jobs

public class CompactProtocolBenchmark4Job <: BenchmarkJob {
    private static let INVERTED_7F: UInt64 = !0x7F_u64

    let value = 2000000000_u64

    private var bbyteVar: UInt8 = 0

    public override func runIteration(): Unit {
        var v = value

        while (true) {
            if ((v & INVERTED_7F) == 0) {
                bbyteVar = UInt8(v)
                break
            } else {
                bbyteVar = UInt8((v & 0x7F_u64) | 0x80_u64)
                v >>= 7
            }
        }
    }
}
