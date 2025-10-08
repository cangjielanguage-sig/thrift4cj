package thrift_benchmark_cangjie.jobs

import thrift4cj.TBinaryProtocol
import thrift4cj.TPagedByteArrayTransport

public class BinaryProtocolBenchmarkJob <: BenchmarkJob {
    let transport = TPagedByteArrayTransport(50 * 1024 * 1024, 50)
    let protocol = TBinaryProtocol(transport)
    let locationBJ = Thrift_GeoLocation(39.9042, 116.4074, "Beijing", Thrift_CountryCode.CN)
    // let locationNY = GeoLocation(40.7128, 74.0060, "NY", CountryCode.US)
    // let locationVn = GeoLocation(49.2827, 123.1207, "Vancouver", CountryCode.CA)

    public override func runIteration(): Unit {
        locationBJ.write(protocol)
        // locationNY.write(protocol)
        // locationVn.write(protocol)
    }
}
