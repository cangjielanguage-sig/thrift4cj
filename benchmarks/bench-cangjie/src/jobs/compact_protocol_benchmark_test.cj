package thrift4cj_cangjie_benchmarks.jobs

@Test
class CompactProtocolBenchmarkTest {
    let job = CompactProtocolBenchmarkJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
