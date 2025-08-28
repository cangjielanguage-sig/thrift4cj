package thrift4cj_cangjie_benchmarks.jobs

import thrift4cj.TCompactProtocol
import thrift4cj.TByteArrayTransport

public class CompactProtocolBenchmarkJob <: BenchmarkJob {
    let transport = TByteArrayTransport()
    let protocol = TCompactProtocol(transport)
    let locationBJ = GeoLocation(39.9042, 116.4074, "Beijing", CountryCode.CN)

    public override func runIteration(): Unit {
        locationBJ.write(protocol)
    }
}
