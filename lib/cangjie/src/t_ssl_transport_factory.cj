package thrift4cj

import stdx.net.tls.TlsClientConfig
import stdx.net.tls.TlsServerConfig
import stdx.net.tls.CertificateVerifyMode
import std.net.SocketException
import std.net.TcpServerSocket
import std.net.IPSocketAddress
import stdx.crypto.x509.X509Certificate
import stdx.crypto.x509.PrivateKey
import stdx.crypto.x509.Pem
import stdx.crypto.x509.PemEntry
import stdx.crypto.x509.DerBlob
import std.collection.filter
import std.collection.map
import std.collection.collectArray
import std.fs.Path
import std.fs.File
import std.fs.exists

/**
 * @brief Factory helpers for creating TLS client and server transports
 * Provides convenient methods for creating SSL/TLS encrypted Thrift transports
 * for both client and server scenarios. Handles certificate management,
 * configuration, and error handling for secure communications.
 * Notes:
 * - Caller must explicitly configure certificate verification via TlsClientConfig.verifyMode
 *   (e.g., CustomCA or TrustAll). There is no global CA store.
 * - On connection or handshake failures, this factory throws TTransportException.NOT_OPEN
 *   with a concise message (e.g., "Connect error").
 */
public class TSSLTransportFactory {
    private init() {}

    /**
     * @brief Create a TLS transport with default config and no timeout
     * The returned transport will use config from defaultClientConfig().
     * Caller should then set verifyMode as needed.
     * @param host The hostname or IP address to connect to
     * @param port The port number to connect to
     * @return A configured TLS socket transport
     */
    public static func getClientSocket(host: String, port: UInt16): TSSLSocketTransport {
        getClientSocket(host, port, 0, defaultClientConfig())
    }

    /**
     * @brief Create a TLS transport with timeout and default config
     * @param host The hostname or IP address to connect to
     * @param port The port number to connect to
     * @param timeoutMillis Connection timeout in milliseconds
     * @return A configured TLS socket transport
     */
    public static func getClientSocket(host: String, port: UInt16, timeoutMillis: Int32): TSSLSocketTransport {
        getClientSocket(host, port, timeoutMillis, defaultClientConfig())
    }

    /**
     * @brief Create a TLS transport with a provided TlsClientConfig
     * The config must define verifyMode explicitly.
     * If cfg.domain is None, it will be set to host for SNI.
     * @param host The hostname or IP address to connect to
     * @param port The port number to connect to
     * @param timeoutMillis Connection timeout in milliseconds
     * @param params TLS client configuration
     * @return A configured TLS socket transport
     * @throws TTransportException on connection or TLS handshake failures (NOT_OPEN)
     */
    public static func getClientSocket(
        host: String,
        port: UInt16,
        timeoutMillis: Int32,
        params: TlsClientConfig
    ): TSSLSocketTransport {
        var cfg = params
        TSSLSocketTransport(host: host, port: port, timeoutMillis: timeoutMillis, config: cfg)
    }

    /**
     * @brief Get the default TLS client configuration
     * @return A default TlsClientConfig instance
     */
    private static func defaultClientConfig(): TlsClientConfig {
        TlsClientConfig()
    }

    /**
     * @brief Build a client transport using a provided CA certificate chain
     * The certificates are used as CustomCA to validate the server.
     * @param host The hostname or IP address to connect to
     * @param port The port number to connect to
     * @param timeoutMillis Connection timeout in milliseconds
     * @param caCerts Array of CA certificates for server validation
     * @return A configured TLS socket transport with custom CA validation
     */
    public static func getClientSocketWithCerts(
        host: String,
        port: UInt16,
        timeoutMillis: Int32,
        caCerts: Array<X509Certificate>
    ): TSSLSocketTransport {
        var cfg = TlsClientConfig()
        cfg.verifyMode = CertificateVerifyMode.CustomCA(caCerts)
        cfg.domain = host
        getClientSocket(host, port, timeoutMillis, cfg)
    }

    /**
     * @brief Load CA certificates from a PEM file and create a client transport
     * The PEM should contain one or more CERTIFICATE entries.
     * @param host The hostname or IP address to connect to
     * @param port The port number to connect to
     * @param timeoutMillis Connection timeout in milliseconds
     * @param caPemPath Path to the PEM file containing CA certificates
     * @return A configured TLS socket transport with CA validation
     * @throws IllegalArgumentException if the PEM file is not found or contains no certificates
     */
    public static func getClientSocketWithCaPem(
        host: String,
        port: UInt16,
        timeoutMillis: Int32,
        caPemPath: String
    ): TSSLSocketTransport {
        let certs = loadCertificatesFromPem(caPemPath)
        getClientSocketWithCerts(host, port, timeoutMillis, certs)
    }

    /**
     * @brief Create a client transport that trusts all certificates (testing only)
     * Do not use in production.
     * @param host The hostname or IP address to connect to
     * @param port The port number to connect to
     * @param timeoutMillis Connection timeout in milliseconds
     * @return A configured TLS socket transport with trust-all validation
     */
    public static func getClientSocketTrustAll(host: String, port: UInt16, timeoutMillis: Int32): TSSLSocketTransport {
        var cfg = TlsClientConfig()
        cfg.verifyMode = CertificateVerifyMode.TrustAll
        cfg.domain = host
        getClientSocket(host, port, timeoutMillis, cfg)
    }

    /**
     * @brief Load X509 certificates (CERTIFICATE entries) from a PEM file
     * @param path Path to the PEM file
     * @return Array of X509 certificates found in the PEM file
     * @throws IllegalArgumentException if the file is not found or does not contain any CERTIFICATE entries
     */
    private static func loadCertificatesFromPem(path: String): Array<X509Certificate> {
        let p = Path(path)
        if (!exists(p)) {
            throw IllegalArgumentException("CA PEM file not found: ${path}")
        }
        let pemText = String.fromUtf8(File.readFrom(p))
        let pem = Pem.decode(pemText)
        let certs = pem |> filter<PemEntry> {e => e.label == PemEntry.LABEL_CERTIFICATE} |>
            map<PemEntry, X509Certificate> {e => X509Certificate.decodeFromDer(e.body ?? DerBlob())} |> collectArray
        if (certs.isEmpty()) {
            throw IllegalArgumentException("No CERTIFICATE entries in PEM: ${path}")
        }
        certs
    }

    // ========== Server Socket Methods ==========

    /**
     * @brief Get a SSL wrapped TServerSocket bound to the specified port with default TLS server config
     * @param port Server port to bind to
     * @param serverConfig TLS server configuration
     * @return A SSL wrapped TServerSocket
     * @throws TTransportException when failed to create server socket
     */
    public static func getServerSocket(port: UInt16, serverConfig: TlsServerConfig): TSSLServerSocket {
        getServerSocket(port, serverConfig, None)
    }

    /**
     * @brief Get a SSL wrapped TServerSocket bound to the specified port and interface
     * @param port Server port to bind to
     * @param serverConfig TLS server configuration
     * @param ifAddress Interface address to bind to
     * @return A SSL wrapped TServerSocket
     * @throws TTransportException when failed to create server socket
     */
    public static func getServerSocket(
        port: UInt16,
        serverConfig: TlsServerConfig,
        ifAddress: ?IPSocketAddress
    ): TSSLServerSocket {
        return createServer(serverConfig, port, ifAddress, TSSLServerSocketTransportArgs())
    }

    /**
     * @brief Get a configured SSL wrapped TServerSocket with custom transport parameters
     * TSSLTransportParameters are used to set the values for socket configuration and other settings
     * @param port Server port to bind to
     * @param serverConfig TLS server configuration
     * @param ifAddress Interface address to bind to
     * @param params SSL transport parameters for socket configuration
     * @return A SSL wrapped TServerSocket
     * @throws TTransportException when failed to create server socket
     */
    public static func getServerSocket(
        port: UInt16,
        serverConfig: TlsServerConfig,
        ifAddress: ?IPSocketAddress,
        params: TSSLServerSocketTransportArgs
    ): TSSLServerSocket {
        return createServer(serverConfig, port, ifAddress, params)
    }

    /**
     * @brief Create a TLS server socket with the specified configuration
     * @param serverConfig TLS server configuration
     * @param port Server port to bind to
     * @param ifAddress Interface address to bind to (None for localhost)
     * @param params SSL transport parameters for socket configuration
     * @return A configured TLS server socket
     */
    private static func createServer(
        serverConfig: TlsServerConfig,
        port: UInt16,
        ifAddress: ?IPSocketAddress,
        params: TSSLServerSocketTransportArgs
    ): TSSLServerSocket {
        let bindAddr = ifAddress.getOrDefault({=> IPSocketAddress("127.0.0.1", port)})
        let serverSocket = TcpServerSocket(bindAt: bindAddr)

        TSSLServerSocket(
            serverSocket,
            serverConfig,
            params
        )
    }
}
