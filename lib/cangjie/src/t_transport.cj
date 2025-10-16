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
        if (size <= 0) {
            return Data()
        }

        // Fast-path: if the first read returns at least the requested size, return it directly.
        var have: Int32 = 0
        var first = this.read(size)
        if (first.size <= 0) {
            throw TTransportException(TTransportException.END_OF_FILE, "Not enough bytes available")
        }
        have = Int32(first.size)
        if (have >= size) {
            return first
        }

        // Otherwise, preallocate and copy first + subsequent chunks
        let buff = Data(Int64(size), repeat: 0_u8)
        first.copyTo(buff, 0, 0, first.size)
        while (have < size) {
            let chunk = read(size - have)
            if (Int32(chunk.size) <= 0) {
                throw TTransportException(TTransportException.END_OF_FILE, "Not enough bytes available")
            }
            chunk.copyTo(buff, 0, Int64(have), chunk.size)
            have += Int32(chunk.size)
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

    /**
     * @brief Ensure there is enough writable capacity for upcoming writes.
     * Default is a no-op; in-memory transports may override to pre-grow.
     * @param additional Number of bytes expected to be written next
     */
    func ensureWritable(_ /* additional */ : Int64): Unit {}

    /**
     * @brief Write bytes directly from an Array without wrapping into Data.
     * Default implementation wraps into Data; in-memory transports may override.
     */
    func writeBytes(array: Array<Byte>): Unit {
        if (array.size == 0) {
            return
        }
        this.write(Data(array))
    }
}
