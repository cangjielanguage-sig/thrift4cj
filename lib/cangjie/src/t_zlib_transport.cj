package thrift4cj

import std.io.InputStream
import std.io.OutputStream
import std.io.BufferedInputStream
import std.io.BufferedOutputStream
import std.net.SocketTimeoutException
import stdx.compress.zlib.CompressLevel
import stdx.compress.zlib.DecompressInputStream
import stdx.compress.zlib.CompressOutputStream

/**
 * Zlib compression transport that extends TStreamTransport.
 * This transport provides compression/decompression capabilities over an underlying transport.
 *
 */
public class TZlibTransport <: TStreamTransport {
    private let transport: TTransport
    private let compressionLevel: CompressLevel

    /**
     * Constructs a new TZlibTransport instance with default compression level.
     *
     * @param transport the underlying transport to read from and write to
     */
    public init(transport: TTransport) {
        this(TConfiguration.DEFAULT, transport, CompressLevel.BestCompression)
    }

    /**
     * Constructs a new TZlibTransport instance.
     *
     * @param transport the underlying transport to read from and write to
     * @param compressionLevel compression level
     */
    public init(config: TConfiguration, transport: TTransport, compressionLevel: CompressLevel) {
        super(
            inputStream: DecompressInputStream(BufferedInputStream(TTransportInputStream(transport)), bufLen: 10),
            outputStream: CompressOutputStream(BufferedOutputStream(TTransportOutputStream(transport)),
                compressLevel: compressionLevel)
        )

        this.transport = transport
        this.compressionLevel = compressionLevel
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
     * Close the transport and underlying transport.
     */
    public override func close(): Unit {
        super.close()
        if (transport.isOpen()) {
            transport.close()
        }
    }

    /**
     * Get the underlying transport.
     */
    public func getTransport(): TTransport {
        transport
    }

    /**
     * Get the compression level.
     */
    public func getCompressionLevel(): CompressLevel {
        compressionLevel
    }

    public override func read(size: Int32): Data {
        let data = super.read(size)
        if (data.size == 0 || data.size == Int64(size)) {
            if (let Some(input) <- inputStream) {
                // input stream can be used only once. Close it and create a new one
                (input as DecompressInputStream).getOrThrow().close()
                this.inputStream = DecompressInputStream(BufferedInputStream(TTransportInputStream(transport)))
            }
        }
        return data
    }

    public override func flush(): Unit {
        super.flush()
        if (let Some(output) <- outputStream) {
            // output stream can be used only once. Close it and create a new one
            (output as CompressOutputStream).getOrThrow().close()
            this.outputStream = CompressOutputStream(BufferedOutputStream(TTransportOutputStream(transport)),
                compressLevel: compressionLevel)
        }
    }
}

/**
 * Input stream adapter that wraps a TTransport for reading.
 * This provides the InputStream interface needed by TStreamTransport.
 */
class TTransportInputStream <: InputStream {
    private let transport: TTransport

    public init(transport: TTransport) {
        this.transport = transport
    }

    public override func read(buffer: Array<Byte>): Int64 {
        var data = transport.read(Int32(buffer.size))
        if (data.size == 0) {
            return 0
        }
        data.toArray().copyTo(buffer, 0, 0, data.size)
        return data.size
    }
}

/**
 * Output stream adapter that wraps a TTransport for writing.
 * This provides the OutputStream interface needed by TStreamTransport.
 */
class TTransportOutputStream <: OutputStream {
    private let transport: TTransport

    public init(transport: TTransport) {
        this.transport = transport
    }

    public override func write(buffer: Array<Byte>): Unit {
        if (buffer.size == 0) {
            return
        }
        transport.write(Data(buffer))
    }

    public override func flush(): Unit {
        transport.flush()
    }
}
