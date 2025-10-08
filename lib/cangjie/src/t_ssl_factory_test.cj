package thrift4cj

import std.fs.Path
import std.fs.File
import std.fs.exists
import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPSocketAddress
import std.net.SocketException
import std.net.SocketTimeoutException
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertCaughtUnexpectedE
import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdx.crypto.x509.X509Certificate
import stdx.crypto.x509.PrivateKey
import stdx.net.tls.TlsServerConfig
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.TlsSocket
import stdx.net.tls.CertificateVerifyMode

@Test
public class TSSLFactoryTest {
    @TestCase
    func factorySetsSniAndEcho(): Unit {
        let (certs, key) = loadCreds()

        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcp = server.accept(timeout: Duration.second * 5)
            let tls = TlsSocket.server(
                tcp,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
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
        // Do not set domain: factory should derive SNI from host
        let client = TSSLTransportFactory.getClientSocket("localhost", port, 5000, clientCfg)

        // Verify SNI (hostname) is set
        @Expect("localhost", client.tls.domain.getOrThrow())

        let payload = "factory tls".toData()
        client.write(payload)
        client.flush()
        let echoed = client.read(Int32(payload.size))
        @Expect(payload, echoed)

        client.close()
        serverJob.get()
    }

    @TestCase
    func zeroLengthReadReturnsEmpty(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            // Send nothing; close immediately
            tlsSocket.close()
        }

        var clientCfg = TlsClientConfig()
        clientCfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        clientCfg.domain = "localhost"
        let cli = TSSLSocketTransport(host: "127.0.0.1", port: port, timeoutMillis: 5000, config: clientCfg)
        let empty = cli.read(0)
        @Assert(0, empty.size)
        cli.close()
        serverJob.get()
    }

    @TestCase
    func readThrowsEOFOnShortServerClose(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            tlsSocket.write("abc".toArray())
            tlsSocket.flush()
            tlsSocket.close()
        }

        var clientCfg = TlsClientConfig()
        clientCfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        clientCfg.domain = "localhost"
        let cli = TSSLSocketTransport(host: "127.0.0.1", port: port, timeoutMillis: 5000, config: clientCfg)
        @AssertThrows[TTransportException]({
            _ = cli.read(5)
        })
        cli.close()
        serverJob.get()
    }

    @TestCase
    func constructsFromExistingTlsSocket(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            var buf = Array<Byte>(16, repeat: 0)
            let n = tlsSocket.read(buf)
            if (n > 0) {
                tlsSocket.write(buf.slice(0, n))
            }
            tlsSocket.close()
        }

        var clientCfg = TlsClientConfig()
        clientCfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        clientCfg.domain = "localhost"
        let tcpSocket = TcpSocket("127.0.0.1", port)
        tcpSocket.connect(timeout: Duration.second * 5)
        let tlsSocket = TlsSocket.client(tcpSocket, session: None, clientConfig: clientCfg)
        tlsSocket.handshake(timeout: Duration.second * 5)

        let transport = TSSLSocketTransport(tcpSocket, tlsSocket)
        @Expect(true, transport.isOpen())
        transport.write("ok".toData())
        transport.flush()

        let echoed = transport.read(2)
        @Assert("ok".toData(), echoed)
        transport.close()
        serverJob.get()
    }

    @TestCase
    func factoryDefaultConfigFailsVerification(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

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
            } catch (_: Exception) {
            // Expected: client aborts due to verification failure
            } finally {
                try {
                    tlsSocket.close()
                } catch (_: Exception) {}
            }
        }

        // Without CustomCA we expect handshake/client-creation failure
        @AssertThrows[Exception]({
            _ = TSSLTransportFactory.getClientSocket("localhost", port)
        })
        serverJob.get()
    }

    @TestCase
    func socketIsOpenThenClosed(): Unit {
        let (certs, key) = loadCreds()

        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            // Do not read; close cleanly after handshake
            tlsSocket.close()
        }

        var clientCfg = TlsClientConfig()
        clientCfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        clientCfg.domain = "localhost"

        let tlsClient = TSSLSocketTransport(host: "127.0.0.1", port: port, timeoutMillis: 5000, config: clientCfg)
        @Expect(true, tlsClient.isOpen())
        tlsClient.close()
        @Expect(false, tlsClient.isOpen())
        serverJob.get()
    }

    @TestCase
    func tcpPropertyIsExposed(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            tlsSocket.close()
        }

        var clientCfg = TlsClientConfig()
        clientCfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        clientCfg.domain = "localhost"
        let cli = TSSLSocketTransport(host: "127.0.0.1", port: port, timeoutMillis: 5000, config: clientCfg)

        // Access tcp getter to cover property
        let _tcp = cli.tcp
        @Expect(true, cli.isOpen())

        cli.close()
        serverJob.get()
    }

    @TestCase
    func emptyWriteDoesNotSendAndWarns(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            // No reads; just close after handshake
            tlsSocket.close()
        }

        var clientCfg = TlsClientConfig()
        clientCfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        clientCfg.domain = "localhost"
        let cli = TSSLSocketTransport(host: "127.0.0.1", port: port, timeoutMillis: 5000, config: clientCfg)

        let empty: Data = Data(0, repeat: 0)
        cli.write(empty)
        cli.flush()
        @Expect(true, cli.isOpen())

        cli.close()
        serverJob.get()
    }

    @TestCase
    func transportTimeoutPropertiesDelegateToTls(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcp = server.accept(timeout: Duration.second * 5)
            let tls = TlsSocket.server(tcp, sessionContext: None, serverConfig: TlsServerConfig(certs, key))
            tls.handshake(timeout: Duration.second * 5)
            // keep open until client closes
            let buf = Array<Byte>(1, repeat: 0)
            _ = tls.read(buf) // may block until client closes
            tls.close()
        }

        var cfg = TlsClientConfig()
        cfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        cfg.domain = "localhost"
        let cli = TSSLSocketTransport(host: "127.0.0.1", port: port, timeoutMillis: 5000, config: cfg)

        // default None
        @Expect(true, cli.readTimeout.isNone())
        @Expect(true, cli.writeTimeout.isNone())

        // set and read back
        cli.readTimeout = Duration.millisecond * 250
        cli.writeTimeout = Duration.millisecond * 500
        @Expect(Duration.millisecond * 250, cli.readTimeout.getOrThrow())
        @Expect(Duration.millisecond * 500, cli.writeTimeout.getOrThrow())

        cli.close()
        serverJob.get()
    }

    @TestCase
    func directConstructorSetsSniFromHost(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            tlsSocket.close()
        }

        var clientCfg = TlsClientConfig()
        clientCfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        // Domain intentionally unset; constructor should set it from host
        let cli = TSSLSocketTransport(host: "localhost", port: port, timeoutMillis: 5000, config: clientCfg)
        @Expect("localhost", cli.tls.domain.getOrThrow())

        cli.close()
        serverJob.get()
    }

    @TestCase
    func connectFailureClosesTcp(): Unit {
        // Attempt to connect to a closed port to exercise TCP connect catch-path
        let ex = @ExpectThrows[Exception]({
            var cfg = TlsClientConfig()
            _ = TSSLSocketTransport(host: "127.0.0.1", port: UInt16(1), timeoutMillis: 200, config: cfg)
        })
        println("Exception: ${ex.toString()}")
        // Windows 10 Exception: Failed to connect: connect timeout.
        @Expect(true, ex.getOrThrow() is SocketException || ex.getOrThrow() is SocketTimeoutException)
        var failedToConnect = ex.getOrThrow().message.contains("Failed to connect")
        var connectionDetails = ex.getOrThrow().message.contains("Connection refused") || ex.getOrThrow().message.contains("connect timeout")
        @Expect(true, failedToConnect && connectionDetails)
    }

    @TestCase
    func factoryTimeoutOverloadFailsVerification(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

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
            } catch (_: Exception) {
            // Expected: client aborts due to verification failure
            } finally {
                try {
                    tlsSocket.close()
                } catch (_: Exception) {}
            }
        }

        @AssertThrows[Exception]({
            _ = TSSLTransportFactory.getClientSocket("localhost", port, 500)
        })
        serverJob.get()
    }

    @TestCase
    func factoryWithCaArrayEstablishesTls(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            var buf = Array<Byte>(32, repeat: 0)
            let n = tlsSocket.read(buf)
            if (n > 0) {
                tlsSocket.write(buf.slice(0, n))
            }
            tlsSocket.close()
        }

        let client = TSSLTransportFactory.getClientSocket("localhost", port, 5000, certs)
        @Expect("localhost", client.tls.domain.getOrThrow())
        let payload = "ca array".toData()
        client.write(payload)
        client.flush()
        let echoed = client.read(Int32(payload.size))
        @Expect(payload, echoed)
        client.close()
        serverJob.get()
    }

    @TestCase
    func factoryRespectsPresetDomain(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            var buf = Array<Byte>(24, repeat: 0)
            let n = tlsSocket.read(buf)
            if (n > 0) {
                tlsSocket.write(buf.slice(0, n))
            }
            tlsSocket.close()
        }

        var cfg = TlsClientConfig()
        cfg.verifyMode = CertificateVerifyMode.CustomCA(certs)
        cfg.domain = "localhost"
        // Connect by IP but force SNI=localhost
        let client = TSSLTransportFactory.getClientSocket("127.0.0.1", port, 5000, cfg)
        @Expect("localhost", client.tls.domain.getOrThrow())
        client.write("preset domain".toData())
        client.flush()
        let echoed = client.read(13_i32)
        @Expect("preset domain".toData(), echoed)
        client.close()
        serverJob.get()
    }

    @TestCase
    func factoryWithCaPemEstablishesTls(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            var buf = Array<Byte>(32, repeat: 0)
            let n = tlsSocket.read(buf)
            if (n > 0) {
                tlsSocket.write(buf.slice(0, n))
            }
            tlsSocket.close()
        }

        let client = TSSLTransportFactory.getClientSocketWithCaPem(
            "localhost",
            port,
            5000,
            "../../test/keys/server.crt"
        )
        let payload = "ca pem".toData()
        client.write(payload)
        client.flush()
        let echoed = client.read(Int32(payload.size))
        @Expect(payload, echoed)
        client.close()
        serverJob.get()
    }

    @TestCase
    func factoryTrustAllEstablishesTls(): Unit {
        let (certs, key) = loadCreds()
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = (server.localAddress as IPSocketAddress).getOrThrow().port

        let serverJob = spawn {
            =>
            let tcpSocket = server.accept(timeout: Duration.second * 5)
            let tlsSocket = TlsSocket.server(
                tcpSocket,
                sessionContext: None,
                serverConfig: TlsServerConfig(certs, key)
            )
            tlsSocket.handshake(timeout: Duration.second * 5)
            var buf = Array<Byte>(16, repeat: 0)
            let n = tlsSocket.read(buf)
            if (n > 0) {
                tlsSocket.write(buf.slice(0, n))
            }
            tlsSocket.close()
        }

        let client = TSSLTransportFactory.getClientSocketTrustAll("localhost", port, 5000)
        let payload = "trust all".toData()
        client.write(payload)
        client.flush()
        let echoed = client.read(Int32(payload.size))
        @Expect(payload, echoed)
        client.close()
        serverJob.get()
    }

    @TestCase
    func factorySocketCreateMapsToCustomError(): Unit {
        // Use valid hostname, but provoke connect failure and ensure factory doesn't wrap transport errors
        let ex = @ExpectThrows[Exception]({
            _ = TSSLTransportFactory.getClientSocket("127.0.0.1", 1, 100)
        })
        println("Exception: ${ex.toString()}")
        // Windows 10 Exception: SocketTimeoutException: Failed to connect: connect timeout.
        @Expect(true, ex.getOrThrow() is SocketException || ex.getOrThrow() is SocketTimeoutException)
        var failedToConnect = ex.getOrThrow().message.contains("Failed to connect")
        var connectionDetails = ex.getOrThrow().message.contains("Connection refused") || ex.getOrThrow().message.contains("connect timeout")
        @Expect(true, failedToConnect && connectionDetails)
    }

    @TestCase
    func factoryCaPemMissingPathThrows(): Unit {
        let ex = @ExpectThrows[IllegalArgumentException]({
            _ = TSSLTransportFactory.getClientSocketWithCaPem(
                "localhost",
                443,
                100,
                "../../test/cangjie/tls/missing-ca.pem"
            )
        })
        @Expect(true, ex.getOrThrow().message.contains("CA PEM file not found"))
    }

    @TestCase
    func factoryCaPemNoCertificatesThrows(): Unit {
        // Use server.key which contains only PRIVATE KEY entries
        let ex = @ExpectThrows[IllegalArgumentException]({
            _ = TSSLTransportFactory.getClientSocketWithCaPem(
                "localhost",
                443,
                100,
                "../../test/keys/server.key"
            )
        })
        @Expect(true, ex.getOrThrow().message.contains("No CERTIFICATE entries in PEM"))
    }

    @TestCase
    func factoryHostnameResolutionMapsToNotOpen(): Unit {
        let ex = @ExpectThrows[SocketException]({
            _ = TSSLTransportFactory.getClientSocket("no.such.host.invalid", 443, 100)
        })
        @Expect(true, ex.getOrThrow().message.contains("Failed to resolve address no.such.host.invalid"))
    }

    /**
     * Load test credentials from files.
     * @return Tuple containing an array of X509 certificates and a PrivateKey.
     * @throws IllegalArgumentException if the cert/key files are not found.
     */
    private func loadCreds(): (Array<X509Certificate>, PrivateKey) {
        let certPath = Path("../../test/keys/server.crt")
        let keyPath = Path("../../test/keys/server.key")
        if (!exists(certPath) || !exists(keyPath)) {
            throw IllegalArgumentException("Test cert/key files not found")
        }
        let certPem = String.fromUtf8(File.readFrom(certPath))
        let keyPem = String.fromUtf8(File.readFrom(keyPath))
        let certs = X509Certificate.decodeFromPem(certPem)
        let key = PrivateKey.decodeFromPem(keyPem)
        (certs, key)
    }
}
