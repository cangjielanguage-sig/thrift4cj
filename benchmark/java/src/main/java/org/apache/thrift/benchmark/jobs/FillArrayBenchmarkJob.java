package org.apache.thrift.benchmark.jobs;

public class FillArrayBenchmarkJob implements BenchmarkJob {

    private final int capacity;
    private final byte[] arrayBuffer;

    public FillArrayBenchmarkJob(Config config) {
        capacity = config.numberOfBatches();
        arrayBuffer = new byte[config.numberOfBatches()];
    }

    @Override
    public void runIteration() {
        long value = 2000000020;
        for (int i = 0; i < arrayBuffer.length; i++) {
            arrayBuffer[i] = (byte) ((value & 0x7F) | 0x80);
        }
    }

    public String getBenchmarkName() {
        return "Fill Array using [] operator";
    }
}
