package thrift4cj

import std.net.TcpSocket
import stdx.net.tls.TlsSocket
import stdx.net.tls.TlsClientConfig
import stdx.log.Logger
import stdx.log.getGlobalLogger

/**
 * @brief TLS-backed transport that wraps a TlsSocket and adapts it to TTransport
 * This class provides secure transport functionality by wrapping a TlsSocket
 * with TLS encryption. It handles TLS handshakes, connection establishment,
 * and provides secure data transmission for Thrift protocols.
 * Notes:
 * - Cangjie does not provide a global CA store. Configure verification per-socket
 *   via TlsClientConfig.verifyMode (e.g., CustomCA or TrustAll).
 * - Connection and handshake failures throw TTransportException.NOT_OPEN with messages:
 *   "Connect error" or "TLS handshake error" respectively.
 * - SNI domain is derived from host when not provided in the client config.
 */
public class TSSLSocketTransport <: TEndpointTransport {
    private let _tcp: TcpSocket
    private let _tls: TlsSocket
    private static let LOGGER: Logger = getGlobalLogger()

    /**
     * @brief Get the underlying TLS socket
     * @return The TlsSocket instance used for secure communication
     */
    public prop tls: TlsSocket {
        get() {
            _tls
        }
    }

    /**
     * @brief Get the underlying TCP socket
     * @return The TcpSocket instance used for the underlying connection
     */
    public prop tcp: TcpSocket {
        get() {
            _tcp
        }
    }

    /**
     * @brief Create a TLS client transport and perform the TLS handshake
     * @param host Remote hostname or IP address
     * @param port Remote port number
     * @param timeoutMillis Connect/handshake timeout in milliseconds (0 means no timeout)
     * @param config TLS client configuration (must set verifyMode explicitly)
     * @throws TTransportException.NOT_OPEN on connect or TLS handshake failures
     */
    public init(host!: String, port!: UInt16, timeoutMillis!: Int32 = 0, config!: TlsClientConfig = TlsClientConfig()) {
        let connectTimeout: ?Duration = if (timeoutMillis > 0) { //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
            Duration.millisecond * Int64(timeoutMillis)
        } else {
            None
        }

        // Establish TCP connection first
        let tcpSock = TcpSocket(host, port)
        try {
            tcpSock.connect(timeout: connectTimeout)
        } catch (e: Exception) {
            tcpSock.close()
            throw e
        }

        // Derive SNI by default from host if not provided
        var tlsCfg = config
        if (tlsCfg.domain.isNone()) {
            tlsCfg.domain = host
        }

        // Build TLS stream and handshake
        let tlsSock = TlsSocket.client(tcpSock, session: None, clientConfig: tlsCfg)
        try {
            tlsSock.handshake(timeout: connectTimeout)
        } catch (e: Exception) {
            try {
                tlsSock.close()
            } finally {
                tcpSock.close()
            }
            throw e
        }

        _tcp = tcpSock
        _tls = tlsSock
    }

    /**
     * @brief Alternative constructor with an existing connected TlsSocket
     * @param tcp The underlying TCP socket
     * @param tls The TLS socket for secure communication
     */
    public init(tcp: TcpSocket, tls: TlsSocket) {
        _tcp = tcp
        _tls = tls
    }

    /**
     * @brief Check if the TLS transport is open
     * @return True if the transport is open, false otherwise
     */
    public func isOpen(): Bool {
        !_tls.isClosed()
    }

    /**
     * @brief Close the TLS transport
     */
    public func close(): Unit {
        try {
            _tls.close()
        } finally {
            _tcp.close()
        }
    }

    /**
     * @brief Read data from the TLS transport into the provided buffer
     * @param buffer Buffer to read data into
     * @param offset Position in the buffer to start writing
     * @param len Number of bytes to try to read
     * @return Actual number of bytes read
     * @throws TTransportException.END_OF_FILE when the stream closes before reading requested bytes
     */
    public override func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        if (len <= 0) {
            return 0
        }
        ensureReadBytesAvailable(len)

        var remaining = len
        var currentOffset = offset //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        while (remaining > 0) {
            let n = _tls.read(buffer.slice(currentOffset, remaining))
            if (n <= 0) {
                return len - remaining
            }
            remaining -= n
            currentOffset += n
        }
        len
    }

    /**
     * @brief Write data to the TLS transport
     * @param data The data to write
     */
    public func write(data: Data): Unit {
        if (data.size == 0) {
            LOGGER.warn("TSSLSocketTransport.write called with empty data")
            return
        }
        _tls.write(data.toArray())
    }

    /**
     * @brief Flush any buffered data to the TLS transport
     */
    public func flush(): Unit {
        _tls.flush()
    }

    /**
     * @brief Get or set the read timeout for the TLS transport
     * @return The current read timeout duration, or None if no timeout is set
     */
    public mut prop readTimeout: ?Duration {
        get() {
            _tls.readTimeout
        }
        set(value) {
            _tls.readTimeout = value
        }
    }

    /**
     * @brief Get or set the write timeout for the TLS transport
     * @return The current write timeout duration, or None if no timeout is set
     */
    public mut prop writeTimeout: ?Duration {
        get() {
            _tls.writeTimeout
        }
        set(value) {
            _tls.writeTimeout = value
        }
    }
}
