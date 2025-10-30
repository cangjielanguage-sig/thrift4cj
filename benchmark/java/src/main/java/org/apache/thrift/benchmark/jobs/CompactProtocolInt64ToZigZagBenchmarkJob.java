package org.apache.thrift.benchmark.jobs;


public class CompactProtocolInt64ToZigZagBenchmarkJob implements BenchmarkJob {

    private final int numberOfBatches;
    private final long value = 2000000020;
    private long result;

    public CompactProtocolInt64ToZigZagBenchmarkJob(Config config) {
        numberOfBatches = config.numberOfBatches();
    }

    @Override
    public void runIteration() {
        for (int i = 0; i < numberOfBatches; i++) {
            result = longToZigzag(value);
        }
    }

    private long longToZigzag(long v) {
        return (v << 1) ^ (v >> 63);
    }

    public String getBenchmarkName() {
        return "i64ToZigZag conversion (used in TCompactProtocol)";
    }
}
