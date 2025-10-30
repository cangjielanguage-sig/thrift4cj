package org.apache.thrift.benchmark;

import org.apache.thrift.benchmark.BenchmarkRunner.ProtocolType;
import org.apache.thrift.benchmark.BenchmarkRunner.TransportType;
import org.apache.thrift.benchmark.jobs.*;
import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.TTransport;
import org.openjdk.jmh.annotations.*;
import org.openjdk.jmh.profile.GCProfiler;
import org.openjdk.jmh.runner.Runner;
import org.openjdk.jmh.runner.RunnerException;
import org.openjdk.jmh.runner.options.Options;
import org.openjdk.jmh.runner.options.OptionsBuilder;

public class JmhBenchmark {

    @State(Scope.Thread)
    public static class BenchmarkState {

        BenchmarkJob binaryProtocolBenchmarkJob = createBenchmarkJob(ProtocolType.BinaryProtocol, TransportType.AutoExpandingBufferTransport);
        BenchmarkJob compactProtocolBenchmarkJob = createBenchmarkJob(ProtocolType.CompactProtocol, TransportType.AutoExpandingBufferTransport);
        BenchmarkJob jsonProtocolBenchmarkJob = createBenchmarkJob(ProtocolType.JsonProtocol, TransportType.AutoExpandingBufferTransport);

        BenchmarkJob createBenchmarkJob(ProtocolType protocolType, TransportType transportType) {
            Config config = Config.getInstance();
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

    public static void main(String[] args) throws RunnerException {
        Options opt = new OptionsBuilder()
                .include(JmhBenchmark.class.getSimpleName())
                .addProfiler(GCProfiler.class)
                .build();

        new Runner(opt).run();
    }
}
