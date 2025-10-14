package org.apache.thrift.benchmark;

import org.apache.thrift.benchmark.jobs.*;
import org.openjdk.jmh.annotations.Benchmark;
import org.openjdk.jmh.annotations.BenchmarkMode;
import org.openjdk.jmh.annotations.Fork;
import org.openjdk.jmh.annotations.Measurement;
import org.openjdk.jmh.annotations.Mode;
import org.openjdk.jmh.annotations.Scope;
import org.openjdk.jmh.annotations.State;
import org.openjdk.jmh.annotations.Warmup;
import org.openjdk.jmh.profile.GCProfiler;
import org.openjdk.jmh.runner.Runner;
import org.openjdk.jmh.runner.RunnerException;
import org.openjdk.jmh.runner.options.Options;
import org.openjdk.jmh.runner.options.OptionsBuilder;

public class JmhBenchmark {

    @State(Scope.Thread)
    public static class BenchmarkState {
        public BinaryProtocolBenchmarkJob binaryProtocolBenchmarkJob = new BinaryProtocolBenchmarkJob(Config.numberOfBatches, Config.numberOfRecordsToWrite, Config.numberOfRecordsToRead, Config.pageSize);
        public JsonProtocolBenchmarkJob jsonProtocolBenchmarkJob = new JsonProtocolBenchmarkJob(Config.numberOfBatches, Config.numberOfRecordsToWrite, Config.numberOfRecordsToRead, Config.pageSize);
        public CompactProtocolBenchmarkJob compactProtocolBenchmarkJob = new CompactProtocolBenchmarkJob(Config.numberOfBatches, Config.numberOfRecordsToWrite, Config.numberOfRecordsToRead, Config.pageSize);
        public BinaryProtocolByteWriteBenchmarkJob binaryProtocolByteWriteBenchmarkJob = new BinaryProtocolByteWriteBenchmarkJob();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchBinaryProtocol(BenchmarkState state) {
        state.binaryProtocolBenchmarkJob.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchJsonProtocol(BenchmarkState state) {
        state.jsonProtocolBenchmarkJob.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchCompactProtocol(BenchmarkState state) {
        state.compactProtocolBenchmarkJob.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchByteWriteBinaryProtocol(BenchmarkState state) {
        state.binaryProtocolByteWriteBenchmarkJob.runIteration();
    }

    public static void main(String[] args) throws RunnerException {
        Options opt = new OptionsBuilder()
                .include(JmhBenchmark.class.getSimpleName())
                .addProfiler(GCProfiler.class)
                .build();

        new Runner(opt).run();
    }
}
