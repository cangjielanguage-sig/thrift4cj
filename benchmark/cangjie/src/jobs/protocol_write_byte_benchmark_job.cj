package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol

public class ProtocolWriteByteBenchmarkJob <: ProtocolBasedBenchmarkJob {
    let bytesArrayToWrite: Array<UInt8>

    public init(protocol: TProtocol, numberOfBatches: Int64) {
        super(protocol)
        bytesArrayToWrite = Array<UInt8>(numberOfBatches, {i => UInt8(i)})
    }

    public func runIteration(): Unit {
        for (i in 0..bytesArrayToWrite.size) {
            writeProtocol.writeByte(bytesArrayToWrite[i])
        }
    }

    public func getBenchmarkName(): String {
        "writeByte"
    }
}
