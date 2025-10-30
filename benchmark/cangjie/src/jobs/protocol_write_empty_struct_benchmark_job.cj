package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol

public class ProtocolWriteEmptyStructBenchmarkJob <: ProtocolBasedBenchmarkJob {
    let numberOfBatches: Int64

    public init(protocol: TProtocol, config: Config) {
        super(protocol)
        numberOfBatches = config.numberOfBatches
    }

    public func runIteration(): Unit {
        for (i in 0..numberOfBatches) {
            writeProtocol.writeStructBegin("GeoLocation")
            writeProtocol.writeStructEnd()
        }
    }

    public func getBenchmarkName(): String {
        "writeStruct"
    }
}
