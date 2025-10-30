package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol
import thrift4cj.TBinaryProtocol
import thrift4cj.TJSONProtocol
import thrift4cj.TCompactProtocol
import thrift4cj.TTransport
import thrift4cj.TByteArrayTransport
import thrift4cj.TPagedByteArrayTransport

public class ProtocolWriteReadBenchmarkJob <: ProtocolBasedBenchmarkJob {
    let readProtocol: TProtocol
    let numberOfBatches: Int64
    let numberOfRecordsToWrite: Int64
    let numberOfRecordsToRead: Int64
    let printDetails: Bool
    let isNullTransport: Bool

    let record = Thrift_GeoLocation(39.9042, 116.4074, "Beijing", Thrift_CountryCode.CN)

    public init(writeProtocol: TProtocol, readProtocol: TProtocol, config: Config) {
        super(writeProtocol)
        isNullTransport = writeProtocol.getTransport() is NullTransport

        if (!isNullTransport && config.numberOfRecordsToRead > config.numberOfRecordsToWrite) {
            throw Exception(
                "Number of records to read must be less or equal of records to write (except for the NullTransport)")
        }

        this.readProtocol = readProtocol
        this.numberOfBatches = config.numberOfBatches
        this.numberOfRecordsToWrite = config.numberOfRecordsToWrite
        this.numberOfRecordsToRead = config.numberOfRecordsToRead
        this.printDetails = config.printDetails

        if (isNullTransport) {
            // generate test data and store it inside NullableTransport
            writeProtocol.getTransport().flush()

            for (recordIndex in 0..numberOfRecordsToRead) {
                record.write(writeProtocol)
            }

            writeProtocol.getTransport().close()
        }
    }

    public override func runIteration(): Unit {
        for (batchIndex in 0..numberOfBatches) {
            if (printDetails) {
                println("Executing batch ${batchIndex + 1} of ${numberOfBatches}")
            }

            for (recordIndex in 0..numberOfRecordsToWrite) {
                if (printDetails) {
                    println("Writing record ${recordIndex + 1} of ${numberOfRecordsToWrite}")
                }

                record.write(writeProtocol)
            }

            if (isNullTransport) {
                // some quircks are needed only for tests where NullTransport is used (to provide ability
                // to read some records without writing them inside benchmarked "runIteration" method)
                readProtocol.getTransport().open()
            }

            for (recordIndex in 0..numberOfRecordsToRead) {
                if (printDetails) {
                    println("Reading record ${recordIndex + 1} of ${numberOfRecordsToRead}")
                }

                Thrift_GeoLocation.read(readProtocol)
            }
        }
    }

    public override func getBenchmarkName(): String {
        "Protocol write/read"
    }
}
