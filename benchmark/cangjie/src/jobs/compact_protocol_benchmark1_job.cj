package thrift_benchmark_cangjie.jobs

import thrift4cj.TCompactProtocol
import thrift4cj.TByteArrayTransport

public class CompactProtocolBenchmark1Job <: BenchmarkJob {
    let transport = TByteArrayTransport(1024 * 1024)
    let protocol = TCompactProtocol(transport)

    public override func runIteration(): Unit {
        protocol.writeStructBegin("GeoLocation")
        protocol.writeStructEnd()
    }
}
