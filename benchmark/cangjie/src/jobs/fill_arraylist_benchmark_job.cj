package thrift_benchmark_cangjie.jobs

import std.collection.ArrayList

public class FillArrayListBenchmarkJob <: BenchmarkJob {
    private let arrayListBuffer: ArrayList<Byte>

    public init(numberOfBatches: Int64) {
        arrayListBuffer = ArrayList<Byte>(numberOfBatches)
    }

    public func runIteration(): Unit {
        arrayListBuffer.clear()
        var value = 2000000020_u64 // cjlint-ignore !G.VAR.02 - Prefer variable to follow the principle of minimizing scope
        for (i in 0..arrayListBuffer.capacity) {
            value++
            arrayListBuffer.add(UInt8((value & 0x7F_u64) | 0x80_u64))
        }
    }

    public func getBenchmarkName(): String {
        "Clear and fill ArrayList using add() method"
    }
}
