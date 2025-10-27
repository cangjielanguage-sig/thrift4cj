package thrift4cj

/**
 * @brief In-memory transport with independent read and write buffers
 * This transport provides in-memory data storage with separate read and write
 * buffers, allowing for efficient data processing and manipulation. It extends
 * TEndpointTransport to provide message size tracking and configuration support.
 */
public class TMemoryBufferTransport <: TEndpointTransport {
    private var _position: Int32 = 0
    private var _readBuffer: Data = Data()
    private var _writeBuffer: Data = Data()

    private var flushHandler: ?(TMemoryBufferTransport, Data) -> Unit = None

    /**
     * @brief Current read position (index) within the read buffer
     * @return Current position, in bytes from the start of readBuffer
     */
    public prop position: Int32 {
        get() {
            _position
        }
    }

    /**
     * @brief Accessor to the current read buffer contents
     * Note: This exposes the internal array; do not mutate it from outside.
     * @return The internal read buffer
     */
    public prop readBuffer: Data {
        get() {
            _readBuffer
        }
    }

    /**
     * @brief Accessor to the current write buffer contents
     * Note: This exposes the internal array; do not mutate it from outside.
     * @return The internal write buffer
     */
    public prop writeBuffer: Data {
        get() {
            _writeBuffer
        }
    }

    /**
     * @brief Remaining readable bytes from the current position
     * Never negative; values less than zero are clamped to 0.
     * @return Number of bytes available to read
     */
    public prop bytesRemainingInBuffer: Int32 {
        get() {
            let remain = Int32(readBuffer.size) - _position
            if (remain < 0) {
                0_i32
            } else {
                remain
            }
        }
    }

    /**
     * @brief Clear both read and write buffers.
     * Note: The current position is preserved.
     */
    public func clear(): Unit {
        _readBuffer = Data()
        _writeBuffer = Data()
    }

    /**
     * @brief Create transport with optional flush handler.
     * @param flushHandler callback invoked on flush() as (this, writeBuffer); may be None
     */
    public init(flushHandler!: ?(TMemoryBufferTransport, Data) -> Unit = None) {
        this.flushHandler = flushHandler
    }

    /**
     * @brief Create transport with predefined read buffer and optional flush handler.
     * @param readBuffer initial contents of the read buffer
     * @param flushHandler callback invoked on flush() as (this, writeBuffer); may be None
     */
    public init(readBuffer: Data, flushHandler!: ?(TMemoryBufferTransport, Data) -> Unit = None) {
        this.flushHandler = flushHandler
        _readBuffer = readBuffer
    }

    /**
     * @brief Create transport with configuration and optional flush handler.
     * @param config configuration for the transport
     * @param flushHandler callback invoked on flush() as (this, writeBuffer); may be None
     */
    public init(config: TConfiguration, flushHandler!: ?(TMemoryBufferTransport, Data) -> Unit = None) {
        super(config: config)
        this.flushHandler = flushHandler
    }

    /**
     * @brief Create transport with predefined read buffer, configuration, and optional flush handler.
     * @param readBuffer initial contents of the read buffer
     * @param config configuration for the transport
     * @param flushHandler callback invoked on flush() as (this, writeBuffer); may be None
     */
    public init(config: TConfiguration, readBuffer: Data, flushHandler!: ?(TMemoryBufferTransport, Data) -> Unit = None) {
        super(config: config)
        this.flushHandler = flushHandler
        _readBuffer = readBuffer
    }

    /**
     * @brief Replace internal buffers.
     * Position is preserved to allow incremental parsing across buffer boundaries.
     * @param readBuffer new read buffer; defaults to empty
     * @param writeBuffer new write buffer; defaults to empty
     */
    public func reset(readBuffer!: Data = Data(), writeBuffer!: Data = Data()): Unit {
        _readBuffer = readBuffer
        _writeBuffer = writeBuffer
    }

    /**
     * @brief Read up to len bytes from the read buffer into the provided buffer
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

        let amountToRead = if (Int64(bytesRemainingInBuffer) < len) {
            Int64(bytesRemainingInBuffer)
        } else {
            len
        }
        if (amountToRead > 0) {
            let dataToRead = readBuffer[Int64(position)..Int64(position) + amountToRead]
            let dataArray = dataToRead.toArray()
            dataArray.copyTo(buffer, offset, 0, Int64(amountToRead))
            _position += Int32(amountToRead)
            return Int64(amountToRead)
        }
        0
    }

    /**
     * @brief Append data to the write buffer.
     * No-op if data is empty.
     * @param data bytes to append
     */
    public override func write(data: Data): Unit {
        if (data.size == 0) {
            return
        }
        _writeBuffer = _writeBuffer.concat(data)
    }

    /**
     * @brief Invoke the flush handler with the current write buffer.
     * This method does not clear or modify the write buffer.
     */
    public override func flush(): Unit {
        flushHandler?(this, writeBuffer)
        super.flush()
    }
}
