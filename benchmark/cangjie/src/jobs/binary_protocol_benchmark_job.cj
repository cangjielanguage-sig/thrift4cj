package thrift_benchmark_cangjie.jobs

import thrift4cj.TTransport
import thrift4cj.TBinaryProtocol
import thrift4cj.TPagedByteArrayTransport

public class BinaryProtocolBenchmarkJob <: BenchmarkProtocolJob {
    public init(
        transport: TTransport,
        numberOfBatches: Int64,
        numberOfRecordsToWrite: Int64,
        numberOfRecordsToRead: Int64
    ) {
        super(TBinaryProtocol(transport), TBinaryProtocol(transport), numberOfBatches, numberOfRecordsToWrite,
            numberOfRecordsToRead)
    }
}
