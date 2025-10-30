package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol

public class ProtocolWriteStringBenchmarkJob <: ProtocolBasedBenchmarkJob {
    let numberOfBatches: Int64
    let strValue: String = "1234567890"

    public init(protocol: TProtocol, config: Config) {
        super(protocol)
        numberOfBatches = config.numberOfBatches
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
