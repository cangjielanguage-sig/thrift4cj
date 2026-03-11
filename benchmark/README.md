# thrift4cj Benchmarks

## Table of Contents

- [Introduction](#introduction)
- [Running End-to-end Performance Tests](#running-end-to-end-performance-tests)
- [Benchmark Results](#benchmark-results)
  - [Known Issues (as of October 2025)](#known-issues-as-of-october-2025)
  - [Optimizations Applied (since October 2025)](#optimizations-applied-since-october-2025)
  - [Test Environment x86-64 i7-13700K](#test-environment-x86-64-i7-13700k)
    - [x86-64 Windows Benchmark Results](#x86-64-windows-benchmark-results)
    - [x86-64 Linux Benchmark Results](#x86-64-linux-benchmark-results)
  - [Test Environment MacBook Pro 14](#test-environment-macbook-pro-14)
    - [AArch64 macOS Benchmark Results](#aarch64-macos-benchmark-results)
    - [AArch64 Linux Benchmark Results](#aarch64-linux-benchmark-results)
- [Summary](#summary)
  - [Performance Summary](#performance-summary)
  - [Key Findings](#key-findings)
  - [Remaining Performance Issues](#remaining-performance-issues)
  - [Optimization Potential](#optimization-potential)

# Introduction

The thrift4cj project provides end-to-end performance tests for comparing the Cangjie and Java Thrift implementations.

The tests are based on the modified cross tests runner that exercises the full RPC pipeline — client request, network transport, server processing, serialization/deserialization, and response — for Binary, Compact, and JSON protocols.

# Running End-to-end Performance Tests

To run end-to-end performance tests execute `make cross-perf` from the root of the repository and get the results from the log files in the `test/log` directory.
End-to-end performance tests are not available on Windows. The underlying Thrift cross tests framework is designed for Linux and macOS only.

# Benchmark Results

## Known Issues (as of October 2025)

As of October 2025, the Cangjie SDK contains several issues affecting overall benchmark results:

- Poor performance of iterators in general and for-loops in particular. See the issue for details:
  - [Critical Performance Issue: Optimize For-Loop Performance by Adding Empty Collection Checks and Improving Iterator Generics Overhead](https://gitcode.com/Cangjie/cangjie_compiler/issues/5)
- Critical dependency on the performance of the Cangjie libraries.
  - These gaps directly impact overall Cangjie libraries performance, as the project heavily relies on Cangjie library components.

## Optimizations Applied (since October 2025)

The following optimizations have been implemented to improve thrift4cj performance:

1. **Enabled `-O2` compiler optimization** — after the `-O2` crash issue was resolved, switched all modules to the `-O2` optimization level.
2. **Improved transport read operations** — redesigned the read path across all transports (`TBinaryProtocol`, `TCompactProtocol`, `TByteArrayTransport`, `TFastFramedTransport`, `TFramedTransport`, etc.) to reduce overhead on data reads. Replaced inefficient byte-by-byte reads with bulk operations and reduced unnecessary intermediate allocations.
3. **Minimized Int64/Int32 casts** — eliminated redundant integer type conversions (`Int64 → Int32` and vice versa) across protocols and transports, reducing unnecessary widening/narrowing overhead in hot paths.
4. **JSON protocol optimization** — improved the JSON protocol serialization/deserialization performance by optimizing string handling and reducing intermediate allocations.
5. **JSON protocol buffer caching** — introduced buffer caching in the JSON protocol to avoid repeated allocations during read/write cycles.
6. **Max parallel requests in the simple server** — added configurable parallelism to `TSimpleServer`, enabling concurrent request processing for end-to-end tests.
7. **Paged byte array transport** — implemented a custom `TPagedByteArrayTransport` with pre-allocated page-based memory management, reducing allocation pressure during high-throughput serialization.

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

### x86-64 Linux Benchmark Results

- Ubuntu 18.04.6 LTS (bionic)
- Linux kernel version: 5.4.0-84-generic

#### Cangjie vs Java x86-64 Linux End-To-End Performance Tests Results

| Protocol | Language | Median (us) | Err (us) | Err%    | Mean (us) |
|:---------|:---------|------------:|---------:|--------:|----------:|
| Binary   | Cangjie  |         547 |   ±0.95  |  ±0.17% |       569 |
|          | Java     |         707 |   ±3.89  |  ±0.51% |       758 |
| Compact  | Cangjie  |         584 |   ±0.98  |  ±0.16% |       605 |
|          | Java     |         702 |   ±3.87  |  ±0.51% |       756 |
| Json     | Cangjie  |         881 |   ±1.17  |  ±0.13% |       918 |
|          | Java     |         858 |   ±4.51  |  ±0.49% |       926 |

| Protocol | Metric | Cangjie (us) | Java (us) | Ratio (Cangjie/Java) |
|:---------|:-------|-------------:|----------:|---------------------:|
| Binary   | Mean   |          569 |       758 |                 0.75 |
| Compact  | Mean   |          605 |       756 |                 0.80 |
| Json     | Mean   |          918 |       926 |                 0.99 |

## Test Environment MacBook Pro 14

- MacBook Pro 14"
- CPU: M4 Pro 10P + 4E cores
- RAM: 48 GB
- SSD: 1 TB

### AArch64 macOS Benchmark Results

- macOS Sequoia 15.6

#### Cangjie vs Java AArch64 macOS End-To-End Performance Tests Results

| Protocol | Language | Median (us) | Err (us) | Err%    | Mean (us) |
|:---------|:---------|------------:|---------:|--------:|----------:|
| Binary   | Cangjie  |         973 |   ±1.96  |  ±0.19% |      1028 |
|          | Java     |        1862 |   ±5.67  |  ±0.28% |      1993 |
| Compact  | Cangjie  |        1038 |   ±1.66  |  ±0.15% |      1079 |
|          | Java     |        2018 |   ±6.76  |  ±0.31% |      2179 |
| Json     | Cangjie  |        1293 |   ±2.22  |  ±0.16% |      1349 |
|          | Java     |        2065 |   ±6.77  |  ±0.30% |      2261 |

| Protocol | Metric | Cangjie (us) | Java (us) | Ratio (Cangjie/Java) |
|:---------|:-------|-------------:|----------:|---------------------:|
| Binary   | Mean   |         1028 |      1993 |                 0.52 |
| Compact  | Mean   |         1079 |      2179 |                 0.50 |
| Json     | Mean   |         1349 |      2261 |                 0.60 |

### AArch64 Linux Benchmark Results

- Ubuntu 18.04

#### Cangjie vs Java AArch64 Linux End-To-End Performance Tests Results

| Protocol | Language | Median (us) | Err (us) | Err%    | Mean (us) |
|:---------|:---------|------------:|---------:|--------:|----------:|
| Binary   | Cangjie  |        1624 |   ±5.17  |  ±0.31% |      1693 |
|          | Java     |        2186 |   ±4.03  |  ±0.17% |      2364 |
| Compact  | Cangjie  |        1628 |   ±5.28  |  ±0.31% |      1704 |
|          | Java     |        2257 |   ±4.13  |  ±0.17% |      2442 |
| Json     | Cangjie  |        1722 |   ±5.51  |  ±0.30% |      1809 |
|          | Java     |        2811 |   ±4.21  |  ±0.15% |      2883 |

| Protocol | Metric | Cangjie (us) | Java (us) | Ratio (Cangjie/Java) |
|:---------|:-------|-------------:|----------:|---------------------:|
| Binary   | Mean   |         1693 |      2364 |                 0.72 |
| Compact  | Mean   |         1704 |      2442 |                 0.70 |
| Json     | Mean   |         1809 |      2883 |                 0.63 |

## Summary

### Performance Summary

| Architecture      | Protocol | Ratio (Cangjie/Java) |
|:------------------|:---------|---------------------:|
| **x86-64 Linux**  | Binary   |                 0.75 |
|                   | Compact  |                 0.80 |
|                   | Json     |                 0.99 |
| **AArch64 macOS** | Binary   |                 0.52 |
|                   | Compact  |                 0.50 |
|                   | Json     |                 0.60 |
| **AArch64 Linux** | Binary   |                 0.72 |
|                   | Compact  |                 0.70 |
|                   | Json     |                 0.63 |

### Key Findings

- **Cangjie outperforms Java** on end-to-end Thrift RPC benchmarks across all tested platforms and all three protocols (Binary, Compact, JSON).
- **AArch64 macOS** shows the best results — Cangjie is **1.7×–2× faster** than Java (ratio 0.50–0.60×).
- **AArch64 Linux** — Cangjie is **1.4×–1.6× faster** than Java (ratio 0.63–0.72×).
- **x86-64 Linux** — Cangjie is **at parity or faster** than Java (ratio 0.75–0.99×), with Binary and Compact protocols clearly ahead, and JSON protocol at near-parity.
- Binary and Compact protocols consistently show the largest advantage for Cangjie, while JSON protocol shows a smaller but still positive gap — likely due to heavier string processing where Cangjie standard library overhead is more visible.

### Remaining Issues and Optimization Potential

- **String operations** — string operations are 3×–5× slower compared to Java.
  - [Cangjie: Poor performance for string operations (vs Java)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/94)
- **Array and list allocations** — array allocations are 4×–5× slower compared to Java.
  - [Cangjie: Slow array (and list) allocations (vs Java)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/95)
- **Iterator and for-loop overhead** — partially mitigated by early-exit checks and manual loop rewrites, but the fundamental compiler issue remains open. Optimized versions of the standard library and STDX library are also needed.
  - [Cangjie: iterators and for-loop performance issues](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/77)
  - [Critical Performance Issue: Optimize For-Loop Performance](https://gitcode.com/Cangjie/cangjie_compiler/issues/5)
- **HashMap performance with string keys** — native hash code caching for Cangjie strings would benefit all map-heavy workloads beyond this and other projects.
  - [Cangjie: Poor map performance with string keys - missing hashCode caching for strings](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/91)

Despite already outperforming Java, further improvements are expected after resolving the Cangjie compiler and standard library issues listed above. The JSON protocol performance gap (0.99× on x86-64 Linux) suggests room for improvement in string-heavy workloads once Cangjie's string operations and iterator performance are optimized at the platform level.
