package thrift4cj

import stdx.net.tls.TlsClientConfig
import stdx.net.tls.CertificateVerifyMode
import std.net.SocketException
import stdx.crypto.x509.X509Certificate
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
 * Factory helpers for creating TLS client transports.
 *
 * Notes:
 * - Caller must explicitly configure certificate verification via TlsClientConfig.verifyMode
 *   (e.g., CustomCA or TrustAll). There is no global CA store.
 * - On connection or handshake failures, this factory throws TTransportException.NOT_OPEN
 *   with a concise message (e.g., "Connect error").
 */
public class TSSLTransportFactory {
    private init() {}

    /**
     * Create a TLS transport with default config and no timeout.
     * The returned transport will use config from defaultClientConfig().
     * Caller should then set verifyMode as needed.
     */
    public static func getClientSocket(host: String, port: UInt16): TSSLSocketTransport {
        getClientSocket(host, port, 0, defaultClientConfig())
    }

    /**
     * Create a TLS transport with timeout (milliseconds) and default config.
     */
    public static func getClientSocket(host: String, port: UInt16, timeoutMillis: Int32): TSSLSocketTransport {
        getClientSocket(host, port, timeoutMillis, defaultClientConfig())
    }

    /**
     * Create a TLS transport with a provided TlsClientConfig.
     * The config must define verifyMode explicitly.
     * If cfg.domain is None, it will be set to host for SNI.
     *
     * @throws TTransportException on connection or TLS handshake failures (NOT_OPEN)
     */
    public static func getClientSocket(
        host: String,
        port: UInt16,
        timeoutMillis: Int32,
        params: TlsClientConfig
    ): TSSLSocketTransport {
        var cfg = params
        if (cfg.domain.isNone()) {
            cfg.domain = host
        }
        try {
            TSSLSocketTransport(host: host, port: port, timeoutMillis: timeoutMillis, config: cfg)
        } catch (e: TTransportException) {
            throw e
        } catch (e: SocketException) {
            throw TTransportException(TTransportException.NOT_OPEN, "Connect error")
        }
    }

    private static func defaultClientConfig(): TlsClientConfig {
        TlsClientConfig()
    }

    /**
     * Convenience: build a client transport using a provided CA certificate chain.
     * The certificates are used as CustomCA to validate the server.
     */
    public static func getClientSocket(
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
     * Convenience: load CA certificates from a PEM file and create a client transport.
     * The PEM should contain one or more CERTIFICATE entries.
     */
    public static func getClientSocketWithCaPem(
        host: String,
        port: UInt16,
        timeoutMillis: Int32,
        caPemPath: String
    ): TSSLSocketTransport {
        let certs = loadCertificatesFromPem(caPemPath)
        getClientSocket(host, port, timeoutMillis, certs)
    }

    /**
     * Explicit TrustAll variant for testing scenarios. Do not use in production.
     */
    public static func getClientSocketTrustAll(host: String, port: UInt16, timeoutMillis: Int32): TSSLSocketTransport {
        var cfg = TlsClientConfig()
        cfg.verifyMode = CertificateVerifyMode.TrustAll
        cfg.domain = host
        getClientSocket(host, port, timeoutMillis, cfg)
    }

    /**
     * Load X509 certificates (CERTIFICATE entries) from a PEM file.
     * @throws IllegalArgumentException if the file is not found or does not contain any CERTIFICATE entries.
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
}
