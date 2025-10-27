package thrift4cj

/**
 * @brief Core transport interface for Thrift data transmission.
 * Provides methods for reading, writing, and managing connections.
 * Extends Resource for automatic resource management.
 */
public interface TTransport <: Resource {
   
    /**
     * @brief Read data from the transport.
     * @param the buffer to put result into
     * @param offset position in the buffer
     * @param len bytes needs to be read
     * @return the actual number of bytes read
     */
    func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64

    /**
     * @brief Read data from the transport.
     * @param the buffer to put result into
     * @return the actual number of bytes read
     */
    func read(buffer: Array<Byte>): Int64 {
        return read(buffer, 0, buffer.size)
    }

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
     * @brief Read all requested bytes from the input stream into the provided buffer
     * Continues reading until the requested amount is obtained or an error occurs.
     * @param buffer Buffer to read data into
     * @return Actual number of bytes read
     * @throws TTransportException If there is an error reading from the transport
     */
    func readAll(buffer: Array<Byte>): Int64 {
        return readAll(buffer, 0, buffer.size)
    }

    /**
     * @brief Read all requested bytes from the input stream into the provided buffer
     * Continues reading until the requested amount is obtained or an error occurs.
     * @param buffer Buffer to read data into
     * @param offset Position in the buffer to start writing
     * @param len Number of bytes to read
     * @return Actual number of bytes read
     * @throws TTransportException If there is an error reading from the transport
     */
    func readAll(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        if (len <= 0) {
            return 0
        }
        var have: Int64 = 0
        while (have < len) {
            let remaining = len - have
            let n = this.read(buffer, offset + have, remaining)
            if (n <= 0) {
                throw TTransportException(TTransportException.END_OF_FILE, "Not enough bytes available")
            }
            have += n
        }
        return have
    }

    /**
     * @brief Ensure that the specified number of bytes are available for reading.
     * Default implementation is a no-op. Concrete implementations may perform
     * validation or prefetching.
     * @param size The number of bytes that should be available
     */
    func ensureReadBytesAvailable(_ /* size */ : Int64): Unit {}
}
