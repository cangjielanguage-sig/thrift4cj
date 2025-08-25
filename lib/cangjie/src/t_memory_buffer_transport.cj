package thrift4cj

/**
 * In-memory transport with independent read and write buffers.
 */
public class TMemoryBufferTransport <: TEndpointTransport {
    private var _position: Int32 = 0
    private var _readBuffer: Data = Data()
    private var _writeBuffer: Data = Data()

    private var flushHandler: ?(TMemoryBufferTransport, Data) -> Unit = None

    /**
     * Current read position (index) within the read buffer.
     * @return current position, in bytes from the start of {@code readBuffer}
     */
    public prop position: Int32 {
        get() {
            _position
        }
    }

    /**
     * Accessor to the current read buffer contents.
     * Note: This exposes the internal array; do not mutate it from outside.
     * @return the internal read buffer
     */
    public prop readBuffer: Data {
        get() {
            _readBuffer
        }
    }

    /**
     * Accessor to the current write buffer contents.
     * Note: This exposes the internal array; do not mutate it from outside.
     * @return the internal write buffer
     */
    public prop writeBuffer: Data {
        get() {
            _writeBuffer
        }
    }

    /**
     * Remaining readable bytes from the current position.
     * Never negative; values less than zero are clamped to 0.
     * @return number of bytes available to read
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
     * Advance the read position by the requested amount, without overrunning the buffer.
     * The advance is clamped to the current {@link #bytesRemainingInBuffer}.
     * @param size desired number of bytes to consume
     */
    public func consumeBuffer(size: Int32): Unit {
        let advance = min(size, bytesRemainingInBuffer)
        _position += advance
    }

    /**
     * Clear both read and write buffers.
     * Note: The current {@link #position} is preserved.
     */
    public func clear(): Unit {
        _readBuffer = Data()
        _writeBuffer = Data()
    }

    /**
     * Create transport with optional flush handler.
     * @param flushHandler callback invoked on {@link #flush()} as {@code (this, writeBuffer)}; may be None
     */
    public init(flushHandler!: ?(TMemoryBufferTransport, Data) -> Unit = None) {
        this.flushHandler = flushHandler
    }

    /**
     * Create transport with predefined read buffer and optional flush handler.
     * @param readBuffer initial contents of the read buffer
     * @param flushHandler callback invoked on {@link #flush()} as {@code (this, writeBuffer)}; may be None
     */
    public init(readBuffer: Data, flushHandler!: ?(TMemoryBufferTransport, Data) -> Unit = None) {
        this.flushHandler = flushHandler
        _readBuffer = readBuffer
    }

    /**
     * Create transport with configuration and optional flush handler.
     * @param config configuration for the transport
     * @param flushHandler callback invoked on {@link #flush()} as {@code (this, writeBuffer)}; may be None
     */
    public init(config: TConfiguration, flushHandler!: ?(TMemoryBufferTransport, Data) -> Unit = None) {
        super(config: config)
        this.flushHandler = flushHandler
    }

    /**
     * Create transport with predefined read buffer, configuration, and optional flush handler.
     * @param readBuffer initial contents of the read buffer
     * @param config configuration for the transport
     * @param flushHandler callback invoked on {@link #flush()} as {@code (this, writeBuffer)}; may be None
     */
    public init(config: TConfiguration, readBuffer: Data, flushHandler!: ?(TMemoryBufferTransport, Data) -> Unit = None) {
        super(config: config)
        this.flushHandler = flushHandler
        _readBuffer = readBuffer
    }

    /**
     * Replace internal buffers.
     * Position is preserved to allow incremental parsing across buffer boundaries.
     * @param readBuffer new read buffer; defaults to empty
     * @param writeBuffer new write buffer; defaults to empty
     */
    public func reset(readBuffer!: Data = Data(), writeBuffer!: Data = Data()): Unit {
        _readBuffer = readBuffer
        _writeBuffer = writeBuffer
    }

    /**
     * Read up to {@code size} bytes, advancing {@link #position} accordingly.
     * Returns an empty buffer when no bytes remain.
     * @param size maximum number of bytes to read
     * @return a buffer with the bytes read; empty if nothing available
     */
    public func read(size: Int32): Data {
        ensureReadBytesAvailable(Int64(size))
        let amountToRead = min(bytesRemainingInBuffer, size)
        if (amountToRead > 0) {
            let ret = readBuffer[Int64(position)..Int64(position + amountToRead)]
            _position += Int32(ret.size)
            return ret
        }
        Data()
    }

    /**
     * Append data to the write buffer.
     * No-op if {@code data} is empty.
     * @param data bytes to append
     */
    public func write(data: Data): Unit {
        if (data.size == 0) {
            return
        }
        _writeBuffer = _writeBuffer.concat(data)
    }

    /**
     * Invoke the flush handler with the current write buffer.
     * This method does not clear or modify the {@link #writeBuffer}.
     */
    public override func flush(): Unit {
        flushHandler?(this, writeBuffer)
        super.flush()
    }
}
