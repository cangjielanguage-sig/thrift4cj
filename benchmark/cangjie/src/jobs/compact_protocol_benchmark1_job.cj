package thrift_benchmark_cangjie.jobs

import thrift4cj.TCompactProtocol
import thrift4cj.TPagedByteArrayTransport

public class CompactProtocolBenchmark1Job <: BenchmarkJob {
    let transport = TPagedByteArrayTransport(50 * 1024 * 1024, 50)
    let protocol = TCompactProtocol(transport)

    public override func runIteration(): Unit {
        protocol.writeStructBegin("GeoLocation")
        protocol.writeStructEnd()
    }
}
