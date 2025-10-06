package thrift4cj

import std.io.InputStream
import std.io.OutputStream

/**
 * Stream-backed transport that adapts std.io streams to Thrift's TTransport.
 * Uses an InputStream for reads and an OutputStream for writes.
 */
public open class TStreamTransport <: TEndpointTransport {
    /**
     * Optional input stream used by read operations.
     */
    public var inputStream: ?InputStream

    /**
     * Optional output stream used by write/flush operations.
     */
    public var outputStream: ?OutputStream

    /**
     * Creates a stream transport with optional input and output streams.
     *
     * @param input optional input stream for reading
     * @param output optional output stream for writing
     */
    public init(inputStream!: ?InputStream = None, outputStream!: ?OutputStream = None) {
        this.inputStream = inputStream
        this.outputStream = outputStream
    }

    /**
     * Creates a stream transport with configuration and optional input and output streams.
     *
     * @param config configuration for the transport
     * @param input optional input stream for reading
     * @param output optional output stream for writing
     */
    public init(config: TConfiguration, inputStream!: ?InputStream = None, outputStream!: ?OutputStream = None) {
        super(config: config)
        this.inputStream = inputStream
        this.outputStream = outputStream
    }

    /**
     * Reads up to size bytes from the input stream.
     * Returns empty data on EOF. Throws if input stream is not set.
     *
     * @param size number of bytes to try to read
     * @return data read (may be smaller than size); empty on EOF
     * @throws TTransportException when input stream is not available
     */
    public open override func read(size: Int32): Data {
        if (size <= 0) {
            return Data()
        }
        if (let Some(input) <- inputStream) {
            var buf: Data = Data(Int64(size), repeat: 0)
            let n = input.read(buf.toArray())
            countConsumedMessageBytes(n)
            if (n <= 0) {
                return Data()
            }
            return buf.slice(0, n)
        }
        throw TTransportException(TTransportException.NOT_OPEN, "Input stream not available")
    }

    /**
     * Writes the provided data to the output stream.
     * No-op for empty data. Throws if output stream is not set.
     *
     * @param data buffer to write
     * @throws TTransportException when output stream is not available
     */
    public override func write(data: Data): Unit {
        if (data.size == 0) {
            return
        }
        if (let Some(output) <- outputStream) {
            output.write(data.toArray())
            return
        }
        throw TTransportException(TTransportException.NOT_OPEN, "Output stream not available")
    }

    /**
     * Flushes the output stream if present.
     */
    public open override func flush(): Unit {
        if (let Some(output) <- outputStream) {
            output.flush()
        }
        super.flush()
    }

    /**
     * Indicates whether this transport is considered open/usable.
     */
    public open override func isOpen(): Bool {
        inputStream.isSome() || outputStream.isSome()
    }

    /**
     * Closes this transport by releasing references to the underlying streams.
     * Subsequent read/write operations will throw NotOpen.
     */
    public open override func close(): Unit {
        inputStream = None
        outputStream = None
    }
}
