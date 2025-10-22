package thrift4cj

import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPSocketAddress

/**
 * @brief TServerSocket implements TServerTransport using std.net.ServerSocket
 * This class provides a Thrift server transport that binds to a TCP port
 * and accepts incoming client connections. It manages client timeouts
 * and integrates with `ServerSocketTransportArgs` for detailed configuration.
 */
public class TServerSocket <: TServerTransport {
    /**
     * Underlying TcpServerSocket object
     */
    private let serverSocket: TcpServerSocket

    private let args: ServerSocketTransportArgs

    /**
     * @brief Timeout for client sockets from accept
     */
    private var clientTimeout: Int32 = 0

    /**
     * @brief Create a server socket from underlying socket object
     * @param serverSocket The underlying TcpServerSocket to use
     */
    public init(serverSocket: TcpServerSocket) {
        this(serverSocket, 0)
    }

    /**
     * @brief Create a server socket from underlying socket object with client timeout
     * @param serverSocket The underlying TcpServerSocket to use
     * @param clientTimeout Timeout for client connections in milliseconds
     */
    public init(serverSocket: TcpServerSocket, clientTimeout: Int32) {
        this(ServerSocketTransportArgs().serverSocket(serverSocket).clientTimeout(clientTimeout))
    }

    /**
     * @brief Create a server socket listening on a specific port
     * @param port The port number to listen on
     */
    public init(port: UInt16) {
        this(port, 0)
    }

    /**
     * @brief Create a server socket listening on a specific port with client timeout
     * @param port The port number to listen on
     * @param clientTimeout Timeout for client connections in milliseconds
     */
    public init(port: UInt16, clientTimeout: Int32) {
        this(IPSocketAddress("127.0.0.1", port), clientTimeout)
    }

    /**
     * @brief Create a server socket bound to a specific address
     * @param bindAddr The IP address and port to bind to
     */
    public init(bindAddr: IPSocketAddress) {
        this(bindAddr, 0)
    }

    /**
     * @brief Create a server socket bound to a specific address with client timeout
     * @param bindAddr The IP address and port to bind to
     * @param clientTimeout Timeout for client connections in milliseconds
     */
    public init(bindAddr: IPSocketAddress, clientTimeout: Int32) {
        this(ServerSocketTransportArgs().bindAddr(bindAddr).clientTimeout(clientTimeout))
    }

    /**
     * @brief Create a server socket from transport arguments
     * @param args The server socket transport configuration arguments
     * @throws TTransportException NOT_OPEN if no bind address is provided
     */
    public init(args: ServerSocketTransportArgs) {
        this.args = args
        clientTimeout = args.getClientTimeout()
        if (let Some(socket) <- args.getServerSocket()) {
            serverSocket = socket
            return
        }

        /**
         * Make server socket
         */
        if (let Some(bindAddr) <- args.getBindAddr()) {
            serverSocket = TcpServerSocket(bindAt: bindAddr)
        } else {
            throw TTransportException(TTransportException.NOT_OPEN, "No bind address provided")
        }
    }

    /**
     * @brief Start listening for incoming connections
     */
    public func listen(): Unit {
        serverSocket.bind()
    }

    /**
     * @brief Accept an incoming client connection
     * @return A TTransport representing the client connection
     */
    public func accept(): TTransport { //cjlint-ignore !G.ITF.04 // The return type of function is interface, please avoid directly using interface as return type, and Try to constrain the generic type by interface as return type.
        let result = serverSocket.accept()
        let socket = TSocket(result)
        configureSocket(result)
        socket
    }

    /**
     * @brief Close the server socket
     */
    public func close(): Unit {
        serverSocket.close()
    }

    /**
     * @brief Interrupt the server socket (closes it)
     */
    public func interrupt(): Unit {
        close()
    }

    /**
     * @brief Check if the server socket is closed
     * @return True if the socket is closed, false otherwise
     */
    public func isClosed(): Bool {
        serverSocket.isClosed()
    }

    /**
     * @brief Get the underlying server socket
     * @return The underlying TcpServerSocket instance
     */
    public func getServerSocket(): TcpServerSocket {
        serverSocket
    }

    private func configureSocket(socket: TcpSocket) {
        if (let Some(keepAliveConfig) <- args.getSocketKeepAliveConfig()) {
            socket.keepAlive = keepAliveConfig
        }
        if (let Some(linger) <- args.getSocketLinger()) {
            socket.linger = linger
        }
        socket.noDelay = args.getSocketNoDelay()
        if (let Some(readTimeout) <- args.getSocketReadTimeout()) {
            socket.readTimeout = readTimeout
        }
        if (let Some(writeTimeout) <- args.getSocketWriteTimeout()) {
            socket.writeTimeout = writeTimeout
        }
        if (let Some(receiveBufferSize) <- args.getSocketReceiveBufferSize()) {
            socket.receiveBufferSize = receiveBufferSize
        }
        if (let Some(sendBufferSize) <- args.getSocketSendBufferSize()) {
            socket.sendBufferSize = sendBufferSize
        }
    }
}
