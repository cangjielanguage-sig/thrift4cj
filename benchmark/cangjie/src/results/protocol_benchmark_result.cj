package thrift_benchmark_cangjie.results

import std.collection.ArrayList

public class ProtocolBenchmarkResult <: BenchmarkResult {
    public let protocol: String
    public let transport: String

    public init(protocol: String, transport: String, durations: ArrayList<Duration>) {
        super(durations)

        this.protocol = protocol
        this.transport = transport
    }
}
