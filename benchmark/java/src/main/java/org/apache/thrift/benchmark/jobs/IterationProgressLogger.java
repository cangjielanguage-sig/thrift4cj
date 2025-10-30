package org.apache.thrift.benchmark.jobs;

public interface IterationProgressLogger {
    void printProgressInfo(int currentIndex, int totalAmount);
}
