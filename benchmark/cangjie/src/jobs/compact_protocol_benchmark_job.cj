package thrift_benchmark_cangjie.jobs

import thrift4cj.TCompactProtocol

public class CompactProtocolBenchmarkJob <: AbstractProtocolReadWriteJob<TCompactProtocol> {
    public init() {
        (writeProtocolOpt, readProtocolOpt) = createWriteReadProtocolInstances()
    }

    protected override func createWriteReadProtocolInstances(): (TCompactProtocol, TCompactProtocol) {
        return (TCompactProtocol(transport), TCompactProtocol(transport))
    }
}
