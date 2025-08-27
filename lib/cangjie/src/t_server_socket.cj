package thrift4cj

import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPSocketAddress

/**
 * TServerSocket implements TServerTransport using std.net.ServerSocket.
 */
public class TServerSocket <: TServerTransport {
    /**
     * Underlying TcpServerSocket object
     */
    private let serverSocket: TcpServerSocket

    private let args: ServerSocketTransportArgs

    /**
     * Timeout for client sockets from accept
     */
    private var clientTimeout: Int32 = 0

    /**
     * Creates a server socket from underlying socket object
     */
    public init(serverSocket: TcpServerSocket) {
        this(serverSocket, 0)
    }

    /**
     * Creates a server socket from underlying socket object
     */
    public init(serverSocket: TcpServerSocket, clientTimeout: Int32) {
        this(ServerSocketTransportArgs().serverSocket(serverSocket).clientTimeout(clientTimeout))
    }

    /**
     * Creates just a port listening server socket
     */
    public init(port: Int32) {
        this(port, 0)
    }

    /**
     * Creates just a port listening server socket
     */
    public init(port: Int32, clientTimeout: Int32) {
        this(IPSocketAddress("0.0.0.0", UInt16(port)), clientTimeout)
    }

    /**
     * Creates a server socket bound to a specific address
     */
    public init(bindAddr: IPSocketAddress) {
        this(bindAddr, 0)
    }

    /**
     * Creates a server socket bound to a specific address with timeout
     */
    public init(bindAddr: IPSocketAddress, clientTimeout: Int32) {
        this(ServerSocketTransportArgs().bindAddr(bindAddr).clientTimeout(clientTimeout))
    }

    /**
     * Creates a server socket from transport arguments
     */
    public init(args: ServerSocketTransportArgs) {
        this.args = args
        clientTimeout = args.getClientTimeout()
        if (let Some(socket) <- args.getServerSocket()) {
            this.serverSocket = socket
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

    public func listen(): Unit {
        serverSocket.bind()
    }

    public func accept(): TTransport {
        try {
            let result = serverSocket.accept()
            configureSocket(result)
            let socket = TSocket(result, clientTimeout)
            return socket
        } catch (e: Exception) {
            throw TTransportException(TTransportException.NOT_OPEN, "Blocking server's accept() may not return NULL")
        }
    }

    public func close(): Unit {
        serverSocket.close()
    }

    public func interrupt(): Unit {
        close()
    }

    public func isClosed(): Bool {
        serverSocket.isClosed()
    }

    /**
     * Get the underlying server socket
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
