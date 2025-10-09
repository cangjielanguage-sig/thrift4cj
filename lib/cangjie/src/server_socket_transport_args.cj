package thrift4cj

import std.net.TcpServerSocket

/**
 * @brief ServerSocketTransportArgs extends AbstractServerTransportArgs for server socket configuration
 * This class provides configuration options for server socket transport in Thrift services.
 * It allows setting and retrieving the underlying TcpServerSocket instance.
 */
public class ServerSocketTransportArgs <: AbstractServerTransportArgs<ServerSocketTransportArgs> {
    protected var _serverSocket: ?TcpServerSocket = None

    /**
     * @brief Set the server socket
     * @param serverSocket the server socket to use
     * @return this instance for method chaining
     */
    public func serverSocket(serverSocket: TcpServerSocket): ServerSocketTransportArgs {
        _serverSocket = serverSocket
        this
    }

    /**
     * @brief Get the server socket
     * @return the server socket or None if not set
     */
    public func getServerSocket(): ?TcpServerSocket {
        _serverSocket
    }

    /**
     * @brief Returns this instance for method chaining
     * @return this instance
     */
    public override func self(): ServerSocketTransportArgs {
        this
    }
}
