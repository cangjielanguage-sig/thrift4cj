package thrift_benchmark_cangjie.jobs

import thrift4cj.TBinaryProtocol

public class BinaryProtocolBenchmarkJob <: AbstractProtocolReadWriteJob<TBinaryProtocol> {
    public init() {
        (writeProtocolOpt, readProtocolOpt) = createWriteReadProtocolInstances()
    }

    protected override func createWriteReadProtocolInstances(): (TBinaryProtocol, TBinaryProtocol) {
        return (TBinaryProtocol(transport), TBinaryProtocol(transport))
    }
}
