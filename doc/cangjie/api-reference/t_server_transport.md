# TServerTransport

Abstract server transport interface for accepting client connections. This interface defines the contract for server transport implementations that can accept incoming client connections in Thrift servers.

## Interface Declaration

```cangjie
public interface TServerTransport
```

## Methods

### `listen(): Unit`

Start listening for incoming connections.

**Throws:**
- `TTransportException` - if there's an error starting the server

### `accept(): TTransport`

Accepts an incoming connection on the server socket. Blocks until a connection is available.

**Returns:**
- `TTransport` - a new server transport for the accepted connection

**Throws:**
- `TTransportException` - if an I/O error occurs

### `close(): Unit`

Close the server transport and stop accepting connections.

### `interrupt(): Unit`

Optional method implementation. This signals to the server transport that it should break out of any accept() or listen() that it is currently blocked on. This method, if implemented, MUST be thread safe, as it may be called from a different thread context than the other TServerTransport methods.

## Purpose

TServerTransport provides:
- Abstraction for server-side connection acceptance
- Blocking accept semantics
- Lifecycle management (listen, accept, close)
- Thread-safe interruption support
- Foundation for different server transport types

## Common Implementations

- **TServerSocket**: TCP/IP socket server transport
- **THttpServerTransport**: HTTP-based server transport (if available)
- Custom implementations for other protocols

## Usage Example

```cangjie
// Using TServerSocket implementation
let serverTransport: TServerTransport = TServerSocket(9090)

// Start listening
serverTransport.listen()

// Accept connections in loop
while (true) {
    try {
        let clientTransport = serverTransport.accept()
        // Handle client connection
        handleClient(clientTransport)
    } catch (e: TTransportException) {
        println("Accept failed: ${e.message}")
        break
    }
}

// Clean up
serverTransport.close()
```

## Implementation Considerations

Implementations should:
1. **Block in accept()** until a connection arrives
2. **Be interruptible** via the interrupt() method
3. **Thread-safe interrupt()** can be called from any thread
4. **Resource cleanup** in close() method
5. **Proper exception handling** for all error cases

## Notes

- Core interface for server-side transports
- accept() blocks until connection available
- interrupt() must be thread-safe
- Default interrupt() implementation is empty
- Implementations typically wrap OS-level server sockets
- Used by all Thrift server implementations

---

# AbstractServerTransportArgs

Abstract base class for server transport arguments. Provides a common structure for configuring server transport properties, including network settings, timeouts, and buffer sizes. This class supports method chaining for fluent configuration.

## Class Declaration

```cangjie
public abstract class AbstractServerTransportArgs<T> where T <: AbstractServerTransportArgs<T>
```

## Protected Fields

- `_backlog: Int32` - Connection backlog (0 = default, currently 50)
- `_clientTimeout: Int32` - Client connection timeout in milliseconds
- `_bindAddr: ?IPSocketAddress` - Bind address and port
- `_maxFrameSize: Int` - Maximum frame size in bytes
- `_socketKeepAliveConfig: ?SocketKeepAliveConfig` - Keep-alive configuration
- `_socketLinger: ?Duration` - Linger duration on close
- `_socketNoDelay: Bool` - TCP_NODELAY flag (default: true)
- `_socketReadTimeout: ?Duration` - Socket read timeout
- `_socketWriteTimeout: ?Duration` - Socket write timeout
- `_socketReceiveBufferSize: ?Int64` - Receive buffer size in bytes
- `_socketSendBufferSize: ?Int64` - Send buffer size in bytes

## Configuration Methods (Setters)

All setter methods return `T` for method chaining.

### `self(): T`

Return this instance for method chaining.

**Returns:**
- `T` - this instance cast to the concrete type T

### `backlog(backlog: Int32): T`

Set the backlog for the server socket.

**Parameters:**
- `backlog: Int32` - the backlog value

### `clientTimeout(clientTimeout: Int32): T`

Set the client timeout.

**Parameters:**
- `clientTimeout: Int32` - the timeout value in milliseconds

### `port(port: Int32): T`

Set the port to bind to (binds to 127.0.0.1).

**Parameters:**
- `port: Int32` - the port number

### `bindAddr(bindAddr: IPSocketAddress): T`

Set the bind address.

**Parameters:**
- `bindAddr: IPSocketAddress` - the address to bind to

### `maxFrameSize(maxFrameSize: Int): T`

Set the maximum frame size.

**Parameters:**
- `maxFrameSize: Int` - the maximum frame size in bytes

### `socketKeepAliveConfig(socketKeepAliveConfig: SocketKeepAliveConfig): T`

Set the socket keep-alive configuration.

**Parameters:**
- `socketKeepAliveConfig: SocketKeepAliveConfig` - the keep-alive configuration

### `socketLinger(socketLinger: Duration): T`

Set the socket linger duration.

**Parameters:**
- `socketLinger: Duration` - the linger duration

### `socketNoDelay(socketNoDelay: Bool): T`

Set whether to enable TCP_NODELAY.

**Parameters:**
- `socketNoDelay: Bool` - true to enable TCP_NODELAY, false to disable

### `socketReadTimeout(socketReadTimeout: Duration): T`

Set the socket read timeout.

**Parameters:**
- `socketReadTimeout: Duration` - the read timeout duration

### `socketWriteTimeout(socketWriteTimeout: Duration): T`

Set the socket write timeout.

**Parameters:**
- `socketWriteTimeout: Duration` - the write timeout duration

### `socketReceiveBufferSize(socketReceiveBufferSize: Int64): T`

Set the socket receive buffer size.

**Parameters:**
- `socketReceiveBufferSize: Int64` - the receive buffer size in bytes

### `socketSendBufferSize(socketSendBufferSize: Int64): T`

Set the socket send buffer size.

**Parameters:**
- `socketSendBufferSize: Int64` - the send buffer size in bytes

## Accessor Methods (Getters)

### `getBacklog(): Int32`

Get the backlog value.

**Returns:**
- `Int32` - the backlog value

### `getClientTimeout(): Int32`

Get the client timeout value.

**Returns:**
- `Int32` - the client timeout value

### `getBindAddr(): ?IPSocketAddress`

Get the bind address.

**Returns:**
- `?IPSocketAddress` - the bind address or None if not set

### `getMaxFrameSize(): Int`

Get the maximum frame size.

**Returns:**
- `Int` - the maximum frame size

### `getSocketKeepAliveConfig(): ?SocketKeepAliveConfig`

Get the socket keep-alive configuration.

**Returns:**
- `?SocketKeepAliveConfig` - the socket keep-alive configuration or None if not set

### `getSocketLinger(): ?Duration`

Get the socket linger duration.

**Returns:**
- `?Duration` - the socket linger duration or None if not set

### `getSocketNoDelay(): Bool`

Get whether TCP_NODELAY is enabled.

**Returns:**
- `Bool` - true if TCP_NODELAY is enabled, false otherwise

### `getSocketReadTimeout(): ?Duration`

Get the socket read timeout.

**Returns:**
- `?Duration` - the socket read timeout duration or None if not set

### `getSocketWriteTimeout(): ?Duration`

Get the socket write timeout.

**Returns:**
- `?Duration` - the socket write timeout duration or None if not set

### `getSocketReceiveBufferSize(): ?Int64`

Get the socket receive buffer size.

**Returns:**
- `?Int64` - the socket receive buffer size in bytes or None if not set

### `getSocketSendBufferSize(): ?Int64`

Get the socket send buffer size.

**Returns:**
- `?Int64` - the socket send buffer size in bytes or None if not set

## Usage Example

```cangjie
// Create concrete implementation (e.g., ServerSocketTransportArgs)
let args = ServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .backlog(100)
    .clientTimeout(30_000)
    .maxFrameSize(16_384_000)
    .socketNoDelay(true)
    .socketKeepAliveConfig(SocketKeepAliveConfig(
        enabled: true,
        idleTime: 60_000,
        interval: 10_000,
        count: 3
    ))
    .socketLinger(Duration.seconds(5))
    .socketReadTimeout(Duration.seconds(30))
    .socketWriteTimeout(Duration.seconds(30))
    .socketReceiveBufferSize(131072)
    .socketSendBufferSize(131072)

// Use with server transport
let serverTransport = TServerSocket(args)
```

## Configuration Examples

### Minimal Configuration

```cangjie
let args = ServerSocketTransportArgs()
    .port(9090)

let serverTransport = TServerSocket(args)
```

### Production Configuration

```cangjie
let args = ServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .backlog(200)
    .clientTimeout(60_000)
    .socketNoDelay(true)
    .socketKeepAliveConfig(SocketKeepAliveConfig(
        enabled: true,
        idleTime: 120_000,
        interval: 30_000,
        count: 3
    ))
    .socketReadTimeout(Duration.seconds(60))
    .socketWriteTimeout(Duration.seconds(60))
    .socketReceiveBufferSize(262144)  // 256 KB
    .socketSendBufferSize(262144)     // 256 KB

let serverTransport = TServerSocket(args)
```

### High-Throughput Configuration

```cangjie
let args = ServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .backlog(500)
    .socketNoDelay(true)
    .socketReceiveBufferSize(524288)  // 512 KB
    .socketSendBufferSize(524288)     // 512 KB
    .maxFrameSize(32_768_000)         // 32 MB

let serverTransport = TServerSocket(args)
```

### Low-Latency Configuration

```cangjie
let args = ServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .socketNoDelay(true)              // Disable Nagle
    .clientTimeout(5_000)             // Short timeout
    .socketReadTimeout(Duration.milliseconds(100))
    .socketWriteTimeout(Duration.milliseconds(100))

let serverTransport = TServerSocket(args)
```

## Configuration Parameters Explained

### Backlog
- Number of pending connections the server can queue
- Default: 0 (uses system default, currently 50)
- Higher values support more concurrent connection attempts
- Useful for high-load scenarios

### Client Timeout
- Timeout for accepted client connections
- In milliseconds (0 = no timeout)
- Applied to all accepted connections
- Helps prevent hung connections

### Bind Address
- IP address and port to bind to
- "127.0.0.1" = localhost only
- "0.0.0.0" = all interfaces
- Can use IPv6 addresses

### Max Frame Size
- Maximum size of a single message frame
- Default: `TConfiguration.DEFAULT_MAX_FRAME_SIZE`
- Protects against memory exhaustion
- Should match client configuration

### Socket Keep-Alive
- Detects dead connections
- `idleTime`: milliseconds before first probe
- `interval`: milliseconds between probes
- `count`: failed probes before closing

### Socket Linger
- Behavior when closing socket with unsent data
- `enabled`: true to wait for data to send
- `timeout`: seconds to wait (0 = immediate)
- Helps ensure data is sent

### TCP_NODELAY
- Disables Nagle's algorithm
- Default: true (disabled)
- True = lower latency, more packets
- False = fewer packets, slightly higher latency

### Read/Write Timeouts
- Duration type for precise timing
- Prevents blocking indefinitely
- Applies per read/write operation
- Essential for reliable servers

### Buffer Sizes
- OS-level socket buffers
- Larger = higher throughput
- Match to typical message sizes
- Too large wastes memory

## Design Pattern

This is a **Builder Pattern** implementation with method chaining:

```cangjie
// Each method returns self() for chaining
args.method1(value1)
    .method2(value2)
    .method3(value3)

// Equivalent to:
args.method1(value1)
args.method2(value2)
args.method3(value3)
```

## Inheritance Example

```cangjie
public class ServerSocketTransportArgs <: AbstractServerTransportArgs<ServerSocketTransportArgs> {
    private var _serverSocket: ?TcpServerSocket = None
    
    public override func self(): ServerSocketTransportArgs {
        this
    }
    
    public func serverSocket(socket: TcpServerSocket): ServerSocketTransportArgs {
        _serverSocket = socket
        this
    }
    
    public func getServerSocket(): ?TcpServerSocket {
        _serverSocket
    }
}
```

## Best Practices

1. **Always set bind address** or port
2. **Enable TCP_NODELAY** for RPC workloads
3. **Configure timeouts** to prevent hung connections
4. **Tune buffer sizes** based on message patterns
5. **Use keep-alive** for long-lived connections
6. **Set appropriate backlog** for expected load
7. **Match frame size** with client configuration
8. **Test configuration** under realistic load

## Thread Safety

- Configuration objects are not thread-safe
- Should be configured before use
- Don't modify after passing to transport
- Create separate instances for concurrent use

## Notes

- Abstract base class requiring concrete implementation
- Generic parameter T enables type-safe method chaining
- All setters return T for fluent API
- All getters return current values
- Optional values default to None
- Backlog 0 means system default (50)
- TCP_NODELAY defaults to true (Nagle disabled)
- Max frame size defaults to TConfiguration constant
- Duration types provide better API than milliseconds
- Socket options are optional (None = OS defaults)
- Configuration is immutable after transport creation
- Used by ServerSocketTransportArgs and similar classes

