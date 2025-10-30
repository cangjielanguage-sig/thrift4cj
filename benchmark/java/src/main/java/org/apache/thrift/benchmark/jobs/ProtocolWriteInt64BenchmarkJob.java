package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TProtocol;

public class ProtocolWriteInt64BenchmarkJob extends ProtocolBasedBenchmarkJob {

    private final int numberOfBatches;
    private final long i64value = 123;

    public ProtocolWriteInt64BenchmarkJob(TProtocol protocol, Config config) {
        super(protocol);
        this.numberOfBatches = config.numberOfBatches();
    }

    @Override
    public void runIteration() {
        try {
            for (int i = 0; i < numberOfBatches; i++) {
                writeProtocol.writeI64(i64value);
            }
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }

    public String getBenchmarkName() {
        return "writeInt64";
    }
}
