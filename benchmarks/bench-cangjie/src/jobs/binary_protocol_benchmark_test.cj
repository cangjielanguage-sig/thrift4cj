package thrift4cj_cangjie_benchmarks.jobs

@Test
class BinaryProtocolBenchmarkTest {
    let job = BinaryProtocolBenchmarkJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
