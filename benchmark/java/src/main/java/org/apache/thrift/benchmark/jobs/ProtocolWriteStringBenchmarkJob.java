package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TProtocol;

public class ProtocolWriteStringBenchmarkJob extends ProtocolBasedBenchmarkJob {

    private final int numberOfBatches;
    private final String strValue = "1234567890";

    public ProtocolWriteStringBenchmarkJob(TProtocol protocol, Config config) {
        super(protocol);
        this.numberOfBatches = config.numberOfBatches();
    }

    @Override
    public void runIteration() {
        try {
            for (int i = 0; i < numberOfBatches; i++) {
                writeProtocol.writeString(strValue);
            }
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }

    public String getBenchmarkName() {
        return "writeString";
    }
}
