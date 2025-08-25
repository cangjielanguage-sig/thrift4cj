package thrift4cj

/**
 * TByteArrayTransport implements TTransport using Data as storage.
 * This is a simple in-memory transport for testing and small data operations.
 */
public class TByteArrayTransport <: TEndpointTransport {
    private var buffer: Data
    private var readPosition: Int32

    /**
     * Default constructor - creates an empty transport
     */
    public init() {
        this.buffer = Data()
        this.readPosition = 0
    }

    /**
     * Constructor with initial data
     */
    public init(data: Data) {
        this.buffer = data
        this.readPosition = 0
    }

    /**
     * Constructor with configuration
     */
    public init(config: TConfiguration) {
        super(config: config)
        this.buffer = Data()
        this.readPosition = 0
    }

    /**
     * Constructor with initial data and configuration
     */
    public init(config: TConfiguration, data: Data) {
        super(config: config)
        this.buffer = data
        this.readPosition = 0
    }

    /**
     * Read data from the transport
     */
    public func read(size: Int32): Data {
        ensureReadBytesAvailable(Int64(size))

        if (this.readPosition >= Int32(this.buffer.size)) {
            throw TTransportException(TTransportException.END_OF_FILE, "Not enough data available")
        }

        let endPos = min(this.readPosition + size, Int32(this.buffer.size))
        let data = this.buffer.slice(Int64(this.readPosition), Int64(endPos - this.readPosition))
        this.countConsumedMessageBytes(data.size)
        this.readPosition = endPos
        if (Int32(data.size) != size) {
            throw TTransportException(TTransportException.END_OF_FILE, "Not enough data available")
        }
        data
    }

    /**
     * Write data to the transport
     */
    public func write(data: Data): Unit {
        this.buffer = this.buffer.concat(data)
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
     */
    public func readAll(size: Int32): Data {
        if (this.readPosition + size > Int32(this.buffer.size)) {
            throw TTransportException(TTransportException.END_OF_FILE, "Not enough data available")
        }

        // slice expects (start, length)
        let data = this.buffer.slice(Int64(this.readPosition), Int64(size))
        this.readPosition += Int32(size)
        data
    }

    /**
     * Get the current buffer
     */
    public func getBuffer(): Data {
        this.buffer
    }

    /**
     * Get the current read position
     */
    public func getReadPosition(): Int32 {
        this.readPosition
    }

    /**
     * Reset the read position to the beginning
     */
    public func reset(): Unit {
        this.readPosition = 0
    }

    /**
     * Clear the buffer and reset position
     */
    public func clear(): Unit {
        this.buffer = Data()
        this.readPosition = 0
    }

    /**
     * Set new data and reset position
     */
    public func setBuffer(data: Data): Unit {
        this.buffer = data
        this.readPosition = 0
    }

    /**
     * Get the size of the buffer
     */
    public func getSize(): Int32 {
        Int32(this.buffer.size)
    }

    /**
     * Check if there's more data to read
     */
    public func hasMoreData(): Bool {
        this.readPosition < Int32(this.buffer.size)
    }

    /**
     * Get remaining data size
     */
    public func getRemainingSize(): Int32 {
        max(0, Int32(this.buffer.size) - this.readPosition)
    }
}
