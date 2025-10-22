package thrift4cj

import stdx.net.http.HttpRequestHandler
import stdx.net.http.HttpContext
import stdx.net.http.HttpHeaders
import stdx.net.http.HttpStatusCode

/**
 * @brief HTTP handler that bridges stdx HTTP server and a Thrift TProcessor.
 * Handles HTTP requests by delegating to Thrift processor for RPC processing.
 * Only supports POST method for Thrift binary protocol over HTTP.
 */
public class THttpServerHandler <: HttpRequestHandler {
    private let processor: TProcessor
    private let protocolFactory: (TTransport) -> TProtocol

    /**
     * @brief Creates a new HTTP handler for Thrift processing.
     * @param processor The Thrift processor that will handle RPC requests
     * @param protocolFactory Factory function to create protocol instances from transports
     */
    public init(
        processor: TProcessor, //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        protocolFactory!: (TTransport) -> TProtocol
    ) {
        this.processor = processor
        this.protocolFactory = protocolFactory
    }

    /**
     * @brief Handle HTTP request by delegating to the Thrift processor.
     * Only POST method is supported for Thrift RPC calls.
     * @param httpContext The HTTP context containing request and response builders
     * @throws Exception Any processing errors are mapped to HTTP 500 status
     */
    public func handle(httpContext: HttpContext): Unit {
        if (httpContext.request.method != "POST") {
            httpContext.responseBuilder.status(HttpStatusCode.STATUS_METHOD_NOT_ALLOWED).body(String.empty)
            return
        }

        try {
            let inTransport = TStreamTransport(inputStream: httpContext.request.body)
            let inProtocol = protocolFactory(inTransport)

            let outTransport = TMemoryBufferTransport()
            let outProtocol = protocolFactory(outTransport)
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
