package thrift4cj_cangjie_benchmarks;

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
import thrift4cj_cangjie_benchmarks.jobs.BinaryProtocolBenchmarkJob;
import thrift4cj_cangjie_benchmarks.jobs.BinaryProtocolByteWriteBenchmarkJob;
import thrift4cj_cangjie_benchmarks.jobs.CompcatProtocolBenchmarkJob;
import thrift4cj_cangjie_benchmarks.jobs.JsonProtocolBenchmarkJob;


public class JmhBenchmark {

    @State(Scope.Thread)
    public static class BenchmarkState {
        public BinaryProtocolBenchmarkJob binaryProtocolBenchmarkJob = new BinaryProtocolBenchmarkJob();
        public JsonProtocolBenchmarkJob jsonProtocolBenchmarkJob = new JsonProtocolBenchmarkJob();
        public CompcatProtocolBenchmarkJob compcatProtocolBenchmarkJob = new CompcatProtocolBenchmarkJob();
        public BinaryProtocolByteWriteBenchmarkJob binaryProtocolByteWriteBenchmarkJob = new BinaryProtocolByteWriteBenchmarkJob();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 5, time = 5)
    @Measurement(iterations = 5, time = 5)
    @Benchmark
    public void benchBinaryProtocol(BenchmarkState state) {
        state.binaryProtocolBenchmarkJob.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 5, time = 5)
    @Measurement(iterations = 5, time = 5)
    @Benchmark
    public void benchJsonProtocol(BenchmarkState state) {
        state.jsonProtocolBenchmarkJob.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 5, time = 5)
    @Measurement(iterations = 5, time = 5)
    @Benchmark
    public void benchCompactProtocol(BenchmarkState state) {
        state.compcatProtocolBenchmarkJob.runIteration();
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 5, time = 5)
    @Measurement(iterations = 5, time = 5)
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
