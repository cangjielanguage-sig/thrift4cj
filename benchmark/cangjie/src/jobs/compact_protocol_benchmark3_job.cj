package thrift_benchmark_cangjie.jobs

import thrift4cj.TCompactProtocol
import thrift4cj.TPagedByteArrayTransport

public class CompactProtocolBenchmark3Job <: BenchmarkJob {
    let transport = TPagedByteArrayTransport(50 * 1024 * 1024, 50)
    let protocol = TCompactProtocol(transport)
    let strValue: String = "qqq123123123123123123123123"

    public override func runIteration(): Unit {
        protocol.writeString(strValue)
    }
}
