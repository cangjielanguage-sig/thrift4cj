package org.apache.thrift.benchmark;

import org.apache.thrift.benchmark.jobs.*;

import java.io.IOException;

public class Main {
    public static void main(String[] args) throws IOException {
        BenchmarkRunner runner = new BenchmarkRunner();

        System.out.println("====================");
        runner.printResult("Write to JSON Protocol", runner.run(new JsonProtocolBenchmarkJob(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Write to binary Protocol", runner.run(new BinaryProtocolBenchmarkJob(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Byte Write to Binary Protocol", runner.run(new BinaryProtocolByteWriteBenchmarkJob(), 1000, 2000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (full)", runner.run(new CompactProtocolBenchmarkJob(), 1000, 5000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol: writeStruct", runner.run(new CompactProtocolBenchmark1Job(), 1000, 5000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol: writeInt64", runner.run(new CompactProtocolBenchmark2Job(), 1000, 5000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol: writeString", runner.run(new CompactProtocolBenchmark3Job(), 1000, 5000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (4): Int64 conversion (light)", runner.run(new CompactProtocolBenchmark4Job(), 1000, 5000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (5): Int64 conversion (full)", runner.run(new CompactProtocolBenchmark5Job(), 1000, 5000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (6): fill Array", runner.run(new CompactProtocolBenchmark6Job(), 1000, 5000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (7): fill ArrayList", runner.run(new CompactProtocolBenchmark7Job(), 1000, 5000));

        System.out.println("====================");
        runner.printResult("Write to Compact Protocol (8): longToZigzag", runner.run(new CompactProtocolBenchmark8Job(), 1000, 5000));
    }
}
