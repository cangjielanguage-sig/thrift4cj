package org.apache.thrift.benchmark;

import java.util.ArrayList;
import java.util.Date;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.annotation.JsonPropertyOrder;

@JsonPropertyOrder({ "Creation time", "Benchmark results" })
public class AllBenchmarksResultsJsonModel {

    @JsonProperty("Creation time")
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd'T'HH:mm:ss.SSSX", timezone = "UTC")
    public final Date creationDate = new Date();

    @JsonProperty("Benchmark results")
    public final ArrayList<BenchmarkDisplayResult> benchmarkResults = new ArrayList<>();
}
