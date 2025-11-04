package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol

public class ProtocolWriteEmptyStructBenchmarkJob <: ProtocolBasedBenchmarkJob {
    let numberOfBatches: Int64

    public init(protocol: TProtocol, numberOfBatches: Int64) {
        super(protocol)
        this.numberOfBatches = numberOfBatches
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
