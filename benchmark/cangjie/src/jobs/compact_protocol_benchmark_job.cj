package thrift_benchmark_cangjie.jobs

import thrift4cj.TCompactProtocol
import thrift4cj.TPagedByteArrayTransport

public class CompactProtocolBenchmarkJob <: BenchmarkJob {
    let transport = TPagedByteArrayTransport(50 * 1024 * 1024, 50)
    let protocol = TCompactProtocol(transport)
    let locationBJ = Thrift_GeoLocation(39.9042, 116.4074, "Beijing", Thrift_CountryCode.CN)

    public override func runIteration(): Unit {
        locationBJ.write(protocol)
    }
}
