package thrift4cj

import std.net.TcpSocket
import std.net.IPSocketAddress
import std.net.SocketTimeoutException
import std.io.BufferedInputStream
import std.io.BufferedOutputStream

/**
 * @brief TSocket implements TTransport using a network socket.
 * This is a simple socket transport for network communication over TCP.
 * Provides timeout control and buffered I/O for efficient data transfer.
 */
public class TSocket <: TStreamTransport {
    private let socket: TcpSocket
    private let timeout: Int32

    /**
     * @brief Constructor with an existing socket.
     * Uses default timeout (no timeout).
     * @param socket The TCP socket to wrap
     */
    public init(socket: TcpSocket) {
        this(socket, 0)
    }

    /**
     * @brief Constructor with socket and timeout.
     * @param socket The TCP socket to wrap
     * @param timeout Read timeout in milliseconds (0 for no timeout)
     */
    public init(socket: TcpSocket, timeout: Int32) {
        super(inputStream: BufferedInputStream(socket), outputStream: BufferedOutputStream(socket))
        this.socket = socket
        this.timeout = timeout
        this.socket.readTimeout = if (timeout > 0) {
            Duration.millisecond * Int64(timeout)
        } else {
            None
        }
    }

    /**
     * @brief Constructor with socket and configuration.
     * Uses default timeout (no timeout).
     * @param config Transport configuration
     * @param socket The TCP socket to wrap
     */
    public init(config: TConfiguration, socket: TcpSocket) {
        this(config, socket, 0)
    }

    /**
     * @brief Constructor with socket, timeout, and configuration.
     * @param config Transport configuration
     * @param socket The TCP socket to wrap
     * @param timeout Read timeout in milliseconds (0 for no timeout)
     */
    public init(config: TConfiguration, socket: TcpSocket, timeout: Int32) {
        super(config, inputStream: BufferedInputStream(socket), outputStream: BufferedOutputStream(socket))
        this.socket = socket
        this.timeout = timeout
        this.socket.readTimeout = if (timeout > 0) {
            Duration.millisecond * Int64(timeout)
        } else {
            None
        }
    }

    /**
     * @brief Get the underlying TCP socket.
     * @return The wrapped TCP socket, or None if not available
     */
    public func getSocket(): ?TcpSocket {
        socket
    }

    /**
     * @brief Get the configured timeout value.
     * @return The read timeout in milliseconds (0 means no timeout)
     */
    public func getTimeout(): Int32 {
        timeout
    }

    /**
     * @brief Check if the transport is open and ready for communication.
     * @return True if the socket is not closed, false otherwise
     */
    public func isOpen(): Bool {
        return !socket.isClosed()
    }

    /**
     * @brief Open the transport by connecting the socket.
     * @throws Exception If the connection fails
     */
    public func open(): Unit {
        let connectTimeout: ?Duration = if (timeout > 0) {
            Duration.millisecond * Int64(timeout)
        } else {
            None
        }
        socket.connect(timeout: connectTimeout)
    }

    /**
     * @brief Close the transport by closing the underlying socket.
     */
    public func close(): Unit {
        super.close()
        socket.close()
    }
}
