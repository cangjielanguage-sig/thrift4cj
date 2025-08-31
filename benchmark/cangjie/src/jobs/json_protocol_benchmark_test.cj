package thrift_benchmark_cangjie.jobs

@Test
class JsonProtocolBenchmarkTest {
    let job = JsonProtocolBenchmarkJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
