package thrift4cj_cangjie_benchmarks.jobs

import thrift4cj.TBinaryProtocol
import thrift4cj.TByteArrayTransport

public class BinaryProtocolByteWriteBenchmarkJob <: BenchmarkJob {
    let transportBuffer = Array<UInt8>(1024, repeat: 0)
    let transport = TByteArrayTransport(transportBuffer)
    let protocol = TBinaryProtocol(transport)
    let bytes = Array<UInt8>(32, {i => UInt8(i)})

    public override func runIteration(): Unit {
        for (i in 0..bytes.size) {
            protocol.writeByte(bytes[i])
        }
    }
}
