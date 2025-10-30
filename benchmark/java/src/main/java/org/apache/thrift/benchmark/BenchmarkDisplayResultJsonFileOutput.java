package org.apache.thrift.benchmark;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import org.apache.thrift.benchmark.jobs.Config;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class BenchmarkDisplayResultJsonFileOutput implements BenchmarkDisplayResultHandler {

    private static final String PLATFORM_ARCH_TOKEN = "%%PLATFORM_ARCH%%";
    private static final String REPORT_FILENAME_TEMPLATE = "Thrift4cj-java-benchmark-" + PLATFORM_ARCH_TOKEN + ".json";

    AllBenchmarksResultsJsonModel model = new AllBenchmarksResultsJsonModel();
    private Path jsonReportFilePath;

    public BenchmarkDisplayResultJsonFileOutput(String parentDirName, Config config) {
        Path parentDirPath = Path.of(parentDirName).normalize();
        File parentDirFile = parentDirPath.toFile();
        if (!parentDirFile.exists()) {
            parentDirFile.mkdir();
        }
        jsonReportFilePath = Path.of(parentDirPath.toString(),
                REPORT_FILENAME_TEMPLATE.replace(PLATFORM_ARCH_TOKEN, config.coarsePlaftformName()));
    }

    public BenchmarkDisplayResult handle(BenchmarkDisplayResult benchmarkDisplayResult) {
        model.benchmarkResults.add(benchmarkDisplayResult);
        return benchmarkDisplayResult;
    }

    public void saveToFile() {
        ObjectMapper mapper = new ObjectMapper().enable(SerializationFeature.INDENT_OUTPUT);
        File outputFile = jsonReportFilePath.toFile();
        if (outputFile.exists()) {
            outputFile.delete();
        }
        try {
            Files.writeString(jsonReportFilePath, mapper.writeValueAsString(model));
        } catch (JsonProcessingException e) {
            throw new RuntimeException(e);
        } catch (IOException ioe) {
            throw new RuntimeException(ioe);
        }
        model.benchmarkResults.clear();
    }
}
