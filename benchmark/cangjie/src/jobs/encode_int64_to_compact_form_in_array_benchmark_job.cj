package thrift_benchmark_cangjie.jobs

import std.collection.ArrayList

public class EncodeInt64ToCompactFormInArrayBenchmarkJob <: BenchmarkJob {
    private static let INVERTED_7F: UInt64 = !0x7F_u64

    private let result = Array<Byte>(16, repeat: 0)

    let value = 2000000020_u64

    public override func runIteration(): Unit {
        var v = value // cjlint-ignore !G.VAR.02 - Prefer variable to follow the principle of minimizing scope
        var idx: Int64 = 0 // cjlint-ignore !G.VAR.02 - Prefer variable to follow the principle of minimizing scope

        while (true) {
            if ((v & INVERTED_7F) == 0) {
                result[idx] = UInt8(v)
                idx++
                break
            } else {
                result[idx] = UInt8((v & 0x7F_u64) | 0x80_u64)
                idx++
                v >>= 7
            }
        }
    }

    public func getBenchmarkName(): String {
        "Int64 conversion + store into Array (used in TCompactProtocol)"
    }
}
