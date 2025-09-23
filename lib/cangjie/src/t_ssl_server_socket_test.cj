package thrift4cj

import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPSocketAddress
import stdx.net.tls.TlsSocket
import stdx.net.tls.TlsServerConfig


@Test
class TSSLServerSocketTest {

    @TestCase
    func testClose(): Unit {
        let serverSocket = TcpServerSocket(bindAt: 0)

        let (certs, key) = loadCreds()
        let serverConfig = TlsServerConfig(certs, key)
        let args = TSSLServerSocketTransportArgs()

        let tSslServerSocket = TSSLServerSocket(serverSocket, serverConfig, args)
        @Assert(false, serverSocket.isClosed())

        tSslServerSocket.close()
        @Assert(true, serverSocket.isClosed())
    }

    @TestCase
    func testInterrupt(): Unit {
        let serverSocket = TcpServerSocket(bindAt: 0)

        let (certs, key) = loadCreds()
        let serverConfig = TlsServerConfig(certs, key)
        let args = TSSLServerSocketTransportArgs()

        let tSslServerSocket = TSSLServerSocket(serverSocket, serverConfig, args)
        @Assert(false, serverSocket.isClosed())

        tSslServerSocket.interrupt()
        @Assert(true, serverSocket.isClosed())
    }

    @TestCase
    func testIsClosed(): Unit {
        let serverSocket = TcpServerSocket(bindAt: 0)

        let (certs, key) = loadCreds()
        let serverConfig = TlsServerConfig(certs, key)
        let args = TSSLServerSocketTransportArgs()

        let tSslServerSocket = TSSLServerSocket(serverSocket, serverConfig, args)
        @Assert(false, serverSocket.isClosed())
        @Assert(false, tSslServerSocket.isClosed())

        tSslServerSocket.close()

        @Assert(true, serverSocket.isClosed())
        @Assert(true, tSslServerSocket.isClosed())
    }
}
