package org.apache.thrift.benchmark;

public class BenchmarkDisplayResultConsolePrinter implements BenchmarkDisplayResultHandler {

    public BenchmarkDisplayResult handle(BenchmarkDisplayResult benchmarkDisplayResult) {
        String protocolAndTransportName = "";
        if (!benchmarkDisplayResult.protocol.isEmpty()) {
            protocolAndTransportName = " [" + benchmarkDisplayResult.protocol + " + " + benchmarkDisplayResult.transport + "]";
        }
        String fullJobName = benchmarkDisplayResult.testName + protocolAndTransportName;

        System.out.println("\n======================================================================");
        System.out.println(fullJobName);
        System.out.println("====================");
        System.out.println(String.format("    # of Iterations: %1$d", benchmarkDisplayResult.numberOfIterations));
        System.out.println(String.format("         Total time: %1$.0f ms", benchmarkDisplayResult.totalTimeMs));
        System.out.println(String.format("                   : %1$.0f us", benchmarkDisplayResult.totalTimeUs));
        System.out.println(String.format("    First iteration: %1$.0f ms", benchmarkDisplayResult.firstIterTimeMs));
        System.out.println(String.format("                   : %1$.0f us", benchmarkDisplayResult.firstIterTimeUs));
        System.out.println(String.format("  Average iteration: %1$f ms", benchmarkDisplayResult.avgIterTimeMs));
        System.out.println(String.format("                   : %1$f us", benchmarkDisplayResult.avgIterTimeUs));

        return benchmarkDisplayResult;
    }
}
