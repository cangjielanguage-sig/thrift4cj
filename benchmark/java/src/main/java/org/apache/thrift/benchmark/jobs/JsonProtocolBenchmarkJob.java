package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TJSONProtocol;

import static org.apache.thrift.benchmark.jobs.TransportFactory.createTransportForReadProtocol;
import static org.apache.thrift.benchmark.jobs.TransportFactory.createTransportForWriteProtocol;

public class JsonProtocolBenchmarkJob extends BenchmarkProtocolJob {

    public JsonProtocolBenchmarkJob(int numberOfBatches, int numberOfRecordsToWrite, int numberOfRecordsToRead, int pageSize) {
        super(new TJSONProtocol(createTransportForWriteProtocol(pageSize)),
                new TJSONProtocol(createTransportForReadProtocol(pageSize)),
                numberOfBatches, numberOfRecordsToWrite, numberOfRecordsToRead);
    }
}
