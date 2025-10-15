# THttpClientTransport

HTTP Client transport for Thrift operations. This transport provides HTTP-based communication for Thrift protocols, allowing data to be sent via HTTP POST requests and responses to be read from HTTP response bodies. It extends TEndpointTransport to provide message size tracking and configuration support.

## Class Declaration

```cangjie
public class THttpClientTransport <: TEndpointTransport
```

## Constructors

### Factory Constructor

```cangjie
public init(factory: THttpClientTransportFactory)
```

Create HTTP client transport with factory.

**Parameters:**
- `factory: THttpClientTransportFactory` - the factory used to create HTTP clients and send requests

### Configuration and Factory Constructor

```cangjie
public init(config: TConfiguration, factory: THttpClientTransportFactory)
```

Create HTTP client transport with factory and configuration.

**Parameters:**
- `config: TConfiguration` - configuration for the transport
- `factory: THttpClientTransportFactory` - the factory used to create HTTP clients and send requests

## Public Methods

### I/O Operations

#### `read(size: Int32): Data`

Read up to size bytes from the last HTTP response body.

**Parameters:**
- `size: Int32` - maximum number of bytes to read

**Returns:**
- `Data` - data read from the response body, empty if no data available

#### `write(data: Data): Unit`

Buffer request data to be sent on the next flush.

**Parameters:**
- `data: Data` - the data to buffer for the next HTTP request

#### `flush(): Unit`

Send buffered request via the factory client and stage the response for reads. Sends the buffered request data via HTTP POST and stages the response for subsequent read operations.

**Throws:**
- `THTTPTransportException` - when HTTP status is not 200

## Usage Example

```cangjie
// Create factory with target URL
let factory = THttpClientTransportFactory("http://localhost:9090/api")

// Optionally customize headers
factory.headers.add("X-Custom-Header", "value")

// Create transport
let transport = THttpClientTransport(factory)

// Or with configuration
let config = TConfiguration.custom()
    .setMaxMessageSize(10 * 1024 * 1024)
    .build()
let configuredTransport = THttpClientTransport(config, factory)

// Use transport
let requestData = Data("thrift payload")
transport.write(requestData)
transport.flush()  // Sends HTTP POST

let response = transport.read(1024)
println("Received: ${response.size} bytes")
```

---

# THttpClientTransportFactory

Factory for creating HTTP client transports. This factory holds shared configuration and constructs THttpClientTransport instances. It manages HTTP client configuration, headers, and provides methods for sending HTTP requests.

## Class Declaration

```cangjie
public class THttpClientTransportFactory
```

## Properties

### `validateResponse: ?(Int32, Data) -> Unit`

Optional callback to validate HTTP responses. Can be used to perform custom validation beyond status code checks.

### `client: Client`

The HTTP client used to send requests.

### `url: String`

The target URL for HTTP requests.

### `headers: HashMap<String, String>`

HTTP headers to include in all requests.

## Constructors

### URL Constructor

```cangjie
public init(url: String)
```

Create factory with URL. Initializes with default headers and a new HTTP client.

**Parameters:**
- `url: String` - the URL to send HTTP requests to

## Static Methods

### `defaultHeaders(): HashMap<String, String>`

Configure default headers for Thrift requests.

**Returns:**
- `HashMap<String, String>` - containing default HTTP headers for Thrift requests

**Default Headers:**
- `Content-Type: application/x-thrift`
- `Accept: application/x-thrift`
- `User-Agent: Thrift/Cangjie (Session)`

## Instance Methods

### `setupDefaultsForHeaders(): Unit`

Set up default headers for HTTP requests. Resets headers to the default set.

### `newTransport(): TTransport`

Create a new HTTP client transport instance.

**Returns:**
- `TTransport` - new THttpClientTransport instance using this factory

### `post(body: Data): (Int32, Data)`

Send a single HTTP POST request to the configured URL using current headers. The request body is provided as-is, and the full response body is read into memory. This method performs a synchronous request/response roundtrip.

**Parameters:**
- `body: Data` - request payload to send

**Returns:**
- `(Int32, Data)` - tuple of (HTTP status code, response body bytes)

## Usage Example

```cangjie
// Basic factory usage
let factory = THttpClientTransportFactory("http://api.example.com/thrift")

// Create multiple transports from same factory
let transport1 = factory.newTransport()
let transport2 = factory.newTransport()

// Customize headers
factory.headers.add("Authorization", "Bearer token123")
factory.headers.add("X-Request-ID", "unique-id")

// Set up custom response validation
factory.validateResponse = Some({ status, body =>
    if (status >= 500) {
        throw TException("Server error: ${status}")
    }
})

// Use the factory directly for single requests
let payload = Data("request data")
let (status, responseBody) = factory.post(payload)
println("Status: ${status}")
```

## Request/Response Flow

1. **Write Phase**: Client writes data to transport buffer
2. **Flush Phase**: 
   - Buffered data is sent as HTTP POST body
   - HTTP headers are applied
   - Request is sent synchronously
3. **Response Phase**:
   - HTTP response is received
   - Status code is validated (must be 200)
   - Response body is staged for reading
4. **Read Phase**: Client reads from staged response data

## Error Handling

### HTTP Status Codes

- **200**: Success, response body is available for reading
- **401**: Authentication error, throws `THTTPTransportException("Authentication Error")`
- **Other non-200**: Throws `THTTPTransportException("Invalid HTTP Status Code ${status}")`

### Custom Validation

Use `validateResponse` callback for additional validation logic beyond status code checks.

## Protocol Compatibility

- Compatible with standard Thrift HTTP protocol
- Uses `application/x-thrift` content type
- Supports any Thrift protocol (Binary, Compact, JSON, etc.)
- Can communicate with any Thrift HTTP server

## Performance Considerations

- **Synchronous**: Each flush() blocks until HTTP response is received
- **Connection Reuse**: HTTP client may reuse connections (depends on HTTP client implementation)
- **Memory Usage**: Full response body is buffered in memory
- **Thread Safety**: Not thread-safe; synchronize externally if needed

## Notes

- Each flush() sends a complete HTTP POST request
- Response data is buffered until next flush() clears it
- Headers are shared across all transports created by the same factory
- Factory pattern allows sharing HTTP client and configuration
- Suitable for request/response patterns, not streaming
- Consider connection pooling for high-throughput scenarios

