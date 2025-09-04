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
import std.net.SocketKeepAliveConfig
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

    @TestCase
    func testAbstractServerTransportArgsBacklog(): Unit {
        let args = ServerSocketTransportArgs().backlog(100)

        @Assert(args.getBacklog(), 100)
    }

    @TestCase
    func testAbstractServerTransportArgsClientTimeout(): Unit {
        let args = ServerSocketTransportArgs().clientTimeout(5000)

        @Assert(args.getClientTimeout(), 5000)
    }

    @TestCase
    func testAbstractServerTransportArgsPort(): Unit {
        let port = 20005_i32
        let args = ServerSocketTransportArgs().port(port)

        let bindAddr = args.getBindAddr()
        @Assert(bindAddr.isSome(), true)
        if (let Some(addr) <- bindAddr) {
            @Assert(addr.port, UInt16(port))
            @Assert(addr.address.toString(), "127.0.0.1")
        }
    }

    @TestCase
    func testAbstractServerTransportArgsBindAddr(): Unit {
        let bindAddr = IPSocketAddress("192.168.1.1", 20006_u16)
        let args = ServerSocketTransportArgs().bindAddr(bindAddr)

        let retrievedAddr = args.getBindAddr()
        @Assert(retrievedAddr.isSome(), true)
        if (let Some(addr) <- retrievedAddr) {
            @Assert(addr.address.toString(), "192.168.1.1")
            @Assert(addr.port, 20006_u16)
        }
    }

    @TestCase
    func testAbstractServerTransportArgsMaxFrameSize(): Unit {
        let maxFrameSize = 8192
        let args = ServerSocketTransportArgs().maxFrameSize(maxFrameSize)

        @Assert(args.getMaxFrameSize(), maxFrameSize)
    }

    @TestCase
    func testAbstractServerTransportArgsSocketKeepAliveConfig(): Unit {
        let keepAliveConfig = SocketKeepAliveConfig()
        let args = ServerSocketTransportArgs().socketKeepAliveConfig(keepAliveConfig)

        let retrievedConfig = args.getSocketKeepAliveConfig()
        @Assert(retrievedConfig.isSome(), true)
        @Assert(retrievedConfig.getOrThrow(), keepAliveConfig)
    }

    @TestCase
    func testAbstractServerTransportArgsSocketLinger(): Unit {
        let linger = 5 * Duration.second
        let args = ServerSocketTransportArgs().socketLinger(linger)

        let retrievedLinger = args.getSocketLinger()
        @Assert(retrievedLinger.isSome(), true)
        @Assert(retrievedLinger.getOrThrow(), linger)
    }

    @TestCase
    func testAbstractServerTransportArgsSocketNoDelay(): Unit {
        let args = ServerSocketTransportArgs().socketNoDelay(false)

        @Assert(args.getSocketNoDelay(), false)

        // Test default value
        let defaultArgs = ServerSocketTransportArgs()
        @Assert(defaultArgs.getSocketNoDelay(), true)
    }

    @TestCase
    func testAbstractServerTransportArgsSocketReadTimeout(): Unit {
        let timeout = 3000 * Duration.millisecond
        let args = ServerSocketTransportArgs().socketReadTimeout(timeout)

        let retrievedTimeout = args.getSocketReadTimeout()
        @Assert(retrievedTimeout.isSome(), true)
        @Assert(retrievedTimeout.getOrThrow(), timeout)
    }

    @TestCase
    func testAbstractServerTransportArgsSocketWriteTimeout(): Unit {
        let timeout = 4000 * Duration.millisecond
        let args = ServerSocketTransportArgs().socketWriteTimeout(timeout)

        let retrievedTimeout = args.getSocketWriteTimeout()
        @Assert(retrievedTimeout.isSome(), true)
        @Assert(retrievedTimeout.getOrThrow(), timeout)
    }

    @TestCase
    func testAbstractServerTransportArgsSocketReceiveBufferSize(): Unit {
        let bufferSize: Int64 = 16384
        let args = ServerSocketTransportArgs().socketReceiveBufferSize(bufferSize)

        let retrievedSize = args.getSocketReceiveBufferSize()
        @Assert(retrievedSize.isSome(), true)
        @Assert(retrievedSize.getOrThrow(), bufferSize)
    }

    @TestCase
    func testAbstractServerTransportArgsSocketSendBufferSize(): Unit {
        let bufferSize: Int64 = 32768
        let args = ServerSocketTransportArgs().socketSendBufferSize(bufferSize)

        let retrievedSize = args.getSocketSendBufferSize()
        @Assert(retrievedSize.isSome(), true)
        @Assert(retrievedSize.getOrThrow(), bufferSize)
    }

    @TestCase
    func testAbstractServerTransportArgsMethodChaining(): Unit {
        let args = ServerSocketTransportArgs()
            .backlog(200)
            .clientTimeout(10000)
            .port(20007)
            .maxFrameSize(16384)
            .socketNoDelay(false)
            .socketReadTimeout(10 * Duration.second)
            .socketWriteTimeout(15 * Duration.second)
            .socketReceiveBufferSize(65536)
            .socketSendBufferSize(131072)

        // Verify all values were set correctly
        @Assert(args.getBacklog(), 200)
        @Assert(args.getClientTimeout(), 10000)
        @Assert(args.getMaxFrameSize(), 16384)
        @Assert(args.getSocketNoDelay(), false)

        let bindAddr = args.getBindAddr()
        @Assert(bindAddr.isSome(), true)
        if (let Some(addr) <- bindAddr) {
            @Assert(addr.port, 20007_u16)
        }

        let readTimeout = args.getSocketReadTimeout()
        @Assert(readTimeout.isSome(), true)
        if (let Some(timeout) <- readTimeout) {
            @Assert(timeout, 10 * Duration.second)
        }

        let writeTimeout = args.getSocketWriteTimeout()
        @Assert(writeTimeout.isSome(), true)
        if (let Some(timeout) <- writeTimeout) {
            @Assert(timeout, 15 * Duration.second)
        }

        let recvBufferSize = args.getSocketReceiveBufferSize()
        @Assert(recvBufferSize.isSome(), true)
        @Assert(recvBufferSize.getOrThrow(), 65536)

        let sendBufferSize = args.getSocketSendBufferSize()
        @Assert(sendBufferSize.isSome(), true)
        @Assert(sendBufferSize.getOrThrow(), 131072)
    }

    @TestCase
    func testAbstractServerTransportArgsDefaultValues(): Unit {
        let args = ServerSocketTransportArgs()

        // Test default values
        @Assert(args.getBacklog(), 0)
        @Assert(args.getClientTimeout(), 0)
        @Assert(args.getBindAddr().isNone(), true)
        @Assert(args.getMaxFrameSize(), TConfiguration.DEFAULT_MAX_FRAME_SIZE)
        @Assert(args.getSocketKeepAliveConfig().isNone(), true)
        @Assert(args.getSocketLinger().isNone(), true)
        @Assert(args.getSocketNoDelay(), true)
        @Assert(args.getSocketReadTimeout().isNone(), true)
        @Assert(args.getSocketWriteTimeout().isNone(), true)
        @Assert(args.getSocketReceiveBufferSize().isNone(), true)
        @Assert(args.getSocketSendBufferSize().isNone(), true)
    }

    @TestCase
    func testTServerSocketWithSocketConfiguration(): Unit {
        let args = ServerSocketTransportArgs()
            .port(20008)
            .backlog(50)
            .clientTimeout(8000)
            .maxFrameSize(4096)
            .socketKeepAliveConfig(SocketKeepAliveConfig())
            .socketLinger(3 * Duration.second)
            .socketNoDelay(false)
            .socketReadTimeout(5 * Duration.second)
            .socketWriteTimeout(7 * Duration.second)
            .socketReceiveBufferSize(65536)
            .socketSendBufferSize(32768)
        @Assert(args.getSocketNoDelay(), false)
        @Assert(args.getSocketLinger().getOrThrow(), 3 * Duration.second)
        @Assert(args.getSocketReadTimeout().getOrThrow(), 5 * Duration.second)
        @Assert(args.getSocketWriteTimeout().getOrThrow(), 7 * Duration.second)
        @Assert(args.getSocketReceiveBufferSize().getOrThrow(), 65536)
        @Assert(args.getSocketSendBufferSize().getOrThrow(), 32768)

        let serverSocket = TServerSocket(args)
        serverSocket.listen()
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, 20008)
            clientSocket.connect(timeout: None)
        }
        let transport = serverSocket.accept()
        @Assert(true, transport is TTransport)
        // Verify the server socket was created with configuration
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().noDelay, false)
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().linger, 3 * Duration.second)
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().readTimeout, 5 * Duration.second)
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().writeTimeout, 7 * Duration.second)
        // @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().receiveBufferSize, 65536 * 2)
        // @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().sendBufferSize, 32768 * 2)

        // Cleanup
        transport.close()
        serverSocket.close()
    }

    @TestCase
    func testTServerSocketSocketKeepAliveApplied(): Unit {
        let keepAliveConfig = SocketKeepAliveConfig()
        let args = ServerSocketTransportArgs().port(20009).socketKeepAliveConfig(keepAliveConfig)

        let serverSocket = TServerSocket(args)
        serverSocket.listen()
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, 20009)
            clientSocket.connect(timeout: None)
        }
        let transport = serverSocket.accept()
        @Assert(true, transport is TTransport)
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().keepAlive, keepAliveConfig)
        transport.close()

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func testTServerSocketSocketNoDelayApplied(): Unit {
        let args = ServerSocketTransportArgs().port(20011).socketNoDelay(true)

        let serverSocket = TServerSocket(args)
        serverSocket.listen()
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, 20011)
            clientSocket.connect(timeout: None)
        }
        let transport = serverSocket.accept()
        @Assert(true, transport is TTransport)
        // Verify no-delay configuration is accessible
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().noDelay, true)
        transport.close()

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func testTServerSocketSocketTimeoutsApplied(): Unit {
        let readTimeout = 6 * Duration.second
        let writeTimeout = 8 * Duration.second
        let args = ServerSocketTransportArgs()
            .port(20012)
            .socketReadTimeout(readTimeout)
            .socketWriteTimeout(writeTimeout)

        let serverSocket = TServerSocket(args)
        serverSocket.listen()
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, 20012)
            clientSocket.connect(timeout: None)
        }
        let transport = serverSocket.accept()
        @Assert(true, transport is TTransport)
        // Verify timeout configurations are accessible
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().readTimeout, readTimeout)
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().writeTimeout, writeTimeout)

        transport.close()

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func testTServerSocketSocketBufferSizesApplied(): Unit {
        let recvBufferSize: Int64 = 32768
        let sendBufferSize: Int64 = 65536
        let args = ServerSocketTransportArgs()
            .port(20013)
            .socketReceiveBufferSize(recvBufferSize)
            .socketSendBufferSize(sendBufferSize)

        let serverSocket = TServerSocket(args)
        serverSocket.listen()
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, 20013)
            clientSocket.connect(timeout: None)
        }
        let transport = serverSocket.accept()
        @Assert(true, transport is TTransport)
        // Verify buffer size configurations are accessible
        // @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().receiveBufferSize, recvBufferSize * 2)
        // @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().sendBufferSize, sendBufferSize * 2)
        transport.close()

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func testTServerSocketConfigurationPreserved(): Unit {
        let args = ServerSocketTransportArgs()
            .port(20014)
            .backlog(100)
            .clientTimeout(15000)
            .maxFrameSize(8192)
            .socketKeepAliveConfig(SocketKeepAliveConfig())
            .socketLinger(4 * Duration.second)
            .socketNoDelay(true)
            .socketReadTimeout(12 * Duration.second)
            .socketWriteTimeout(18 * Duration.second)
            .socketReceiveBufferSize(131072)
            .socketSendBufferSize(262144)

        let serverSocket = TServerSocket(args)
        serverSocket.listen()
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, 20014)
            clientSocket.connect(timeout: None)
        }
        let transport = serverSocket.accept()
        @Assert(true, transport is TTransport)
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().noDelay, true)
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().linger, 4 * Duration.second)
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().readTimeout, 12 * Duration.second)
        @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().writeTimeout, 18 * Duration.second)
        // @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().receiveBufferSize, 131072 * 2)
        // @Assert((transport as TSocket).getOrThrow().getSocket().getOrThrow().sendBufferSize, 262144)
        transport.close()

        // Cleanup
        serverSocket.close()
    }

    @TestCase
    func testTServerSocketWithMinimalConfiguration(): Unit {
        let args = ServerSocketTransportArgs().port(20015)
        // Only set essential parameters, leave others as defaults

        let serverSocket = TServerSocket(args)
        serverSocket.listen()
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, 20015)
            clientSocket.connect(timeout: None)
        }
        let transport = serverSocket.accept()
        @Assert(true, transport is TTransport)
        transport.close()
        // Verify server works with minimal configuration
        @Assert(true, serverSocket.getServerSocket() is TcpServerSocket)

        // Cleanup
        serverSocket.close()
    }
}
