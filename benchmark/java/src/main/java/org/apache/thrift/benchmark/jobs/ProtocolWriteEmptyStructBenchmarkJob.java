package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.protocol.TStruct;

public class ProtocolWriteEmptyStructBenchmarkJob extends ProtocolBasedBenchmarkJob {

    private final int numberOfBatches;
    private final TStruct locationBJ = new TStruct("Beijing");

    public ProtocolWriteEmptyStructBenchmarkJob(TProtocol protocol, Config config) {
        super(protocol);
        this.numberOfBatches = config.numberOfBatches();
    }

    @Override
    public void runIteration() {
        try {
            for (int i = 0; i < numberOfBatches; i++) {
                writeProtocol.writeStructBegin(locationBJ);
                writeProtocol.writeStructEnd();
            }
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }

    public String getBenchmarkName() {
        return "writeStruct";
    }
}
