package org.apache.thrift.benchmark.jobs;

import java.util.ArrayList;

public class CompactProtocolBenchmark6Job implements BenchmarkJob {

    private static int SIZE = 16;
    private final byte[] arrayBuffer = new byte[SIZE];
    private long n = 2000000000;

    @Override
    public void runIteration() {
        for (int i = 0; i < arrayBuffer.length; i++) {
            arrayBuffer[i] = (byte) ((n & 0x7F) | 0x80);
        }
    }
}
