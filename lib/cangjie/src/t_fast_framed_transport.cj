package thrift4cj

/**
 * @brief Fast framed transport that uses TByteArrayTransport for efficient buffering
 * This transport provides better performance than TFramedTransport by using
 * pre-allocated buffers and avoiding frequent memory allocations.
 * It implements the framed transport protocol with optimized buffering
 * for high-performance Thrift applications.
 */
public class TFastFramedTransport <: TTransport {
    public static let DEFAULT_BUF_CAPACITY: Int32 = 1024

    private let transport: TTransport
    private var writeBuffer: TByteArrayTransport
    private var readBuffer: TByteArrayTransport
    private var readArray: Data
    private let initialBufferCapacity: Int32
    private let maxLength: Int32
    private let config: TConfiguration
    private let headerBuffer: Array<Byte> = Array(4, repeat: 0_u8)

    /**
     * @brief Create a new TFastFramedTransport with default settings
     * Use the defaults for initial buffer size and max frame length.
     * @param underlying Transport that real reads and writes will go through to
     */
    public init(underlying: TTransport) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this(underlying, DEFAULT_BUF_CAPACITY, Int32(TConfiguration.DEFAULT_MAX_FRAME_SIZE))
    }

    /**
     * @brief Create a new TFastFramedTransport with custom buffer capacity
     * Use the specified initial buffer capacity and the default max frame length.
     * @param underlying Transport that real reads and writes will go through to
     * @param initialBufferCapacity The initial size of the read and write buffers. In practice, it's
     * not critical to set this unless you know in advance that your messages are going to be very large
     */
    public init(underlying: TTransport, initialBufferCapacity: Int32) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this(underlying, initialBufferCapacity, Int32(TConfiguration.DEFAULT_MAX_FRAME_SIZE))
    }

    /**
     * @brief Create a new TFastFramedTransport with full configuration
     * @param underlying Transport that real reads and writes will go through to
     * @param initialBufferCapacity The initial size of the read and write buffers. In practice, it's
     * not critical to set this unless you know in advance that your messages are going to be very large
     * @param maxLength The max frame size you are willing to read. You can use this parameter to
     * limit how much memory can be allocated
     */
    public init(underlying: TTransport, initialBufferCapacity: Int32, maxLength: Int32) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this.transport = underlying
        this.maxLength = maxLength
        this.initialBufferCapacity = initialBufferCapacity

        // Create configuration with max frame size
        this.config = TConfiguration.custom().setMaxFrameSize(Int64(maxLength)).build()

        // Initialize read and write buffers
        this.readArray = Data(Int64(initialBufferCapacity), repeat: 0_u8)
        this.readBuffer = TByteArrayTransport(config, readArray)
        this.readBuffer.resetWritePosition()
        this.writeBuffer = TByteArrayTransport(config, Int64(initialBufferCapacity))
    }

    /**
     * @brief Close the underlying transport
     */
    public override func close(): Unit {
        transport.close()
    }

    /**
     * @brief Check if the underlying transport is open
     * @return True if the underlying transport is open, false otherwise
     */
    public override func isOpen(): Bool {
        transport.isOpen()
    }

    /**
     * @brief Open the underlying transport
     */
    public override func open(): Unit {
        transport.open()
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

        let got = readBuffer.read(buffer, offset, len)
        if (got > 0) {
            return got
        }

        // Read another frame of data
        readFrame()

        return readBuffer.readAll(buffer, offset, len)
    }

    /**
     * Read a complete frame from the underlying transport.
     * @throws TTransportException - CORRUPTED_DATA if the frame is corrupted
     * @throws TTransportException - MESSAGE_SIZE_LIMIT if the frame size exceeds maxLength
     * @throws TTransportException - END_OF_FILE if the frame is not found
     */
    private func readFrame(): Unit {
        // Read frame header (4 bytes)
        let headerBytes = transport.readAll(headerBuffer)
        if (headerBytes < 4) {
            close()
            throw TTransportException(
                TTransportException.CORRUPTED_DATA,
                "Read a frame header with less than 4 bytes!"
            )
        }
        let size = TFramedTransport.decodeFrameSize(headerBuffer)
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
        if (Int64(size) > readArray.size) {
            readArray = Data(Int64(size), repeat: 0_u8)
        }
        transport.readAll(readArray.getStorage(), 0, Int64(size))
        readBuffer.setBuffer(readArray.slice(0, Int64(size)))
    }

    /**
     * @brief Write data to the transport buffer
     * @param data Bytes to write
     */
    public override func write(data: Data): Unit {
        writeBuffer.write(data)
    }

    /**
     * @brief Clear the read buffer
     * Only clears the read buffer, not the write buffer.
     */
    public func clear(): Unit {
        readBuffer.reset()
        readBuffer.resetWritePosition()
    }

    /**
     * @brief Flush the write buffer as a framed message
     * Writes the buffered data as a complete framed message to the underlying transport.
     */
    public override func flush(): Unit {
        let data = writeBuffer.getBuffer()
        let payloadLength = Int32(data.size)

        // Encode frame size in the first 4 bytes
        TFramedTransport.encodeFrameSize(payloadLength, headerBuffer)
        transport.write(Data(headerBuffer))
        transport.write(data)
        writeBuffer.reset()
        writeBuffer.resetWritePosition()
        transport.flush()
    }

    /**
     * @brief Get the current read buffer
     * @return The read buffer data
     */
    public func getBuffer(): Data {
        readBuffer.getBuffer()
    }

    /**
     * @brief Get the current read position
     * @return The read position in the buffer
     */
    public func getBufferPosition(): Int32 {
        readBuffer.getReadPosition()
    }

    /**
     * @brief Get the number of bytes remaining in the read buffer
     * @return Bytes remaining in buffer
     */
    public func getBytesRemainingInBuffer(): Int32 {
        readBuffer.getRemainingSize()
    }
}
