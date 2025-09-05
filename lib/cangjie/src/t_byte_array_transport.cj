package thrift4cj

/**
 * TByteArrayTransport implements TTransport using Data as storage.
 * This is a simple in-memory transport for testing and small data operations.
 */
public class TByteArrayTransport <: TEndpointTransport {
    private var buffer: Data
    private var writePosition: Int32
    private var readPosition: Int32

    /**
     * Default constructor - creates an empty transport
     */
    public init() {
        buffer = Data()
        writePosition = 0
        readPosition = 0
    }

    /**
     * Constructor with initial data
     */
    public init(data: Data) {
        buffer = data
        writePosition = Int32(data.size)
        readPosition = 0
    }

    /**
     * Constructor with preallocated capacity.
     */
    public init(capacity: Int64) {
        buffer = Data(capacity, repeat: 0_u8)
        writePosition = 0
        readPosition = 0
    }

    /**
     * Constructor with configuration
     */
    public init(config: TConfiguration) {
        super(config: config)
        buffer = Data()
        writePosition = 0
        readPosition = 0
    }

    /**
     * Constructor with initial data and configuration
     */
    public init(config: TConfiguration, data: Data) {
        super(config: config)
        buffer = data
        writePosition = Int32(data.size)
        readPosition = 0
    }

    /**
     * Read data from the transport
     * @throws TTransportException if there is not enough data available
     */
    public func read(size: Int32): Data {
        ensureReadBytesAvailable(Int64(size))

        if (readPosition >= writePosition) {
            throw TTransportException(TTransportException.END_OF_FILE, "Not enough data available")
        }

        let endPos = min(readPosition + size, writePosition)
        let data = buffer.slice(Int64(readPosition), Int64(endPos - readPosition))
        countConsumedMessageBytes(data.size)
        readPosition = endPos
        if (Int32(data.size) != size) {
            throw TTransportException(TTransportException.END_OF_FILE, "Not enough data available")
        }
        data
    }

    /**
     * Write data to the transport
     */
    public func write(data: Data): Unit {
        let size = data.size
        if (size == 0) {
            return
        }

        let requiredSize = Int64(writePosition) + size

        if (requiredSize <= buffer.size) {
            data.copyTo(buffer, 0, Int64(writePosition), size)
            writePosition = Int32(requiredSize)
        } else {
            let newSize = computeNewSize(requiredSize)
            let newBuffer: Data = Data(newSize) {_ => 0u8}
            if (writePosition > 0) {
                buffer.copyTo(newBuffer, 0, 0, Int64(writePosition))
            }
            data.copyTo(newBuffer, 0, Int64(writePosition), size)
            buffer = newBuffer
            writePosition = Int32(requiredSize)
        }
    }

    private func computeNewSize(requiredSize: Int64): Int64 {
        // Java-like 1.5x growth: newCapacity = max(current + current/2, requiredSize)
        let currentCapacity = buffer.size
        let growCapacity = currentCapacity + (currentCapacity >> 1)
        max(growCapacity, requiredSize)
    }

    /**
     * Check if the transport is open
     */
    public func isOpen(): Bool {
        true
    }

    /**
     * Open the transport (no-op for in-memory transport)
     */
    public func open(): Unit {
        // No-op for in-memory transport
    }

    /**
     * Close the transport (no-op for in-memory transport)
     */
    public func close(): Unit {
        // No-op for in-memory transport
    }

    /**
     * Read all requested data
     * @throws TTransportException if there is not enough data available
     */
    public func readAll(size: Int32): Data {
        if (readPosition + size > writePosition) {
            throw TTransportException(TTransportException.END_OF_FILE, "Not enough data available")
        }

        // slice expects (start, length)
        let data = buffer.slice(Int64(readPosition), Int64(size))
        readPosition += Int32(size)
        data
    }

    /**
     * Get the current buffer
     */
    public func getBuffer(): Data {
        buffer.slice(0, Int64(writePosition))
    }

    /**
     * Get the current read position
     */
    public func getReadPosition(): Int32 {
        readPosition
    }

    /**
     * Reset the read position to the beginning
     */
    public func reset(): Unit {
        readPosition = 0
    }

    /**
     * Clear the buffer and reset position
     */
    public func clear(): Unit {
        buffer = Data()
        writePosition = 0
        readPosition = 0
    }

    /**
     * Set new data and reset position
     */
    public func setBuffer(data: Data): Unit {
        buffer = data
        writePosition = Int32(data.size)
        readPosition = 0
    }

    /**
     * Get the size of the buffer
     */
    public func getSize(): Int32 {
        writePosition
    }

    /**
     * Check if there's more data to read
     */
    public func hasMoreData(): Bool {
        readPosition < writePosition
    }

    /**
     * Get remaining data size
     */
    public func getRemainingSize(): Int32 {
        max(0, writePosition - readPosition)
    }
}
