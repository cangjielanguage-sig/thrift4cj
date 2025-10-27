package thrift4cj

import std.core.Duration
import std.fs.Path
import std.fs.File
import std.fs.exists
import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPSocketAddress
import std.net.SocketException
import std.net.SocketTimeoutException
import stdx.net.tls.TlsException
import stdx.crypto.x509.X509Certificate
import stdx.crypto.x509.PrivateKey
import stdx.net.tls.TlsServerConfig
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.TlsSocket
import stdx.net.tls.CertificateVerifyMode
import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.failExpect
import std.unittest.expectCaughtUnexpectedE
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

/**
 * Tests for TSSLSocketTransport class
 */
@Test
public class TSSLSocketTransportTest {
    @TestCase
    func testBasicConnectionAndCommunication(): Unit {
        let (certs, key) = loadTestCredentials()

        // Start TLS server using factory
        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21001, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            let transport = sslServer.accept()

            // Echo server
            let data = Array(16, repeat: 0_u8)
            let bytesRead = transport.read(data, 0, 16)
            if (bytesRead > 0) {
                transport.write(Data(data.slice(0, bytesRead)))
            }
        }
        sleep(100 * Duration.millisecond)
        // Create TLS client using factory
        let client = TSSLTransportFactory.getClientSocketWithCerts("127.0.0.1", port, 5000, certs)

        // Test basic communication
        @Assert(true, client.isOpen())

        let testMessage = "Hello TLS World!".toData()
        client.write(testMessage)
        client.flush()
        let response = Array(testMessage.size, repeat: 0_u8)
        let bytesRead = client.read(response, 0, testMessage.size)
        @Assert(testMessage, Data(response.slice(0, bytesRead)) )

        client.close()
        @Assert(false, client.isOpen())

        serverJob.cancel()
    }

    @TestCase
    func testConnectionWithTimeout(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21002, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            sslServer.accept()
        }
        sleep(100 * Duration.millisecond)

        // Test with timeout using factory
        let client = TSSLTransportFactory.getClientSocketWithCerts("127.0.0.1", port, 2000, certs)
        @Assert(true, client.isOpen())
        client.close()

        serverJob.cancel()
    }

    @TestCase
    func testConnectionWithoutTimeout(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21003, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            sslServer.accept()
        }
        sleep(100 * Duration.millisecond)

        // Test without timeout (0 means no timeout) using factory
        let client = TSSLTransportFactory.getClientSocketWithCerts("127.0.0.1", port, 0, certs)
        @Assert(true, client.isOpen())
        client.close()

        serverJob.cancel()
    }

    @TestCase
    func testConnectionWithDefaultConfig(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21004, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            try {
                sslServer.accept()
            } catch (_: TlsException) { //cjlint-ignore !G.ERR.01 // Exceptions should not be discarded without any processing.
            }
        }
        sleep(100 * Duration.millisecond)

        // Test with default config (should fail without proper verification)
        let ex = @ExpectThrows[TlsException]({
            _ = TSSLTransportFactory.getClientSocket("127.0.0.1", port, 2000)
        })
        @Assert(true, ex.getOrThrow().toString().contains("TLS handshake failed"))

        serverJob.cancel()
    }

    @TestCase
    func testConnectionWithTrustAllMode(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21005, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            sslServer.accept()
        }
        sleep(100 * Duration.millisecond)
        // Test with TrustAll mode (for testing only) using factory
        let client = TSSLTransportFactory.getClientSocketTrustAll("127.0.0.1", port, 2000)
        @Assert(true, client.isOpen())
        client.close()

        serverJob.cancel()
    }

    @TestCase
    func testConnectionFailureWithInvalidHost(): Unit {
        let ex = @ExpectThrows[SocketException]({
            _ = TSSLTransportFactory.getClientSocket("invalid.host.that.does.not.exist", 443u16, 1000)
        })
        @Assert(true, ex.getOrThrow().toString().contains("Failed to resolve address invalid.host.that.does.not.exist"))
    }

    @TestCase
    func testReadWriteOperations(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21006, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            let transport = sslServer.accept()

            // Read and echo multiple messages
            for (_ in 0..3) {
                let data = Array(9, repeat: 0_u8)
                let bytesRead = transport.read(data, 0, 9)
                if (bytesRead > 0) {
                    transport.write(Data(data.slice(0, bytesRead)))
                }
            }
        }
        sleep(100 * Duration.millisecond)

        let client = TSSLTransportFactory.getClientSocketWithCerts("127.0.0.1", port, 5000, certs)

        // Test multiple read/write operations
        let messages = ["Message 1", "Message 2", "Message 3"]
        for (message in messages) {
            let data = message.toData()
            client.write(data)
            client.flush()

            let response = Array(data.size, repeat: 0_u8)
            let bytesRead = client.read(response, 0, data.size)
            @Expect(data.size, bytesRead)
            @Assert(data, Data(response.slice(0, bytesRead)))
        }

        client.close()
        serverJob.cancel()
    }

    @TestCase
    func testReadTimeoutConfiguration(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21007, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            sslServer.accept()
        }
        sleep(100 * Duration.millisecond)

        let client = TSSLTransportFactory.getClientSocketWithCerts("127.0.0.1", port, 2000, certs)

        // Test read timeout configuration
        client.readTimeout = Duration.millisecond * 100
        @Assert(Some(Duration.millisecond * 100), client.readTimeout)

        client.close()
        serverJob.cancel()
    }

    @TestCase
    func testWriteTimeoutConfiguration(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21008, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            sslServer.accept()
        }
        sleep(100 * Duration.millisecond)

        let client = TSSLTransportFactory.getClientSocketWithCerts("127.0.0.1", port, 2000, certs)

        // Test write timeout configuration
        client.writeTimeout = Duration.millisecond * 200
        @Assert(Some(Duration.millisecond * 200), client.writeTimeout)

        client.close()
        serverJob.cancel()
    }

    @TestCase
    func testEmptyWriteHandling(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21009, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            sslServer.accept()
        }
        sleep(100 * Duration.millisecond)

        let client = TSSLTransportFactory.getClientSocketWithCerts("127.0.0.1", port, 2000, certs)

        // Test writing empty data (should not throw, just log warning)
        client.write(Data())
        client.flush()

        client.close()
        serverJob.cancel()
    }

    @TestCase
    func testAlternativeConstructor(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21010, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            sslServer.accept()
        }
        sleep(100 * Duration.millisecond)

        // Test alternative constructor with existing sockets
        let tcpSock = TcpSocket("127.0.0.1", port)
        tcpSock.connect(timeout: Duration.second * 5)

        var clientConfig = TlsClientConfig()
        clientConfig.verifyMode = CertificateVerifyMode.CustomCA(certs)
        clientConfig.domain = "localhost"

        let tlsSock = TlsSocket.client(tcpSock, session: None, clientConfig: clientConfig)
        tlsSock.handshake(timeout: Duration.second * 5)

        let client = TSSLSocketTransport(tcpSock, tlsSock)
        @Assert(true, client.isOpen())

        // Test that we can access the underlying sockets
        @Assert(true, client.tcp is TcpSocket)
        @Assert(true, client.tls is TlsSocket)

        client.close()
        serverJob.cancel()
    }

    @TestCase
    func testFactoryWithCaPemFile(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21012, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            sslServer.accept()
        }
        sleep(100 * Duration.millisecond)

        // Test factory method with CA PEM file path
        let client = TSSLTransportFactory.getClientSocketWithCaPem(
            "127.0.0.1",
            port,
            2000,
            "../../test/keys/server.crt"
        )
        @Assert(true, client.isOpen())
        client.close()

        serverJob.cancel()
    }

    @TestCase
    func testFactoryWithCustomConfig(): Unit {
        let (certs, key) = loadTestCredentials()

        let serverConfig = TlsServerConfig(certs, key)
        let sslServer = TSSLTransportFactory.getServerSocket(21013, serverConfig)
        let port = UInt16((sslServer.getServerSocket().localAddress as IPSocketAddress).getOrThrow().port)

        let serverJob = spawn {
            sslServer.listen()
            sslServer.accept()
        }
        sleep(100 * Duration.millisecond)

        // Test factory method with custom TlsClientConfig
        var customConfig = TlsClientConfig()
        customConfig.verifyMode = CertificateVerifyMode.CustomCA(certs)
        customConfig.domain = "localhost"

        let client = TSSLTransportFactory.getClientSocket(
            "127.0.0.1",
            port,
            2000,
            customConfig
        )
        @Assert(true, client.isOpen())
        client.close()

        serverJob.cancel()
    }

    @TestCase
    func testFactoryDefaultMethods(): Unit {
        // Test factory default methods (should fail without proper verification)
        let ex1 = @ExpectThrows[SocketException]({
            _ = TSSLTransportFactory.getClientSocket("127.0.0.1", 21014)
        })
        println("Exception: ${ex1.toString()}")
        // Windows 10 Exception: Failed to connect 10061: No connection could be made because the target machine actively refused it.
        var failedToConnect = ex1.getOrThrow().message.contains("Failed to connect")
        var connectionRefused = ex1.getOrThrow().message.contains("Connection refused") ||
            ex1.getOrThrow().message.contains("actively refused")
        @Assert(true, failedToConnect && connectionRefused)

        let ex2 = @ExpectThrows[Exception]({
            _ = TSSLTransportFactory.getClientSocket("127.0.0.1", 21014, 1000)
        })
        println("Exception: ${ex2.toString()}")
        @Expect(true, ex2.getOrThrow() is SocketException || ex2.getOrThrow() is SocketTimeoutException)
        failedToConnect = ex1.getOrThrow().message.contains("Failed to connect")
        connectionRefused = ex1.getOrThrow().message.contains("Connection refused") ||
            ex1.getOrThrow().message.contains("actively refused")
        @Assert(true, failedToConnect && connectionRefused)
    }

    /**
     * Load test credentials from files.
     *
     * @return Tuple containing an array of X509 certificates and a PrivateKey.
     * @throws IllegalArgumentException if the cert/key files are not found.
     */
    private func loadTestCredentials(): (Array<X509Certificate>, PrivateKey) {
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
