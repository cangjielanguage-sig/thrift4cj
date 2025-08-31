package thrift_benchmark_cangjie.jobs

@Test
class CompactProtocolBenchmarkTest {
    let job = CompactProtocolBenchmarkJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
