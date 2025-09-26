package org.apache.thrift.benchmark.jobs;

public class CompactProtocolBenchmark5Job implements BenchmarkJob {

    private final byte[] temp = new byte[16];

    @Override
    public void runIteration() {
        long n = 2000000000;
        int idx = 0;
        while (true) {
            if ((n & ~0x7F) == 0) {
                temp[idx++] = (byte) n;
                //bbyteVar = (byte) n;
                break;
            } else {
                temp[idx++] = (byte) ((n & 0x7F) | 0x80);
                //bbyteVar = (byte) ((n & 0x7F) | 0x80);
                n >>>= 7;
            }
        }
    }
}
