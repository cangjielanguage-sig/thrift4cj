package org.apache.thrift.benchmark.jobs;

public class IterationProgressLoggerImpl implements IterationProgressLogger {

    private String logLineTemplate;

    IterationProgressLoggerImpl(String logLineTemplate) {
        this.logLineTemplate = logLineTemplate;
    }

    public void printProgressInfo(int currentIndex, int totalAmount) {
        System.out.println(String.format(logLineTemplate, currentIndex, totalAmount));
    }
}
