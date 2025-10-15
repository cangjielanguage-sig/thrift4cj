# TTransportException

Transport-level exceptions for Thrift operations. Represents various types of transport errors that can occur during network communication, I/O operations, and connection management.

## Class Declaration

```cangjie
public open class TTransportException <: TException
```

## Constants

### Exception Type Constants

```cangjie
public static let UNKNOWN: Int = 0
public static let NOT_OPEN: Int = 1
public static let ALREADY_OPEN: Int = 2
public static let TIMED_OUT: Int = 3
public static let END_OF_FILE: Int = 4
public static let CORRUPTED_DATA: Int = 5
public static let MESSAGE_SIZE_LIMIT: Int = 6
```

### Exception Types Explained

- **UNKNOWN (0)**: Unspecified transport error
- **NOT_OPEN (1)**: Transport is not open or connection failed
- **ALREADY_OPEN (2)**: Transport is already open when trying to open again
- **TIMED_OUT (3)**: Operation timed out
- **END_OF_FILE (4)**: Unexpected end of file or connection closed
- **CORRUPTED_DATA (5)**: Data corruption detected during transmission
- **MESSAGE_SIZE_LIMIT (6)**: Message size exceeds configured limit

## Constructors

### Default Constructor

```cangjie
init()
```

Creates a default TTransportException with UNKNOWN type.

### Type Constructor

```cangjie
init(exceptionType: Int)
```

Creates a TTransportException with the specified exception type.

**Parameters:**
- `exceptionType: Int` - the type of exception (e.g., NOT_OPEN, TIMED_OUT)

### Type and Message Constructor

```cangjie
init(exceptionType: Int, message: String)
```

Creates a TTransportException with type and message.

**Parameters:**
- `exceptionType: Int` - the type of exception
- `message: String` - the error message

### Message Constructor

```cangjie
init(message: String)
```

Creates a TTransportException with just a message (UNKNOWN type).

**Parameters:**
- `message: String` - the error message

## Methods

### `getType(): Int`

Gets the exception type code.

**Returns:**
- `Int` - the exception type (one of the static constants)

## Usage Examples

### Throwing Exceptions

```cangjie
// Connection not open
throw TTransportException(
    TTransportException.NOT_OPEN,
    "Transport is not connected"
)

// Timeout
throw TTransportException(
    TTransportException.TIMED_OUT,
    "Read operation timed out after 5 seconds"
)

// End of file
throw TTransportException(
    TTransportException.END_OF_FILE,
    "Connection closed by peer"
)

// Message size limit
throw TTransportException(
    TTransportException.MESSAGE_SIZE_LIMIT,
    "Message size 10MB exceeds limit of 5MB"
)
```

### Catching and Handling Exceptions

```cangjie
try {
    transport.open()
    let data = transport.read(100)
} catch (e: TTransportException) {
    match (e.getType()) {
        case TTransportException.NOT_OPEN =>
            println("Connection failed: ${e.message}")
            // Retry connection logic
        case TTransportException.TIMED_OUT =>
            println("Operation timed out: ${e.message}")
            // Retry or fail
        case TTransportException.END_OF_FILE =>
            println("Connection closed: ${e.message}")
            // Reconnect logic
        case TTransportException.MESSAGE_SIZE_LIMIT =>
            println("Message too large: ${e.message}")
            // Handle size limit error
        case _ =>
            println("Transport error: ${e.message}")
    }
}
```

## Common Scenarios

### NOT_OPEN

```cangjie
// Connection not established
if (!transport.isOpen()) {
    throw TTransportException(
        TTransportException.NOT_OPEN,
        "Transport must be open before reading"
    )
}

// Failed to connect
try {
    socket.connect()
} catch (e: Exception) {
    throw TTransportException(
        TTransportException.NOT_OPEN,
        "Failed to connect to ${host}:${port}"
    )
}

// SSL handshake failed
try {
    tlsSocket.handshake()
} catch (e: Exception) {
    throw TTransportException(
        TTransportException.NOT_OPEN,
        "TLS handshake failed: ${e.message}"
    )
}
```

### ALREADY_OPEN

```cangjie
// Trying to open already open transport
if (transport.isOpen()) {
    throw TTransportException(
        TTransportException.ALREADY_OPEN,
        "Transport is already open"
    )
}
```

### TIMED_OUT

```cangjie
// Read timeout
try {
    let data = socket.read(buffer)
} catch (e: SocketTimeoutException) {
    throw TTransportException(
        TTransportException.TIMED_OUT,
        "Read timed out after ${timeout}ms"
    )
}

// Write timeout
try {
    socket.write(buffer)
} catch (e: SocketTimeoutException) {
    throw TTransportException(
        TTransportException.TIMED_OUT,
        "Write timed out after ${timeout}ms"
    )
}

// Connect timeout
try {
    socket.connect(timeout: Duration.seconds(5))
} catch (e: Exception) {
    throw TTransportException(
        TTransportException.TIMED_OUT,
        "Connection timed out"
    )
}
```

### END_OF_FILE

```cangjie
// Unexpected connection close
let bytesRead = stream.read(buffer)
if (bytesRead <= 0) {
    throw TTransportException(
        TTransportException.END_OF_FILE,
        "Connection closed by peer"
    )
}

// Incomplete read
if (bytesRead < expected) {
    throw TTransportException(
        TTransportException.END_OF_FILE,
        "Expected ${expected} bytes, got ${bytesRead}"
    )
}
```

### CORRUPTED_DATA

```cangjie
// Invalid frame header
if (frameSize < 0) {
    throw TTransportException(
        TTransportException.CORRUPTED_DATA,
        "Invalid frame size: ${frameSize}"
    )
}

// Checksum mismatch
if (calculatedChecksum != receivedChecksum) {
    throw TTransportException(
        TTransportException.CORRUPTED_DATA,
        "Data corruption detected (checksum mismatch)"
    )
}

// Invalid data format
if (!isValidFormat(data)) {
    throw TTransportException(
        TTransportException.CORRUPTED_DATA,
        "Invalid data format"
    )
}
```

### MESSAGE_SIZE_LIMIT

```cangjie
// Message too large
if (messageSize > maxMessageSize) {
    throw TTransportException(
        TTransportException.MESSAGE_SIZE_LIMIT,
        "Message size ${messageSize} exceeds limit ${maxMessageSize}"
    )
}

// Frame too large
if (frameSize > maxFrameSize) {
    throw TTransportException(
        TTransportException.MESSAGE_SIZE_LIMIT,
        "Frame size ${frameSize} exceeds limit ${maxFrameSize}"
    )
}
```

## Error Handling Patterns

### Retry Logic

```cangjie
func readWithRetry(transport: TTransport, size: Int32, maxRetries: Int32 = 3): Data {
    var retries = 0
    
    while (retries < maxRetries) {
        try {
            return transport.read(size)
        } catch (e: TTransportException) {
            match (e.getType()) {
                case TTransportException.TIMED_OUT =>
                    retries++
                    if (retries >= maxRetries) {
                        throw e
                    }
                    println("Retry ${retries}/${maxRetries} after timeout")
                case TTransportException.END_OF_FILE =>
                    // Reconnect and retry
                    transport.close()
                    transport.open()
                    retries++
                case _ =>
                    // Other errors are not retryable
                    throw e
            }
        }
    }
    
    throw TTransportException("Failed after ${maxRetries} retries")
}
```

### Graceful Degradation

```cangjie
try {
    let result = callRemoteService(transport)
    return Some(result)
} catch (e: TTransportException) {
    match (e.getType()) {
        case TTransportException.TIMED_OUT =>
            println("Service timed out, using cached value")
            return getCachedValue()
        case TTransportException.NOT_OPEN =>
            println("Service unavailable, using fallback")
            return getFallbackValue()
        case _ =>
            println("Service error: ${e.message}")
            return None
    }
}
```

### Connection Management

```cangjie
func ensureConnected(transport: TTransport): Unit {
    if (!transport.isOpen()) {
        try {
            transport.open()
        } catch (e: TTransportException) {
            if (e.getType() == TTransportException.ALREADY_OPEN) {
                // Already open, ignore
                return
            }
            throw e
        }
    }
}
```

## Difference from TProtocolException

```cangjie
// TTransportException: Transport layer (network, I/O)
try {
    transport.read(100)
} catch (e: TTransportException) {
    // Connection issues, timeouts, EOF, etc.
}

// TProtocolException: Protocol layer (data format, parsing)
try {
    let value = protocol.readInt32()
} catch (e: TProtocolException) {
    // Invalid data, bad version, size limits, etc.
}
```

## Best Practices

1. **Use specific types**: Choose appropriate exception type
2. **Include context**: Add descriptive error messages
3. **Handle retryable errors**: Implement retry logic for timeouts
4. **Log errors**: Record transport failures for debugging
5. **Clean up resources**: Close transports on errors
6. **Distinguish layers**: Separate transport from protocol errors
7. **Validate before throwing**: Check conditions accurately
8. **Test error paths**: Ensure proper error handling

## Testing

```cangjie
@Test
func testTransportExceptionTypes() {
    let e1 = TTransportException(TTransportException.NOT_OPEN, "Not open")
    assert(e1.getType() == TTransportException.NOT_OPEN)
    assert(e1.message == "Not open")
    
    let e2 = TTransportException(TTransportException.TIMED_OUT)
    assert(e2.getType() == TTransportException.TIMED_OUT)
    
    let e3 = TTransportException("Generic error")
    assert(e3.getType() == TTransportException.UNKNOWN)
}
```

---

# THTTPTransportException

HTTP-specific transport exception. Specialized exception for HTTP transport layer errors.

## Class Declaration

```cangjie
public class THTTPTransportException <: TTransportException
```

## Constructor

### `init(message: String)`

Creates an HTTP transport exception with the specified message.

**Parameters:**
- `message: String` - the error message describing the HTTP transport issue

## Usage Examples

### Throwing HTTP Exceptions

```cangjie
// HTTP error response
if (statusCode != 200) {
    throw THTTPTransportException(
        "HTTP error: ${statusCode} ${statusMessage}"
    )
}

// Invalid HTTP response
if (!isValidHttpResponse(response)) {
    throw THTTPTransportException(
        "Invalid HTTP response format"
    )
}

// Missing required headers
if (contentType != "application/x-thrift") {
    throw THTTPTransportException(
        "Invalid Content-Type: ${contentType}"
    )
}
```

### Catching HTTP Exceptions

```cangjie
try {
    let response = httpTransport.request(requestData)
} catch (e: THTTPTransportException) {
    println("HTTP transport error: ${e.message}")
    // Handle HTTP-specific errors
} catch (e: TTransportException) {
    println("General transport error: ${e.message}")
}
```

## Common HTTP Scenarios

```cangjie
// 4xx Client Errors
if (statusCode >= 400 && statusCode < 500) {
    throw THTTPTransportException(
        "Client error: ${statusCode} - Check request format"
    )
}

// 5xx Server Errors
if (statusCode >= 500) {
    throw THTTPTransportException(
        "Server error: ${statusCode} - Service unavailable"
    )
}

// Connection refused
throw THTTPTransportException(
    "Failed to connect to HTTP server at ${url}"
)

// Read timeout
throw THTTPTransportException(
    "HTTP request timed out after ${timeout}ms"
)
```

## Notes

### TTransportException
- Open class (can be extended)
- Extends TException for Thrift exception hierarchy
- 7 predefined error types
- Type codes enable programmatic error handling
- Used by all transport implementations
- Distinguishes transport errors from protocol errors
- Essential for robust error handling
- Thread-safe (exception objects are short-lived)

### THTTPTransportException
- Specialized for HTTP transport
- Always uses UNKNOWN type
- Simpler than creating with type parameter
- Clearly identifies HTTP-related issues
- Can be caught specifically or as TTransportException
- Used by HTTP transport implementations

