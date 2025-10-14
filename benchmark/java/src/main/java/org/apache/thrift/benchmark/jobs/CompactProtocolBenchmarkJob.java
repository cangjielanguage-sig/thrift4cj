package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TCompactProtocol;

import static org.apache.thrift.benchmark.jobs.TransportFactory.createTransportForReadProtocol;
import static org.apache.thrift.benchmark.jobs.TransportFactory.createTransportForWriteProtocol;

public class CompactProtocolBenchmarkJob extends BenchmarkProtocolJob {

    public CompactProtocolBenchmarkJob(int numberOfBatches, int numberOfRecordsToWrite, int numberOfRecordsToRead, int pageSize) {
        super(new TCompactProtocol(createTransportForWriteProtocol(pageSize)),
                new TCompactProtocol(createTransportForReadProtocol(pageSize)),
                numberOfBatches, numberOfRecordsToWrite, numberOfRecordsToRead);
    }
}
