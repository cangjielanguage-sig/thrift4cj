package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol
import thrift4cj.TBinaryProtocol
import thrift4cj.TJSONProtocol
import thrift4cj.TCompactProtocol
import thrift4cj.TTransport
import thrift4cj.TByteArrayTransport
import thrift4cj.TPagedByteArrayTransport
import std.reflect.TypeInfo

public abstract class ProtocolBasedBenchmarkJob <: BenchmarkJob {
    let writeProtocol: TProtocol

    public init(writeProtocol: TProtocol) {
        this.writeProtocol = writeProtocol
    }

    public override func getProtocolName(): String {
        let typeInfo = TypeInfo.of(writeProtocol)
        return typeInfo.name
    }

    public override func getTransportName(): String {
        let typeInfo = TypeInfo.of(writeProtocol.getTransport())
        return typeInfo.name
    }
}
