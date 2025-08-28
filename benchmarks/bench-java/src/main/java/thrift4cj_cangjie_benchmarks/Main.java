package thrift4cj_cangjie_benchmarks;

import thrift4cj_cangjie_benchmarks.jobs.*;

import java.io.IOException;

public class Main {
    public static void main(String[] args) throws IOException {
        BenchmarkRunner runner = new BenchmarkRunner();

        System.out.println("====================");
        runner.printResult("Write to JSON Protocol", runner.run(new JsonProtocolBenchmarkJob(), 1000, 2000));
        System.out.println("====================");
        runner.printResult("Write to binary Protocol", runner.run(new BinaryProtocolBenchmarkJob(), 1000, 2000));
        System.out.println("====================");
        runner.printResult("Write to Compact Protocol", runner.run(new CompcatProtocolBenchmarkJob(), 1000, 2000));
        System.out.println("====================");
        runner.printResult("Byte Write to Binary Protocol", runner.run(new BinaryProtocolByteWriteBenchmarkJob(), 1000, 2000));
        System.out.println("====================");

    }
}
