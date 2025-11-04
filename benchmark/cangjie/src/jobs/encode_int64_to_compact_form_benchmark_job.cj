package thrift_benchmark_cangjie.jobs

public class EncodeInt64ToCompactFormBenchmarkJob <: BenchmarkJob {
    private static let INVERTED_7F: UInt64 = !0x7F_u64

    let value = 2000000020_u64

    private var intermediateCalculatedResult: UInt8 = 0

    public func runIteration(): Unit {
        var v = value // cjlint-ignore !G.VAR.02 - Prefer variable to follow the principle of minimizing scope

        while (true) {
            if ((v & INVERTED_7F) == 0) {
                intermediateCalculatedResult = UInt8(v)
                break
            } else {
                intermediateCalculatedResult = UInt8((v & 0x7F_u64) | 0x80_u64)
                v >>= 7
            }
        }
    }

    public func getBenchmarkName(): String {
        "Int64 conversion (used in TCompactProtocol)"
    }
}
