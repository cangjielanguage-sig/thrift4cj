package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TProtocol;

public class ProtocolWriteByteBenchmarkJob extends ProtocolBasedBenchmarkJob {

    private final byte[] bytesArrayToWrite;

    public ProtocolWriteByteBenchmarkJob(TProtocol protocol, Config config) {
        super(protocol);
        bytesArrayToWrite = new byte[config.numberOfBatches()];
        for (byte i = 0; i < bytesArrayToWrite.length; i++) {
            bytesArrayToWrite[i] = i;
        }
    }

    @Override
    public void runIteration() {
        try {
            for (byte i = 0; i < bytesArrayToWrite.length; i++) {
                writeProtocol.writeByte(bytesArrayToWrite[i]);
            }
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }

    public String getBenchmarkName() {
        return "writeByte";
    }
}
