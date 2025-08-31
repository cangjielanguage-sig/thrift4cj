package thrift_benchmark_cangjie.jobs

@Test
class BinaryProtocolByteWriteBenchmarkTest {
    let job = BinaryProtocolByteWriteBenchmarkJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
