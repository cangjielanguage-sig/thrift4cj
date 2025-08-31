package thrift_benchmark_cangjie.jobs

@Test
class BinaryProtocolBenchmarkTest {
    let job = BinaryProtocolBenchmarkJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
