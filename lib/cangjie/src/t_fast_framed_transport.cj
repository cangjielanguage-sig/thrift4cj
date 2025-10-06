package thrift4cj

/**
 * Fast framed transport that uses TByteArrayTransport for efficient buffering.
 * This transport provides better performance than TFramedTransport by using
 * pre-allocated buffers and avoiding frequent memory allocations.
 */
public class TFastFramedTransport <: TTransport {
    public static let DEFAULT_BUF_CAPACITY: Int32 = 1024

    private let transport: TTransport
    private var writeBuffer: TByteArrayTransport
    private var readBuffer: TByteArrayTransport
    private let initialBufferCapacity: Int32
    private let maxLength: Int32
    private let config: TConfiguration

    /**
     * Create a new TFastFramedTransport. Use the defaults for initial buffer size and max
     * frame length.
     *
     * @param underlying Transport that real reads and writes will go through to.
     */
    public init(underlying: TTransport) {
        this(underlying, DEFAULT_BUF_CAPACITY, Int32(TConfiguration.DEFAULT_MAX_FRAME_SIZE))
    }

    /**
     * Create a new TFastFramedTransport. Use the specified initial buffer capacity and the
     * default max frame length.
     *
     * @param underlying Transport that real reads and writes will go through to.
     * @param initialBufferCapacity The initial size of the read and write buffers. In practice, it's
     *     not critical to set this unless you know in advance that your messages are going to be very
     *     large.
     */
    public init(underlying: TTransport, initialBufferCapacity: Int32) {
        this(underlying, initialBufferCapacity, Int32(TConfiguration.DEFAULT_MAX_FRAME_SIZE))
    }

    /**
     * @param underlying Transport that real reads and writes will go through to.
     * @param initialBufferCapacity The initial size of the read and write buffers. In practice, it's
     *     not critical to set this unless you know in advance that your messages are going to be very
     *     large.
     * @param maxLength The max frame size you are willing to read. You can use this parameter to
     *     limit how much memory can be allocated.
     */
    public init(underlying: TTransport, initialBufferCapacity: Int32, maxLength: Int32) {
        this.transport = underlying
        this.maxLength = maxLength
        this.initialBufferCapacity = initialBufferCapacity

        // Create configuration with max frame size
        this.config = TConfiguration.custom().setMaxFrameSize(Int64(maxLength)).build()

        // Initialize read and write buffers
        this.readBuffer = TByteArrayTransport(config, Int64(initialBufferCapacity))
        this.writeBuffer = TByteArrayTransport(config, Int64(initialBufferCapacity))
    }

    /**
     * Close the underlying transport.
     */
    public override func close(): Unit {
        transport.close()
    }

    /**
     * Check if the underlying transport is open.
     */
    public override func isOpen(): Bool {
        transport.isOpen()
    }

    /**
     * Open the underlying transport.
     */
    public override func open(): Unit {
        transport.open()
    }

    /**
     * Read data from the transport.
     * @param size maximum number of bytes to read
     * @return data read from the transport
     */
    public override func read(size: Int32): Data {
        let got = readBuffer.read(size)
        if (got.size > 0) {
            return got
        }

        // Read another frame of data
        readFrame()

        return readBuffer.readAll(size)
    }

    /**
     * Read a complete frame from the underlying transport.
     *
     * @throws TTransportException - CORRUPTED_DATA if the frame is corrupted
     * @throws TTransportException - MESSAGE_SIZE_LIMIT if the frame size exceeds maxLength
     * @throws TTransportException - END_OF_FILE if the frame is not found
     */
    private func readFrame(): Unit {
        // Read frame header (4 bytes)
        let header = transport.readAll(4)
        if (header.size < 4) {
            close()
            throw TTransportException(
                TTransportException.CORRUPTED_DATA,
                "Read a frame header with less than 4 bytes!"
            )
        }
        let size = TFramedTransport.decodeFrameSize(header)
        if (size < 0) {
            close()
            throw TTransportException(
                TTransportException.CORRUPTED_DATA,
                "Read a negative frame size (${size})!"
            )
        }

        if (size > maxLength) {
            close()
            throw TTransportException(
                TTransportException.CORRUPTED_DATA,
                "Frame size (${size}) larger than max length (${maxLength})!"
            )
        }
        let payload = transport.readAll(size)
        readBuffer.setBuffer(payload)
    }

    /**
     * Write data to the transport buffer.
     * @param data bytes to write
     */
    public override func write(data: Data): Unit {
        writeBuffer.write(data)
    }

    /**
     * Consume bytes from the read buffer.
     * @param len number of bytes to consume
     */
    public func consumeBuffer(len: Int32): Unit {
        read(len)
    }

    /**
     * Only clears the read buffer!
     */
    public func clear(): Unit {
        readBuffer = TByteArrayTransport(config, Int64(initialBufferCapacity))
    }

    /**
     * Flush the write buffer as a framed message.
     */
    public override func flush(): Unit {
        let payloadLength = writeBuffer.getSize()
        let data = writeBuffer.getBuffer()

        // Encode frame size in the first 4 bytes
        let header = TFramedTransport.encodeFrameSize(payloadLength)
        let num = TFramedTransport.decodeFrameSize(header)
        transport.write(header)
        transport.write(data)
        writeBuffer = TByteArrayTransport(config, Int64(initialBufferCapacity))
        transport.flush()
    }

    /**
     * Get the current read buffer.
     * @return the read buffer data
     */
    public func getBuffer(): Data {
        readBuffer.getBuffer()
    }

    /**
     * Get the current read position.
     * @return the read position
     */
    public func getBufferPosition(): Int32 {
        readBuffer.getReadPosition()
    }

    /**
     * Get the number of bytes remaining in the read buffer.
     * @return bytes remaining in buffer
     */
    public func getBytesRemainingInBuffer(): Int32 {
        readBuffer.getRemainingSize()
    }
}
