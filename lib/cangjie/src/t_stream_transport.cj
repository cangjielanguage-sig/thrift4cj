package thrift4cj

import std.io.InputStream
import std.io.OutputStream

/**
 * @brief Stream-backed transport that adapts std.io streams to Thrift's TTransport
 * Uses an InputStream for reads and an OutputStream for writes.
 * Provides a bridge between Thrift's transport layer and standard I/O streams,
 * enabling Thrift to work with any stream-based data source or destination.
 */
public open class TStreamTransport <: TEndpointTransport {
    /**
     * @brief Optional input stream used by read operations
     */
    public var inputStream: ?InputStream

    /**
     * @brief Optional output stream used by write/flush operations
     */
    public var outputStream: ?OutputStream

    /**
     * @brief Create a stream transport with optional input and output streams
     * @param inputStream Optional input stream for reading
     * @param outputStream Optional output stream for writing
     */
    public init(inputStream!: ?InputStream = None, outputStream!: ?OutputStream = None) {
        this.inputStream = inputStream
        this.outputStream = outputStream
    }

    /**
     * @brief Create a stream transport with configuration and optional input and output streams
     * @param config Configuration for the transport
     * @param inputStream Optional input stream for reading
     * @param outputStream Optional output stream for writing
     */
    public init(config: TConfiguration, inputStream!: ?InputStream = None, outputStream!: ?OutputStream = None) {
        super(config: config)
        this.inputStream = inputStream
        this.outputStream = outputStream
    }

    /**
     * @brief Read up to size bytes from the input stream
     * Returns empty data on EOF. Throws if input stream is not set.
     * @param size Number of bytes to try to read
     * @return Data read (may be smaller than size); empty on EOF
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
     * @brief Write the provided data to the output stream
     * No-op for empty data. Throws if output stream is not set.
     * @param data Buffer to write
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
     * @brief Flush the output stream if present
     */
    public open override func flush(): Unit {
        if (let Some(output) <- outputStream) {
            output.flush()
        }
        super.flush()
    }

    /**
     * @brief Check if this transport is considered open/usable
     * @return True if either input or output stream is available
     */
    public open override func isOpen(): Bool {
        inputStream.isSome() || outputStream.isSome()
    }

    /**
     * @brief Close this transport by releasing references to the underlying streams
     * Subsequent read/write operations will throw NotOpen.
     */
    public open override func close(): Unit {
        if (let Some(input) <- inputStream) {
            if (input is Resource) {
                try {   
                    (input as Resource)?.close()
                } catch (e: Exception) {} //cjlint-ignore !G.ERR.01 // Ignore close errors - resource is being released anyway
            }
        }
        if (let Some(output) <- outputStream) {
            if (output is Resource) {
                try {
                    (output as Resource)?.close()
                } catch (e: Exception) {} //cjlint-ignore !G.ERR.01 // Ignore close errors - resource is being released anyway
            }
        }
        inputStream = None
        outputStream = None
        super.close()
    }
}
