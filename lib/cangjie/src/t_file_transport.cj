package thrift4cj

import std.fs.File
import std.fs.OpenMode
import std.fs.Path

/**
 * File-backed transport.
 */
public class TFileTransport <: TEndpointTransport {
    private var file: File

    /**
     * Create transport from an existing File.
     */
    public init(file: File) {
        this.file = file
    }

    /**
     * Open file by name using ReadWrite mode (create if absent).
     * @param filename path to the file
     * @throws TTransportError(NotOpen) if the file cannot be opened
     */
    public init(filename: String) {
        this(Path(filename))
    }

    /**
     * Open file by path using ReadWrite mode (create if absent).
     * @param path filesystem path
     * @throws TTransportException.NOT_OPEN if the file cannot be opened
     */
    public init(path: Path) {
        try {
            file = File(path, OpenMode.ReadWrite)
        } catch (_: Exception) {
            throw TTransportException(TTransportException.NOT_OPEN, "Failed to open file")
        }
    }

    /**
     * Create transport from an existing File with configuration.
     */
    public init(config: TConfiguration, file: File) {
        super(config: config)
        this.file = file
    }

    /**
     * Open file by name using ReadWrite mode with configuration.
     * @param filename path to the file
     * @param config configuration for the transport
     * @throws TTransportError(NotOpen) if the file cannot be opened
     */
    public init(config: TConfiguration, filename: String) {
        this(config, Path(filename))
    }

    /**
     * Open file by path using ReadWrite mode with configuration.
     * @param path filesystem path
     * @param config configuration for the transport
     * @throws TTransportException.NOT_OPEN if the file cannot be opened
     */
    public init(config: TConfiguration, path: Path) {
        super(config: config)
        try {
            file = File(path, OpenMode.ReadWrite)
        } catch (_: Exception) {
            throw TTransportException(TTransportException.NOT_OPEN, "Failed to open file")
        }
    }

    /**
     * Whether the underlying file is open.
     */
    public override func isOpen(): Bool {
        !file.isClosed()
    }

    /**
     * Close the file if open.
     */
    public override func close(): Unit {
        if (!file.isClosed()) {
            file.close()
        }
    }

    /**
     * Read up to size bytes; returns empty on EOF.
     */
    public override func read(size: Int32): Data {
        if (size <= 0) {
            return Data()
        }
        ensureReadBytesAvailable(Int64(size))
        var buf: Data = Data(Int64(size), repeat: 0)
        var readBytes: Int32 = 0
        try {
            readBytes = Int32(file.read(buf.toArray()))
        } catch (_: Exception) {
            return Data()
        }
        if (readBytes <= 0) {
            return Data()
        }
        if (readBytes == Int32(buf.size)) {
            return buf
        }
        buf[0..Int64(readBytes)]
    }

    /**
     * Write provided bytes; no-op for empty input.
     *
     * @throws TTransportException - UNKNOWN if the file cannot be written
     */
    public override func write(data: Data): Unit {
        if (data.size == 0) {
            return
        }
        try {
            file.write(data.toArray())
        } catch (_: Exception) {
            throw TTransportException(TTransportException.UNKNOWN, "Failed to write to file")
        }
    }

    /**
     * Flush underlying buffers (std.fs.File flush is a no-op).
     */
    public override func flush(): Unit {
        file.flush()
        super.flush()
    }
}
