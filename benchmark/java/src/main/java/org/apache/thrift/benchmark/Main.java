package org.apache.thrift.benchmark;

import org.apache.thrift.benchmark.jobs.*;

import java.io.IOException;

public class Main {
    public static void main(String[] args) throws IOException {
        BenchmarkRunner runner = new BenchmarkRunner();

        System.out.println("====================");
        System.out.println("==================== Read/Write Protocol tests:");
        System.out.println("====================");
        runner.printResult("Write/Read to JSON Protocol", runner.run(new JsonProtocolBenchmarkJob(Config.numberOfBatches, Config.numberOfRecordsToWrite, Config.numberOfRecordsToRead, Config.pageSize), 20, 100));

        System.out.println("====================");
        runner.printResult("Write/Read to Binary Protocol", runner.run(new BinaryProtocolBenchmarkJob(Config.numberOfBatches, Config.numberOfRecordsToWrite, Config.numberOfRecordsToRead, Config.pageSize), 20, 100));
        System.out.println("====================");

        runner.printResult("Write/Read to Compact Protocol", runner.run(new CompactProtocolBenchmarkJob(Config.numberOfBatches, Config.numberOfRecordsToWrite, Config.numberOfRecordsToRead, Config.pageSize), 20, 100));

        System.out.println("\n====================");
        System.out.println("==================== Micro-operations tests: ");
        System.out.println("====================");
        runner.printResult("Byte Write to Binary Protocol", runner.run(new BinaryProtocolByteWriteBenchmarkJob(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (1): writeStruct", runner.run(new CompactProtocolBenchmark1Job(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (2): writeInt64", runner.run(new CompactProtocolBenchmark2Job(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (3): writeString", runner.run(new CompactProtocolBenchmark3Job(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (4): Int64 conversion (light)", runner.run(new CompactProtocolBenchmark4Job(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (5): Int64 conversion (full)", runner.run(new CompactProtocolBenchmark5Job(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (6): fill Array", runner.run(new CompactProtocolBenchmark6Job(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (7): fill ArrayList", runner.run(new CompactProtocolBenchmark7Job(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (8): longToZigzag", runner.run(new CompactProtocolBenchmark8Job(), 1000, 2000));
    }
}
