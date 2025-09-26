package org.apache.thrift.benchmark.jobs;


public class CompactProtocolBenchmark8Job implements BenchmarkJob {

    private long n = 2000000000;

    private long result;

    @Override
    public void runIteration() {
        result = longToZigzag(n);
    }

    private long longToZigzag(long l) {
        return (l << 1) ^ (l >> 63);
    }

}
