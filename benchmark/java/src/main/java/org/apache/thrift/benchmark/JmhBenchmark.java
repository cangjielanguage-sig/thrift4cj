package org.apache.thrift.benchmark;

import org.apache.thrift.benchmark.BenchmarkRunner.ProtocolType;
import org.apache.thrift.benchmark.BenchmarkRunner.TransportType;
import org.apache.thrift.benchmark.jobs.BenchmarkJob;
import org.apache.thrift.benchmark.jobs.Config;
import org.apache.thrift.benchmark.jobs.ProtocolWriteReadBenchmarkJob;
import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.TTransport;
import org.openjdk.jmh.annotations.Benchmark;
import org.openjdk.jmh.annotations.BenchmarkMode;
import org.openjdk.jmh.annotations.Fork;
import org.openjdk.jmh.annotations.Measurement;
import org.openjdk.jmh.annotations.Mode;
import org.openjdk.jmh.annotations.OutputTimeUnit;
import org.openjdk.jmh.annotations.Scope;
import org.openjdk.jmh.annotations.State;
import org.openjdk.jmh.annotations.Warmup;
import org.openjdk.jmh.infra.Blackhole;
import org.openjdk.jmh.profile.GCProfiler;
import org.openjdk.jmh.runner.Runner;
import org.openjdk.jmh.runner.RunnerException;
import org.openjdk.jmh.runner.options.Options;
import org.openjdk.jmh.runner.options.OptionsBuilder;
import org.openjdk.jmh.results.format.ResultFormatType;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.concurrent.TimeUnit;

@BenchmarkMode(Mode.AverageTime)
@OutputTimeUnit(TimeUnit.MICROSECONDS)
public class JmhBenchmark {

    @State(Scope.Thread)
    public static class BenchmarkState {

        private final Config config = Config.getInstance();

        public final BenchmarkJob binaryProtocolNullTransport =
                createBenchmarkJob(ProtocolType.BinaryProtocol, TransportType.NullTransport);

        public final BenchmarkJob compactProtocolNullTransport =
                createBenchmarkJob(ProtocolType.CompactProtocol, TransportType.NullTransport);

        public final BenchmarkJob jsonProtocolNullTransport =
                createBenchmarkJob(ProtocolType.JsonProtocol, TransportType.NullTransport);

        private BenchmarkJob createBenchmarkJob(ProtocolType protocolType, TransportType transportType) {
            TTransport writeTransport = transportType.createTransportOfType(true, config);
            TTransport readTransport = writeTransport;
            if (transportType.useDifferentTransportsForWriteAndRead()) {
                readTransport = transportType.createTransportOfType(false, config);
            }
            TProtocol writeProtocol = protocolType.createProtocolOfType(writeTransport);
            TProtocol readProtocol = protocolType.createProtocolOfType(readTransport);
            return new ProtocolWriteReadBenchmarkJob(writeProtocol, readProtocol, config);
        }
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void binaryProtocolWithNullTransport(BenchmarkState state, Blackhole bh) {
        state.binaryProtocolNullTransport.runIteration();
        bh.consume(state);
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void compactProtocolWithNullTransport(BenchmarkState state, Blackhole bh) {
        state.compactProtocolNullTransport.runIteration();
        bh.consume(state);
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void jsonProtocolWithNullTransport(BenchmarkState state, Blackhole bh) {
        state.jsonProtocolNullTransport.runIteration();
        bh.consume(state);
    }

    public static void main(String[] args) throws RunnerException {
        try {
            Files.createDirectories(Path.of("build/reports/jmh"));
        } catch (Exception ignored) {
        }

        Options opt = new OptionsBuilder()
                .include(JmhBenchmark.class.getSimpleName())
                .shouldDoGC(true)
                .addProfiler(GCProfiler.class)
                .resultFormat(ResultFormatType.JSON)
                .result("build/reports/jmh/jmh.json")
                .jvmArgs("-Xms4g", "-Xmx4g", "-XX:+UseG1GC", "-XX:MaxGCPauseMillis=1000")
                .build();

        new Runner(opt).run();
    }
}
