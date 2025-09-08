package thrift4cj

import stdx.net.http.HttpRequestHandler
import stdx.net.http.HttpContext
import stdx.net.http.HttpHeaders
import stdx.net.http.HttpStatusCode
// no extra IO adapters needed

/**
 * HTTP handler that bridges stdx HTTP server and a Thrift TProcessor.
 */
public class THttpServerHandler <: HttpRequestHandler {
    private let processor: TProcessor
    private let protocolFactory: (TTransport) -> TProtocol

    public init(
        processor: TProcessor,
        protocolFactory!: (TTransport) -> TProtocol
    ) {
        this.processor = processor
        this.protocolFactory = protocolFactory
    }

    /**
     * Handle HTTP request by delegating to the Thrift processor. Only POST is supported.
     */
    public func handle(httpContext: HttpContext): Unit {
        if (httpContext.request.method != "POST") {
            httpContext.responseBuilder.status(HttpStatusCode.STATUS_METHOD_NOT_ALLOWED).body(String.empty)
            return
        }

        // Build stream-backed input and an in-memory output transport
        let inTransport = TStreamTransport(inputStream: httpContext.request.body)
        let outTransport = TMemoryBufferTransport()

        // Create protocols using provided builder
        let inProtocol = protocolFactory(inTransport)
        let outProtocol = protocolFactory(outTransport)

        try {
            processor.process(inProtocol, outProtocol)

            // Ensure any buffered data is visible
            outProtocol.getTransport().flush()

            let headers = HttpHeaders()
            headers.add("content-type", "application/x-thrift")

            // Write response headers and full body from accumulated bytes
            httpContext
                .responseBuilder
                .status(HttpStatusCode.STATUS_OK)
                .setHeaders(headers)
                .body(outTransport.writeBuffer.toArray())
        } catch (e: Exception) {
            // Map all unexpected failures to 500
            httpContext
                .responseBuilder
                .status(HttpStatusCode.STATUS_INTERNAL_SERVER_ERROR)
                .header("content-type", "text/plain; charset=utf-8")
                .body(e.message)
        }
    }
}
