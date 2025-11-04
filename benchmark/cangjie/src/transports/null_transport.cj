package thrift_benchmark_cangjie.transports

import thrift4cj.TConfiguration
import thrift4cj.TEndpointTransport
import thrift4cj.Data

public class NullTransport <: TEndpointTransport {
    private var serializedData = Data()
    private var writePosition: Int64 = 0
    private var readPos: Int64 = 0
    private var accumulateWrittenData = true
    private let printDetails: Bool

    public init(printDetails: Bool) {
        super()
        this.printDetails = printDetails
    }

    public init(tconfiguration: TConfiguration, printDetails: Bool) {
        super(config: tconfiguration)
        this.printDetails = printDetails
    }

    public func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        ensureReadBytesAvailable(len)
        if (len == 0) {
            return 0
        }
        let bytesToRead = len
        let data = serializedData.slice(readPos, bytesToRead) // cjlint-ignore !G.VAR.02 - Prefer variable to follow the principle of minimizing scope
        for (i in 0..bytesToRead) {
            buffer[offset + i] = data[i]
        }
        readPos += bytesToRead
        countConsumedMessageBytes(bytesToRead)
        return bytesToRead
    }

    public func read(size: Int32): Data {
        ensureReadBytesAvailable(Int64(size))
        let bytesToRead = Int64(size)
        if (bytesToRead == 0) {
            return Data(0, repeat: 0_u8)
        }
        let arr = serializedData.slice(readPos, bytesToRead)
        readPos += bytesToRead
        countConsumedMessageBytes(bytesToRead)
        return arr
    }

    public func write(dataToWrite: Data): Unit {
        if (accumulateWrittenData) {
            let size = dataToWrite.size
            if (size == 0) {
                return
            }

            let requiredSize = writePosition + size

            if (requiredSize <= serializedData.size) {
                dataToWrite.copyTo(serializedData, 0, Int64(writePosition), size)
                writePosition = requiredSize
            } else {
                let newSize = computeNewSize(requiredSize)
                let newBuffer: Data = Data(newSize, repeat: 0_u8)
                if (writePosition > 0) {
                    serializedData.copyTo(newBuffer, 0, 0, Int64(writePosition))
                }
                dataToWrite.copyTo(newBuffer, 0, Int64(writePosition), size)
                serializedData = newBuffer
                writePosition = requiredSize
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
        serializedData = Data()
        readPos = 0
        writePosition = 0
        accumulateWrittenData = true
    }
}
