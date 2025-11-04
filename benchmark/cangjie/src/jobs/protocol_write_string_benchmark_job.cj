package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol

public class ProtocolWriteStringBenchmarkJob <: ProtocolBasedBenchmarkJob {
    let numberOfBatches: Int64
    let strValue: String = "1234567890"

    public init(protocol: TProtocol, numberOfBatches: Int64) {
        super(protocol)
        this.numberOfBatches = numberOfBatches
    }

    public func runIteration(): Unit {
        for (i in 0..numberOfBatches) {
            writeProtocol.writeString(strValue)
        }
    }

    public func getBenchmarkName(): String {
        "writeString"
    }
}
