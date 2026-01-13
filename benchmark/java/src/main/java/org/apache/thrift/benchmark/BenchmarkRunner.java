package org.apache.thrift.benchmark;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.benchmark.jobs.BenchmarkJob;
import org.apache.thrift.benchmark.jobs.Config;
import org.apache.thrift.benchmark.jobs.NullTransport;
import org.apache.thrift.protocol.TBinaryProtocol;
import org.apache.thrift.protocol.TCompactProtocol;
import org.apache.thrift.protocol.TJSONProtocol;
import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.AutoExpandingBufferReadTransport;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;
import org.apache.thrift.transport.TTransport;
import org.apache.thrift.transport.TTransportException;

import java.time.Duration;

public class BenchmarkRunner {

    public enum ProtocolType {
        BinaryProtocol,
        CompactProtocol,
        JsonProtocol;

        public TProtocol createProtocolOfType(TTransport transport) {
            switch (this) {
                case BinaryProtocol: return new TBinaryProtocol(transport);
                case CompactProtocol: return new TCompactProtocol(transport);
                case JsonProtocol: return new TJSONProtocol(transport);
                default: throw new IllegalArgumentException("Invalid value for ProtocolType: " + this.name());
            }
        }

        @Override
        public String toString() {
            switch (this) {
                case BinaryProtocol: return "BinaryProtocol";
                case CompactProtocol: return "CompactProtocol";
                case JsonProtocol: return "JsonProtocol";
                default: throw new IllegalArgumentException("Invalid value for ProtocolType: " + this.name());
            }
        }
    }

    public enum TransportType {
        AutoExpandingBufferTransport,
        NullTransport;

        public boolean useDifferentTransportsForWriteAndRead() {
            return this.equals(AutoExpandingBufferTransport);
        }

        public TTransport createTransportOfType(boolean forWriteProtocol, Config config) {
            try {
                switch (this) {
                    case AutoExpandingBufferTransport: {
                        if (forWriteProtocol) {
                            return new AutoExpandingBufferWriteTransport(new TConfiguration(), config.numberOfPagesToPreAllocate() * config.pageSize(), 0);
                        } else {
                            return new AutoExpandingBufferReadTransport(new TConfiguration(), config.numberOfPagesToPreAllocate() * config.pageSize());
                        }
                    }
                    case NullTransport: return new NullTransport(new TConfiguration(), config.pageSize());
                    default: throw new IllegalArgumentException("Invalid value for TransportType: " + this.name());
                }
            } catch (TTransportException e) {
                throw new RuntimeException("Error creating TTransport of type AutoExpandingBufferTransport", e);
            }
        }

        @Override
        public String toString() {
            switch (this) {
                case AutoExpandingBufferTransport: return "AutoExpandingBufferTransport";
                case NullTransport: return "NullTransport (for tests only!)";
                default: throw new IllegalArgumentException("Invalid value for TransportType: " + this.name());
            }
        }
    }

    BenchmarkDisplayResult run(BenchmarkJob benchmarkJob, Config config) {
        Duration firstIterationDuration = measure(() -> benchmarkJob.runIteration());

        // Warmup iterations are used to avoid cold start effects.
        Duration warmupDuration = measure(() -> {
            for (int i = 1; i <= config.numberOfWarmupIterations(); i++) {
                benchmarkJob.runIteration();
            }
        });

        Duration benchmarkDuration = measure(() -> {
            for (int i = 1; i <= config.numberOfIterations(); i++) {
                benchmarkJob.runIteration();
            }
        });

        BenchmarkResult benchmarkResult = new BenchmarkResult(config.numberOfIterations(), firstIterationDuration, warmupDuration, benchmarkDuration);
        return new BenchmarkDisplayResult(benchmarkJob.getBenchmarkName(), benchmarkJob.getProtocolName(), benchmarkJob.getTransportName(), benchmarkResult, config);
    }

    private Duration measure(Runnable action) {
        long begin = System.nanoTime();
        action.run();
        return Duration.ofNanos(System.nanoTime() - begin);
    }
}
