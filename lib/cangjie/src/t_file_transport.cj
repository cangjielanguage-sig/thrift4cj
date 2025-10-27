package thrift4cj

import std.fs.File
import std.fs.OpenMode
import std.fs.Path

/**
 * @brief File-backed transport for Thrift operations
 * This transport provides file-based I/O for Thrift protocols, allowing
 * data to be read from and written to files. It extends TEndpointTransport
 * to provide message size tracking and configuration support.
 */
public class TFileTransport <: TEndpointTransport {
    private var file: File

    /**
     * @brief Create transport from an existing File
     * @param file The file object to use for I/O operations
     */
    public init(file: File) {
        this.file = file
    }

    /**
     * @brief Open file by name using ReadWrite mode (create if absent)
     * @param filename Path to the file
     * @throws TTransportException.NOT_OPEN if the file cannot be opened
     */
    public init(filename: String) {
        this(Path(filename))
    }

    /**
     * @brief Open file by path using ReadWrite mode (create if absent)
     * @param path Filesystem path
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
     * @brief Create transport from an existing File with configuration
     * @param config Configuration for the transport
     * @param file The file object to use for I/O operations
     */
    public init(config: TConfiguration, file: File) {
        super(config: config)
        this.file = file
    }

    /**
     * @brief Open file by name using ReadWrite mode with configuration
     * @param filename Path to the file
     * @param config Configuration for the transport
     * @throws TTransportException.NOT_OPEN if the file cannot be opened
     */
    public init(config: TConfiguration, filename: String) {
        this(config, Path(filename))
    }

    /**
     * @brief Open file by path using ReadWrite mode with configuration
     * @param path Filesystem path
     * @param config Configuration for the transport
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
     * @brief Check whether the underlying file is open
     * @return True if the file is open, false otherwise
     */
    public override func isOpen(): Bool {
        !file.isClosed()
    }

    /**
     * @brief Close the file if open
     */
    public override func close(): Unit {
        if (!file.isClosed()) {
            file.close()
        }
    }

    /**
     * @brief Read up to len bytes from the file into the provided buffer
     * @param buffer Buffer to read data into
     * @param offset Position in the buffer to start writing
     * @param len Number of bytes to try to read
     * @return Actual number of bytes read
     */
    public override func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        if (len <= 0) {
            return 0
        }
        ensureReadBytesAvailable(len)

        try {
            let n = file.read(buffer.slice(offset, len))
            return n
        } catch (_: Exception) {
            return 0
        }
    }

    /**
     * @brief Write provided bytes to the file
     * No-op for empty input.
     * @param data The data to write to the file
     * @throws TTransportException.UNKNOWN if the file cannot be written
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
     * @brief Flush underlying buffers
     * Note: std.fs.File flush is a no-op, but this method also calls
     * the parent class flush to reset message size tracking.
     */
    public override func flush(): Unit {
        file.flush()
        super.flush()
    }
}
