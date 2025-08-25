package thrift4cj

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.HashMap
import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPSocketAddress

/**
 * Test argument class for testMethod
 */
public class SimpleServerTestMethodArgs <: TSerializable<SimpleServerTestMethodArgs> {
    public var value: Int32

    public init(value: Int32) {
        this.value = value
    }

    public init() {
        this.value = 0
    }

    public func write(oprot: TProtocol): Unit {
        oprot.writeStructBegin("SimpleServerTestMethodArgs")
        oprot.writeFieldBegin(TField("value", TType.I32, 1))
        this.value.write(oprot)
        oprot.writeFieldEnd()
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): SimpleServerTestMethodArgs {
        let args = SimpleServerTestMethodArgs()
        iprot.readStructBegin()
        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            match (field.id) {
                case 1 =>
                    if (field.fieldType == TType.I32) {
                        args.value = iprot.readInt32()
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }

                case _ => TProtocolUtil.skip(iprot, field.fieldType.toByte())
            }
            iprot.readFieldEnd()
        }
        iprot.readStructEnd()
        args
    }
}

/**
 * Test result class for testMethod
 */
public class SimpleServerTestMethodResult <: TSerializable<SimpleServerTestMethodResult> {
    public var success: Int32

    public init(success: Int32) {
        this.success = success
    }

    public func write(oprot: TProtocol): Unit {
        oprot.writeStructBegin("SimpleServerTestMethodResult")
        oprot.writeFieldBegin(TField("success", TType.I32, 0))
        this.success.write(oprot)
        oprot.writeFieldEnd()
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): SimpleServerTestMethodResult {
        let result = SimpleServerTestMethodResult(0)
        iprot.readStructBegin()
        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            match (field.id) {
                case 0 =>
                    if (field.fieldType == TType.I32) {
                        result.success = iprot.readInt32()
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }
                case _ => TProtocolUtil.skip(iprot, field.fieldType.toByte())
            }
            iprot.readFieldEnd()
        }
        iprot.readStructEnd()
        result
    }
}

/**
 * Test service implementation
 */
public class SimpleServerTestService {
    private var shouldThrowException: Bool = false

    public init() {}

    public func setShouldThrowException(shouldThrow: Bool): Unit {
        this.shouldThrowException = shouldThrow
    }

    public func testMethod(args: SimpleServerTestMethodArgs): SimpleServerTestMethodResult {
        if (this.shouldThrowException) {
            throw TApplicationException(TApplicationException.INTERNAL_ERROR, "Test exception")
        }
        SimpleServerTestMethodResult(args.value * 2)
    }
}

/**
 * Test process function implementation for testMethod
 */
public class SimpleServerTestMethodProcessFunction <: ProcessFunction<SimpleServerTestService, SimpleServerTestMethodArgs,
    SimpleServerTestMethodResult> {
    public init() {
        super("testMethod")
    }

    protected override func processEndpoint(iface: SimpleServerTestService, args: SimpleServerTestMethodArgs): SimpleServerTestMethodResult {
        iface.testMethod(args)
    }

    protected override func readArgsInstance(iprot: TProtocol): SimpleServerTestMethodArgs {
        SimpleServerTestMethodArgs.read(iprot)
    }

    protected override func isOneway(): Bool {
        false
    }
}

/**
 * Test processor implementation
 */
public class SimpleServerTestProcessor <: TBaseProcessor<SimpleServerTestService> {
    public init(service: SimpleServerTestService,
        processMap: HashMap<String, (Int32, TProtocol, TProtocol, SimpleServerTestService) -> Unit>) {
        super(service, processMap)
    }
}

/**
 * Test class for TSimpleServer
 */
@Test
class TSimpleServerTest {
    private static let TEST_PORT: UInt16 = 30001_u16
    private static let TEST_HOST: String = "127.0.0.1"

    private var serverTransport: TServerSocket = TServerSocket(TcpServerSocket(bindAt: TEST_PORT))
    private var simpleServerTestService: SimpleServerTestService = SimpleServerTestService()
    let processMap = HashMap<String, (Int32, TProtocol, TProtocol, SimpleServerTestService) -> Unit>()
    private var SimpleServerTestProcessor: SimpleServerTestProcessor = SimpleServerTestProcessor(
        this.simpleServerTestService, this.processMap)
    private var serverArgs: ServerArgs = ServerArgs(this.serverTransport)

    init() {
        let testProcessFunction = SimpleServerTestMethodProcessFunction()

        // Add the test method to the process map
        processMap.add(testProcessFunction.getMethodName(), testProcessFunction.process)
    }

    @BeforeAll
    func beforeAll(): Unit {
        // Create server args with test components
        this.serverArgs = ServerArgs(this.serverTransport)
            .setProcessor {client => this.SimpleServerTestProcessor}
            .setTransport {=> TByteArrayTransport()}
            .setProtocol {transport => TBinaryProtocol(transport)}

        this.serverTransport.listen()
    }

    @AfterAll
    func afterAll(): Unit {
        this.serverTransport.close()
    }

    @TestCase
    func testConstructor(): Unit {
        let server = TSimpleServer(this.serverArgs)
        @Assert(false, server.isServing())
        @Assert(false, server.getShouldStop())
    }

    @TestCase
    func testServerStartup(): Unit {
        let port = 30002_u16
        let serverTransport = TServerSocket(TcpServerSocket(bindAt: port))
        let args = ServerArgs(serverTransport)
            .setProcessor {client => this.SimpleServerTestProcessor}
            .setTransport {=> TByteArrayTransport()}
            .setProtocol {transport => TBinaryProtocol(transport)}

        let server = TSimpleServer(args)

        // Start server in background
        spawn {
            server.serve()
        }

        // Give server time to start
        sleep(100 * Duration.millisecond)

        @Assert(true, server.isServing())

        // Stop server
        server.stop()

        // Give server time to stop
        sleep(100 * Duration.millisecond)

        @Assert(false, server.isServing())
    }

    @TestCase
    func testServerStop(): Unit {
        let server = TSimpleServer(this.serverArgs)

        @Assert(false, server.getShouldStop())

        server.stop()

        @Assert(true, server.getShouldStop())
    }

    @TestCase
    func testSetShouldStop(): Unit {
        let server = TSimpleServer(this.serverArgs)

        server.setShouldStop(true)
        @Assert(true, server.getShouldStop())

        server.setShouldStop(false)
        @Assert(false, server.getShouldStop())
    }

    @TestCase
    func testServerWithClientConnection(): Unit {
        let port = 30003_u16
        let serverTransport = TServerSocket(TcpServerSocket(bindAt: port))
        let args = ServerArgs(serverTransport)
            .setProcessor {client => this.SimpleServerTestProcessor}
            .setTransport {=> TByteArrayTransport()}
            .setProtocol {transport => TBinaryProtocol(transport)}

        let server = TSimpleServer(args)

        // Start server in background
        spawn {
            server.serve()
        }

        // Give server time to start
        sleep(100 * Duration.millisecond)

        // Create a client connection
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, port)
            clientSocket.connect(timeout: None)
            sleep(50 * Duration.millisecond)
            clientSocket.close()
        }

        // Give some time for the connection
        sleep(200 * Duration.millisecond)

        // Stop server
        server.stop()

        sleep(100 * Duration.millisecond)

        @Assert(false, server.isServing())
    }

    @TestCase
    func testServerBasicFlow(): Unit {
        let port = 30004_u16
        let serverTransport = TServerSocket(TcpServerSocket(bindAt: port))
        let args = ServerArgs(serverTransport)
            .setProcessor {client => this.SimpleServerTestProcessor}
            .setTransport {=> TByteArrayTransport()}
            .setProtocol {transport => TBinaryProtocol(transport)}

        let server = TSimpleServer(args)

        // Start server in background
        spawn {
            server.serve()
        }

        // Give server time to start
        sleep(100 * Duration.millisecond)

        @Assert(true, server.isServing())

        // Stop server
        server.stop()

        sleep(100 * Duration.millisecond)

        @Assert(false, server.isServing())
    }

    @TestCase
    func testServerInterrupt(): Unit {
        let port = 30005_u16
        let serverTransport = TServerSocket(TcpServerSocket(bindAt: port))
        let args = ServerArgs(serverTransport)
            .setProcessor {client => this.SimpleServerTestProcessor}
            .setTransport {=> TByteArrayTransport()}
            .setProtocol {transport => TBinaryProtocol(transport)}

        let server = TSimpleServer(args)

        // Start server in background
        spawn {
            server.serve()
        }

        // Give server time to start
        sleep(100 * Duration.millisecond)

        // stop the server
        server.stop()

        // Give server time to stop
        sleep(100 * Duration.millisecond)

        @Assert(false, server.isServing())
    }

    @TestCase
    func testMethodInvocationSuccess(): Unit {
        let port = 30006_u16
        let serverTransport = TServerSocket(TcpServerSocket(bindAt: port))
        let args = ServerArgs(serverTransport)
            .setProcessor {client => this.SimpleServerTestProcessor}
            .setTransport {=> TByteArrayTransport()}
            .setProtocol {transport => TBinaryProtocol(transport)}

        let server = TSimpleServer(args)

        // Start server in background
        spawn {
            server.serve()
        }

        // Give server time to start
        sleep(100 * Duration.millisecond)

        // Create a client connection and invoke testMethod
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, port)
            clientSocket.connect(timeout: None)

            // Create client transport and protocol
            let clientTransport = TSocket(clientSocket)
            let clientProtocol = TBinaryProtocol(clientTransport)

            // Write test method call
            clientProtocol.writeMessageBegin("testMethod", TMessageType.CALL, 1)

            // Write arguments
            let testArgs = SimpleServerTestMethodArgs(42)
            testArgs.write(clientProtocol)

            clientProtocol.writeMessageEnd()
            clientTransport.flush()

            // Read response
            let (name, messageType, seqId) = clientProtocol.readMessageBegin()
            @Assert("testMethod", name)
            @Assert(TMessageType.REPLY, messageType)
            @Assert(1, seqId)

            let result = SimpleServerTestMethodResult.read(clientProtocol)
            @Assert(84, result.success) // 42 * 2

            clientProtocol.readMessageEnd()

            clientTransport.close()
        }

        // Give time for the method invocation
        sleep(300 * Duration.millisecond)

        // Stop server
        server.stop()
        sleep(100 * Duration.millisecond)

        @Assert(false, server.isServing())
    }

    @TestCase
    func testMethodInvocationWithException(): Unit {
        let port = 30007_u16
        let serverTransport = TServerSocket(TcpServerSocket(bindAt: port))
        let args = ServerArgs(serverTransport)
            .setProcessor {client => this.SimpleServerTestProcessor}
            .setTransport {=> TByteArrayTransport()}
            .setProtocol {transport => TBinaryProtocol(transport)}

        let server = TSimpleServer(args)

        // Set service to throw exception
        this.simpleServerTestService.setShouldThrowException(true)

        // Start server in background
        spawn {
            server.serve()
        }

        // Give server time to start
        sleep(100 * Duration.millisecond)

        // Create a client connection and invoke testMethod
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, port)
            clientSocket.connect()

            // Create client transport and protocol
            let clientTransport = TSocket(clientSocket)
            let clientProtocol = TBinaryProtocol(clientTransport)

            // Write test method call
            clientProtocol.writeMessageBegin("testMethod", TMessageType.CALL, 1)

            // Write arguments
            let testArgs = SimpleServerTestMethodArgs(42)
            testArgs.write(clientProtocol)

            clientProtocol.writeMessageEnd()
            clientTransport.flush()

            // Read response
            let (name, messageType, seqId) = clientProtocol.readMessageBegin()
            @Assert("testMethod", name)
            @Assert(TMessageType.EXCEPTION, messageType)
            @Assert(1, seqId)

            let exception = TApplicationException.readFrom(clientProtocol)
            @Assert(TApplicationException.INTERNAL_ERROR, exception.getType())
            @Assert("Test exception", exception.message)

            clientProtocol.readMessageEnd()

            clientTransport.close()
        }

        // Give time for the method invocation
        sleep(300 * Duration.millisecond)

        // Reset service state
        this.simpleServerTestService.setShouldThrowException(false)

        // Stop server
        server.stop()
        sleep(100 * Duration.millisecond)

        @Assert(false, server.isServing())
    }

    @TestCase
    func testMethodInvocationMultipleCalls(): Unit {
        let port = 30008_u16
        let serverTransport = TServerSocket(TcpServerSocket(bindAt: port))
        let args = ServerArgs(serverTransport)
            .setProcessor {client => this.SimpleServerTestProcessor}
            .setTransport {=> TByteArrayTransport()}
            .setProtocol {transport => TBinaryProtocol(transport)}

        let server = TSimpleServer(args)

        // Start server in background
        spawn {
            server.serve()
        }

        // Give server time to start
        sleep(100 * Duration.millisecond)

        // Create multiple client connections and invoke testMethod
        for (i in 0..3) {
            spawn {
                let clientSocket = TcpSocket(TEST_HOST, port)
                clientSocket.connect(timeout: None)

                // Create client transport and protocol
                let clientTransport = TSocket(clientSocket)
                let clientProtocol = TBinaryProtocol(clientTransport)

                // Write test method call
                clientProtocol.writeMessageBegin("testMethod", TMessageType.CALL, Int32(i + 1))

                // Write arguments with different values
                let testArgs = SimpleServerTestMethodArgs(Int32(i + 10))
                testArgs.write(clientProtocol)

                clientProtocol.writeMessageEnd()
                clientTransport.flush()

                // Read response
                let (name, messageType, seqId) = clientProtocol.readMessageBegin()
                @Assert("testMethod", name)
                @Assert(TMessageType.REPLY, messageType)
                @Assert(Int32(i + 1), seqId)

                let result = SimpleServerTestMethodResult.read(clientProtocol)
                let expectedValue = Int32(i + 10) * 2
                @Assert(expectedValue, result.success)

                clientProtocol.readMessageEnd()

                clientTransport.close()
            }
        }

        // Give time for all method invocations
        sleep(500 * Duration.millisecond)

        // Stop server
        server.stop()
        sleep(100 * Duration.millisecond)

        @Assert(false, server.isServing())
    }

    @TestCase
    func testMethodInvocationWithInvalidMethod(): Unit {
        let port = 30009_u16
        let serverTransport = TServerSocket(TcpServerSocket(bindAt: port))
        let args = ServerArgs(serverTransport)
            .setProcessor {client => this.SimpleServerTestProcessor}
            .setTransport {=> TByteArrayTransport()}
            .setProtocol {transport => TBinaryProtocol(transport)}

        let server = TSimpleServer(args)

        // Start server in background
        spawn {
            server.serve()
        }

        // Give server time to start
        sleep(100 * Duration.millisecond)

        // Create a client connection and invoke invalid method
        spawn {
            let clientSocket = TcpSocket(TEST_HOST, port)
            clientSocket.connect(timeout: None)

            // Create client transport and protocol
            let clientTransport = TSocket(clientSocket)
            let clientProtocol = TBinaryProtocol(clientTransport)

            // Write invalid method call
            clientProtocol.writeMessageBegin("invalidMethod", TMessageType.CALL, 1)

            // Write some dummy arguments
            clientProtocol.writeStructBegin("DummyArgs")
            clientProtocol.writeFieldStop()
            clientProtocol.writeStructEnd()

            clientProtocol.writeMessageEnd()
            clientTransport.flush()

            // Read response - should get UNKNOWN_METHOD exception
            let (name, messageType, seqId) = clientProtocol.readMessageBegin()
            @Assert("invalidMethod", name)
            @Assert(TMessageType.EXCEPTION, messageType)
            @Assert(1, seqId)

            let exception = TApplicationException.readFrom(clientProtocol)
            @Assert(TApplicationException.UNKNOWN_METHOD, exception.getType())

            clientProtocol.readMessageEnd()

            clientTransport.close()
        }

        // Give time for the method invocation
        sleep(300 * Duration.millisecond)

        // Stop server
        server.stop()
        sleep(100 * Duration.millisecond)

        @Assert(false, server.isServing())
    }
}
