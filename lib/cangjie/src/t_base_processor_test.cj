package thrift4cj

import std.collection.HashMap
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.assertEqual
import std.unittest.UnitTestCase
import std.unittest.mock.ConfigureMock
import std.unittest.mock.StubMode
import std.unittest.mock.mock
import std.unittest.mock.ValueListener
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.mock.Matchers
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

/**
 * Test class for TBaseProcessor
 */
@Test
class TBaseProcessorTest {
    private var transport: TByteArrayTransport
    private var protocol: TBinaryProtocol
    private var processor: TestProcessor
    private var service: TestService

    init() {
        this.transport = TByteArrayTransport()
        this.protocol = TBinaryProtocol(this.transport)
        this.service = TestService()
        this.processor = TestProcessor(this.service)
    }

    @TestCase
    func testConstructor(): Unit {
        @Assert(this.processor.getProcessor().getProcessMapView().size, 2)
        @Assert(this.processor.getProcessor().getProcessMapView().contains("testMethod"), true)
    }

    @TestCase
    func testProcessKnownMethod(): Unit {
        // Write a test message
        this.protocol.writeMessageBegin("testMethod", TMessageType.CALL, 1)
        this.protocol.writeFieldBegin(TField(String.empty, TType.I32, 1))
        this.protocol.writeInt32(42)
        this.protocol.writeFieldEnd()
        this.protocol.writeMessageEnd()

        // Process the message
        this.processor.getProcessor().process(this.protocol, this.protocol)

        // Verify response was written
        @Assert(true, this.transport.getSize() > 0)

        // Read and verify response
        let (name, messageType, seqId) = this.protocol.readMessageBegin()
        @Assert("testMethod", name)
        @Assert(TMessageType.REPLY, messageType)
        @Assert(1, seqId)

        let result = this.protocol.readInt32()
        @Assert(84, result) // 42 * 2

        this.protocol.readMessageEnd()
    }

    @TestCase
    func testProcessUnknownMethod(): Unit {
        // Clear transport to start fresh
        this.transport.clear()

        // Write a test message with unknown method
        this.protocol.writeMessageBegin("unknownMethod", TMessageType.CALL, 1)
        this.protocol.writeStructBegin(String.empty)
        this.protocol.writeFieldBegin(TField(String.empty, TType.I32, 1))
        this.protocol.writeInt32(42)
        this.protocol.writeFieldEnd()
        this.protocol.writeFieldStop()
        this.protocol.writeStructEnd()
        this.protocol.writeMessageEnd()

        // Process the message
        this.processor.getProcessor().process(this.protocol, this.protocol)

        // Verify error response was written to output transport
        @Assert(true, this.transport.getSize() > 0)

        // Read and verify error response
        let (name, messageType, seqId) = this.protocol.readMessageBegin()

        // Debug output - check each value separately and see what we actually got
        @Assert("unknownMethod", name)
        @Assert(1, seqId)

        // Now check if it's the expected type - this is where it's failing
        @Assert(TMessageType.EXCEPTION, messageType)

        let exception = TApplicationException.readFrom(this.protocol)
        @Assert(TApplicationException.UNKNOWN_METHOD, exception.getType())
        @Assert("Invalid method name: 'unknownMethod'", exception.message)

        this.protocol.readMessageEnd()
    }

    @TestCase
    func testProcessWithException(): Unit {
        // Clear transport to start fresh
        this.transport.clear()

        // Set service to throw exception
        this.service.setShouldThrowException(true)

        // Write a test message
        this.protocol.writeMessageBegin("testMethod", TMessageType.CALL, 1)
        this.protocol.writeFieldBegin(TField(String.empty, TType.I32, 1))
        this.protocol.writeInt32(42)
        this.protocol.writeFieldEnd()
        this.protocol.writeMessageEnd()

        // Reset read position for processing
        this.transport.reset()

        // Process the message
        this.processor.getProcessor().process(this.protocol, this.protocol)

        // Verify error response was written
        @Assert(true, this.transport.getSize() > 0)

        // Read and verify error response
        let (name, messageType, seqId) = this.protocol.readMessageBegin()
        @Assert("testMethod", name)
        @Assert(TMessageType.EXCEPTION, messageType)
        @Assert(1, seqId)

        let exception = TApplicationException.readFrom(this.protocol)
        @Assert(TApplicationException.INTERNAL_ERROR, exception.getType())

        this.protocol.readMessageEnd()

        // Reset service state
        this.service.setShouldThrowException(false)
    }

    @TestCase
    func testSimpleExceptionWriteAndRead(): Unit {
        // Clear transport to start fresh
        this.transport.clear()

        // Write a simple exception message
        this.protocol.writeMessageBegin("test", TMessageType.EXCEPTION, 1)
        let exception = TApplicationException(TApplicationException.UNKNOWN_METHOD, "Test error")
        exception.write(this.protocol)
        this.protocol.writeMessageEnd()

        let (name, messageType, seqId) = this.protocol.readMessageBegin()
        @Assert("test", name)
        @Assert(TMessageType.EXCEPTION, messageType)
        @Assert(1, seqId)

        let readException = TApplicationException.readFrom(this.protocol)
        @Assert(TApplicationException.UNKNOWN_METHOD, readException.getType())
        @Assert("Test error", readException.message)

        this.protocol.readMessageEnd()
    }

    @TestCase
    func testProcessThrowingException(): Unit {
        let input = mock<TProtocol>(StubMode.ReturnsDefaults)
        @On(input.readMessageBegin()).returns(("testMethodWithException", TMessageType.CALL, -123_i32))

        let output = mock<TProtocol>(StubMode.ReturnsDefaults)
        @On(output.writeString(_)).returns()

        let mockedTransport = mock<TTransport>(StubMode.ReturnsDefaults)
        @On(output.getTransport()).returns(mockedTransport)

        processor.getProcessor().process(input, output)

        Verify.that(
            @Called(output.writeMessageBegin(eq("testMethodWithException"), eq<TMessageType>(TMessageType.EXCEPTION), eq(-123_i32)))
                .once())
        Verify.that(@Called(output.writeStructBegin(eq("TApplicationException"))).once())
        Verify.that(@Called(output.writeFieldBegin(ofType<TField>())).atLeastOnce())
        Verify.that(
            @Called(output.writeString(eq("Error executing method 'testMethodWithException': Test Exception"))).once())
        Verify.that(@Called(output.writeFieldEnd()).atLeastOnce())
        Verify.that(@Called(output.writeMessageEnd()).once())
        Verify.that(@Called(mockedTransport.flush()).once())
    }
}

/**
 * Test implementation that creates a TBaseProcessor directly
 */
class TestProcessor {
    private let processor: TBaseProcessor<TestService>

    init(service: TestService) {
        let testProcessFunction = TestProcessFunction("testMethod")
        this.processor = TBaseProcessor<TestService>(service)
        this.processor.getProcessMapView().add("testMethod", testProcessFunction.process)
        this.processor.getProcessMapView().add("testMethodWithException", processWithThrow)
    }

    func getProcessor(): TBaseProcessor<TestService> {
        this.processor
    }
}

/**
 * Test service interface
 */
class TestService {
    private var shouldThrowException: Bool = false

    func setShouldThrowException(value: Bool): Unit {
        shouldThrowException = value
    }

    /**
     * @throws Exception if shouldThrowException is true
     */
    func processRequest(input: Int32): Int32 {
        if (shouldThrowException) {
            throw Exception("Test exception")
        }
        input * 2
    }
}

class TestProcessFunction <: ProcessFunction<TestService, Int32, Int32> {
    init(methodName: String) {
        super(methodName)
    }

    protected override func processEndpoint(iface: TestService, args: Int32): Int32 {
        iface.processRequest(args)
    }

    protected override func readArgsInstance(iprot: TProtocol): Int32 { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        iprot.readFieldBegin()
        let arg = iprot.readInt32()
        iprot.readFieldEnd()
        arg
    }

    protected override func isOneway(): Bool {
        false
    }
}

/**
 * @throws Exception - test exception
 */
func processWithThrow(_ /* seqid */ : Int32, _ /* iprot */ : TProtocol, _ /* oprot */ : TProtocol, _ /* iface */ : TestService): Unit { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
    throw Exception("Test Exception")
}
