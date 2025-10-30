package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol

public class ProtocolWriteInt64BenchmarkJob <: ProtocolBasedBenchmarkJob {
    let numberOfBatches: Int64
    let i64value: Int64 = 123

    public init(protocol: TProtocol, config: Config) {
        super(protocol)
        numberOfBatches = config.numberOfBatches
    }

    public func runIteration(): Unit {
        for (i in 0..numberOfBatches) {
            writeProtocol.writeInt64(i64value)
        }
    }

    public func getBenchmarkName(): String {
        "writeInt64"
    }
}
