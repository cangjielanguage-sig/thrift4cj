package thrift4cj

/**
 * @brief TByteArrayTransport implements TTransport using Data as storage
 * This is a simple in-memory transport for testing and small data operations.
 * It provides efficient random access to buffered data with automatic growth
 * and supports both reading and writing operations on the internal buffer.
 */
public class TByteArrayTransport <: TEndpointTransport {
    private var buffer: Data
    private var writePosition: Int32
    private var readPosition: Int32

    /**
     * @brief Default constructor - creates an empty transport.
     */
    public init() {
        buffer = Data()
        writePosition = 0
        readPosition = 0
    }

    /**
     * @brief Constructor with initial data.
     * @param data Initial data to populate the transport buffer
     */
    public init(data: Data) {
        buffer = data
        writePosition = Int32(data.size)
        readPosition = 0
    }

    /**
     * @brief Constructor with preallocated capacity.
     * @param capacity The initial capacity of the buffer in bytes
     */
    public init(capacity: Int64) {
        buffer = Data(capacity, repeat: 0_u8)
        writePosition = 0
        readPosition = 0
    }

    /**
     * @brief Constructor with configuration
     * @param config The transport configuration
     */
    public init(config: TConfiguration) {
        super(config: config)
        buffer = Data()
        writePosition = 0
        readPosition = 0
    }

    /**
     * @brief Constructor with initial data and configuration
     * @param config The transport configuration
     * @param capacity The initial capacity of the buffer in bytes
     */
    public init(config: TConfiguration, capacity: Int64) {
        super(config: config)
        buffer = Data(capacity, repeat: 0_u8)
        writePosition = 0
        readPosition = 0
    }

    /**
     * @brief Constructor with capacity and configuration
     * @param config The transport configuration
     * @param data Initial data to populate the transport buffer
     */
    public init(config: TConfiguration, data: Data) {
        super(config: config)
        buffer = data
        writePosition = Int32(data.size)
        readPosition = 0
    }

    /**
     * @brief Read data from the transport into the provided buffer
     * @param buffer Buffer to read data into
     * @param offset Position in the buffer to start writing
     * @param len Number of bytes to try to read
     * @return Actual number of bytes read
     */
    public override func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        if (len <= 0) {
            return 0
        }
        ensureReadBytesAvailable(len)

        if (readPosition >= writePosition) {
            return 0
        }

        let endPos = if (readPosition + Int32(len) < writePosition) {
            readPosition + Int32(len)
        } else {
            writePosition
        }
        let dataToRead = this.buffer.slice(Int64(readPosition), Int64(endPos - readPosition))

        // Copy the data to the destination buffer
        let dataArray = dataToRead.toArray()
        dataArray.copyTo(buffer, 0, offset, dataArray.size)

        countConsumedMessageBytes(dataArray.size)
        readPosition = endPos
        dataArray.size
    }

    /**
     * @brief Write data to the transport
     * @param data The data to write to the transport
     */
    public override func write(data: Data): Unit {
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
            let newBuffer: Data = Data(newSize, repeat: 0_u8)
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
     * @brief Check if the transport is open
     * @return Always true for in-memory transport
     */
    public func isOpen(): Bool {
        true
    }

    /**
     * @brief Open the transport (no-op for in-memory transport)
     */
    public func open(): Unit {
        // No-op for in-memory transport
    }

    /**
     * @brief Close the transport (no-op for in-memory transport)
     */
    public func close(): Unit {
        // No-op for in-memory transport
    }

    /**
     * @brief Get the current buffer
     * @return A slice of the buffer containing only the written data
     */
    public func getBuffer(): Data {
        buffer.slice(0, Int64(writePosition))
    }

    /**
     * @brief Get the current read position
     * @return The current read position in the buffer
     */
    public func getReadPosition(): Int32 {
        readPosition
    }

    /**
     * @brief Reset the read position to the beginning
     */
    public func reset(): Unit {
        readPosition = 0
    }

    /**
     * @brief Reset the write position to the beginning
     */
    public func resetWritePosition(): Unit {
        writePosition = 0
    }

    /**
     * @brief Clear the buffer and reset position
     */
    public func clear(): Unit {
        buffer = Data()
        writePosition = 0
        readPosition = 0
    }

    /**
     * @brief Set new data and reset position
     * @param data The new data to set as the buffer content
     */
    public func setBuffer(data: Data): Unit {
        buffer = data
        writePosition = Int32(data.size)
        readPosition = 0
    }

    /**
     * @brief Get the size of the buffer
     * @return The number of bytes written to the buffer
     */
    public func getSize(): Int32 {
        writePosition
    }

    /**
     * @brief Check if there's more data to read
     * @return True if there is more data available to read
     */
    public func hasMoreData(): Bool {
        readPosition < writePosition
    }

    /**
     * @brief Get remaining data size
     * @return The number of bytes remaining to be read
     */
    public func getRemainingSize(): Int32 {
        max(0, writePosition - readPosition)
    }
}
