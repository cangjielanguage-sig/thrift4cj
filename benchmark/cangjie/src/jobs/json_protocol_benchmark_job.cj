package thrift_benchmark_cangjie.jobs

import thrift4cj.TJSONProtocol

public class JsonProtocolBenchmarkJob <: AbstractProtocolReadWriteJob<TJSONProtocol> {
    public init() {
        (writeProtocolOpt, readProtocolOpt) = createWriteReadProtocolInstances()
    }

    protected override func createWriteReadProtocolInstances(): (TJSONProtocol, TJSONProtocol) {
        return (TJSONProtocol(transport), TJSONProtocol(transport))
    }
}
