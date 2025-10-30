package org.apache.thrift.benchmark.jobs;

public class EncodeInt64ToCompactFormInArrayBenchmarkJob implements BenchmarkJob {

    final long value = 2000000020;
    private final byte[] result = new byte[16];

    @Override
    public void runIteration() {
        long v = value;
        int idx = 0;
        while (true) {
            if ((v & ~0x7F) == 0) {
                result[idx++] = (byte) v;
                break;
            } else {
                result[idx++] = (byte) ((v & 0x7F) | 0x80);
                v >>>= 7;
            }
        }
    }

    public String getBenchmarkName() {
        return "Int64 conversion + store into Array (used in TCompactProtocol)";
    }
}
