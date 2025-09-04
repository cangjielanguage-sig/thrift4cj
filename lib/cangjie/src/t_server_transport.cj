package thrift4cj

import std.net.IPSocketAddress
import std.net.SocketKeepAliveConfig

/**
 * Abstract server transport interface for accepting client connections.
 */
public interface TServerTransport {
    /**
     * Start listening for incoming connections.
     * @throws TTransportException if there's an error starting the server
     */
    func listen(): Unit

    /**
     * Accept incoming connection on the server socket. When there is no incoming connection
     * available: either it should block infinitely in a blocking implementation, either it should
     * return null in a nonblocking implementation.
     *
     * @return new connection or null if no connection available
     * @throws TTransportException if IO error
     */
    func accept(): TTransport

    /**
     * Close the server transport and stop accepting connections.
     */
    func close(): Unit

    /**
     * Optional method implementation. This signals to the server transport that it should break out
     * of any accept() or listen() that it is currently blocked on. This method, if implemented, MUST
     * be thread safe, as it may be called from a different thread context than the other
     * TServerTransport methods.
     */
    func interrupt(): Unit {}
}

/**
 * Abstract base class for server transport arguments.
 */
public abstract class AbstractServerTransportArgs<T> where T <: AbstractServerTransportArgs<T> {
    protected var _backlog: Int32 = 0 // A value of 0 means the default value will be used (currently set at 50)
    protected var _clientTimeout: Int32 = 0
    protected var _bindAddr: ?IPSocketAddress = None
    protected var _maxFrameSize: Int = TConfiguration.DEFAULT_MAX_FRAME_SIZE
    protected var _socketKeepAliveConfig: ?SocketKeepAliveConfig = None
    protected var _socketLinger: ?Duration = None
    protected var _socketNoDelay: Bool = true
    protected var _socketReadTimeout: ?Duration = None
    protected var _socketWriteTimeout: ?Duration = None
    protected var _socketReceiveBufferSize: ?Int64 = None
    protected var _socketSendBufferSize: ?Int64 = None

    /**
     * Set the backlog for the server socket.
     * @param backlog the backlog value
     * @return this instance for method chaining
     */
    public func backlog(backlog: Int32): T {
        this._backlog = backlog
        return (this as T).getOrThrow()
    }

    /**
     * Set the client timeout.
     * @param clientTimeout the timeout value in milliseconds
     * @return this instance for method chaining
     */
    public func clientTimeout(clientTimeout: Int32): T {
        this._clientTimeout = clientTimeout
        return (this as T).getOrThrow()
    }

    /**
     * Set the port to bind to.
     * @param port the port number
     * @return this instance for method chaining
     */
    public func port(port: Int32): T {
        this._bindAddr = IPSocketAddress("127.0.0.1", UInt16(port))
        return (this as T).getOrThrow()
    }

    /**
     * Set the bind address.
     * @param bindAddr the address string in format "host:port"
     * @return this instance for method chaining
     */
    public func bindAddr(bindAddr: IPSocketAddress): T {
        this._bindAddr = bindAddr
        return (this as T).getOrThrow()
    }

    /**
     * Set the maximum frame size.
     * @param maxFrameSize the maximum frame size in bytes
     * @return this instance for method chaining
     */
    public func maxFrameSize(maxFrameSize: Int): T {
        this._maxFrameSize = maxFrameSize
        return (this as T).getOrThrow()
    }

    /**
     * Set the socket keep-alive configuration.
     * @param socketKeepAliveConfig the keep-alive configuration
     * @return this instance for method chaining
     */
    public func socketKeepAliveConfig(socketKeepAliveConfig: SocketKeepAliveConfig): T {
        this._socketKeepAliveConfig = socketKeepAliveConfig
        return (this as T).getOrThrow()
    }

    /**
     * Set the socket linger duration.
     * @param socketLinger the linger duration
     * @return this instance for method chaining
     */
    public func socketLinger(socketLinger: Duration): T {
        this._socketLinger = socketLinger
        return (this as T).getOrThrow()
    }

    /**
     * Set whether to enable TCP_NODELAY.
     * @param socketNoDelay true to enable TCP_NODELAY, false to disable
     * @return this instance for method chaining
     */
    public func socketNoDelay(socketNoDelay: Bool): T {
        this._socketNoDelay = socketNoDelay
        return (this as T).getOrThrow()
    }

    /**
     * Set the socket read timeout.
     * @param socketReadTimeout the read timeout duration
     * @return this instance for method chaining
     */
    public func socketReadTimeout(socketReadTimeout: Duration): T {
        this._socketReadTimeout = socketReadTimeout
        return (this as T).getOrThrow()
    }

    /**
     * Set the socket write timeout.
     * @param socketWriteTimeout the write timeout duration
     * @return this instance for method chaining
     */
    public func socketWriteTimeout(socketWriteTimeout: Duration): T {
        this._socketWriteTimeout = socketWriteTimeout
        return (this as T).getOrThrow()
    }

    /**
     * Set the socket receive buffer size.
     * @param socketReceiveBufferSize the receive buffer size in bytes
     * @return this instance for method chaining
     */
    public func socketReceiveBufferSize(socketReceiveBufferSize: Int64): T {
        this._socketReceiveBufferSize = socketReceiveBufferSize
        return (this as T).getOrThrow()
    }

    /**
     * Set the socket send buffer size.
     * @param socketSendBufferSize the send buffer size in bytes
     * @return this instance for method chaining
     */
    public func socketSendBufferSize(socketSendBufferSize: Int64): T {
        this._socketSendBufferSize = socketSendBufferSize
        return (this as T).getOrThrow()
    }

    /**
     * Get the backlog value.
     * @return the backlog value
     */
    public func getBacklog(): Int32 {
        this._backlog
    }

    /**
     * Get the client timeout value.
     * @return the client timeout value
     */
    public func getClientTimeout(): Int32 {
        this._clientTimeout
    }

    /**
     * Get the bind address.
     * @return the bind address string or None if not set
     */
    public func getBindAddr(): ?IPSocketAddress {
        this._bindAddr
    }

    /**
     * Get the maximum frame size.
     * @return the maximum frame size
     */
    public func getMaxFrameSize(): Int {
        this._maxFrameSize
    }

    /**
     * Get the socket keep-alive configuration.
     * @return the socket keep-alive configuration or None if not set
     */
    public func getSocketKeepAliveConfig(): ?SocketKeepAliveConfig {
        this._socketKeepAliveConfig
    }

    /**
     * Get the socket linger duration.
     * @return the socket linger duration or None if not set
     */
    public func getSocketLinger(): ?Duration {
        this._socketLinger
    }

    /**
     * Get whether TCP_NODELAY is enabled.
     * @return true if TCP_NODELAY is enabled, false otherwise
     */
    public func getSocketNoDelay(): Bool {
        this._socketNoDelay
    }

    /**
     * Get the socket read timeout.
     * @return the socket read timeout duration or None if not set
     */
    public func getSocketReadTimeout(): ?Duration {
        this._socketReadTimeout
    }

    /**
     * Get the socket write timeout.
     * @return the socket write timeout duration or None if not set
     */
    public func getSocketWriteTimeout(): ?Duration {
        this._socketWriteTimeout
    }

    /**
     * Get the socket receive buffer size.
     * @return the socket receive buffer size in bytes or None if not set
     */
    public func getSocketReceiveBufferSize(): ?Int64 {
        this._socketReceiveBufferSize
    }

    /**
     * Get the socket send buffer size.
     * @return the socket send buffer size in bytes or None if not set
     */
    public func getSocketSendBufferSize(): ?Int64 {
        this._socketSendBufferSize
    }
}
