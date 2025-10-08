package thrift_benchmark_cangjie.jobs

import thrift4cj.TCompactProtocol
import thrift4cj.TPagedByteArrayTransport

public class CompactProtocolBenchmark2Job <: BenchmarkJob {
    let transport = TPagedByteArrayTransport(50 * 1024 * 1024, 50)
    let protocol = TCompactProtocol(transport)
    let i64value: Int64 = 123

    public override func runIteration(): Unit {
        protocol.writeInt64(i64value)
    }
}
