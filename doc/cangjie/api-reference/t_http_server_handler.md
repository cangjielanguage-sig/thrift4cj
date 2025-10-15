# THttpServerHandler

HTTP handler that bridges stdx HTTP server and a Thrift TProcessor. Handles HTTP requests by delegating to Thrift processor for RPC processing. Only supports POST method for Thrift binary protocol over HTTP.

## Class Declaration

```cangjie
public class THttpServerHandler <: HttpRequestHandler
```

## Constructor

```cangjie
public init(processor: TProcessor, protocolFactory: (TTransport) -> TProtocol)
```

Creates a new HTTP handler for Thrift processing.

**Parameters:**
- `processor: TProcessor` - the Thrift processor that will handle RPC requests
- `protocolFactory: (TTransport) -> TProtocol` - factory function to create protocol instances from transports

## Public Methods

### `handle(httpContext: HttpContext): Unit`

Handle HTTP request by delegating to the Thrift processor. Only POST method is supported for Thrift RPC calls.

**Parameters:**
- `httpContext: HttpContext` - the HTTP context containing request and response builders

**Throws:**
- `Exception` - any processing errors are mapped to HTTP 500 status

## Usage Example

```cangjie
// Define your Thrift service processor
let processor = MyServiceProcessor(MyServiceImpl())

// Create protocol factory (e.g., for binary protocol)
let protocolFactory = { transport: TTransport =>
    TBinaryProtocol(transport)
}

// Create the HTTP handler
let handler = THttpServerHandler(processor, protocolFactory)

// Use with stdx HTTP server
import stdx.net.http.HttpServer
import stdx.net.http.HttpServerBuilder

let server = HttpServerBuilder()
    .host("0.0.0.0")
    .port(9090)
    .requestHandler(handler)
    .build()

server.serve()
```

## Request/Response Flow

1. **Request Validation**:
   - Check HTTP method is POST
   - Reject with 405 Method Not Allowed if not POST

2. **Request Processing**:
   - Create input transport from HTTP request body stream
   - Create input protocol using factory
   - Create output transport (in-memory buffer)
   - Create output protocol using factory
   - Delegate to Thrift processor for RPC handling

3. **Response Generation**:
   - Flush output protocol to ensure all data is written
   - Set `Content-Type: application/x-thrift` header
   - Return accumulated response bytes with HTTP 200

4. **Error Handling**:
   - Catch all exceptions during processing
   - Return HTTP 500 Internal Server Error
   - Set `Content-Type: text/plain; charset=utf-8`
   - Return exception message as response body

## HTTP Method Support

### Supported Methods

- **POST**: Thrift RPC calls

### Unsupported Methods

- **GET, PUT, DELETE, PATCH, etc.**: Return 405 Method Not Allowed

## Response Headers

### Success (200 OK)
```
Content-Type: application/x-thrift
```

### Method Not Allowed (405)
```
(no custom headers)
```

### Error (500 Internal Server Error)
```
Content-Type: text/plain; charset=utf-8
```

## Protocol Compatibility

The handler is protocol-agnostic and works with any Thrift protocol through the factory function:

```cangjie
// Binary Protocol
let binaryHandler = THttpServerHandler(processor, {t => TBinaryProtocol(t)})

// Compact Protocol
let compactHandler = THttpServerHandler(processor, {t => TCompactProtocol(t)})

// JSON Protocol
let jsonHandler = THttpServerHandler(processor, {t => TJsonProtocol(t)})
```

## Complete Server Example

```cangjie
import thrift4cj.*
import stdx.net.http.*

// 1. Define your service implementation
class CalculatorImpl <: Calculator {
    public func add(a: Int32, b: Int32): Int32 {
        a + b
    }
}

// 2. Create processor
let processor = CalculatorProcessor(CalculatorImpl())

// 3. Create handler with binary protocol
let handler = THttpServerHandler(
    processor: processor,
    protocolFactory: {transport => TBinaryProtocol(transport)}
)

// 4. Start HTTP server
let server = HttpServerBuilder()
    .host("localhost")
    .port(9090)
    .requestHandler(handler)
    .build()

println("Thrift HTTP server listening on http://localhost:9090")
server.serve()
```

## Client Compatibility

Compatible with:
- `THttpClientTransport` from this library
- Standard Thrift HTTP clients from other languages
- Any HTTP client sending POST requests with Thrift-encoded payloads

## Performance Considerations

- **Synchronous Processing**: Each request blocks until processed
- **Memory Buffering**: Response is fully buffered in memory before sending
- **No Streaming**: Not suitable for large response payloads
- **Thread Safety**: Create separate handler instances or ensure processor is thread-safe

## Error Response Format

When exceptions occur, the response body contains the error message:

```
HTTP/1.1 500 Internal Server Error
Content-Type: text/plain; charset=utf-8

Error message from exception
```

## Notes

- Only POST method is supported for Thrift RPC semantics
- Input is read from request body as stream
- Output is accumulated in memory buffer
- Processor must be provided by caller (service implementation)
- Protocol factory allows flexibility in protocol choice
- Compatible with standard Thrift HTTP protocol
- Suitable for request/response patterns, not duplex/streaming

