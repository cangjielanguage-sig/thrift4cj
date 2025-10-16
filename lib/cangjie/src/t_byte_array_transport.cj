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
     * @brief Read data from the transport
     * @param size The number of bytes to read
     * @return The data read from the transport
     * @throws TTransportException if there is not enough data available
     */
    public func read(size: Int32): Data {
        ensureReadBytesAvailable(Int64(size))

        if (readPosition >= writePosition) {
            return Data(0, repeat: 0_u8)
        }

        let endPos = min(readPosition + size, writePosition)
        // Use range view to avoid copying the underlying bytes
        let data = buffer[Int64(readPosition)..Int64(readPosition + (endPos - readPosition))]
        countConsumedMessageBytes(data.size)
        readPosition = endPos
        data
    }

    /**
     * @brief Write data to the transport
     * @param data The data to write to the transport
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
        // Growth policy: 1.5x or at least +8 KiB, whichever is larger.
        // This reduces frequent reallocations for many small writes.
        let currentCapacity = buffer.size
        let minStep = 8192_i64
        let step = max(currentCapacity >> 1, minStep)
        let growCapacity = currentCapacity + step
        if (growCapacity < requiredSize) {
            requiredSize
        } else {
            growCapacity
        }
    }

    /**
     * @brief Ensure that internal buffer can accommodate additional bytes (pre-grow).
     * @param additional The number of bytes expected to be written next
     */
    public override func ensureWritable(additional: Int64): Unit {
        if (additional <= 0) {
            return
        }
        let requiredSize = Int64(writePosition) + additional
        if (requiredSize <= buffer.size) {
            return
        }
        let newSize = computeNewSize(requiredSize)
        let newBuffer: Data = Data(newSize, repeat: 0_u8)
        if (writePosition > 0) {
            buffer.copyTo(newBuffer, 0, 0, Int64(writePosition))
        }
        buffer = newBuffer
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
     * @brief Clear the buffer and reset position
     */
    public func clear(): Unit {
        // Preserve allocated capacity to avoid future reallocations.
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

    /**
     * @brief Write directly from Array<Byte> without wrapping to Data.
     * @param array Source bytes
     */
    public override func writeBytes(array: Array<Byte>): Unit {
        let size = array.size
        if (size == 0) {
            return
        }
        let requiredSize = Int64(writePosition) + size
        if (requiredSize <= buffer.size) {
            array.copyTo(buffer.getStorage(), 0, Int64(writePosition), size)
            writePosition = Int32(requiredSize)
        } else {
            let newSize = computeNewSize(requiredSize)
            let newBuffer: Data = Data(newSize, repeat: 0_u8)
            if (writePosition > 0) {
                buffer.copyTo(newBuffer, 0, 0, Int64(writePosition))
            }
            array.copyTo(newBuffer.getStorage(), 0, Int64(writePosition), size)
            buffer = newBuffer
            writePosition = Int32(requiredSize)
        }
    }
}
