package thrift4cj

/**
 * @brief Core transport interface for Thrift data transmission.
 * Provides methods for reading, writing, and managing connections.
 * Extends Resource for automatic resource management.
 */
public interface TTransport <: Resource {
    /**
     * @brief Read data from the transport.
     * @param size The maximum number of bytes to read
     * @return The data that was read (may be less than requested size)
     */
    func read(size: Int32): Data

    /**
     * @brief Write data to the transport.
     * @param data The data to write
     */
    func write(data: Data): Unit

    /**
     * @brief Flush any buffered data to the underlying transport.
     */
    func flush(): Unit

    /**
     * @brief Check if the transport is open and ready for I/O.
     * @return True if the transport is open, false otherwise
     */
    func isOpen(): Bool {
        true
    }

    /**
     * @brief Check if the transport is closed.
     * @return True if the transport is closed, false otherwise
     */
    func isClosed(): Bool {
        !isOpen()
    }

    /**
     * @brief Open the transport for I/O operations.
     * Default implementation is a no-op.
     */
    func open(): Unit {}

    /**
     * @brief Close the transport and release resources.
     * Default implementation is a no-op.
     */
    func close(): Unit {}

    /**
     * @brief Read all data from the transport into a buffer.
     * Continues reading until the requested amount is obtained or an error occurs.
     * @param size The number of bytes to read
     * @return A buffer containing the read data
     * @throws TTransportException If there is an error reading from the transport
     */
    func readAll(size: Int32): Data {
        var buff: Data = Data()
        var have: Int32 = 0
        while (have < size) {
            let chunk = this.read(size - have)
            if (Int32(chunk.size) <= 0) {
                throw TTransportException(TTransportException.END_OF_FILE, "Not enough bytes available")
            }
            have += Int32(chunk.size)
            buff = buff.concat(chunk)
        }
        buff
    }

    /**
     * @brief Ensure that the specified number of bytes are available for reading.
     * Default implementation is a no-op. Concrete implementations may perform
     * validation or prefetching.
     * @param size The number of bytes that should be available
     */
    func ensureReadBytesAvailable(_ /* size */ : Int64): Unit {}
}
