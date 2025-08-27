package thrift4cj_cangjie_benchmarks.jobs

@Test
class JsonProtocolBenchmarkTest {
    let job = JsonProtocolBenchmarkJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
