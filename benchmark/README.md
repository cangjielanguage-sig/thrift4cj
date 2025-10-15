# thrift4cj Benchmarks

## Table of Contents

- [Introduction](#introduction)
  - [Serialization Benchmarks](#serialization-benchmarks)
  - [End-to-end Performance Tests](#end-to-end-performance-tests)
- [What is being tested](#what-is-being-tested)
- [Benchmarks Architecture](#benchmarks-architecture)
  - [BenchmarkProtocolJob](#benchmarkprotocoljob)
  - [Additional Benchmark Jobs](#additional-benchmark-jobs)
  - [Test Extensibility](#test-extensibility)
- [Benchmark Parameters](#benchmark-parameters)
- [Running Benchmarks](#running-benchmarks)
  - [Cangjie Benchmarks](#cangjie-benchmarks)
  - [Java Benchmarks](#java-benchmarks)
- [Benchmark Results](#benchmark-results)
  - [Test Environment x86-64 i7-13700K](#test-environment-x86-64-i7-13700k)
    - [x86-64 Windows Benchmark Results](#x86-64-windows-benchmark-results)
    - [x86-64 Linux Benchmark Results](#x86-64-linux-benchmark-results)
  - [Test Environment MacBook Pro 14](#test-environment-macbook-pro-14)
    - [AArch64 macOS Benchmark Results](#aarch64-macos-benchmark-results)
    - [AArch64 Linux Benchmark Results](#aarch64-linux-benchmark-results)
- [Summary](#summary)
  - [Serialization Benchmarks Results](#serialization-benchmarks-results)
  - [End-to-end Tests Results](#end-to-end-tests-results)
  - [Key Findings](#key-findings)
  - [Optimization Potential](#optimization-potential)

# Introduction

## Serialization Benchmarks

The thrift4cj provides serialization benchmark projects for measuring performance.
The project includes two benchmark suites:

- Primary benchmarks for the Cangjie implementation
- Java comparison benchmarks to evaluate performance against the original library

The benchmark project structure is illustrated in the diagram below.

```
benchmark/
|-- cangjie/                        # Cangjie language implementation
|   |
|   `-- src/                        # Benchmark source code for Cangjie
|       |-- main.cj                 # Application entry point
|       `-- jobs/                   # Various benchmark jobs
|
`-- java/                           # Java implementation (for comparison)
    `-- src/                        # Java benchmark source code
        |-- main/java/org/apache/thrift/benchmark/ # Java implementation of similar tests
            |-- Main.java           # Application entry point
            `-- jobs/               # Various benchmark jobs (Java versions)
```

## End-to-end performance tests

The project also provides end-to-end performance tests via the modified cross tests runner.
To run end-to-end performance tests execute `make cross-perf` from the root of the repository and get the results from the log files in the `test/log` directory.

# What is being tested

Serialization operations (read and write operations) for Binary and Json protocols

# Benchmarks Architecture

## BenchmarkProtocolJob

`BenchmarkProtocolJob` is the main benchmark job that is a parent for all other protocol related jobs.

```cangjie
public abstract class BenchmarkProtocolJob <: BenchmarkJob {
    public init(
        writeProtocol: TProtocol,
        readProtocol: TProtocol,
        numberOfBatches: Int64,
        numberOfRecordsToWrite: Int64,
        numberOfRecordsToRead: Int64) {
...
```

The job has the only constructor that accepts

- writeProtocol: Protocol that is tested for write operations
- readProtocol: Protocol that is tested for read operations
- numberOfBatches: The number of batches to run for one iteration
- numberOfRecordsToWrite: The number of records to write to the protocol
- numberOfRecordsToRead: The number of records to read from the protocol

### Initialization

The job should be properly instantiated before running iterations.

```cangjie
let transport = TPagedByteArrayTransport(Config.pageSize, Config.numberOfPagesToPreAllocate)
let job = BenchmarkProtocolJob(
    TBinaryProtocol(transport),
    TBinaryProtocol(transport),
    Config.numberOfBatches,
    Config.numberOfRecordsToWrite,
    Config.numberOfRecordsToRead)
```

In the above example the benchmark job is created for testing binary protocol with byte array transport.

### Benchmarking

`job.runIteration()` method should be called within benchmarking method.

```cangjie
@Bench
func binaryProtocolWithByteArrayTransport() {
    job.runIteration()
}
```

The `runIteration()` method contains the basic implementation that writes a sequence of records to the protocol (and to the transport) and then reads them back. The iteration is implemnted by several batches. The number of batches and the number of write/read opearations is configured through the `config.cj` file.

```cangjie
public override func runIteration(): Unit {
    for (batchIndex in 0..numberOfBatches) {
        if (Config.printDetails) {
            println("Executing batch ${batchIndex} of ${numberOfBatches}")
        }

        for (recordIndex in 0..numberOfRecordsToWrite) {
            if (Config.printDetails) {
                println("Writing record ${recordIndex} of ${numberOfRecordsToWrite}")
            }

            record.write(writeProtocol)
        }

        for (recordIndex in 0..numberOfRecordsToRead) {
            if (Config.printDetails) {
                println("Reading record ${recordIndex} of ${numberOfRecordsToWrite}")
            }

            Thrift_GeoLocation.read(readProtocol)
        }
    }
}
```

## Additional Benchmark Jobs

The benchmark suite includes additional jobs for both Cangjie and Java implementations, enabling direct performance comparisons between atomic operations such as:
- write string
- write integer values
- bitwise operations
This comparative analysis is essential for evaluating optimization effectiveness across implementations.

## Test Extensibility

### Adding New Benchmarks

#### Create a new job class

Implement your own custom job that is based on `BenchmarkJob` and override `runIteration` method.

```cangjie
public class MyCustomJob <: BenchmarkJob {
    public override func runIteration(): Unit {
        // Your testing logic
    }
}
```

You can also implement your own custom protocol job that is based on `BenchmarkProtocolJob` and override `runIteration` method.

```cangjie
public class MyCustomProtocolJob <: BenchmarkProtocolJob {
    public override func runIteration(): Unit {
        // Your testing logic
    }
}
```

#### Add a new test class

```cangjie
@Test
class MyCustomTest {
    let job = MyCustomJob(...)
    
    @Bench
    func benchmarkMyFeature() {
        job.runIteration()
    }
}
```

#### Register the test in main.cj

```cangjie
let job = MyCustomJob(...)
BenchmarkRunner.run(job, Config.numberOfWarmupIterations, Config.numberOfIterations)
```

## Benchmark Parameters

- **Config.numberOfWarmupIterations**: 3000 - JIT/optimization warmup
- **Config.numberOfIterations**: 6000 - number of measurements for statistics
- Configurable through `BenchmarkRunner.run()` parameters

These parameters allow to fine tune the number of comparison iterations for each benchmark job.

# Running Benchmarks

## Cangjie Benchmarks

Change to the Cangjie benchmarks directory
```
$ cd benchmark/cangjie
```
Generate `.cj` file with the thrift compiler
```
../../compiler/cpp/thrift --gen cangjie --out ./src/benchmark.thrift
```

Run the `cjpm run` command
```
$ cjpm run
```

The expected output should look like this:
```
====================
BinaryProtocol with PagedByteArrayTransport
    # of Iterations: 6000
         Total time: 439 ms
                   : 439054 us
    First iteration: 0 ms
                   : 480 us
  Average iteration: 0.073167 ms
                   : 73.175667 us
====================
BinaryProtocol with ByteArrayTransport
    # of Iterations: 6000
         Total time: 523 ms
                   : 523348 us
    First iteration: 0 ms
                   : 145 us
  Average iteration: 0.087167 ms
                   : 87.224667 us
====================
JsonProtocol with PagedByteArrayTransport
    # of Iterations: 6000
         Total time: 3896 ms
                   : 3896027 us
    First iteration: 0 ms
                   : 715 us
  Average iteration: 0.649333 ms
                   : 649.337833 us
====================
JsonProtocol with ByteArrayTransport
    # of Iterations: 6000
         Total time: 4970 ms
                   : 4970192 us
    First iteration: 1 ms
                   : 1582 us
  Average iteration: 0.828333 ms
                   : 828.365333 us
====================
Byte Write to Binary Protocol
    # of Iterations: 2000
         Total time: 3 ms
                   : 3251 us
    First iteration: 0 ms
                   : 9 us
  Average iteration: 0.001500 ms
                   : 1.625500 us
====================
Write to Compact Protocol (full)
    # of Iterations: 5000
         Total time: 5 ms
                   : 5407 us
    First iteration: 0 ms
                   : 20 us
  Average iteration: 0.001000 ms
                   : 1.081400 us
====================
Write to Compact Protocol: writeStruct
    # of Iterations: 5000
         Total time: 0 ms
                   : 269 us
    First iteration: 0 ms
                   : 8 us
  Average iteration: 0.000000 ms
                   : 0.053800 us
====================
Write to Compact Protocol: writeInt64
    # of Iterations: 5000
         Total time: 0 ms
                   : 595 us
    First iteration: 0 ms
                   : 9 us
  Average iteration: 0.000000 ms
                   : 0.119000 us
====================
Write to Compact Protocol: writeString
    # of Iterations: 5000
         Total time: 2 ms
                   : 2562 us
    First iteration: 0 ms
                   : 11 us
  Average iteration: 0.000400 ms
                   : 0.512400 us
====================
Write to Compact Protocol (4): Int64 conversion (light)
    # of Iterations: 5000
         Total time: 0 ms
                   : 12 us
    First iteration: 0 ms
                   : 2 us
  Average iteration: 0.000000 ms
                   : 0.002400 us
====================
Write to Compact Protocol (5): Int64 conversion (full)
    # of Iterations: 5000
         Total time: 0 ms
                   : 423 us
    First iteration: 0 ms
                   : 0 us
  Average iteration: 0.000000 ms
                   : 0.084600 us
====================
Write to Compact Protocol (6): fill Array
    # of Iterations: 5000
         Total time: 0 ms
                   : 709 us
    First iteration: 0 ms
                   : 1 us
  Average iteration: 0.000000 ms
                   : 0.141800 us
====================
Write to Compact Protocol (7): fill ArrayList
    # of Iterations: 5000
         Total time: 1 ms
                   : 1392 us
    First iteration: 0 ms
                   : 2 us
  Average iteration: 0.000200 ms
                   : 0.278400 us
====================
Write to Compact Protocol (8): i64ToZigZag
    # of Iterations: 5000
         Total time: 0 ms
                   : 10 us
    First iteration: 0 ms
                   : 3 us
  Average iteration: 0.000000 ms
                   : 0.002000 us

cjpm run finished
```

Run the `cjpm bench` command

```
$ cjpm bench
```
The expected output should look like this:
```
...
...
--------------------------------------------------------------------------------------------------
TP: thrift_benchmark_cangjie.jobs, time elapsed: 12958187308 ns, RESULT:
    TCS: BinaryProtocolByteWriteBenchmarkTest, time elapsed: 3802942433 ns, RESULT:
    | Case              |   Median |       Err |   Err% |     Mean |
    |:------------------|---------:|----------:|-------:|---------:|
    | benchmarkValidate | 9.254 us | ±0.425 us |  ±4.6% | 9.793 us |
    TCS: BinaryProtocolBenchmarkTest, time elapsed: 6054321604 ns, RESULT:
    | Case                                      |   Median |       Err |   Err% |     Mean |
    |:------------------------------------------|---------:|----------:|-------:|---------:|
    | binaryProtocolWithByteArrayTransport      | 403.9 us | ±25.41 us |  ±6.3% | 417.3 us |
    | binaryProtocolWithPagedByteArrayTransport | 302.7 us | ±10.68 us |  ±3.5% | 312.4 us |
    TCS: CompactProtocolBenchmarkTest, time elapsed: 319832679 ns, RESULT:
    | Case              |   Median |       Err |   Err% |     Mean |
    |:------------------|---------:|----------:|-------:|---------:|
    | benchmarkValidate | 1.260 us | ±1.032 us | ±81.9% | 4.114 us |
    TCS: JsonProtocolBenchmarkTest, time elapsed: 2780716218 ns, RESULT:
    | Case                                      |   Median |       Err |   Err% |     Mean |
    |:------------------------------------------|---------:|----------:|-------:|---------:|
    | binaryProtocolWithByteArrayTransport      | 3.678 ms | ±0.282 ms |  ±7.7% | 3.650 ms |
    | binaryProtocolWithPagedByteArrayTransport | 2.791 ms | ±0.214 ms |  ±7.7% | 2.902 ms |
Summary: TOTAL: 6
    PASSED: 6, SKIPPED: 0, ERROR: 0
    FAILED: 0
--------------------------------------------------------------------------------------------------
Project tests finished, time elapsed: 12963824695 ns, RESULT:
TP: thrift_benchmark_cangjie.*, time elapsed: 12963717154 ns, RESULT:
    PASSED:
    TP: thrift_benchmark_cangjie.jobs, time elapsed: 12958187308 ns
Summary: TOTAL: 6
    PASSED: 6, SKIPPED: 0, ERROR: 0
    FAILED: 0
--------------------------------------------------------------------------------------------------
cjpm bench success
```

The last row in the table is the average duration of the iteration.

## Java Benchmarks

Change to the Java benchmarks directory
```
$ cd benchmark/java
```

Run the `gradlew clean run` command
```
$ ./gradlew clean run
```

The expected output should look like this:
```
...
> Task :run
====================
==================== Read/Write Protocol tests:
====================
Write/Read to JSON Protocol
    # of Iterations: 100
         Total time: 11 ms
                   : 11208 us
    First iteration: 3 ms
                   : 3071 us
  Average iteration: 0.110000 ms
                   : 112.083640 us
====================
Write/Read to Binary Protocol
    # of Iterations: 100
         Total time: 1 ms
                   : 1055 us
    First iteration: 2 ms
                   : 2611 us
  Average iteration: 0.010000 ms
                   : 10.551630 us
====================
Write/Read to Compact Protocol
    # of Iterations: 100
         Total time: 1 ms
                   : 1770 us
    First iteration: 0 ms
                   : 154 us
  Average iteration: 0.010000 ms
                   : 17.695570 us

====================
==================== Micro-operations tests: 
====================
Byte Write to Binary Protocol
    # of Iterations: 2000
         Total time: 0 ms
                   : 323 us
    First iteration: 0 ms
                   : 4 us
  Average iteration: 0.000000 ms
                   : 0.161274 us
====================
Write to Compact Protocol (1): writeStruct
    # of Iterations: 2000
         Total time: 0 ms
                   : 200 us
    First iteration: 0 ms
                   : 8 us
  Average iteration: 0.000000 ms
                   : 0.099868 us
====================
Write to Compact Protocol (2): writeInt64
    # of Iterations: 2000
         Total time: 0 ms
                   : 379 us
    First iteration: 0 ms
                   : 8 us
  Average iteration: 0.000000 ms
                   : 0.189704 us
====================
Write to Compact Protocol (3): writeString
    # of Iterations: 2000
         Total time: 0 ms
                   : 228 us
    First iteration: 0 ms
                   : 12 us
  Average iteration: 0.000000 ms
                   : 0.114076 us
====================
Write to Compact Protocol (4): Int64 conversion (light)
    # of Iterations: 2000
         Total time: 0 ms
                   : 139 us
    First iteration: 0 ms
                   : 3 us
  Average iteration: 0.000000 ms
                   : 0.069660 us
====================
Write to Compact Protocol (5): Int64 conversion (full)
    # of Iterations: 2000
         Total time: 0 ms
                   : 105 us
    First iteration: 0 ms
                   : 1 us
  Average iteration: 0.000000 ms
                   : 0.052301 us
====================
Write to Compact Protocol (6): fill Array
    # of Iterations: 2000
         Total time: 0 ms
                   : 164 us
    First iteration: 0 ms
                   : 1 us
  Average iteration: 0.000000 ms
                   : 0.082204 us
====================
Write to Compact Protocol (7): fill ArrayList
    # of Iterations: 2000
         Total time: 0 ms
                   : 323 us
    First iteration: 0 ms
                   : 20 us
  Average iteration: 0.000000 ms
                   : 0.161391 us
====================
Write to Compact Protocol (8): longToZigzag
    # of Iterations: 2000
         Total time: 0 ms
                   : 175 us
    First iteration: 0 ms
                   : 1 us
  Average iteration: 0.000000 ms
                   : 0.087285 us
```

The last line is the average duration of the schema validation operation.

# Benchmark Results

As of Octomer 2025, the Cangjie SDK contains several serious issues affecting overall benchmark results.

- The `-O2` compiler option causes the `cjpm test` command to crash. See the issue for details:
  - [Cangjie: cjpm test crashes with "-O2" parameter - terminate called after throwing an instance of...](https://gitcode.com/Cangjie-TPC/thrift4cj/issues/83)
  - This issue prevents the library from being tested with the maximum optimization level available in Cangjie. Therefore, all results below use the `-O1` compiler option.
- Poor performance of iterators in general and for-loops in particular. See the issue for details:
  - [Critical Performance Issue: Optimize For-Loop Performance by Adding Empty Collection Checks and Improving Iterator Generics Overhead](https://gitcode.com/Cangjie/cangjie_compiler/issues/5)
- Critical dependency on the performance of the Cangjie libraries.
  - These gaps directly impact overall Cangjie libraries performance, as the project heavily relies on Cangjie library components.
  - Even with iterator optimizations, the standard and STDX libraries require major revisions.

Disclaimer: The tests were conducted **with the `-O1` compiler optimization level**, which does not allow for a fully accurate comparison with Java's heavily optimized runtime performance.
**The current results are preliminary and require re-evaluation once the aforementioned issues are resolved and new optimized library versions are released.**

## Test Environment x86-64 i7-13700K

- CPU: 13th Gen Intel(R) Core(TM) i7-13700K 3.40 GHz
- Motherboard: MSI PRO Z790-A MAX WIFI
    - BIOS: 2024-08-13 7E07vM5
        - Limit CPUID Maximum: Disabled
        - Intel Virtualization Tech: Enabled
        - Intel VT-D Tech: Enabled
        - Hardware Prefetcher: Enabled
        - CPU AES Instructions: Enabled
        - Intel Dynamic Tuning Technology: Disabled
        - Total Memory Encryption: Disabled
- RAM: 64.0 GB
- SSD: Samsung 840 Pro 1 TB

### x86-64 Windows Benchmark Results

- Windows 10 Pro
- Version: 22H2
- Build 19045.3803

#### Cangjie x86-64 Windows Benchmark Results

| Benchmark | Median | Err (Err%) | Mean |
|:----------|-------:|:-----------|-----:|
| Binary Protocol | 259.1 us | ±40.74 us (±15.7%) | 275.6 us |
| JSON Protocol | 2.356 ms | ±0.132 ms (±5.6%) | 2.416 ms |

#### Cangjie vs Java x86-64 Windows Benchmark Results

| Benchmark | Metric | Cangjie | Java | Ratio (Cangjie/Java) |
|:----------|:-------|--------:|-----:|------------:|
| Binary Protocol | Average iteration | 275.6 us | 465.62 us | 0.59× |
| JSON Protocol | Average iteration | 2.416 ms | 509.2 us | 4.75× |

#### Cangjie vs Java x86-64 Windows End-To-End Performance Tests Results

End-To-End Performance Tests are based on the cross tests. The original Thrift cross tests do not work on Windows 

### x86-64 Linux Benchmark Results

- Ubuntu 18.04.6 LTS (bionic)
- Linux kernel version: 5.4.0-84-generic

#### Cangjie x86-64 Linux Benchmark Results

| Benchmark | Median | Err (Err%) | Mean |
|:----------|-------:|:-----------|-----:|
| Binary Protocol | 142.3 us | ±3.268 us (±2.3%) | 136.2 us |
| JSON Protocol | 1.252 ms | ±0.0102 ms (±0.8%) | 1.258 ms |

#### Cangjie vs Java x86-64 Linux Benchmark Results

| Benchmark | Metric | Cangjie | Java | Ratio (Cangjie/Java) |
|:----------|:-------|--------:|-----:|---------------------:|
| Binary Protocol | Average iteration | 136.2 us | 10.52 us | 12.95× |
| JSON Protocol | Average iteration | 1.258 ms | 24.99 us | 50.34× |


#### Cangjie vs Java x86-64 Linux End-To-End Performance Tests Results

| Protocol | Cangjie | Java | Ratio (Cangjie/Java) |
|:---------|--------:|-----:|---------------------:|
| Binary Protocol | 874 us | 1459 us | 0.60× |
| JSON Protocol | 2312 us | 1583 us | 1.46× |

## Test Environment MacBook Pro 14

- MacBook Pro 14"
- CPU: M4 Pro 10P + 4E cores
- RAM: 48 GB
- SSD: 1 TB

### AArch64 macOS Benchmark Results

- macOS Sequoia 15.6

#### Cangjie AArch64 macOS Benchmark Results

| Benchmark | Median | Err (Err%) | Mean |
|:----------|-------:|:-----------|-----:|
| Binary Protocol | 145.2 us | ±5.031 us (±3.5%) | 151.9 us |
| JSON Protocol | 1.412 ms | ±0.0290 ms (±2.1%) | 1.428 ms |

#### Cangjie vs Java AArch64 macOS Benchmark Results

| Benchmark | Metric | Cangjie | Java | Ratio (Cangjie/Java) |
|:----------|:-------|--------:|-----:|---------------------:|
| Binary Protocol | Average iteration | 151.9 us | 10,74 us | 14.14× |
| JSON Protocol | Average iteration | 1.428 ms | 77,58 us | 18.41× |

#### Cangjie vs Java AArch64 macOS End-To-End Performance Tests Results

| Protocol | Cangjie | Java | Ratio (Cangjie/Java) |
|:---------|--------:|-----:|---------------------:|
| Binary Protocol | 1129 us | 2435 us | 0.46× |
| JSON Protocol | 2391 us | 2601 us | 0.92× |

### AArch64 Linux Benchmark Results

- Ubuntu 18.04

#### Cangjie AArch64 Linux Benchmark Results

| Benchmark | Median | Err (Err%) | Mean |
|:----------|-------:|:-----------|-----:|
| Binary Protocol | 295.3 us | ±5.798 us (±2.0%) | 287.2 us |
| JSON Protocol | 2.642 ms | ±0.0572 ms (±2.2%) | 2.655 ms |

#### Cangjie vs Java AArch64 Linux Benchmark Results

| Benchmark | Metric | Cangjie | Java | Ratio (Cangjie/Java) |
|:----------|:-------|--------:|-----:|---------------------:|
| Binary Protocol | Average iteration | 287 us | 9.46 us | 30.34× |
| JSON Protocol | Average iteration | 2.655 ms | 86.61 us | 30.66× |

#### Cangjie vs Java AArch64 Linux End-To-End Performance Tests Results

| Protocol | Cangjie | Java | Ratio (Cangjie/Java) |
|:---------|:--------|-----:|---------------------:|
| Binary Protocol | 2447 us | 2066 us | 1.18× |
| JSON Protocol | 3958 us | 2221 us | 1.78× |

## Summary

### Serialization Benchmarks Results

Performance comparison for serialization benchmarks (Cangjie/Java ratio):

| Platform | Binary Protocol | JSON Protocol |
|:---------|----------------:|--------------:|
| **x86-64 Windows** | **0.59×** (Cangjie faster) | 4.75× (Java faster) |
| **x86-64 Linux** | 12.95× (Java faster) | 50.34× (Java faster) |
| **AArch64 macOS** | 14.14× (Java faster) | 18.41× (Java faster) |
| **AArch64 Linux** | 30.34× (Java faster) | 30.66× (Java faster) |

**Key Findings:**
- Windows x86-64 shows Cangjie faster for Binary Protocol (0.59×)
- AArch64 platforms show moderate performance gaps (14-30×)
- Linux x86-64 shows the worst performance for both protocols (12.95× and 50.34×)

### End-to-end Tests Results

Performance comparison for end-to-end tests (Cangjie/Java ratio):

| Platform | Binary Protocol | JSON Protocol |
|:---------|----------------:|--------------:|
| **x86-64 Windows** | N/A (cross tests not supported) | N/A (cross tests not supported) |
| **x86-64 Linux** | **0.60×** (Cangjie faster) | 1.46× (Java faster) |
| **AArch64 macOS** | **0.46×** (Cangjie faster) | **0.92×** (Cangjie faster) |
| **AArch64 Linux** | 1.18× (Java faster) | 1.78× (Java faster) |

**Key Findings:**
- **Cangjie shows excellent performance in end-to-end scenarios**
- x86-64 Linux: Cangjie is 1.67× faster for Binary Protocol
- AArch64 macOS: Cangjie is faster for both protocols (2.17× for Binary, 1.09× for JSON)
- AArch64 Linux shows moderate performance gaps where Java is faster

### Key Findings

- **Serialization Benchmarks vs End-to-End Tests**: Cangjie performs significantly better in end-to-end scenarios compared to isolated serialization benchmarks
- **Platform Performance**: 
   - AArch64 macOS shows the best results for Cangjie in end-to-end tests
   - Windows x86-64 shows competitive performance for Binary Protocol serialization
- End-to-end tests show much better results (0.46-1.78×), indicating that Cangjie sockets implementation is more optimal than Java's one.

#### Critical Performance Issues

- **-O1 compiler optimization** limitation prevents optimal performance comparison
- Iterator and for-loop performance issues significantly affect overall trift4cj performance
  - Serialization benchmarks show 12-50× performance gaps on most platforms


### Optimization Potential

Performance improvements are expected after resolving the following issues:

- Fix iterator and for-loop performance issues in the Cangjie compiler
  - [Critical Performance Issue: Optimize For-Loop Performance](https://gitcode.com/Cangjie/cangjie_compiler/issues/5)
- Fix cjpm test crashes with "-O2" parameter to enable full optimization
  - [Cangjie: cjpm test crashes with "-O2" parameter](https://gitcode.com/Cangjie-TPC/thrift4cj/issues/83)
- Release new optimized versions of the Cangjie standard library and STDX library

End-to-end test results demonstrate that Cangjie can achieve competitive or event better performance compared to Java when the aforementioned compiler issues are resolved.
