package thrift_benchmark_cangjie.jobs

import thrift4cj.TBinaryProtocol
import thrift4cj.TPagedByteArrayTransport

public class BinaryProtocolByteWriteBenchmarkJob <: BenchmarkJob {
    let transport = TPagedByteArrayTransport(50 * 1024 * 1024, 50)
    let protocol = TBinaryProtocol(transport)
    let bytes = Array<UInt8>(32, {i => UInt8(i)})

    public override func runIteration(): Unit {
        for (i in 0..bytes.size) {
            protocol.writeByte(bytes[i])
        }
    }
}
