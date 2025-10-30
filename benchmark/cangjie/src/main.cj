package thrift_benchmark_cangjie

import std.runtime.gc
import thrift_benchmark_cangjie.jobs.*

// Benchmarks can be executed in two different ways:
//
// 1.1 "cjpm run" without arguments (then the field "platform" in the JSON report will be "unknown_platform" value)
//    - Executes the "main" function and prints total execution time and average iteration time.
// 1.2 cjpm run --run-args="--platform _some_platform_name_", where _some_platform_name_ is "Linux_x64" or "Darwing" or "Win_x64" or "Linux_ARM"
//
// 2. cjpm bench
//    - Executes tests from this project and prints a detailed table with:
//      - Median latency
//      - Confidence interval
//      - Coefficient of variation of the median
//      - Mean latency
//

main(args: Array<String>): Unit {
    let config = Config.createInstance(args)
    let consolePrinter = BenchmarkDisplayResultConsolePrinter()
    let jsonSaver = BenchmarkDisplayResultJsonFileOutput("../_benchmark_reports", config)

    let protocolTypesForTest = [ProtocolType.BINARY_PROTOCOL, ProtocolType.COMPACT_PROTOCOL, ProtocolType.JSON_PROTOCOL]
    let transportTypesForTest = [TransportType.PAGED_BYTE_ARRAY_TRANSPORT, TransportType.BYTE_ARRAY_TRANSPORT,
        TransportType.NULL_TRANSPORT]

    // Write/Read benchmarking for all protocol + all transports
    for (protocolType in protocolTypesForTest) {
        for (transportType in transportTypesForTest) {
            let transport = createTransport(transportType, config)
            jsonSaver.handle(
                consolePrinter.handle(
                    runBenchmarkJob(
                        ProtocolWriteReadBenchmarkJob(createProtocol(protocolType, transport),
                            createProtocol(protocolType, transport), config), config)))
        }
    }
    gc()

    // Single byte write for all protocol + all transports
    for (protocolType in protocolTypesForTest) {
        for (transportType in transportTypesForTest) {
            let transport = createTransport(transportType, config)
            jsonSaver.handle(
                consolePrinter.handle(
                    runBenchmarkJob(ProtocolWriteByteBenchmarkJob(createProtocol(protocolType, transport), config),
                        config)))
        }
    }
    gc()

    // Empty structure write for all protocol + all transports
    for (protocolType in protocolTypesForTest) {
        for (transportType in transportTypesForTest) {
            let transport = createTransport(transportType, config)
            jsonSaver.handle(
                consolePrinter.handle(
                    runBenchmarkJob(ProtocolWriteEmptyStructBenchmarkJob(createProtocol(protocolType, transport), config),
                        config)))
        }
    }
    gc()

    // Int64 value write for all protocol + all transports
    for (protocolType in protocolTypesForTest) {
        for (transportType in transportTypesForTest) {
            let transport = createTransport(transportType, config)
            jsonSaver.handle(
                consolePrinter.handle(
                    runBenchmarkJob(ProtocolWriteInt64BenchmarkJob(createProtocol(protocolType, transport), config),
                        config)))
        }
    }
    gc()

    // String value write for all protocol + all transports
    for (protocolType in protocolTypesForTest) {
        for (transportType in transportTypesForTest) {
            let transport = createTransport(transportType, config)
            jsonSaver.handle(
                consolePrinter.handle(
                    runBenchmarkJob(ProtocolWriteStringBenchmarkJob(createProtocol(protocolType, transport), config),
                        config)))
        }
    }
    gc()

    // Some arbitary micro-benchmarks

    jsonSaver.handle(consolePrinter.handle(runBenchmarkJob(CompactProtocolInt64ToZigZagBenchmarkJob(config), config)))

    jsonSaver.handle(consolePrinter.handle(runBenchmarkJob(EncodeInt64ToCompactFormBenchmarkJob(), config)))

    jsonSaver.handle(consolePrinter.handle(runBenchmarkJob(EncodeInt64ToCompactFormInArrayBenchmarkJob(), config)))

    jsonSaver.handle(consolePrinter.handle(runBenchmarkJob(FillArrayBenchmarkJob(config), config)))

    jsonSaver.handle(consolePrinter.handle(runBenchmarkJob(FillArrayListBenchmarkJob(config), config)))

    jsonSaver.saveToFile()
}
