package thrift4cj

import std.net.TcpSocket
import std.net.IPSocketAddress
import std.net.SocketTimeoutException
import std.io.BufferedInputStream
import std.io.BufferedOutputStream

/**
 * TSocket implements TTransport using a network socket.
 * This is a simple socket transport for network communication.
 */
public class TSocket <: TStreamTransport {
    private let socket: TcpSocket
    private let timeout: Int32

    /**
     * Constructor with an existing socket
     */
    public init(socket: TcpSocket) {
        this(socket, 0)
    }

    /**
     * Constructor with socket and timeout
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
     * Constructor with socket and configuration
     */
    public init(config: TConfiguration, socket: TcpSocket) {
        this(config, socket, 0)
    }

    /**
     * Constructor with socket, timeout, and configuration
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
     * Get the underlying socket
     */
    public func getSocket(): ?TcpSocket {
        socket
    }

    /**
     * Get the timeout value
     */
    public func getTimeout(): Int32 {
        timeout
    }

    /**
     * Check if the transport is open
     */
    public func isOpen(): Bool {
        return !socket.isClosed()
    }

    /**
     * Open the transport
     */
    public func open(): Unit {
        socket.connect()
    }

    /**
     * Close the transport
     */
    public func close(): Unit {
        socket.close()
    }
}
