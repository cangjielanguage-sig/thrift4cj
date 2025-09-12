package thrift_benchmark_cangjie.jobs

import thrift4cj.TCompactProtocol
import thrift4cj.TByteArrayTransport

public class CompactProtocolBenchmarkJob <: BenchmarkJob {
    let transport = TByteArrayTransport(1024 * 1024)
    let protocol = TCompactProtocol(transport)
    let locationBJ = Thrift_GeoLocation(39.9042, 116.4074, "Beijing", Thrift_CountryCode.CN)

    public override func runIteration(): Unit {
        locationBJ.write(protocol)
    }
}
