package thrift_benchmark_cangjie.jobs

public interface BenchmarkJob {
    /**
     * Returns the human understandable naming of what if actually measured,
     * like: "WriteInt64", "Filling ArrayList", "Convert Int64 to String", etc.
     */
    func getBenchmarkName(): String

    func getProtocolName(): String {
        ""
    }

    func getTransportName(): String {
        ""
    }

    /**
     * Executes single iteration of the benchmark test.
     * Test initialization is currently suggested to be implemented
     * in the init() constructor of the class that implement this interface.
     */
    func runIteration(): Unit
}
