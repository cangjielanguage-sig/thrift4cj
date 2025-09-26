package thrift_benchmark_cangjie.jobs

import thrift4cj.TCompactProtocol
import thrift4cj.TByteArrayTransport

public class CompactProtocolBenchmark3Job <: BenchmarkJob {
    let transport = TByteArrayTransport(1024 * 1024)
    let protocol = TCompactProtocol(transport)
    let strValue: String = "qqq123123123123123123123123"

    public override func runIteration(): Unit {
        protocol.writeString(strValue)
    }
}
