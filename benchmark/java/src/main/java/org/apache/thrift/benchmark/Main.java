package org.apache.thrift.benchmark;

import org.apache.thrift.benchmark.BenchmarkRunner.ProtocolType;
import org.apache.thrift.benchmark.BenchmarkRunner.TransportType;
import org.apache.thrift.benchmark.jobs.*;
import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.TTransport;

import java.io.IOException;

public class Main {
    public static void main(String[] args) throws IOException {
        Config config = Config.getInstance();
        BenchmarkRunner runner = new BenchmarkRunner();

        BenchmarkDisplayResultConsolePrinter benchmarkDisplayResultConsolePrinter =
                new BenchmarkDisplayResultConsolePrinter();

        BenchmarkDisplayResultJsonFileOutput benchmarkDisplayResultJsonFileOutput =
                new BenchmarkDisplayResultJsonFileOutput("../_benchmark_reports", config);

        // Write/Read benchmarking for all protocol + all transports
        for (ProtocolType protocolType : ProtocolType.values()) {
            for (TransportType transportType : TransportType.values()) {
                TTransport writeTransport = transportType.createTransportOfType(true, config);
                TTransport readTransport = writeTransport;
                if (transportType.useDifferentTransportsForWriteAndRead()) {
                    readTransport = transportType.createTransportOfType(false, config);
                }
                TProtocol writeProtocol = protocolType.createProtocolOfType(writeTransport);
                TProtocol readProtocol = protocolType.createProtocolOfType(readTransport);
                benchmarkDisplayResultJsonFileOutput.handle(benchmarkDisplayResultConsolePrinter.handle(
                        runner.run(new ProtocolWriteReadBenchmarkJob(writeProtocol, readProtocol, config), config)));
            }
        }
        System.gc();

        // Single byte write for all protocol + all transports
        for (ProtocolType protocolType : ProtocolType.values()) {
            for (TransportType transportType : TransportType.values()) {
                TTransport writeTransport = transportType.createTransportOfType(true, config);
                TProtocol writeProtocol = protocolType.createProtocolOfType(writeTransport);
                benchmarkDisplayResultJsonFileOutput.handle(benchmarkDisplayResultConsolePrinter.handle(
                        runner.run(new ProtocolWriteByteBenchmarkJob(writeProtocol, config), config)));
            }
        }
        System.gc();

        // Empty structure write for all protocol + all transports
        for (ProtocolType protocolType : ProtocolType.values()) {
            for (TransportType transportType : TransportType.values()) {
                TTransport writeTransport = transportType.createTransportOfType(true, config);
                TProtocol writeProtocol = protocolType.createProtocolOfType(writeTransport);
                benchmarkDisplayResultJsonFileOutput.handle(benchmarkDisplayResultConsolePrinter.handle(
                        runner.run(new ProtocolWriteEmptyStructBenchmarkJob(writeProtocol, config), config)));
            }
        }
        System.gc();

        // Int64 value write for all protocol + all transports
        for (ProtocolType protocolType : ProtocolType.values()) {
            for (TransportType transportType : TransportType.values()) {
                TTransport writeTransport = transportType.createTransportOfType(true, config);
                TProtocol writeProtocol = protocolType.createProtocolOfType(writeTransport);
                benchmarkDisplayResultJsonFileOutput.handle(benchmarkDisplayResultConsolePrinter.handle(
                        runner.run(new ProtocolWriteInt64BenchmarkJob(writeProtocol, config), config)));
            }
        }
        System.gc();

        // String value write for all protocol + all transports
        for (ProtocolType protocolType : ProtocolType.values()) {
            for (TransportType transportType : TransportType.values()) {
                TTransport writeTransport = transportType.createTransportOfType(true, config);
                TProtocol writeProtocol = protocolType.createProtocolOfType(writeTransport);
                benchmarkDisplayResultJsonFileOutput.handle(benchmarkDisplayResultConsolePrinter.handle(
                        runner.run(new ProtocolWriteStringBenchmarkJob(writeProtocol, config), config)));
            }
        }
        System.gc();

        // Some arbitary micro-benchmarks

        benchmarkDisplayResultJsonFileOutput.handle(benchmarkDisplayResultConsolePrinter.handle(runner.run(new CompactProtocolInt64ToZigZagBenchmarkJob(config), config)));

        benchmarkDisplayResultJsonFileOutput.handle(benchmarkDisplayResultConsolePrinter.handle(runner.run(new EncodeInt64ToCompactFormBenchmarkJob(), config)));

        benchmarkDisplayResultJsonFileOutput.handle(benchmarkDisplayResultConsolePrinter.handle(runner.run(new EncodeInt64ToCompactFormInArrayBenchmarkJob(), config)));

        benchmarkDisplayResultJsonFileOutput.handle(benchmarkDisplayResultConsolePrinter.handle(runner.run(new FillArrayBenchmarkJob(config), config)));

        benchmarkDisplayResultJsonFileOutput.handle(benchmarkDisplayResultConsolePrinter.handle(runner.run(new FillArrayListBenchmarkJob(config), config)));

        benchmarkDisplayResultJsonFileOutput.saveToFile();
    }
}
