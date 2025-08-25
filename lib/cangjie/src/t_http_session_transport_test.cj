package thrift4cj

import std.collection.HashMap
import std.sync.Condition
import std.sync.Mutex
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
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Matchers
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.On
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdx.log.LogLevel
import stdx.net.http.Client
import stdx.net.http.ClientBuilder
import stdx.net.http.HttpContext
import stdx.net.http.HttpHeaders
import stdx.net.http.HttpRequestDistributor
import stdx.net.http.HttpRequestHandler
import stdx.net.http.Server
import stdx.net.http.ServerBuilder

@Test
class THTTPSessionTransportTest {
    private static let PORT = 18999_u16

    @TestCase
    func defaultHeadersWithoutProtocol(): Unit {
        let headers = THTTPSessionFactory.defaultHeaders(None)
        @Assert(headers.get("Content-Type").getOrThrow(), "application/x-thrift")
        @Assert(headers.get("Accept").getOrThrow(), "application/x-thrift")
        @Assert(headers.get("User-Agent").getOrThrow(), "Thrift/Cangjie (Session)")
    }

    @TestCase
    func defaultHeadersWithProtocol(): Unit {
        let headers = THTTPSessionFactory.defaultHeaders("json")
        @Assert(headers.get("Content-Type").getOrThrow(), "application/x-thrift; p=json")
        @Assert(headers.get("Accept").getOrThrow(), "application/x-thrift; p=json")
    }

    @TestCase
    func flushMaps401ToAuthErrorAndClearsResponse(): Unit {
        withServer(
            responseStatus: 401_i32,
            responseBody: "ERR".toArray(),
            clientAction: {
                =>
                let factory = newFactory()
                let called: Box<Bool> = Box<Bool>(false)
                factory.validateResponse = {_, _ => called.value = true}
                let transport = THTTPSessionTransport(factory)

                transport.write("PING".toArray())
                let lock1 = Mutex()
                let cond1 = synchronized(lock1) {
                    lock1.condition()
                }
                let done = Box<Bool>(false)
                let errOpt: Box<?TError> = Box(None)
                transport.flush({
                    _, e => synchronized(lock1) {
                        errOpt.value = e
                        done.value = true
                        cond1.notify()
                    }
                })
                synchronized(lock1) {
                    while (!done.value) {
                        cond1.wait()
                    }
                }

                @Assert(called.value, true)
                @Assert(
                    errOpt.value.getOrThrow().errorCode.thriftErrorCode,
                    HTTPErrorCode.Authentication.thriftErrorCode
                )
                @ExpectThrows[TTransportError]({ _ = transport.readAll(1_i32) })
            }
        )
    }

    @TestCase
    func flushMaps500ToInvalidStatus(): Unit {
        withServer(
            responseStatus: 500_i32,
            responseBody: Data(),
            clientAction: {
                =>
                let transport = THTTPSessionTransport(newFactory())
                let lock2 = Mutex()
                let cond2 = synchronized(lock2) {
                    lock2.condition()
                }
                let done = Box<Bool>(false)
                let errOpt: Box<?TError> = Box(None)
                transport.flush({
                    _, e => synchronized(lock2) {
                        errOpt.value = e
                        done.value = true
                        cond2.notify()
                    }
                })
                synchronized(lock2) {
                    while (!done.value) {
                        cond2.wait()
                    }
                }
                @Assert(
                    errOpt.value.getOrThrow().errorCode.thriftErrorCode,
                    HTTPErrorCode.InvalidStatus(500_i32).thriftErrorCode
                )
            }
        )
    }

    @TestCase
    func syncFlushThrowsOn401(): Unit {
        withServer(
            responseStatus: 401_i32,
            responseBody: Data(),
            clientAction: {
                =>
                let transport = THTTPSessionTransport(newFactory())
                transport.write("PING".toArray())
                @ExpectThrows[THTTPTransportError]({ transport.flush() })
            }
        )
    }

    @TestCase
    func successStagesResponseAndSupportsReads(): Unit {
        withServer(
            responseStatus: 200_i32,
            responseBody: "ABC".toArray(),
            clientAction: {
                =>
                let transport = THTTPSessionTransport(newFactory(protocolName: "json"))
                transport.flush()
                let d1 = transport.read(2_i32)
                @Assert(String.fromUtf8(d1), "AB")
                let d2 = transport.read(5_i32)
                @Assert(String.fromUtf8(d2), "C")
                @ExpectThrows[TTransportError]({ _ = transport.readAll(1_i32) })
            }
        )
    }

    @TestCase
    func requestBodyConcatenatesAndHeadersForwarded(): Unit {
        let captured = Box(HashMap<String, String>())
        withServer(
            responseStatus: 200_i32,
            responseBody: Data(),
            requestHeadersCapture: captured,
            clientAction: {
                =>
                let transport = THTTPSessionTransport(newFactory(protocolName: "cjproto"))
                transport.write("A".toArray())
                transport.write("B".toArray())
                transport.flush()
                @Assert(captured.value.get("content-type").getOrThrow(), "application/x-thrift; p=cjproto")
                @Assert(captured.value.get("accept").getOrThrow(), "application/x-thrift; p=cjproto")
                @Assert(captured.value.get("user-agent").getOrThrow(), "Thrift/Cangjie (Session)")
            }
        )
    }

    @TestCase
    func setupDefaultsForHeadersResetsHeaders(): Unit {
        let factory = newFactory(url: "http://127.0.0.1:1/nowhere")
        factory.setupDefaultsForHeaders("json")
        @Assert(factory.headers.get("Content-Type").getOrThrow(), "application/x-thrift; p=json")
        @Assert(factory.headers.get("Accept").getOrThrow(), "application/x-thrift; p=json")
        @Assert(factory.headers.get("User-Agent").getOrThrow(), "Thrift/Cangjie (Session)")
    }

    @TestCase
    func newTransportCreatesUsableTransport(): Unit {
        withServer(
            responseStatus: 200_i32,
            responseBody: "OK".toArray(),
            clientAction: {=> newFactory().newTransport().flush()}
        )
    }

    @TestCase
    func readAllSuccessReturnsExactBytes(): Unit {
        withServer(
            responseStatus: 200_i32,
            responseBody: "XYZ".toArray(),
            clientAction: {
                =>
                let transport = THTTPSessionTransport(newFactory())
                transport.flush()
                let r = transport.readAll(3_i32)
                @Assert(String.fromUtf8(r), "XYZ")
            }
        )
    }

    @TestCase
    func writeIgnoresEmptyData(): Unit {
        let capturedBody = Box(Data())
        withServer(
            responseStatus: 200_i32,
            responseBody: Data(),
            requestBodyCapture: capturedBody,
            clientAction: {
                =>
                let transport = THTTPSessionTransport(newFactory())
                transport.write(Data())
                transport.flush()
                @Assert(0, capturedBody.value.size)
            }
        )
    }

    @TestCase
    func readZeroSizeReturnsEmpty(): Unit {
        withServer(
            responseStatus: 200_i32,
            responseBody: "AB".toArray(),
            clientAction: {
                =>
                let transport = THTTPSessionTransport(newFactory())
                transport.flush()
                let r = transport.read(0_i32)
                @Assert(0, r.size)
            }
        )
    }

    @TestCase
    func roundTripManyWritesReads(): Unit {
        let capturedBody = Box(Data())
        let expectedRequest = "The quick brown fox jumps over the lazy dog."
        let expectedResponse = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789" +
            "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
        let expectedResponseData = expectedResponse.toArray()
        withServer(
            responseStatus: 200_i32,
            responseBody: expectedResponseData,
            requestBodyCapture: capturedBody,
            clientAction: {
                =>
                let transport = THTTPSessionTransport(newFactory())

                // many small writes
                transport.write("The ".toArray())
                transport.write("quick ".toArray())
                transport.write("brown ".toArray())
                transport.write("fox ".toArray())
                transport.write("jumps ".toArray())
                transport.write("over ".toArray())
                transport.write("the ".toArray())
                transport.write("lazy ".toArray())
                transport.write("dog".toArray())
                transport.write(".".toArray())

                // flush and assert request body roundtrip (server saw concatenation)
                transport.flush()
                @Assert(String.fromUtf8(capturedBody.value), expectedRequest)

                // read response in multiple chunks
                var acc = Data()
                while (true) {
                    let chunk = transport.read(7_i32)
                    if (chunk.size == 0) {
                        break
                    }
                    acc = acc.concat(chunk)
                }
                @Assert(String.fromUtf8(acc), expectedResponse)

                // stage another response and read all at once
                transport.flush()
                let all = transport.readAll(Int32(expectedResponseData.size))
                @Assert(String.fromUtf8(all), expectedResponse)
            }
        )
    }

    @TestCase
    func testMaxMessageSize(): Unit {
        // Test with custom configuration
        let config = TConfiguration()
        config.setMaxMessageSize(1000)
        let transport = THTTPSessionTransport(config, newFactory())
        let maxSize = transport.getConfiguration().getMaxMessageSize()
        @Assert(maxSize, 1000)

        // Test that reading beyond max size throws exception
        let exception = @ExpectThrows[TTransportException]({ 
            transport.read(Int32(maxSize + 1)) 
        })
        @Assert(exception.getOrThrow().getType(), TTransportException.MESSAGE_SIZE_LIMIT)
    }

    @TestCase
    func testConstructorWithFactoryAndConfiguration(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(500)
        config.setMaxFrameSize(100)

        let transport = THTTPSessionTransport(config, newFactory())
        @Assert(transport.getConfiguration().getMaxMessageSize(), 500)
        @Assert(transport.getConfiguration().getMaxFrameSize(), 100)
    }

    @TestCase
    func testConstructorWithConfigurationPreservesFactory(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(1000)
        let factory = newFactory(protocolName: "json")

        let transport = THTTPSessionTransport(config, factory)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 1000)

        // Test that the transport still works with the factory
        transport.write("test".toArray())
        // Should not throw when using the configured transport
        @Assert(transport.getConfiguration().getMaxFrameSize() > 0, true)
    }

    private func withServer(
        responseStatus!: Int32,
        responseBody!: Data,
        requestHeadersCapture!: ?Box<HashMap<String, String>> = None,
        requestBodyCapture!: ?Box<Data> = Box(Data()),
        clientAction!: () -> Unit
    ): Unit {
        let distributor = LocalDistributor()
        distributor.register("/api",
            LocalCaptureHandler(responseStatus, responseBody, requestHeadersCapture, requestBodyCapture))
        // wait for afterBind to avoid hangs
        let lock0 = Mutex()
        let cond0 = synchronized(lock0) {
            lock0.condition()
        }
        let server = ServerBuilder()
            .addr("127.0.0.1")
            .port(PORT)
            .distributor(distributor)
            .afterBind({
                => synchronized(lock0) {
                    cond0.notify()
                }
            })
            .build()
        server.logger.level = LogLevel.ERROR
        spawn {server.serve()}
        synchronized(lock0) {
            _ = cond0.wait(timeout: 2 * Duration.second)
        }
        try {
            clientAction()
        } finally {
            server.close()
        }
    }

    private func newFactory(
        client!: Client = ClientBuilder().build(),
        url!: String = "http://127.0.0.1:${PORT}/api",
        protocolName!: ?String = None
    ) {
        THTTPSessionFactory(
            client: client,
            url: url,
            protocolName: protocolName
        )
    }
}

class LocalDistributor <: HttpRequestDistributor {
    private let map = HashMap<String, HttpRequestHandler>()
    public func register(path: String, handler: HttpRequestHandler): Unit {
        map.add(path, handler)
    }
    public func distribute(path: String): HttpRequestHandler {
        map.get(path) ?? LocalNotFoundHandler()
    }
}

class LocalNotFoundHandler <: HttpRequestHandler {
    public func handle(ctx: HttpContext): Unit {
        ctx.responseBuilder.status(404_u16).body("Not Found")
    }
}

private class LocalCaptureHandler <: HttpRequestHandler {
    private let status: Int32
    private let body: Data
    private let headersCapture: ?Box<HashMap<String, String>>
    private let bodyCapture: ?Box<Data>

    public init(
        status: Int32,
        body: Data,
        headersCapture: ?Box<HashMap<String, String>>,
        bodyCapture: ?Box<Data>
    ) {
        this.status = status
        this.body = body
        this.headersCapture = headersCapture
        this.bodyCapture = bodyCapture
    }

    public func handle(ctx: HttpContext): Unit {
        let h = HashMap<String, String>()
        let it = ctx.request.headers.iterator()
        while (let Some((k, _)) <- it.next()) {
            if (let Some(val) <- ctx.request.headers.getFirst(k)) {
                h.add(k, val)
            } else {
                h.add(k, String.empty)
            }
        }
        headersCapture?.value = h
        var buf = Data(4096, repeat: 0)
        var out = Data()
        while (true) {
            let n = ctx.request.body.read(buf)
            if (n <= 0) {
                break
            }
            out = out.concat(buf.slice(0, n))
        }
        bodyCapture?.value = out
        ctx.responseBuilder.status(UInt16(status)).body(body)
    }
}
