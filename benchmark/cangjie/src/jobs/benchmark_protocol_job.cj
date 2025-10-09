package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol

public abstract class BenchmarkProtocolJob <: BenchmarkJob {
    let writeProtocol: TProtocol
    let readProtocol: TProtocol
    let numberOfBatches: Int64
    let numberOfRecordsToWrite: Int64
    let numberOfRecordsToRead: Int64
    let record = Thrift_GeoLocation(39.9042, 116.4074, "Beijing", Thrift_CountryCode.CN)

    public init(writeProtocol: TProtocol, readProtocol: TProtocol, numberOfBatches: Int64,
        numberOfRecordsToWrite: Int64, numberOfRecordsToRead: Int64) {
        this.writeProtocol = writeProtocol
        this.readProtocol = readProtocol
        this.numberOfBatches = numberOfBatches
        if (numberOfRecordsToRead > numberOfRecordsToWrite) {
            throw Exception("number of read operations should be less or equal to the number of write operations")
        }
        this.numberOfRecordsToWrite = numberOfRecordsToWrite
        this.numberOfRecordsToRead = numberOfRecordsToRead
    }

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
}
