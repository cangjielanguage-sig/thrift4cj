package thrift4cj

import std.net.TcpServerSocket

/**
 * ServerSocketTransportArgs extends AbstractServerTransportArgs for server socket configuration.
 */
public class ServerSocketTransportArgs <: AbstractServerTransportArgs<ServerSocketTransportArgs> {
    protected var _serverSocket: ?TcpServerSocket = None

    /**
     * Set the server socket.
     * @param serverSocket the server socket to use
     * @return this instance for method chaining
     */
    public func serverSocket(serverSocket: TcpServerSocket): ServerSocketTransportArgs {
        this._serverSocket = serverSocket
        return this
    }

    /**
     * Get the server socket.
     * @return the server socket or None if not set
     */
    public func getServerSocket(): ?TcpServerSocket {
        this._serverSocket
    }
}
