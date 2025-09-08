package thrift4cj

import std.net.TcpSocket
import stdx.net.tls.TlsSocket
import stdx.net.tls.TlsClientConfig
import stdx.log.Logger
import stdx.log.getGlobalLogger

/**
 * TLS-backed transport. Wraps a TlsSocket and adapts it to TTransport.
 *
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

    public prop tls: TlsSocket {
        get() {
            _tls
        }
    }

    public prop tcp: TcpSocket {
        get() {
            _tcp
        }
    }

    /**
     * Create a TLS client transport and perform the TLS handshake.
     *
     * @param host remote hostname or IP
     * @param port remote port
     * @param timeoutMillis connect/handshake timeout in milliseconds (0 means no timeout)
     * @param config TLS client configuration (must set verifyMode explicitly)
     * @throws TTransportException.NOT_OPEN on connect or TLS handshake failures
     */
    public init(host!: String, port!: UInt16, timeoutMillis!: Int32 = 0, config!: TlsClientConfig = TlsClientConfig()) {
        let connectTimeout: ?Duration = if (timeoutMillis > 0) {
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
            throw TTransportException(TTransportException.NOT_OPEN, "Connect error")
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
            throw TTransportException(TTransportException.NOT_OPEN, "TLS handshake error")
        }

        _tcp = tcpSock
        _tls = tlsSock
    }

    /**
     * Alternative constructor with an existing connected TlsSocket.
     */
    public init(tcp: TcpSocket, tls: TlsSocket) {
        _tcp = tcp
        _tls = tls
    }

    public func isOpen(): Bool {
        !_tls.isClosed()
    }

    public func close(): Unit {
        try {
            _tls.close()
        } finally {
            _tcp.close()
        }
    }

    /**
     * @throws TTransportException.END_OF_FILE when the stream closes before reading requested bytes
     */
    public func read(size: Int32): Data {
        ensureReadBytesAvailable(Int64(size))

        let buf = Array<Byte>(Int64(size), repeat: 0)
        var remaining = size
        var offset: Int64 = 0
        while (remaining > 0) {
            let n = _tls.read(buf[offset..])
            if (n <= 0) {
                throw TTransportException(TTransportException.END_OF_FILE, "End of file")
            }
            remaining -= Int32(n)
            offset += n
        }
        Data(buf)
    }

    public func write(data: Data): Unit {
        if (data.size == 0) {
            LOGGER.warn("TSSLSocketTransport.write called with empty data")
            return
        }
        _tls.write(data.toArray())
    }

    public func flush(): Unit {
        _tls.flush()
    }

    public mut prop readTimeout: ?Duration {
        get() {
            _tls.readTimeout
        }
        set(value) {
            _tls.readTimeout = value
        }
    }

    public mut prop writeTimeout: ?Duration {
        get() {
            _tls.writeTimeout
        }
        set(value) {
            _tls.writeTimeout = value
        }
    }
}
