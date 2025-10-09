package thrift_benchmark_cangjie.jobs

import thrift4cj.TTransport
import thrift4cj.TJSONProtocol
import thrift4cj.TPagedByteArrayTransport

public class JsonProtocolBenchmarkJob <: BenchmarkProtocolJob {
    public init(
        transport: TTransport,
        numberOfBatches: Int64,
        numberOfRecordsToWrite: Int64,
        numberOfRecordsToRead: Int64
    ) {
        super(TJSONProtocol(transport), TJSONProtocol(transport), numberOfBatches, numberOfRecordsToWrite,
            numberOfRecordsToRead)
    }
}
