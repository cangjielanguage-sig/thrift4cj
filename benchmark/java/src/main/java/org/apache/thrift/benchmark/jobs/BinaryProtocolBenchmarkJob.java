package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TBinaryProtocol;

import static org.apache.thrift.benchmark.jobs.TransportFactory.createTransportForReadProtocol;
import static org.apache.thrift.benchmark.jobs.TransportFactory.createTransportForWriteProtocol;

public class BinaryProtocolBenchmarkJob extends BenchmarkProtocolJob {

    public BinaryProtocolBenchmarkJob(int numberOfBatches, int numberOfRecordsToWrite, int numberOfRecordsToRead, int pageSize) {
        super(new TBinaryProtocol(createTransportForWriteProtocol(pageSize)),
                new TBinaryProtocol(createTransportForReadProtocol(pageSize)),
                numberOfBatches, numberOfRecordsToWrite, numberOfRecordsToRead);
    }
}
