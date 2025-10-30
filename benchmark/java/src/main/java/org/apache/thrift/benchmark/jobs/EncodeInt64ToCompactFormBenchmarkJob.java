package org.apache.thrift.benchmark.jobs;


public class EncodeInt64ToCompactFormBenchmarkJob implements BenchmarkJob {

    long value = 2000000020;
    byte intermediateCalculatedResult;

    @Override
    public void runIteration() {
        long v = value;
        int idx = 0;
        while (true) {
            if ((v & ~0x7F) == 0) {
                intermediateCalculatedResult = (byte) v;
                break;
            } else {
                intermediateCalculatedResult = (byte) ((v & 0x7F) | 0x80);
                v >>>= 7;
            }
        }
    }

    public String getBenchmarkName() {
        return "Int64 conversion (used in TCompactProtocol)";
    }
}
