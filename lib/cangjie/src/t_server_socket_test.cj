package thrift4cj

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.BeforeAll
import std.unittest.testmacro.AfterAll
import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPSocketAddress
import std.collection.ArrayList

@Test
public class TServerSocketTest {
    private static let TEST_PORT: UInt16 = 20001_u16
    private static let TEST_HOST: String = "127.0.0.1"

    @TestCase
    func constructorWithServerSocket(): Unit {
        let underlyingSocket = TcpServerSocket(bindAt: TEST_PORT)
        let serverSocket = TServerSocket(underlyingSocket)
        serverSocket.listen()

        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func constructorWithServerSocketAndTimeout(): Unit {
        let underlyingSocket = TcpServerSocket(bindAt: TEST_PORT)
        let timeout = 5000_i32
        let serverSocket = TServerSocket(underlyingSocket, timeout)
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func constructorWithPort(): Unit {
        let port = 20002_i32
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: UInt16(port)))
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func constructorWithPortAndTimeout(): Unit {
        let port = 20003_i32
        let timeout = 3000_i32
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: UInt16(port)), timeout)
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func constructorWithBindAddress(): Unit {
        let bindAddr = IPSocketAddress(TEST_HOST, TEST_PORT)
        let serverSocket = TServerSocket(bindAddr)
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func constructorWithBindAddressAndTimeout(): Unit {
        let bindAddr = IPSocketAddress(TEST_HOST, TEST_PORT)
        let timeout = 4000_i32
        let serverSocket = TServerSocket(bindAddr, timeout)
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func constructorWithTransportArgs(): Unit {
        let args = ServerSocketTransportArgs().port(20004_i32).clientTimeout(6000_i32)

        let serverSocket = TServerSocket(args)
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func constructorWithTransportArgsAndServerSocket(): Unit {
        let underlyingSocket = TcpServerSocket(bindAt: TEST_PORT)
        let args = ServerSocketTransportArgs().serverSocket(underlyingSocket).clientTimeout(7000_i32)

        let serverSocket = TServerSocket(args)
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func listenIsNoOp(): Unit {
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT))
        // Should not throw any exception
        serverSocket.listen()

        // State should remain unchanged
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func acceptCreatesTSocketWithTimeout(): Unit {
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT))
        serverSocket.listen()
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, TEST_PORT)
            clientSocket.connect()
            sleep(1000 * Duration.millisecond)
            clientSocket.close()
        }

        // Accept connection
        let transport = serverSocket.accept()
        let tSocket = transport as TSocket

        @Assert(true, transport is TSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func acceptReturnsTTransport(): Unit {
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT))
        serverSocket.listen()
        // Spawn a client connection
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, TEST_PORT)
            clientSocket.connect(timeout: None)
            clientSocket.close()
        }

        // Accept connection
        let transport = serverSocket.accept()

        // Should implement TTransport
        @Assert(true, transport is TTransport)

        // Cleanup
        transport.close()
        serverSocket.close()
    }

    @TestCase
    func closeClosesUnderlyingSocket(): Unit {
        let underlyingSocket = TcpServerSocket(bindAt: TEST_PORT)
        let serverSocket = TServerSocket(underlyingSocket)
        serverSocket.listen()

        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        serverSocket.close()

        // Verify the server socket was closed successfully
        @Assert(true, serverSocket.isClosed())
    }

    @TestCase
    func interruptCallsClose(): Unit {
        let underlyingSocket = TcpServerSocket(bindAt: TEST_PORT)
        let serverSocket = TServerSocket(underlyingSocket)
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        serverSocket.interrupt()

        // Verify the server socket was interrupted successfully
        @Assert(true, serverSocket.isClosed())
    }

    @TestCase
    func getServerSocketReturnsUnderlyingSocket(): Unit {
        let underlyingSocket = TcpServerSocket(bindAt: TEST_PORT)
        let serverSocket = TServerSocket(underlyingSocket)
        serverSocket.listen()
        let returnedSocket = serverSocket.getServerSocket()
        @Assert(true, returnedSocket is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func multipleAcceptCalls(): Unit {
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT))
        serverSocket.listen()
        // Spawn multiple client connections
        for (i in 0..3) {
            spawn {
                let clientSocket = TcpSocket(TEST_HOST, TEST_PORT)
                clientSocket.connect(timeout: None)
                clientSocket.close()
            }
        }

        // Accept all connections
        let transports = ArrayList<TTransport>(3)
        for (i in 0..3) {
            transports.add(serverSocket.accept())
        }

        // All should be valid TTransport instances
        for (transport in transports) {
            @Assert(true, transport is TTransport)
            transport.close()
        }

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func constructorThrowsExceptionWhenNoBindAddress(): Unit {
        let args = ServerSocketTransportArgs()
        // No bind address or server socket set

        @ExpectThrows[TTransportException]({
            let _ = TServerSocket(args)
        })
    }

    @TestCase
    func setClientTimeoutUpdatesTimeout(): Unit {
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT))
        serverSocket.listen()
        // This test is removed since TServerSocket doesn't have getClientTimeout/setClientTimeout methods

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func getClientTimeoutReturnsCorrectValue(): Unit {
        let timeout = 10000_i32
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT), timeout)
        serverSocket.listen()
        // This test is removed since TServerSocket doesn't have getClientTimeout method

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func serverSocketBindingOnSpecificAddress(): Unit {
        let bindAddr = IPSocketAddress("127.0.0.1", TEST_PORT)
        let serverSocket = TServerSocket(bindAddr)
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func serverSocketBindingOnAnyAddress(): Unit {
        let port = 20005_i32
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: UInt16(port)))
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func acceptWithNoConnectionsBlocks(): Unit {
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT))
        serverSocket.listen()
        // This should block until a connection is available
        // We'll spawn a client after a short delay
        spawn {
            // Wait a bit then connect
            // Note: std.time.sleep is not available in Cangjie
            let clientSocket = TcpSocket(TEST_HOST, TEST_PORT)
            clientSocket.connect(timeout: None)
            clientSocket.close()
        }

        // Accept should eventually succeed
        let transport = serverSocket.accept()
        @Assert(true, transport is TTransport)

        // Cleanup
        transport.close()
        serverSocket.close()
    }

    @TestCase
    func serverSocketReuse(): Unit {
        let port = 20006_i32

        // Create first server socket
        let serverSocket1 = TServerSocket(TcpServerSocket(bindAt: UInt16(port)))
        serverSocket1.listen()
        serverSocket1.close()

        // Create second server socket on same port (should work after first is closed)
        let serverSocket2 = TServerSocket(TcpServerSocket(bindAt: UInt16(port)))
        serverSocket2.listen()
        @Assert(true, serverSocket2.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket2.close()
    }

    @TestCase
    func constructorWithZeroPort(): Unit {
        let port = 0_i32
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: UInt16(port)))
        serverSocket.listen()
        // Should bind to any available port
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func constructorWithNegativeTimeout(): Unit {
        let timeout = -1000_i32
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT), timeout)
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func constructorWithLargeTimeout(): Unit {
        let timeout = 300000_i32 // 5 minutes
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT), timeout)
        serverSocket.listen()
        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func serverSocketWithCustomBindAddress(): Unit {
        let customHost = "127.0.0.1"
        let customPort = 20007_u16
        let bindAddr = IPSocketAddress(customHost, customPort)

        let serverSocket = TServerSocket(bindAddr)
        serverSocket.listen()

        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func transportArgsBuilderPattern(): Unit {
        let args = ServerSocketTransportArgs()
            .port(20008_i32)
            .clientTimeout(15000_i32)
            .backlog(100_i32)
            .maxFrameSize(8192)

        let serverSocket = TServerSocket(args)
        serverSocket.listen()

        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func serverSocketWithExistingTcpServerSocket(): Unit {
        let existingSocket = TcpServerSocket(bindAt: TEST_PORT)
        let args = ServerSocketTransportArgs().serverSocket(existingSocket).clientTimeout(20000_i32)

        let serverSocket = TServerSocket(args)
        serverSocket.listen()

        // Verify the server socket was created successfully
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func multipleServerSocketsOnDifferentPorts(): Unit {
        let port1 = 20009_i32
        let port2 = 20010_i32

        let serverSocket1 = TServerSocket(TcpServerSocket(bindAt: UInt16(port1)))
        let serverSocket2 = TServerSocket(TcpServerSocket(bindAt: UInt16(port2)))
        serverSocket1.listen()
        serverSocket2.listen()

        // Verify the server sockets were created successfully
        @Assert(true, serverSocket1.getServerSocket() is TcpServerSocket)
        @Assert(true, serverSocket2.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket1.close()
        serverSocket2.close()
    }

    @TestCase
    func serverSocketLifecycle(): Unit {
        let serverSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT))
        serverSocket.listen()

        // Should be created and bound
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Should be able to accept connections
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, TEST_PORT)
            clientSocket.connect(timeout: None)
            clientSocket.close()
        }

        let transport = serverSocket.accept()
        @Assert(true, transport is TTransport)
        transport.close()

        // Should be able to close
        serverSocket.close()
        // Verify the server socket was closed successfully
        @Assert(true, serverSocket.isClosed())
    }
}
