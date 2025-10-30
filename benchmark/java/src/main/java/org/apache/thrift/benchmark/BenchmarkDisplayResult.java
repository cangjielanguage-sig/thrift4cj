package org.apache.thrift.benchmark;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.annotation.JsonPropertyOrder;
import org.apache.thrift.benchmark.jobs.Config;

@JsonPropertyOrder({
        "Test Name", "Protocol", "Transport", "Platform", "Language",
        "Number of iterations",
        "Total time, ms", "Total time, us",
        "First iteration time, ms", "First iteration time, us",
        "Average iteration time, ms", "Average iteration time, us"
})
public class BenchmarkDisplayResult {

    @JsonProperty("Test Name")
    final String testName;

    @JsonProperty("Protocol")
    final String protocol;

    @JsonProperty("Transport")
    final String transport;

    @JsonProperty("Platform")
    final String platformName;

    @JsonProperty("Language")
    final String language = "Java";

    @JsonProperty("Number of iterations")
    final long numberOfIterations;

    @JsonProperty("Total time, ms")
    final double totalTimeMs;

    @JsonProperty("Total time, us")
    final double totalTimeUs;

    @JsonProperty("First iteration time, ms")
    final double firstIterTimeMs;

    @JsonProperty("First iteration time, us")
    final double firstIterTimeUs;

    @JsonProperty("Average iteration time, ms")
    final double avgIterTimeMs;

    @JsonProperty("Average iteration time, us")
    final double avgIterTimeUs;

    public BenchmarkDisplayResult(String testName, String protocol, String transport, BenchmarkResult benchmarkResult, Config config) {
        this.testName = testName;
        this.protocol = protocol;
        this.transport = transport;

        this.numberOfIterations = benchmarkResult.numberOfIterations;

        totalTimeMs = (double) benchmarkResult.benchmarkDuration.toMillis();
        totalTimeUs = (double) benchmarkResult.benchmarkDuration.toNanos() / 1000.0d;

        firstIterTimeMs = (double) benchmarkResult.firstIterationDuration.toMillis();
        firstIterTimeUs = (double) benchmarkResult.firstIterationDuration.toNanos() / 1000.0d;

        final double numberOfIterationsAsDouble = benchmarkResult.numberOfIterations;
        avgIterTimeMs = totalTimeMs / numberOfIterationsAsDouble;
        avgIterTimeUs = totalTimeUs / numberOfIterationsAsDouble;

        this.platformName = config.platformName();
    }
}
