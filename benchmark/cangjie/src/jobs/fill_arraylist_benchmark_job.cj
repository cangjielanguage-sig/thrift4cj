package thrift_benchmark_cangjie.jobs

import std.collection.ArrayList

public class FillArrayListBenchmarkJob <: BenchmarkJob {
    private let arrayListBuffer: ArrayList<Byte>

    public init(config: Config) {
        arrayListBuffer = ArrayList<Byte>(config.numberOfBatches)
    }

    public func runIteration(): Unit {
        arrayListBuffer.clear()
        var value = 2000000020_u64
        for (i in 0..arrayListBuffer.capacity) {
            value++
            arrayListBuffer.add(UInt8((value & 0x7F_u64) | 0x80_u64))
        }
    }

    public func getBenchmarkName(): String {
        "Clear and fill ArrayList using add() method"
    }
}
