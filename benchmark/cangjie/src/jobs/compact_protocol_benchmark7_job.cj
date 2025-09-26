package thrift_benchmark_cangjie.jobs

import std.collection.ArrayList

public class CompactProtocolBenchmark7Job <: BenchmarkJob {
    private static const SIZE: Int64 = 16
    private let arrayListBuffer = ArrayList<Byte>(SIZE)
    private let value = 2000000000_u64

    public override func runIteration(): Unit {
        arrayListBuffer.clear()
        for (i in 0..SIZE) {
            arrayListBuffer.add(UInt8((value & 0x7F_u64) | 0x80_u64))
        }
    }
}
