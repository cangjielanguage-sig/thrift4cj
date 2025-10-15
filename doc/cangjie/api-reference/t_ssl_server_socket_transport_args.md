# TSSLServerSocketTransportArgs

SSL/TLS transport parameters for configuring server sockets. This class holds configuration parameters for SSL/TLS server connections, extending `AbstractServerTransportArgs` to provide common socket settings along with SSL/TLS specific options.

## Class Declaration

```cangjie
public class TSSLServerSocketTransportArgs <: AbstractServerTransportArgs<TSSLServerSocketTransportArgs>
```

## Methods

### `self(): TSSLServerSocketTransportArgs`

Return this instance for method chaining.

**Returns:**
- `TSSLServerSocketTransportArgs` - this TSSLServerSocketTransportArgs instance

## Inherited Configuration Methods

All methods from `AbstractServerTransportArgs` are available:

### Network Configuration
- `backlog(backlog: Int32)` - set connection backlog
- `clientTimeout(clientTimeout: Int32)` - set client timeout in milliseconds
- `port(port: Int32)` - set port to bind to
- `bindAddr(bindAddr: IPSocketAddress)` - set bind address
- `maxFrameSize(maxFrameSize: Int)` - set maximum frame size

### Socket Options
- `socketKeepAliveConfig(config: SocketKeepAliveConfig)` - set keep-alive configuration
- `socketLinger(linger: Duration)` - set linger duration
- `socketNoDelay(noDelay: Bool)` - set TCP_NODELAY flag
- `socketReadTimeout(timeout: Duration)` - set read timeout
- `socketWriteTimeout(timeout: Duration)` - set write timeout
- `socketReceiveBufferSize(size: Int64)` - set receive buffer size
- `socketSendBufferSize(size: Int64)` - set send buffer size

## Purpose

TSSLServerSocketTransportArgs provides:
- Configuration for SSL/TLS server sockets
- Method chaining for fluent API
- Inheritance of common socket options
- Foundation for secure Thrift servers

## Usage Examples

### Basic SSL Server Configuration

```cangjie
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9090))
    .clientTimeout(30_000)
    .socketNoDelay(true)

// Use with TSSLServerSocket
let serverTransport = TSSLServerSocket(args)
```

### Production SSL Configuration

```cangjie
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .backlog(200)
    .clientTimeout(60_000)
    .maxFrameSize(16_384_000)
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

let serverTransport = TSSLServerSocket(args)
```

### Minimal Configuration

```cangjie
let args = TSSLServerSocketTransportArgs()
    .port(9443)

let serverTransport = TSSLServerSocket(args)
```

### With Custom Timeouts

```cangjie
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .clientTimeout(30_000)  // 30 seconds
    .socketReadTimeout(Duration.seconds(45))
    .socketWriteTimeout(Duration.seconds(45))

let serverTransport = TSSLServerSocket(args)
```

### High-Security Configuration

```cangjie
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .socketNoDelay(true)
    .socketReadTimeout(Duration.seconds(30))
    .socketWriteTimeout(Duration.seconds(30))
    .maxFrameSize(10_000_000)  // 10 MB limit
    .clientTimeout(20_000)      // Short timeout

let serverTransport = TSSLServerSocket(args)
```

## Method Chaining Pattern

```cangjie
// All methods return self() for chaining
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .clientTimeout(30_000)
    .socketNoDelay(true)
    .socketKeepAliveConfig(keepAlive)
    .socketReceiveBufferSize(131072)
    .socketSendBufferSize(131072)

// Equivalent to:
let args = TSSLServerSocketTransportArgs()
args.bindAddr(IPSocketAddress("0.0.0.0", 9443))
args.clientTimeout(30_000)
args.socketNoDelay(true)
// ... etc
```

## Accessing Configured Values

```cangjie
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .clientTimeout(30_000)

// Read back values
println("Bind address: ${args.getBindAddr()}")
println("Client timeout: ${args.getClientTimeout()}")
println("TCP_NODELAY: ${args.getSocketNoDelay()}")
```

## Complete Server Example

```cangjie
// Configure SSL server transport
let sslArgs = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .backlog(100)
    .clientTimeout(60_000)
    .socketNoDelay(true)
    .socketReadTimeout(Duration.seconds(30))
    .socketWriteTimeout(Duration.seconds(30))

// Create SSL server transport
let serverTransport = TSSLServerSocket(sslArgs)

// Configure server
let serverArgs = ServerArgs(serverTransport)
    .setProcessor({ _ => MyServiceProcessor(MyServiceImpl()) })
    .setTransport({ t => TFramedTransport(t) })
    .setProtocol({ t => TBinaryProtocol(t) })

// Start server
let server = TSimpleServer(serverArgs)
println("Starting SSL server on port 9443...")
server.serve()
```

## Configuration Recommendations

### For Development

```cangjie
let args = TSSLServerSocketTransportArgs()
    .port(9443)
    .socketNoDelay(true)
```

### For Production

```cangjie
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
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
    .socketReceiveBufferSize(262144)
    .socketSendBufferSize(262144)
    .maxFrameSize(16_384_000)
```

### For High-Throughput

```cangjie
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .backlog(500)
    .socketNoDelay(true)
    .socketReceiveBufferSize(524288)  // 512 KB
    .socketSendBufferSize(524288)     // 512 KB
    .maxFrameSize(32_768_000)         // 32 MB
```

### For Low-Latency

```cangjie
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .socketNoDelay(true)              // Disable Nagle
    .clientTimeout(5_000)             // Short timeout
    .socketReadTimeout(Duration.milliseconds(100))
    .socketWriteTimeout(Duration.milliseconds(100))
```

## Security Considerations

When using SSL/TLS:
1. **Always use port 9443 or similar** - convention for SSL services
2. **Set appropriate timeouts** - prevent resource exhaustion
3. **Limit frame size** - protect against DoS attacks
4. **Enable keep-alive** - detect dead connections
5. **Configure buffer sizes** - balance memory vs throughput
6. **Use TCP_NODELAY** - typically desired for RPC

## Difference from ServerSocketTransportArgs

```cangjie
// Regular (non-SSL)
let regularArgs = ServerSocketTransportArgs()
    .port(9090)

let regularTransport = TServerSocket(regularArgs)

// SSL/TLS
let sslArgs = TSSLServerSocketTransportArgs()
    .port(9443)

let sslTransport = TSSLServerSocket(sslArgs)
```

Both share the same configuration options, but SSL transport adds encryption.

## Best Practices

1. **Use standard SSL port (9443)** for HTTPS-like services
2. **Configure timeouts** to prevent hung connections
3. **Enable TCP_NODELAY** for low-latency RPC
4. **Set buffer sizes** appropriate to message sizes
5. **Use keep-alive** for long-lived connections
6. **Set backlog** based on expected load
7. **Limit frame size** for security
8. **Test configuration** under realistic load

## Thread Safety

- Configuration objects are not thread-safe
- Configure before passing to TSSLServerSocket
- Don't modify after transport creation
- Create separate instances for concurrent configuration

## Default Values

Inherited from `AbstractServerTransportArgs`:
- `backlog`: 0 (system default, typically 50)
- `clientTimeout`: 0 (no timeout)
- `socketNoDelay`: true (Nagle disabled)
- `maxFrameSize`: TConfiguration.DEFAULT_MAX_FRAME_SIZE
- Other socket options: None (OS defaults)

## Notes

- Extends AbstractServerTransportArgs for configuration
- Provides type-safe method chaining via self()
- All inherited socket options available
- Used exclusively with TSSLServerSocket
- Shares configuration API with ServerSocketTransportArgs
- SSL/TLS specific options may be added in future
- Currently focused on socket-level configuration
- Encryption parameters handled by TSSLServerSocket
- Method chaining enables fluent configuration
- Getter methods available for all properties
- Port 9443 is convention for SSL services
- Compatible with all Thrift server implementations

