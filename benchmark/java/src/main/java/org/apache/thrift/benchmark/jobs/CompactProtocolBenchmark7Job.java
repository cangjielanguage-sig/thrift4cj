package org.apache.thrift.benchmark.jobs;

import java.util.ArrayList;


public class CompactProtocolBenchmark7Job implements BenchmarkJob {

    private static int SIZE = 16;
    private final ArrayList<Byte> arrayListBuffer = new ArrayList<Byte>(SIZE);
    private long n = 2000000000;

    @Override
    public void runIteration() {
        arrayListBuffer.clear();
        for (int i = 0; i < SIZE; i++) {
            arrayListBuffer.add((byte) ((n & 0x7F) | 0x80));
        }
    }
}
