package thrift4cj_cangjie_benchmarks.jobs

@Test
class BinaryProtocolByteWriteBenchmarkTest {
    let job = BinaryProtocolByteWriteBenchmarkJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
