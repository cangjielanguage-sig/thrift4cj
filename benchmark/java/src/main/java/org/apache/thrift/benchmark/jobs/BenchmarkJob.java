package org.apache.thrift.benchmark.jobs;

public interface BenchmarkJob {
    /**
     * Executes single iteration of the benchmark test.
     * Test initialization is currently suggested to be implemented
     * in the init() constructor of the class that implement this interface.
     */
    void runIteration();

    String getBenchmarkName();

    default String getProtocolName() {
        return "";
    }

    default String getTransportName() {
        return "";
    }
}

