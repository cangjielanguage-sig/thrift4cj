package thrift_benchmark_cangjie.jobs

import thrift4cj.TConfiguration
import thrift4cj.TEndpointTransport
import thrift4cj.Data

public class NullTransport <: TEndpointTransport {
    private var serializedData: Data
    private var writePosition: Int64 = 0
    private var readPos: Int64 = 0
    private var accumulateWrittenData = true
    private let printDetails: Bool
    private let benchmarkConfig: Config

    public init(benchmarkConfig: Config) {
        super()
        this.benchmarkConfig = benchmarkConfig
        this.serializedData = Data(benchmarkConfig.pageSize, repeat: 0_u8)
        printDetails = benchmarkConfig.printDetails
    }

    public init(tconfiguration: TConfiguration, benchmarkConfig: Config) {
        super(config: tconfiguration)
        this.benchmarkConfig = benchmarkConfig
        this.serializedData = Data(benchmarkConfig.pageSize, repeat: 0_u8)
        printDetails = benchmarkConfig.printDetails
    }

    public func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        ensureReadBytesAvailable(len)
        if (len == 0) {
            return 0
        }
        serializedData.getStorage().copyTo(buffer, readPos, offset, len)
        readPos += len
        countConsumedMessageBytes(len)
        return len
    }

    public func write(dataToWrite: Data): Unit {
        if (accumulateWrittenData) {
            let size = dataToWrite.size
            if (size == 0) {
                return
            }

            let requiredSize = writePosition + size

            if (requiredSize <= serializedData.size) {
                dataToWrite.copyTo(serializedData, 0, writePosition, size)
                writePosition = requiredSize
            } else {
                throw Exception("Expand transport not supported")
            }
        }
    }

    private func computeNewSize(requiredSize: Int64): Int64 {
        let currentCapacity = serializedData.size
        let growCapacity = currentCapacity + (currentCapacity >> 1)
        max(growCapacity, requiredSize)
    }

    public func isOpen(): Bool {
        true
    }

    public func open(): Unit {
        super.flush()
        readPos = 0
    }

    public func close(): Unit {
        accumulateWrittenData = false
    }

    public override func flush(): Unit {
        super.flush()
        readPos = 0
        writePosition = 0
        accumulateWrittenData = true
    }
}
