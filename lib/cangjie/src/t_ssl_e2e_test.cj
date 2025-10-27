package thrift4cj

import std.core.Duration
import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPSocketAddress
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.failExpect
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdx.net.tls.TlsServerConfig
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.TlsSocket
import stdx.net.tls.CertificateVerifyMode
import stdx.net.tls.TlsException

/**
 * End-to-end TLS echo using a self-signed certificate provided via files.
 *
 * Provide two files before running tests:
 * - TLS_TEST_CERT_PATH: PEM file with server certificate (self-signed or chain)
 * - TLS_TEST_KEY_PATH: PEM file with matching private key
 *
 * Client verification is configured to trust only the provided cert(s).
 */
@Test
public class TLSE2ETest <: CertAwareAbstractTest {
    @TestCase
    func echoOverTlsSelfSigned(): Unit {
        // Start TCP server on a random port
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = UInt16((server.localAddress as IPSocketAddress).getOrThrow().port)

        // Start TLS server accept in background
        let serverJob = spawn {
            =>
            let tcp = server.accept(timeout: Duration.second * 5)
            let cfg = TlsServerConfig(certs, key)
            let tls = TlsSocket.server(tcp, sessionContext: None, serverConfig: cfg)
            tls.handshake(timeout: Duration.second * 5)
            // Echo one message
            var buf = Array<Byte>(1024, repeat: 0)
            let n = tls.read(buf)
            if (n > 0) {
                tls.write(buf.slice(0, n))
            }
            tls.close()
        }

        // TLS client configured to trust the server self-signed cert
        var clientCfg = TlsClientConfig()
        clientCfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        clientCfg.domain = "localhost"

        let client = TSSLSocketTransport(host: "127.0.0.1", port: port, timeoutMillis: 5000, config: clientCfg)

        let payload = "hello tls".toData()
        client.write(payload)
        client.flush()
        let echoed = Array(payload.size, repeat: 0_u8)
        let bytesRead = client.read(echoed, 0, payload.size)
        @Expect(payload.size, bytesRead)
        @Expect(payload, Data(echoed.slice(0, bytesRead)))

        client.close()
        serverJob.get()
    }

    @TestCase
    func echoOverTlsIpWithPresetSniDomain(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = UInt16((server.localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            =>
            let tcp = server.accept(timeout: Duration.second * 5)
            let cfg = TlsServerConfig(certs, key)
            let tls = TlsSocket.server(tcp, sessionContext: None, serverConfig: cfg)
            tls.handshake(timeout: Duration.second * 5)
            var buf = Array<Byte>(1024, repeat: 0)
            let n = tls.read(buf)
            if (n > 0) {
                tls.write(buf.slice(0, n))
            }
            tls.close()
        }

        var clientCfg = TlsClientConfig()
        clientCfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        clientCfg.domain = "localhost"
        let client = TSSLSocketTransport(host: "127.0.0.1", port: port, timeoutMillis: 5000, config: clientCfg)

        let payload = "e2e preset sni".toData()
        client.write(payload)
        client.flush()
        let echoed = Array(payload.size, repeat: 0_u8)
        let bytesRead = client.read(echoed, 0, payload.size)
        @Expect(payload.size, bytesRead)
        @Expect(payload, Data(echoed.slice(0, bytesRead)))

        client.close()
        serverJob.get()
    }

    @TestCase
    func echoWithoutCustomCAFails(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = UInt16((server.localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            try {
                tlsSocket.handshake(timeout: Duration.second * 5)
            } catch (e: Exception) {
                LOGGER.error(e.message)
            } finally {
                try {
                    tlsSocket.close()
                } catch (e: Exception) {
                    LOGGER.error(e.message)
                }
            }
        }

        var clientCfg = TlsClientConfig()
        clientCfg.domain = "localhost"
        let ex = @ExpectThrows[TlsException]({
            _ = TSSLSocketTransport(host: "127.0.0.1", port: port, timeoutMillis: 2000, config: clientCfg)
        })
        @Expect(true, ex.getOrThrow().toString().contains("TLS handshake failed"))

        serverJob.get()
    }
}
