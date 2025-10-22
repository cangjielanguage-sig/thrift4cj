package thrift4cj

/**
 * @brief Length-prefixed (framed) transport layered over another TTransport
 * Frames are written as: a 4-byte big-endian header containing the payload size,
 * followed by the payload bytes. Reads never cross frame boundaries and will
 * transparently read the next frame header once the current frame is exhausted.
 * Size limits are enforced both when reading headers and when flushing writes.
 * Thread-safety: instances are not thread-safe; synchronize externally if needed.
 */
public class TFramedTransport <: TTransport {
    /**
     * @brief 4-byte big-endian frame header length, in bytes
     */
    public static let HEADER_SIZE: Int32 = 4

    /**
     * @brief Default maximum allowed frame size, in bytes
     */
    public static let DEFAULT_MAX_FRAME_SIZE: Int32 = 16384000

    private let transport: TTransport
    private var writeBuffer: Data = Data()
    private var maxFrameSize: Int32
    private var remainingBytesInFrame: Int32 = 0

    /**
     * @brief Create a framed transport over an existing transport with a custom size limit.
     * @param transport underlying transport that provides raw reads/writes
     * @param maxSize maximum allowed frame size (bytes); frames larger than this are rejected
     */
    public init(transport!: TTransport, maxSize!: Int32) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this.transport = transport
        maxFrameSize = maxSize
    }

    /**
     * @brief Create a framed transport over an existing transport using the default size limit.
     * @param transport underlying transport that provides raw reads/writes
     */
    public init(transport!: TTransport) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this.transport = transport
        maxFrameSize = DEFAULT_MAX_FRAME_SIZE
    }

    /**
     * @brief Read and validate the next frame header.
     * @throws TTransportException(SizeLimit) if the decoded size exceeds maxFrameSize.
     */
    private func readHeader(): Unit {
        let header = transport.readAll(HEADER_SIZE)
        if (header.size < Int64(HEADER_SIZE)) {
            close()
            throw TTransportException(TTransportException.CORRUPTED_DATA, "Read a frame header with less than 4 bytes!")
        }
        remainingBytesInFrame = decodeFrameSize(header)
        if (remainingBytesInFrame > maxFrameSize) {
            close()
            throw TTransportException(TTransportException.MESSAGE_SIZE_LIMIT,
                "Payload exceeds maxFrameSize ${maxFrameSize} (received ${remainingBytesInFrame})")
        }
    }

    /**
     * @brief Read up to size bytes from the current frame
     * If the current frame is exhausted, the next call will read a new header.
     * Returns an empty buffer only if size <= 0.
     * @param size Maximum number of bytes to read
     * @return At most size bytes from the current frame
     * @throws TTransportException.CORRUPTED_DATA if the frame is corrupted
     */
    public override func read(size: Int32): Data {
        if (size <= 0) {
            return Data()
        }
        while (remainingBytesInFrame <= 0) {
            readHeader()
        }

        let toRead = min(remainingBytesInFrame, size)
        let data = transport.readAll(toRead)
        if (data.size != Int64(toRead)) {
            close()
            throw TTransportException(
                TTransportException.CORRUPTED_DATA,
                "Read a frame payload with non equal than the expected size (${size})!"
            )
        }
        remainingBytesInFrame -= Int32(data.size)
        data
    }

    /**
     * @brief Buffer data for the next frame
     * The data is not sent until flush() is called.
     * @param data Bytes to append to the pending frame; no-op if empty
     */
    public override func write(data: Data): Unit {
        if (data.size == 0) {
            return
        }
        writeBuffer = writeBuffer.concat(data)
    }

    /**
     * @brief Flush the buffered payload as a single frame
     * Writes a 4-byte big-endian header followed by the payload bytes.
     * @throws TTransportException.MESSAGE_SIZE_LIMIT when the payload exceeds maxFrameSize
     */
    public override func flush(): Unit {
        let buff = writeBuffer
        writeBuffer = Data()

        if (Int32(buff.size) > maxFrameSize) {
            throw TTransportException(
                TTransportException.MESSAGE_SIZE_LIMIT,
                "Payload exceeds maxFrameSize ${maxFrameSize} (received ${buff.size})"
            )
        }

        let header = encodeFrameSize(Int32(buff.size))
        transport.write(header)
        transport.write(buff)
        transport.flush()
    }

    /**
     * @brief Open the underlying transport
     */
    public override func open(): Unit {
        transport.open()
    }
    /**
     * @brief Close the underlying transport
     */
    public override func close(): Unit {
        transport.close()
    }
    /**
     * @brief Check whether the underlying transport is open
     * @return True if the underlying transport is open, false otherwise
     */
    public override func isOpen(): Bool {
        transport.isOpen()
    }

    /**
     * @brief Encode a payload length as a 4-byte big-endian header
     * @param size Payload size in bytes; only the low 32 bits are encoded
     * @return A 4-byte buffer containing the big-endian representation
     */
    public static func encodeFrameSize(size: Int32): Data {
        var d: Data = Data(4, repeat: 0)
        d[0] = UInt8(0xff & (size >> 24))
        d[1] = UInt8(0xff & (size >> 16))
        d[2] = UInt8(0xff & (size >> 8))
        d[3] = UInt8(0xff & (size))
        d
    }

    /**
     * @brief Decode a 4-byte big-endian header into a payload length
     * @param data A buffer of exactly 4 bytes representing the frame header
     * @return Decoded payload size in bytes (non-negative)
     */
    public static func decodeFrameSize(data: Data): Int32 {
        var s: Int32 = 0
        s = (Int32(data[0] & 0xff) << 24)
        s |= (Int32(data[1] & 0xff) << 16)
        s |= (Int32(data[2] & 0xff) << 8)
        s |= (Int32(data[3] & 0xff))
        s
    }
}
