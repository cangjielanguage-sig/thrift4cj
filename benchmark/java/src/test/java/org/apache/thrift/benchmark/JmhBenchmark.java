package org.apache.thrift.benchmark;

import org.apache.thrift.benchmark.jobs.*;
import org.openjdk.jmh.annotations.*;
import org.openjdk.jmh.profile.GCProfiler;
import org.openjdk.jmh.runner.Runner;
import org.openjdk.jmh.runner.RunnerException;
import org.openjdk.jmh.runner.options.Options;
import org.openjdk.jmh.runner.options.OptionsBuilder;

public class JmhBenchmark {

    @State(Scope.Thread)
    public static class BenchmarkState {
        public BinaryProtocolBenchmarkJob binaryProtocolBenchmarkJob = new BinaryProtocolBenchmarkJob();
        public JsonProtocolBenchmarkJob jsonProtocolBenchmarkJob = new JsonProtocolBenchmarkJob();
        public CompactProtocolBenchmarkJob compactProtocolBenchmarkJob = new CompactProtocolBenchmarkJob();
        public BinaryProtocolByteWriteBenchmarkJob binaryProtocolByteWriteBenchmarkJob = new BinaryProtocolByteWriteBenchmarkJob();

        public CompactProtocolBenchmark1Job compactProtocolBenchmark1Job = new CompactProtocolBenchmark1Job();
        public CompactProtocolBenchmark2Job compactProtocolBenchmark2Job = new CompactProtocolBenchmark2Job();
        public CompactProtocolBenchmark3Job compactProtocolBenchmark3Job = new CompactProtocolBenchmark3Job();
        public CompactProtocolBenchmark4Job compactProtocolBenchmark4Job = new CompactProtocolBenchmark4Job();
        public CompactProtocolBenchmark5Job compactProtocolBenchmark5Job = new CompactProtocolBenchmark5Job();
        public CompactProtocolBenchmark6Job compactProtocolBenchmark6Job = new CompactProtocolBenchmark6Job();
        public CompactProtocolBenchmark7Job compactProtocolBenchmark7Job = new CompactProtocolBenchmark7Job();
        public CompactProtocolBenchmark8Job compactProtocolBenchmark8Job = new CompactProtocolBenchmark8Job();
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

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchCompactProtocol1(BenchmarkState state) {
        state.compactProtocolBenchmark1Job.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchCompactProtocol2(BenchmarkState state) {
        state.compactProtocolBenchmark2Job.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchCompactProtocol3(BenchmarkState state) {
        state.compactProtocolBenchmark3Job.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchCompactProtocol4(BenchmarkState state) {
        state.compactProtocolBenchmark4Job.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchCompactProtocol5(BenchmarkState state) {
        state.compactProtocolBenchmark5Job.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchCompactProtocol6(BenchmarkState state) {
        state.compactProtocolBenchmark6Job.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchCompactProtocol7(BenchmarkState state) {
        state.compactProtocolBenchmark7Job.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void benchCompactProtocol8(BenchmarkState state) {
        state.compactProtocolBenchmark8Job.runIteration();
    }

    public static void main(String[] args) throws RunnerException {
        Options opt = new OptionsBuilder()
                .include(JmhBenchmark.class.getSimpleName())
                .addProfiler(GCProfiler.class)
                .build();

        new Runner(opt).run();
    }
}
