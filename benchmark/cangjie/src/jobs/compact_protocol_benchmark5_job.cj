package thrift_benchmark_cangjie.jobs

import std.collection.ArrayList

public class CompactProtocolBenchmark5Job <: BenchmarkJob {
    private static let INVERTED_7F: UInt64 = !0x7F_u64

    private let buffer = ArrayList<Byte>(16)

    let value = 2000000000_u64

    public override func runIteration(): Unit {
        buffer.clear()

        var v = value

        while (true) {
            if ((v & INVERTED_7F) == 0) {
                buffer.add(UInt8(v))
                break
            } else {
                buffer.add(UInt8((v & 0x7F_u64) | 0x80_u64))
                v >>= 7
            }
        }
    }
}
