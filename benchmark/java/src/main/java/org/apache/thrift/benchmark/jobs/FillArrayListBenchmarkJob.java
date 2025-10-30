package org.apache.thrift.benchmark.jobs;

import java.util.ArrayList;


public class FillArrayListBenchmarkJob implements BenchmarkJob {

    private final ArrayList<Byte> arrayListBuffer;
    private final int capacity;

    public FillArrayListBenchmarkJob(Config config) {
        capacity = config.numberOfBatches();
        arrayListBuffer = new ArrayList<>(config.numberOfBatches());
    }

    @Override
    public void runIteration() {
        arrayListBuffer.clear();
        long value = 2000000020;
        for (int i = 0; i < capacity; i++) {
            arrayListBuffer.add((byte) ((value & 0x7F) | 0x80));
        }
    }

    public String getBenchmarkName() {
        return "Clear and fill ArrayList using add() method";
    }
}
