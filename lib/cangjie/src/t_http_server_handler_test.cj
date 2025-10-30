package thrift4cj

import std.collection.HashMap
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdx.net.http.Server
import stdx.net.http.ServerBuilder
import stdx.net.http.Client
import stdx.net.http.ClientBuilder
import stdx.net.http.HttpRequestBuilder
import stdx.net.http.HttpResponse
import stdx.log.LogLevel

// cjlint-ignore -start !G.FUN.01
@Test
class THttpServerHandlerTest {
    private static let PORT = 18998_u16

    @TestCase
    func echoesRawBodyWithCompact(): Unit {
        withServer(
            protoFactory: {t => TCompactProtocol(t)},
            clientAction: {
                =>
                let client = ClientBuilder().build()
                // For simplicity, EchoProcessor echoes raw bytes
                let request = HttpRequestBuilder()
                    .post()
                    .url("http://127.0.0.1:${PORT}/rpc")
                    .body("PING".toArray())
                    .build()
                let response = client.send(request)
                @Assert(200, Int32(response.status))
                // Drain response body
                var out: Data = Data()
                let buf: Data = Data(4096, repeat: 0)
                while (true) {
                    let n = response.body.read(buf.toArray())
                    if (n <= 0) {
                        break
                    }
                    out = out.concat(buf.slice(0, n))
                }
                @Assert("PING", String.fromUtf8(out))
            }
        )
    }

    @TestCase
    func returns405OnNonPost(): Unit {
        withServer(
            protoFactory: {t => TCompactProtocol(t)},
            clientAction: {
                =>
                let client = ClientBuilder().build()
                let request = HttpRequestBuilder().get().url("http://127.0.0.1:${PORT}/rpc").build()
                let response = client.send(request)
                @Assert(405, Int32(response.status))
            }
        )
    }

    /**
     * Builds a real Thrift RPC request for method "add" with two i32 args using TCompactProtocol,
     * sends it through THttpHandler backed by CalculatorProcessor, and parses the reply.
     * Steps:
     * - Serialize request: writeMessageBegin("add", CALL, seqId=1), write struct add_args
     *   with fields (1:i32 a, 2:i32 b), then writeMessageEnd().
     * - POST the serialized bytes to /rpc.
     * - Handler invokes CalculatorProcessor which reads args and writes a REPLY with struct
     *   add_result { 0:i32 success }.
     * - Test reads HTTP response body and deserializes it, asserting success == 42.
     */
    @TestCase
    func processesAddRpcWithCompactTransport(): Unit {
        withServer(
            processor: CalculatorProcessor(),
            protoFactory: {t => TCompactProtocol(t)},
            clientAction: {
                =>
                // Build a real Thrift CALL for method "add" with args {1:i32 a, 2:i32 b}
                let transport = TMemoryBufferTransport()
                let response = writeToProtoAndSend(TCompactProtocol(transport), transport)
                @Assert(200, Int32(response.status))

                // Read response body fully
                var out: Data = Data()
                let buf: Data = Data(4096, repeat: 0)
                while (true) {
                    let n = response.body.read(buf.toArray())
                    if (n <= 0) {
                        break
                    }
                    out = out.concat(buf.slice(0, n))
                }

                // Decode and validate header and payload
                let mem = TMemoryBufferTransport(out)
                let proto = TCompactProtocol(mem)
                let (name, msgType, seqId, result) = readFromProto(proto)
                @Assert("add", name)
                @Assert(TMessageType.REPLY, msgType)
                @Assert(1, seqId)
                @Assert(42, result)
            }
        )
    }

    /**
     * Same as processesAddRpcWithCompactTransport, but using TJSONProtocol on both sides.
     * Builds a real Thrift CALL add(7,35) with JSON protocol, posts to /rpc, and asserts success == 42.
     */
    @TestCase
    func processesAddRpcWithJsonTransport(): Unit {
        withServer(
            processor: CalculatorProcessor(),
            protoFactory: {t => TJSONProtocol(t)},
            clientAction: {
                =>
                // Build a real Thrift CALL for method "add" with args {1:i32 a, 2:i32 b}
                let transport = TMemoryBufferTransport()
                let response = writeToProtoAndSend(TJSONProtocol(transport), transport)
                @Assert(200, Int32(response.status))

                // Read response body fully
                var out: Data = Data()
                let buf: Data = Data(4096, repeat: 0)
                while (true) {
                    let n = response.body.read(buf.toArray())
                    if (n <= 0) {
                        break
                    }
                    out = out.concat(buf.slice(0, n))
                }

                // Decode and validate header and payload
                let mem = TMemoryBufferTransport(out)
                let proto = TJSONProtocol(mem)
                let (name, msgType, seqId, result) = readFromProto(proto)
                @Assert("add", name)
                @Assert(TMessageType.REPLY, msgType)
                @Assert(1, seqId)
                @Assert(42, result)
            }
        )
    }

    /**
     * End-to-end test that goes through the full HTTP session transport:
     * - Client uses THTTPSessionTransport + TCompactProtocol to serialize a Thrift CALL add(7,35);
     * - transport.flush() performs HTTP POST to the local server endpoint handled by THttpHandler;
     * - THttpHandler invokes CalculatorProcessor which computes the sum and writes a REPLY;
     * - Client reads the response via the same protocol and asserts the result value (42).
     */
    @TestCase
    func processesAddRpcWithCompactTransportViaHttpClientTransport(): Unit {
        withServer(
            processor: CalculatorProcessor(),
            protoFactory: {t => TCompactProtocol(t)},
            clientAction: {
                =>
                let factory = THttpClientTransportFactory(url: "http://127.0.0.1:${PORT}/rpc")
                let transport = THttpClientTransport(factory)
                let proto = TCompactProtocol(transport)

                writeToProto(proto)

                transport.flush()

                // Read and validate response header and struct name
                let (name, msgType, seqId, result) = readFromProto(proto)
                @Assert("add", name)
                @Assert(TMessageType.REPLY, msgType)
                @Assert(1, seqId)
                @Assert(42, result)
            }
        )
    }
    /**
     * Same as processesAddRpcWithCompactTransportViaHttpClientTransport,
     * but using TJSONProtocol on both sides.
     */
    @TestCase
    func processesAddRpcWithJsonTransportViaHttpClientTransport(): Unit {
        withServer(
            processor: CalculatorProcessor(),
            protoFactory: {t => TJSONProtocol(t)},
            clientAction: {
                =>
                let factory = THttpClientTransportFactory(url: "http://127.0.0.1:${PORT}/rpc")
                let transport = THttpClientTransport(factory)
                let proto = TJSONProtocol(transport)

                writeToProto(proto)

                transport.flush()

                // Read and validate response header and struct name
                let (name, msgType, seqId, result) = readFromProto(proto)
                @Assert("add", name)
                @Assert(TMessageType.REPLY, msgType)
                @Assert(1, seqId)
                @Assert(42, result)
            }
        )
    }

    private func writeToProtoAndSend(proto: TProtocol, transport: TMemoryBufferTransport): HttpResponse { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        writeToProto(proto)
        let requestBody = transport.writeBuffer

        let client = ClientBuilder().build()
        let request = HttpRequestBuilder()
            .post()
            .url("http://127.0.0.1:${PORT}/rpc")
            .body(requestBody.toArray())
            .build()
        client.send(request)
    }

    private func writeToProto(proto: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        proto.writeMessageBegin("add", TMessageType.CALL, 1)
        proto.writeStructBegin("add_args")
        proto.writeFieldInt32(1, "a", 7)
        proto.writeFieldInt32(2, "b", 35)
        proto.writeFieldStop()
        proto.writeStructEnd()
        proto.writeMessageEnd()
    }

    private func readFromProto(proto: TProtocol): (String, TMessageType, Int32, Int32) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (name, msgType, seqId) = proto.readMessageBegin()
        _ = proto.readStructBegin()
        var result: Int32 = 0
        while (true) {
            let field = proto.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            if (field.id == 0 && field.fieldType == TType.I32) {
                result = proto.readInt32()
            } else {
                TProtocolUtil.skip(proto, field.fieldType)
            }
            proto.readFieldEnd()
        }
        proto.readStructEnd()
        proto.readMessageEnd()
        (name, msgType, seqId, result)
    }

    @TestCase
    func returns500OnProcessorException(): Unit {
        withServer(
            processor: FailingProcessor(),
            protoFactory: {t => TCompactProtocol(t)},
            clientAction: {
                =>
                let client = ClientBuilder().build()
                let request = HttpRequestBuilder()
                    .post()
                    .url("http://127.0.0.1:${PORT}/rpc")
                    .body("X".toArray())
                    .build()
                let response = client.send(request)
                @Assert(500, Int32(response.status))
            }
        )
    }

    private func withServer(
        processor!: TProcessor = EchoProcessor(), //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        protoFactory!: (TTransport) -> TProtocol,
        clientAction!: () -> Unit
    ): Unit {
        let distributor = LocalDistributor()
        distributor.register(
            "/rpc",
            THttpServerHandler(
                processor,
                protocolFactory: protoFactory
            )
        )

        let server = ServerBuilder().addr("127.0.0.1").port(PORT).distributor(distributor).build()
        server.logger.level = LogLevel.ERROR
        spawn {server.serve()}
        sleep(3000 * Duration.millisecond)
        try {
            clientAction()
        } finally {
            server.close()
        }
    }
}

/**
 * A simple processor that echoes raw request bytes into the response
 */
private class EchoProcessor <: TProcessor {
    public func process(input: TProtocol, output: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        // Read all available bytes from the underlying transport and write back
        let inTr = input.getTransport()  //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        let outTr = output.getTransport()  //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        let chunk = Array(4096, repeat: 0_u8) //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        while (true) {
            let bytesRead = inTr.read(chunk, 0, 4096)
            if (bytesRead == 0) {
                break
            }
            outTr.write(Data(chunk.slice(0, bytesRead)))
        }
    }
}

/**
 * A processor that always throws
 */
private class FailingProcessor <: TProcessor {
    /**
     * @throws TException
     */
    public func process(_ /* input */ : TProtocol, _ /* output */ : TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        throw TException("boom")
    }
}

/**
 * Simple processor implementation for tests that handles a single RPC method:
 * add(i32 a, i32 b) -> i32. It parses the incoming message/struct using the provided
 * protocol, computes a + b, and returns the result in the standard Thrift REPLY envelope
 * with struct { 0:i32 success }.
 */
private class CalculatorProcessor <: TProcessor {
    /**
     * @throws TException
     */
    public func process(input: TProtocol, output: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (name, msgType, seqId) = input.readMessageBegin()
        if (name != "add" || msgType != TMessageType.CALL) {
            throw TException("Unknown method")
        }
        _ = input.readStructBegin()
        var a: Int32 = 0
        var b: Int32 = 0
        while (true) {
            let field = input.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            if (field.id == 1 && field.fieldType == TType.I32) {
                a = input.readInt32()
            } else if (field.id == 2 && field.fieldType == TType.I32) {
                b = input.readInt32()
            } else {
                TProtocolUtil.skip(input, field.fieldType)
            }
            input.readFieldEnd()
        }
        input.readStructEnd()
        input.readMessageEnd()

        let sum = a + b
        output.writeMessageBegin("add", TMessageType.REPLY, seqId)
        output.writeStructBegin("add_result")
        output.writeFieldBegin(TField("success", TType.I32, 0))
        output.writeInt32(sum)
        output.writeFieldEnd()
        output.writeFieldStop()
        output.writeStructEnd()
        output.writeMessageEnd()
    }
}
// cjlint-ignore -end !G.FUN.01
