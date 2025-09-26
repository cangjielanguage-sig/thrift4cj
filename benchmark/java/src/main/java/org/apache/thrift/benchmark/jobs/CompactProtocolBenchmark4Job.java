package org.apache.thrift.benchmark.jobs;


public class CompactProtocolBenchmark4Job implements BenchmarkJob {

    byte bbyteVar;

    @Override
    public void runIteration() {
        long n = 2000000000;
        int idx = 0;
        while (true) {
            if ((n & ~0x7F) == 0) {
                //temp[idx++] = (byte) n;
                bbyteVar = (byte) n;
                break;
            } else {
                //temp[idx++] = (byte) ((n & 0x7F) | 0x80);
                bbyteVar = (byte) ((n & 0x7F) | 0x80);
                n >>>= 7;
            }
        }
    }
}
