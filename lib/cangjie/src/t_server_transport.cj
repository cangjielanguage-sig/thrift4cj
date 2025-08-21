package thrift4cj

import std.net.IPSocketAddress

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
        this._bindAddr = IPSocketAddress("0.0.0.0", UInt16(port))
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
}
