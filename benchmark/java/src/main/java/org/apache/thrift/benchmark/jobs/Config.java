package org.apache.thrift.benchmark.jobs;

public class Config {

    public static final boolean printDetails = false;

    public static final int numberOfWarmupIterations = 3000;

    public static final int numberOfIterations = 6000;

    public static final int pageSize = 2 * 1024 * 1024;

    public static final int numberOfPagesToPreAllocate = 20;

    public static final int numberOfBatches = 10;

    public static final int numberOfRecordsToWrite = 3;

    public static final int numberOfRecordsToRead = 3;
}
