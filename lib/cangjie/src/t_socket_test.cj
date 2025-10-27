package thrift4cj

import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.failExpect
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AfterAll
import std.unittest.testmacro.BeforeAll
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.net.TcpSocket
import std.net.TcpServerSocket
import std.net.SocketAddress
import std.net.IPSocketAddress

@Test
public class TSocketTest {
    private static let TEST_PORT: UInt16 = 20000_u16
    private static let TEST_HOST: String = "127.0.0.1"
    private var serverSocket: ?TcpServerSocket = None

    private func getServerSocket(): TcpServerSocket {
        return serverSocket.getOrThrow()
    }

    @BeforeAll
    func setup() {
        spawn {
            serverSocket = TcpServerSocket(bindAt: TEST_PORT)
            getServerSocket().bind()
        }
        sleep(50 * Duration.millisecond)
    }

    @AfterAll
    func teardown() {
        getServerSocket().close()
    }

    @TestCase
    func defaultConstructorSetsDefaultTimeout(): Unit {
        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
        }
        let clientSocket = getServerSocket().accept()
        let socket = TSocket(clientSocket)

        @Assert(0_i32, socket.getTimeout())
        @Assert(true, socket.isOpen())

        // Cleanup
        clientSocket.close()
    }

    @TestCase
    func constructorWithTimeoutSetsTimeout(): Unit {
        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
        }
        let clientSocket = getServerSocket().accept()
        let timeout = 5000_i32
        let socket = TSocket(clientSocket, timeout)

        @Assert(timeout, socket.getTimeout())
        @Assert(true, socket.isOpen())

        // Cleanup
        clientSocket.close()
    }

    @TestCase
    func isOpenAlwaysReturnsTrue(): Unit {
        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
        }
        let clientSocket = getServerSocket().accept()
        let socket = TSocket(clientSocket)

        @Assert(true, socket.isOpen())

        // Even after operations, should still return true
        socket.flush()

        @Assert(true, socket.isOpen())

        // Cleanup
        socket.close()
    }

    @TestCase
    func socketIsOpenedAFterConnect(): Unit {
        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
        }
        let clientSocket = getServerSocket().accept()
        let socket = TSocket(clientSocket)

        // State should remain unchanged
        @Assert(true, socket.isOpen())

        // Cleanup
        clientSocket.close()
    }

    @TestCase
    func closeClosesUnderlyingSocket(): Unit {
        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
        }
        let clientSocket = getServerSocket().accept()
        let socket = TSocket(clientSocket)

        // Socket should be initially "open" from TSocket perspective
        @Assert(true, socket.isOpen())

        socket.close()

        @Assert(false, socket.isOpen())
    }

    @TestCase
    func writeWithEmptyDataIsOK(): Unit {
        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
            // Should not throw any exception
            socket.write([])
            socket.flush()
        }
        let clientSocket = getServerSocket().accept()
        let clientTSocket = TSocket(clientSocket)

        // Cleanup
        clientSocket.close()
    }

    @TestCase
    func readMoreDataThanAvailable(): Unit {
        let testData = dataOf([1, 2, 3, 4, 5])
        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
            socket.write(testData.toArray())
            socket.flush()
        }
        let clientSocket = getServerSocket().accept()
        let clientTSocket = TSocket(clientSocket)

        let result = Array(10, repeat: 0_u8)
        let bytesRead = clientTSocket.read(result, 0, 10)
        @Expect(5_i64, bytesRead)
        @Assert(result[0], 1)
        @Assert(result[1], 2)
        @Assert(result[2], 3)
        @Assert(result[3], 4)
        @Assert(result[4], 5)

        // Cleanup
        clientSocket.close()
    }

    @TestCase
    func readAllReadsCompleteData(): Unit {
        let testData = dataOf([1, 2, 3, 4, 5])
        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
            socket.write(testData.toArray())
            socket.flush()
        }
        let clientSocket = getServerSocket().accept()
        let clientTSocket = TSocket(clientSocket)

        // Read all data on server
        let result = Array(2, repeat: 0_u8)
        var bytesRead = clientTSocket.readAll(result, 0, 2)
        @Expect(2_i64, bytesRead)

        @Expect(testData[0..2], Data(result.slice(0, bytesRead)))
        let remaining = Array(3, repeat: 0_u8)
        bytesRead = clientTSocket.readAll(remaining, 0, 3)
        @Expect(3_i64, bytesRead)
        @Expect(testData[2..], Data(remaining.slice(0, bytesRead)))

        // Cleanup
        clientSocket.close()
    }

    @TestCase
    func largeDataTransfer(): Unit {
        // Create larger test data
        let largeData = createLargeData(1000)

        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
            socket.write(largeData.toArray())
            socket.flush()
        }
        let clientSocket = getServerSocket().accept()
        let clientTSocket = TSocket(clientSocket)

        // Read data on server
        let result = Array(1000, repeat: 0_u8)
        let bytesRead = clientTSocket.read(result, 0, 1000)
        @Expect(1000_i64, bytesRead)

        @Expect(largeData, Data(result.slice(0, bytesRead)))

        // Cleanup
        clientSocket.close()
    }

    @TestCase
    func bidirectionalCommunication(): Unit {
        let clientData = dataOf([1, 2, 3, 4])
        let serverData = dataOf([4, 5, 6])
        let socket = TcpSocket(TEST_HOST, TEST_PORT)
        socket.connect()
        socket.write(clientData.toArray())
        socket.flush()
        let clientSocket = getServerSocket().accept()
        let clientTSocket = TSocket(clientSocket)

        // Client receives from server
        let receivedFromClient = Array(4, repeat: 0_u8)
        let bytesRead = clientTSocket.read(receivedFromClient, 0, 4)
        @Expect(4_i64, bytesRead)
        @Expect(clientData, Data(receivedFromClient.slice(0, bytesRead)))

        // Client sends to server
        clientTSocket.write(serverData)
        clientTSocket.flush()

        // Server receives from client
        let receivedFromServer = Array<UInt8>(3) {_ => 0_u8}
        socket.read(receivedFromServer)
        @Expect(serverData, receivedFromServer.toData())

        // Cleanup
        clientSocket.close()
    }

    /**
     * Creates test data from an array of integers
     */
    private func dataOf(bytes: Array<Int32>): Data {
        var data: Data = Data()
        for (byte in bytes) {
            let byteValue = UInt8(byte % 256)
            let singleByte: Data = Data(1) {_ => byteValue}
            data = data.concat(singleByte)
        }
        data
    }

    /**
     * Creates large test data for testing
     */
    private func createLargeData(size: Int32): Data {
        var data: Data = Data()
        for (i in 0..size) {
            let byteValue = UInt8(i % 256)
            let singleByte: Data = Data(1) {_ => byteValue}
            data = data.concat(singleByte)
        }
        data
    }

    @TestCase
    func testMaxMessageSize(): Unit {
        // Test with custom configuration
        let config = TConfiguration()
        config.setMaxMessageSize(1000)

        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
            socket.write(createLargeData(1100).toArray())
            socket.flush()
        }
        let clientSocket = getServerSocket().accept()
        let transport = TSocket(config, clientSocket)
        let maxSize = transport.getConfiguration().getMaxMessageSize()
        @Assert(maxSize, 1000)

        // Test that reading beyond max size throws exception
        let exception = @ExpectThrows[TTransportException]({
            let read = Array(maxSize + 1, repeat: 0_u8)
            transport.read(read, 0, maxSize + 1)
        })
        @Assert(exception.getOrThrow().getType(), TTransportException.MESSAGE_SIZE_LIMIT)

        // Cleanup
        clientSocket.close()
    }

    @TestCase
    func testConstructorWithSocketAndConfiguration(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(500)
        config.setMaxFrameSize(100)

        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
        }
        let clientSocket = getServerSocket().accept()
        let transport = TSocket(config, clientSocket)

        @Assert(transport.getConfiguration().getMaxMessageSize(), 500)
        @Assert(transport.getConfiguration().getMaxFrameSize(), 100)
        @Assert(transport.getTimeout(), 0)
        @Assert(transport.isOpen(), true)

        // Cleanup
        clientSocket.close()
    }

    @TestCase
    func testConstructorWithSocketTimeoutAndConfiguration(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(1000)
        config.setMaxFrameSize(200)
        let timeout: Int32 = 5000

        try (socket = TcpSocket(TEST_HOST, TEST_PORT)) {
            socket.connect()
        }
        let clientSocket = getServerSocket().accept()
        let transport = TSocket(config, clientSocket, timeout)

        @Assert(transport.getConfiguration().getMaxMessageSize(), 1000)
        @Assert(transport.getConfiguration().getMaxFrameSize(), 200)
        @Assert(transport.getTimeout(), timeout)
        @Assert(transport.isOpen(), true)

        // Cleanup
        clientSocket.close()
    }
}
