package thrift4cj

/**
 * Length-prefixed (framed) transport layered over another {@link TTransport}.
 *
 * Frames are written as: a 4-byte big-endian header containing the payload size,
 * followed by the payload bytes. Reads never cross frame boundaries and will
 * transparently read the next frame header once the current frame is exhausted.
 *
 * Size limits are enforced both when reading headers and when flushing writes.
 *
 * Thread-safety: instances are not thread-safe; synchronize externally if needed.
 */
public class TFramedTransport <: TTransport {
    /**
     * 4-byte big-endian frame header length, in bytes.
     */
    public static let HEADER_SIZE: Int = 4

    /**
     * Default maximum allowed frame size, in bytes.
     */
    public static let DEFAULT_MAX_FRAME_SIZE: Int64 = 16384000

    private let transport: TTransport
    private var writeBuffer: Data = Data()
    private var maxFrameSize: Int64
    private var remainingBytesInFrame: Int64 = 0

    /**
     * Create a framed transport over an existing transport with a custom size limit.
     * @param transport underlying transport that provides raw reads/writes
     * @param maxSize maximum allowed frame size (bytes); frames larger than this are rejected
     */
    public init(transport!: TTransport, maxSize!: Int64) {
        this.transport = transport
        this.maxFrameSize = maxSize
    }

    /**
     * Create a framed transport over an existing transport using the default size limit.
     * @param transport underlying transport that provides raw reads/writes
     */
    public init(transport!: TTransport) {
        this.transport = transport
        this.maxFrameSize = DEFAULT_MAX_FRAME_SIZE
    }

    /**
     * Read and validate the next frame header.
     * Throws TTransportError(SizeLimit) if the decoded size exceeds maxFrameSize.
     */
    private func readHeader(): Unit {
        let header = transport.readAll(HEADER_SIZE)
        remainingBytesInFrame = decodeFrameSize(header)
        if (remainingBytesInFrame > maxFrameSize) {
            close()
            throw TTransportError(errorCode: ErrorCode.SizeLimit(maxFrameSize, remainingBytesInFrame))
        }
    }

    /**
     * Read up to {@code size} bytes from the current frame.
     * If the current frame is exhausted, the next call will read a new header.
     * Returns an empty buffer only if {@code size <= 0}.
     *
     * @param size maximum number of bytes to read
     * @return at most {@code size} bytes from the current frame
     */
    public override func read(size: Int): Data {
        if (size <= 0) {
            return Data()
        }
        while (remainingBytesInFrame <= 0) {
            readHeader()
        }

        let toRead: Int64 = min(remainingBytesInFrame, Int64(size))
        let data = transport.readAll(toRead)
        remainingBytesInFrame -= data.size
        data
    }

    /**
     * Buffer data for the next frame.
     * The data is not sent until {@link #flush()} is called.
     * @param data bytes to append to the pending frame; no-op if empty
     */
    public override func write(data: Data): Unit {
        if (data.size == 0) {
            return
        }
        writeBuffer = writeBuffer.concat(data)
    }

    /**
     * Flush the buffered payload as a single frame.
     * Writes a 4-byte big-endian header followed by the payload bytes.
     *
     * @throws TTransportError(SizeLimit) when the payload exceeds {@code maxFrameSize}
     */
    public override func flush(): Unit {
        let buff = writeBuffer
        writeBuffer = Data()

        if (buff.size > maxFrameSize) {
            throw TTransportError(errorCode: ErrorCode.SizeLimit(maxFrameSize, buff.size))
        }

        let header = encodeFrameSize(buff.size)
        transport.write(header)
        transport.write(buff)
        transport.flush()
    }

    /**
     * Open the underlying transport.
     */
    public override func open(): Unit {
        transport.open()
    }
    /**
     * Close the underlying transport.
     */
    public override func close(): Unit {
        transport.close()
    }
    /**
     * Whether the underlying transport is open.
     */
    public override func isOpen(): Bool {
        transport.isOpen()
    }

    /**
     * Encode a payload length as a 4-byte big-endian header.
     * @param size payload size in bytes; only the low 32 bits are encoded
     * @return a 4-byte buffer containing the big-endian representation
     */
    private static func encodeFrameSize(size: Int64): Data {
        var d = Data(4, repeat: 0)
        d[0] = UInt8(0xff & (size >> 24))
        d[1] = UInt8(0xff & (size >> 16))
        d[2] = UInt8(0xff & (size >> 8))
        d[3] = UInt8(0xff & (size))
        d
    }

    /**
     * Decode a 4-byte big-endian header into a payload length.
     * @param data a buffer of exactly 4 bytes representing the frame header
     * @return decoded payload size in bytes (non-negative)
     */
    private static func decodeFrameSize(data: Data): Int64 {
        var s: Int64 = 0
        s = (Int64(data[0] & 0xff) << 24)
        s |= (Int64(data[1] & 0xff) << 16)
        s |= (Int64(data[2] & 0xff) << 8)
        s |= (Int64(data[3] & 0xff))
        s
    }
}
