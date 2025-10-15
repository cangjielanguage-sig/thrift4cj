# TSocket

TSocket implements TTransport using a network socket. This is a simple socket transport for network communication over TCP. Provides timeout control and buffered I/O for efficient data transfer.

## Class Declaration

```cangjie
public class TSocket <: TStreamTransport
```

## Constructors

### Socket Constructor

```cangjie
public init(socket: TcpSocket)
```

Constructor with an existing socket. Uses default timeout (no timeout).

**Parameters:**
- `socket: TcpSocket` - the TCP socket to wrap

### Socket with Timeout Constructor

```cangjie
public init(socket: TcpSocket, timeout: Int32)
```

Constructor with socket and timeout.

**Parameters:**
- `socket: TcpSocket` - the TCP socket to wrap
- `timeout: Int32` - read timeout in milliseconds (0 for no timeout)

### Configuration Constructor

```cangjie
public init(config: TConfiguration, socket: TcpSocket)
```

Constructor with socket and configuration. Uses default timeout (no timeout).

**Parameters:**
- `config: TConfiguration` - transport configuration
- `socket: TcpSocket` - the TCP socket to wrap

### Full Configuration Constructor

```cangjie
public init(config: TConfiguration, socket: TcpSocket, timeout: Int32)
```

Constructor with socket, timeout, and configuration.

**Parameters:**
- `config: TConfiguration` - transport configuration
- `socket: TcpSocket` - the TCP socket to wrap
- `timeout: Int32` - read timeout in milliseconds (0 for no timeout)

## Methods

### `getSocket(): ?TcpSocket`

Get the underlying TCP socket.

**Returns:**
- `?TcpSocket` - the wrapped TCP socket, or None if not available

### `getTimeout(): Int32`

Get the configured timeout value.

**Returns:**
- `Int32` - the read timeout in milliseconds (0 means no timeout)

### `isOpen(): Bool`

Check if the transport is open and ready for communication.

**Returns:**
- `Bool` - true if the socket is not closed, false otherwise

### `open(): Unit`

Open the transport by connecting the socket.

**Throws:**
- `Exception` - if the connection fails

### `close(): Unit`

Close the transport by closing the underlying socket.

## Features

- **TCP-based transport**: Uses standard TCP sockets
- **Buffered I/O**: Wraps streams with BufferedInputStream/BufferedOutputStream
- **Timeout support**: Configurable read timeout
- **Stream-based**: Extends TStreamTransport for stream operations
- **Configuration support**: Optional TConfiguration for advanced settings

## Usage Examples

### Basic Client Connection

```cangjie
// Create socket to server
let socket = TcpSocket(connectTo: IPSocketAddress("localhost", 9090))
let transport = TSocket(socket)

// Open connection
transport.open()

// Use with protocol
let protocol = TBinaryProtocol(transport)
let client = MyServiceClient(protocol)

// Make calls
let result = client.someMethod(args)

// Clean up
transport.close()
```

### With Timeout

```cangjie
// 5 second read timeout
let socket = TcpSocket(connectTo: IPSocketAddress("localhost", 9090))
let transport = TSocket(socket, timeout: 5000)

transport.open()

try {
    // Operations with timeout
    let protocol = TBinaryProtocol(transport)
    let result = protocol.readInt32()
} catch (e: SocketTimeoutException) {
    println("Read timed out after 5 seconds")
}

transport.close()
```

### With Configuration

```cangjie
// Create configuration
let config = TConfigurationBuilder()
    .setMaxMessageSize(10_000_000)
    .setMaxFrameSize(16_384_000)
    .build()

let socket = TcpSocket(connectTo: IPSocketAddress("localhost", 9090))
let transport = TSocket(config, socket, timeout: 30_000)

transport.open()
// Use transport...
transport.close()
```

### Server-Side Usage

```cangjie
// In server accept handler
let serverSocket = TcpServerSocket(bindAt: IPSocketAddress("0.0.0.0", 9090))
serverSocket.bind()

let clientSocket = serverSocket.accept()
let transport = TSocket(clientSocket, timeout: 60_000)

// Transport is already open (connected)
let protocol = TBinaryProtocol(transport)
// Process requests...
```

### With Framed Protocol

```cangjie
let socket = TcpSocket(connectTo: IPSocketAddress("localhost", 9090))
let baseTransport = TSocket(socket, timeout: 10_000)
baseTransport.open()

// Wrap with framed transport
let framedTransport = TFramedTransport(baseTransport)
let protocol = TBinaryProtocol(framedTransport)

let client = MyServiceClient(protocol)
```

### Connection Retry Logic

```cangjie
func connectWithRetry(host: String, port: UInt16, maxRetries: Int32 = 3): TSocket {
    var retries = 0
    
    while (retries < maxRetries) {
        try {
            let socket = TcpSocket(connectTo: IPSocketAddress(host, port))
            let transport = TSocket(socket, timeout: 5000)
            transport.open()
            return transport
        } catch (e: Exception) {
            retries++
            if (retries >= maxRetries) {
                throw e
            }
            println("Connection failed, retrying (${retries}/${maxRetries})...")
            Thread.sleep(1000 * retries)  // Exponential backoff
        }
    }
    
    throw Exception("Failed to connect after ${maxRetries} retries")
}

// Usage
let transport = connectWithRetry("localhost", 9090)
```

### Checking Connection Status

```cangjie
let transport = TSocket(socket)

if (transport.isOpen()) {
    println("Transport is open")
    // Make calls...
} else {
    println("Transport is closed, reconnecting...")
    transport.open()
}
```

## Timeout Behavior

```cangjie
// No timeout (blocks indefinitely)
let transport1 = TSocket(socket, timeout: 0)

// 1 second timeout
let transport2 = TSocket(socket, timeout: 1000)

// 30 second timeout
let transport3 = TSocket(socket, timeout: 30_000)

// When timeout occurs:
try {
    transport2.read(buffer)
} catch (e: SocketTimeoutException) {
    println("Read operation timed out")
    // Handle timeout (retry, reconnect, fail, etc.)
}
```

## Buffering

TSocket automatically uses buffered streams:
- **BufferedInputStream**: For reading
- **BufferedOutputStream**: For writing

This improves performance by reducing system calls:

```cangjie
// TSocket internally does:
super(
    inputStream: BufferedInputStream(socket),
    outputStream: BufferedOutputStream(socket)
)

// Writes are buffered until flush()
transport.write(data)
transport.write(moreData)
transport.flush()  // Actual network I/O happens here
```

## Error Handling

### Connection Errors

```cangjie
try {
    let socket = TcpSocket(connectTo: IPSocketAddress("localhost", 9090))
    let transport = TSocket(socket)
    transport.open()
} catch (e: Exception) {
    println("Connection failed: ${e.message}")
    // Handle: retry, use fallback server, report error
}
```

### Read/Write Errors

```cangjie
try {
    transport.read(buffer)
} catch (e: SocketTimeoutException) {
    println("Read timeout")
} catch (e: TTransportException) {
    println("Transport error: ${e.message}")
    transport.close()
}
```

### Graceful Cleanup

```cangjie
let transport = TSocket(socket)
try {
    transport.open()
    // Use transport...
} finally {
    if (transport.isOpen()) {
        transport.close()
    }
}
```

## Socket Configuration

```cangjie
// Configure socket before wrapping
let socket = TcpSocket(connectTo: IPSocketAddress("localhost", 9090))

// Set socket options
socket.noDelay = true  // Disable Nagle's algorithm
socket.keepAlive = SocketKeepAliveConfig(
    enabled: true,
    idleTime: 60_000,
    interval: 10_000,
    count: 3
)
socket.receiveBufferSize = 65536
socket.sendBufferSize = 65536

// Wrap in TSocket
let transport = TSocket(socket, timeout: 30_000)
transport.open()
```

## Performance Considerations

- **Buffering**: Automatic buffering improves performance
- **Timeout**: Set appropriate timeouts to prevent hanging
- **TCP_NODELAY**: Disable Nagle for low-latency RPC
- **Buffer sizes**: Tune socket buffers for throughput
- **Reuse connections**: Avoid frequent connect/disconnect

## Thread Safety

- TSocket is not thread-safe
- Don't share across threads
- Create separate instance per thread
- Close from same thread that uses it

```cangjie
// Wrong: shared socket
let transport = TSocket(socket)
spawn { transport.write(data1) }  // ✗ Race condition
spawn { transport.write(data2) }  // ✗ Race condition

// Right: separate sockets
spawn {
    let socket1 = TcpSocket(connectTo: address)
    let transport1 = TSocket(socket1)
    transport1.open()
    // Use transport1...
}

spawn {
    let socket2 = TcpSocket(connectTo: address)
    let transport2 = TSocket(socket2)
    transport2.open()
    // Use transport2...
}
```

## Best Practices

1. **Always set timeouts** for production code
2. **Check isOpen()** before operations
3. **Close in finally block** to ensure cleanup
4. **Handle timeout exceptions** appropriately
5. **Configure TCP options** for your use case
6. **Use connection pooling** for high-throughput
7. **Implement retry logic** for transient failures
8. **Monitor socket state** for debugging

## Connection Lifecycle

```cangjie
// 1. Create socket
let socket = TcpSocket(connectTo: IPSocketAddress("localhost", 9090))
let transport = TSocket(socket, timeout: 5000)

// 2. Connect
transport.open()
println(transport.isOpen())  // true

// 3. Use transport
let protocol = TBinaryProtocol(transport)
// Make RPC calls...

// 4. Close
transport.close()
println(transport.isOpen())  // false
```

## Comparison with Other Transports

### TSocket
- Direct TCP socket
- Simple and efficient
- Good for most use cases

### TFramedTransport
- Wraps TSocket
- Adds message framing
- Required for some servers

### THttpClientTransport
- HTTP-based transport
- Works through firewalls
- Higher overhead

### TMemoryBufferTransport
- In-memory transport
- For testing/serialization
- No network I/O

## Common Patterns

### Connection Pool

```cangjie
public class SocketPool {
    private let available: Queue<TSocket>
    private let address: IPSocketAddress
    
    public func acquire(): TSocket {
        if (let Some(socket) <- available.dequeue()) {
            if (socket.isOpen()) {
                return socket
            }
        }
        
        // Create new connection
        let socket = TcpSocket(connectTo: address)
        let transport = TSocket(socket, timeout: 30_000)
        transport.open()
        return transport
    }
    
    public func release(transport: TSocket): Unit {
        if (transport.isOpen()) {
            available.enqueue(transport)
        }
    }
}
```

### Automatic Reconnection

```cangjie
public class ReconnectingSocket {
    private var transport: TSocket
    private let address: IPSocketAddress
    
    public func ensureConnected(): Unit {
        if (!transport.isOpen()) {
            println("Reconnecting...")
            let socket = TcpSocket(connectTo: address)
            transport = TSocket(socket, timeout: 5000)
            transport.open()
        }
    }
    
    public func execute<R>(operation: (TSocket) -> R): R {
        var attempts = 0
        while (attempts < 3) {
            try {
                ensureConnected()
                return operation(transport)
            } catch (e: Exception) {
                attempts++
                println("Operation failed, attempt ${attempts}")
                transport.close()
            }
        }
        throw Exception("Operation failed after 3 attempts")
    }
}
```

## Debugging

```cangjie
// Log socket state
println("Socket open: ${transport.isOpen()}")
println("Timeout: ${transport.getTimeout()}ms")
if (let Some(socket) <- transport.getSocket()) {
    println("Socket closed: ${socket.isClosed()}")
    println("Remote address: ${socket.remoteAddress}")
}
```

## Notes

- Extends TStreamTransport for stream-based I/O
- Wraps standard library TcpSocket
- Automatically buffers input and output
- Timeout applies to read operations only
- Zero timeout means no timeout (blocks indefinitely)
- isOpen() checks socket state
- open() connects the socket
- close() closes underlying socket
- Server-side sockets are already connected
- Client-side sockets need open() call
- Supports TConfiguration for advanced settings
- Thread-safe socket options before wrapping
- Not thread-safe for concurrent read/write
- Most common transport in Thrift
- Foundation for other transports (framed, buffered)

