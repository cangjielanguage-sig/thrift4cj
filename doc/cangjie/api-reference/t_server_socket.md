# TServerSocket

TServerSocket implements TServerTransport using std.net.ServerSocket. This class provides a Thrift server transport that binds to a TCP port and accepts incoming client connections. It manages client timeouts and integrates with `ServerSocketTransportArgs` for detailed configuration.

## Class Declaration

```cangjie
public class TServerSocket <: TServerTransport
```

## Constructors

### From ServerSocket

#### `init(serverSocket: TcpServerSocket)`

Create a server socket from underlying socket object.

**Parameters:**
- `serverSocket: TcpServerSocket` - the underlying TcpServerSocket to use

#### `init(serverSocket: TcpServerSocket, clientTimeout: Int32)`

Create a server socket from underlying socket object with client timeout.

**Parameters:**
- `serverSocket: TcpServerSocket` - the underlying TcpServerSocket to use
- `clientTimeout: Int32` - timeout for client connections in milliseconds

### From Port

#### `init(port: UInt16)`

Create a server socket listening on a specific port.

**Parameters:**
- `port: UInt16` - the port number to listen on

#### `init(port: UInt16, clientTimeout: Int32)`

Create a server socket listening on a specific port with client timeout.

**Parameters:**
- `port: UInt16` - the port number to listen on
- `clientTimeout: Int32` - timeout for client connections in milliseconds

### From Address

#### `init(bindAddr: IPSocketAddress)`

Create a server socket bound to a specific address.

**Parameters:**
- `bindAddr: IPSocketAddress` - the IP address and port to bind to

#### `init(bindAddr: IPSocketAddress, clientTimeout: Int32)`

Create a server socket bound to a specific address with client timeout.

**Parameters:**
- `bindAddr: IPSocketAddress` - the IP address and port to bind to
- `clientTimeout: Int32` - timeout for client connections in milliseconds

### From Configuration

#### `init(args: ServerSocketTransportArgs)`

Create a server socket from transport arguments.

**Parameters:**
- `args: ServerSocketTransportArgs` - the server socket transport configuration arguments

**Throws:**
- `TTransportException` - NOT_OPEN if no bind address is provided

## Methods

### `listen(): Unit`

Start listening for incoming connections.

### `accept(): TTransport`

Accept an incoming client connection.

**Returns:**
- `TTransport` - a TTransport representing the client connection

### `close(): Unit`

Close the server socket.

### `interrupt(): Unit`

Interrupt the server socket (closes it).

### `isClosed(): Bool`

Check if the server socket is closed.

**Returns:**
- `Bool` - true if the socket is closed, false otherwise

### `getServerSocket(): TcpServerSocket`

Get the underlying server socket.

**Returns:**
- `TcpServerSocket` - the underlying TcpServerSocket instance

## Usage Examples

### Basic Server Socket

```cangjie
// Create server socket on port 9090
let serverTransport = TServerSocket(9090)

// Start listening
serverTransport.listen()

// Accept connections
while (!serverTransport.isClosed()) {
    let clientTransport = serverTransport.accept()
    // Handle client connection
    processClient(clientTransport)
}

// Clean up
serverTransport.close()
```

### With Client Timeout

```cangjie
// 30 second timeout for client connections
let serverTransport = TServerSocket(9090, clientTimeout: 30_000)

serverTransport.listen()

try {
    let client = serverTransport.accept()
    // Client socket has 30s timeout configured
} catch (e: Exception) {
    println("Accept failed: ${e.message}")
}
```

### Bind to Specific Address

```cangjie
// Bind to specific interface
let bindAddr = IPSocketAddress("192.168.1.100", 9090)
let serverTransport = TServerSocket(bindAddr)

serverTransport.listen()

println("Server listening on ${bindAddr}")
```

### Using ServerSocketTransportArgs

```cangjie
// Full configuration
let args = ServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .clientTimeout(30_000)
    .socketNoDelay(true)
    .socketKeepAliveConfig(SocketKeepAliveConfig(
        enabled: true,
        idleTime: 60_000,
        interval: 10_000,
        count: 3
    ))
    .socketReadTimeout(5_000)
    .socketWriteTimeout(5_000)
    .socketReceiveBufferSize(65536)
    .socketSendBufferSize(65536)
    .socketLinger(LingerConfig(enabled: true, timeout: 5))

let serverTransport = TServerSocket(args)
serverTransport.listen()
```

### Using Existing ServerSocket

```cangjie
// Create and configure TcpServerSocket manually
let tcpSocket = TcpServerSocket(bindAt: IPSocketAddress("127.0.0.1", 9090))
// Custom configuration...

// Wrap in TServerSocket
let serverTransport = TServerSocket(tcpSocket)
serverTransport.listen()
```

### Multi-threaded Server

```cangjie
let serverTransport = TServerSocket(9090)
serverTransport.listen()

// Accept clients in loop
spawn {
    while (!serverTransport.isClosed()) {
        try {
            let clientTransport = serverTransport.accept()
            
            // Handle each client in separate thread
            spawn {
                handleClient(clientTransport)
            }
        } catch (e: Exception) {
            if (!serverTransport.isClosed()) {
                println("Accept error: ${e.message}")
            }
        }
    }
}

// Later: stop server
serverTransport.interrupt()
```

### With Graceful Shutdown

```cangjie
let serverTransport = TServerSocket(9090)
serverTransport.listen()

// Track active connections
let activeClients = ConcurrentHashSet<TTransport>()

try {
    while (!serverTransport.isClosed()) {
        let client = serverTransport.accept()
        activeClients.add(client)
        
        spawn {
            try {
                processClient(client)
            } finally {
                activeClients.remove(client)
                client.close()
            }
        }
    }
} finally {
    // Graceful shutdown
    serverTransport.close()
    
    // Wait for active clients
    while (!activeClients.isEmpty()) {
        Thread.sleep(100)
    }
}
```

## Integration with Thrift Servers

### Simple Server

```cangjie
// Server transport
let serverTransport = TServerSocket(9090)

// Protocol factory
let protocolFactory = { transport: TTransport =>
    TBinaryProtocol(transport)
}

// Processor
let processor = MyServiceProcessor(MyServiceImpl())

// Create server
let server = TSimpleServer(
    processor: processor,
    serverTransport: serverTransport,
    protocolFactory: protocolFactory
)

// Start server
server.serve()
```

### Thread Pool Server

```cangjie
let serverTransport = TServerSocket(
    port: 9090,
    clientTimeout: 60_000
)

let server = TThreadPoolServer(
    processor: processor,
    serverTransport: serverTransport,
    protocolFactory: { t => TBinaryProtocol(t) },
    minThreads: 10,
    maxThreads: 100
)

server.serve()
```

## Socket Configuration

### TCP_NODELAY (Nagle's Algorithm)

```cangjie
let args = ServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .socketNoDelay(true)  // Disable Nagle's algorithm for low latency

let serverTransport = TServerSocket(args)
```

### Keep-Alive

```cangjie
let keepAlive = SocketKeepAliveConfig(
    enabled: true,
    idleTime: 60_000,    // 60 seconds idle before probe
    interval: 10_000,     // 10 seconds between probes
    count: 3              // 3 failed probes before close
)

let args = ServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .socketKeepAliveConfig(keepAlive)

let serverTransport = TServerSocket(args)
```

### Linger Options

```cangjie
let linger = LingerConfig(
    enabled: true,
    timeout: 5  // Wait up to 5 seconds for unsent data
)

let args = ServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .socketLinger(linger)

let serverTransport = TServerSocket(args)
```

### Buffer Sizes

```cangjie
let args = ServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .socketReceiveBufferSize(131072)  // 128 KB
    .socketSendBufferSize(131072)     // 128 KB

let serverTransport = TServerSocket(args)
```

### Timeouts

```cangjie
let args = ServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .socketReadTimeout(30_000)   // 30s read timeout
    .socketWriteTimeout(30_000)  // 30s write timeout

let serverTransport = TServerSocket(args)
```

## Error Handling

```cangjie
try {
    let serverTransport = TServerSocket(9090)
    serverTransport.listen()
    
    while (true) {
        try {
            let client = serverTransport.accept()
            handleClient(client)
        } catch (e: TTransportException) {
            println("Client accept failed: ${e.message}")
            // Continue accepting other clients
        }
    }
} catch (e: TTransportException) {
    match (e.getType()) {
        case TTransportException.NOT_OPEN =>
            println("Failed to bind to port")
        case TTransportException.ALREADY_OPEN =>
            println("Port already in use")
        case _ =>
            println("Transport error: ${e.message}")
    }
}
```

## Common Patterns

### Port Already in Use Retry

```cangjie
func createServerWithRetry(basePort: UInt16, maxRetries: Int32): TServerSocket {
    var port = basePort
    var attempts = 0
    
    while (attempts < maxRetries) {
        try {
            let server = TServerSocket(port)
            server.listen()
            println("Server started on port ${port}")
            return server
        } catch (e: TTransportException) {
            println("Port ${port} in use, trying ${port + 1}")
            port += 1
            attempts += 1
        }
    }
    
    throw TTransportException(
        TTransportException.NOT_OPEN,
        "Could not find available port"
    )
}
```

### Health Check Endpoint

```cangjie
let serverTransport = TServerSocket(9090)
serverTransport.listen()

// Separate health check port
let healthCheckTransport = TServerSocket(9091)
healthCheckTransport.listen()

spawn {
    while (true) {
        let client = healthCheckTransport.accept()
        spawn {
            // Simple health response
            client.write("OK\n".toUtf8())
            client.close()
        }
    }
}
```

## Performance Considerations

- **Accept is blocking**: Use separate thread for accepting connections
- **Socket options impact performance**: Tune buffer sizes and TCP_NODELAY
- **Keep-alive helps detect dead clients**: Reduces resource leaks
- **Timeouts prevent hung connections**: Set appropriate read/write timeouts
- **Buffer sizes affect throughput**: Larger buffers = higher throughput

## Thread Safety

- Server socket itself is thread-safe for accept operations
- Can accept connections from multiple threads
- Each accepted client transport is independent
- Close/interrupt should be called from single thread

## Best Practices

1. **Always call listen()** before accept()
2. **Configure timeouts** to prevent hung connections
3. **Enable TCP_NODELAY** for low-latency RPC
4. **Set buffer sizes** based on message sizes
5. **Handle accept exceptions** and continue serving
6. **Use graceful shutdown** to finish active requests
7. **Monitor accepted connections** to prevent resource exhaustion
8. **Close client transports** after handling

## Notes

- Wraps standard library TcpServerSocket
- Default bind address is 127.0.0.1 (localhost only)
- Use "0.0.0.0" to bind to all interfaces
- Client timeout applies to accepted sockets
- Socket configuration applied to each accepted client
- Interrupt() is equivalent to close()
- isClosed() checks underlying socket state
- Supports IPv4 and IPv6 addresses
- Port numbers are UInt16 (0-65535)
- Zero clientTimeout means no timeout
- ServerSocketTransportArgs provides full configuration control

