package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol
import thrift4cj.TBinaryProtocol
import thrift4cj.TJSONProtocol
import thrift4cj.TCompactProtocol
import thrift4cj.TTransport
import thrift4cj.TByteArrayTransport
import thrift4cj.TPagedByteArrayTransport

public abstract class ProtocolBasedBenchmarkJob <: BenchmarkJob {
    let writeProtocol: TProtocol

    public init(writeProtocol: TProtocol) {
        this.writeProtocol = writeProtocol
    }

    public override func getProtocolName(): String {
        if (writeProtocol is TBinaryProtocol) {
            "TBinaryProtocol"
        } else if (writeProtocol is TJSONProtocol) {
            "TJSONProtocol"
        } else if (writeProtocol is TCompactProtocol) {
            "TCompactProtocol"
        } else {
            throw IllegalArgumentException("Unknown TProtocol class")
        }
    }

    public override func getTransportName(): String {
        if (writeProtocol.getTransport() is NullTransport) {
            "NullTransport (for tests only)"
        } else if (writeProtocol.getTransport() is TPagedByteArrayTransport) {
            "TPagedByteArrayTransport"
        } else if (writeProtocol.getTransport() is TByteArrayTransport) {
            "TByteArrayTransport"
        } else {
            throw IllegalArgumentException("Unknown TTransport class")
        }
    }
}
