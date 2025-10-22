package thrift4cj

import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPSocketAddress
import stdx.net.tls.TlsSocket
import stdx.net.tls.TlsServerConfig

/**
 * @brief SSL/TLS server socket implementation that wraps a TcpServerSocket with TLS functionality
 * This class provides secure server socket functionality by wrapping a TcpServerSocket
 * with TLS encryption. It handles TLS handshakes, socket configuration, and creates
 * secure transport instances for client connections.
 */
public class TSSLServerSocket <: TServerTransport {
    private let serverSocket: TcpServerSocket
    private let serverConfig: TlsServerConfig
    private let args: TSSLServerSocketTransportArgs

    /**
     * @brief Create a TLS server socket with the specified configuration
     * @param serverSocket The underlying TcpServerSocket to wrap
     * @param serverConfig The TLS server configuration for encryption
     * @param args The SSL server socket transport arguments
     */
    public init(
        serverSocket: TcpServerSocket,
        serverConfig: TlsServerConfig,
        args: TSSLServerSocketTransportArgs
    ) {
        this.serverSocket = serverSocket
        this.serverConfig = serverConfig
        this.args = args
    }

    /**
     * @brief Start listening for incoming TLS connections
     */
    public func listen(): Unit {
        serverSocket.bind()
    }

    /**
     * @brief Accept a TLS connection from the server socket
     * @return A TTransport object representing the TLS connection
     * @throws TTransportException if the connection cannot be accepted
     */
    public func accept(): TTransport { //cjlint-ignore !G.ITF.04 // The return type of function is interface, please avoid directly using interface as return type, and Try to constrain the generic type by interface as return type.
        var tcpSocketOption: ?TcpSocket = Option<TcpSocket>.None
        var tlsSocketOption: ?TlsSocket = Option<TlsSocket>.None
        try {
            tcpSocketOption = serverSocket.accept()
            if (let Some(tcpSocket) <- tcpSocketOption) {
                configureSocket(tcpSocket)

                // Create TLS socket from TCP socket
                tlsSocketOption = TlsSocket.server(tcpSocket, serverConfig: serverConfig)
                if (let Some(tlsSocket) <- tlsSocketOption) {

                    // Perform TLS handshake
                    let handshakeTimeout = if (args.getClientTimeout() > 0) {
                        Duration.millisecond * Int64(args.getClientTimeout())
                    } else {
                        Duration.second * 30 // Default 30 second timeout
                    }
                    tlsSocket.handshake(timeout: handshakeTimeout)

                    if (let Some(rt) <- args.getSocketReadTimeout()) {
                        tlsSocket.readTimeout = rt
                    }
                    if (let Some(wt) <- args.getSocketWriteTimeout()) {
                        tlsSocket.writeTimeout = wt
                    }

                    // Create SSL transport from TLS socket
                    return TSSLSocketTransport(tcpSocket, tlsSocket)
                }
            }
        } catch (e: Exception) {
            try {
                tlsSocketOption?.close()
            } finally {
                tcpSocketOption?.close()
            }
            throw e
        }
        throw TTransportException(TTransportException.NOT_OPEN, "Failed to accept TLS connection")
    }

    /**
     * @brief Close the TLS server socket
     */
    public func close(): Unit {
        serverSocket.close()
    }

    /**
     * @brief Interrupt the TLS server socket (closes it)
     */
    public func interrupt(): Unit {
        close()
    }

    /**
     * @brief Check if the TLS server socket is closed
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
