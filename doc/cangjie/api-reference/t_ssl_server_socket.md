# TSSLServerSocket

SSL/TLS server socket implementation that wraps a TcpServerSocket with TLS functionality. This class provides secure server socket functionality by wrapping a TcpServerSocket with TLS encryption. It handles TLS handshakes, socket configuration, and creates secure transport instances for client connections.

## Class Declaration

```cangjie
public class TSSLServerSocket <: TServerTransport
```

## Constructor

### `init(serverSocket: TcpServerSocket, serverConfig: TlsServerConfig, args: TSSLServerSocketTransportArgs)`

Create a TLS server socket with the specified configuration.

**Parameters:**
- `serverSocket: TcpServerSocket` - the underlying TcpServerSocket to wrap
- `serverConfig: TlsServerConfig` - the TLS server configuration for encryption
- `args: TSSLServerSocketTransportArgs` - the SSL server socket transport arguments

## Methods

### `listen(): Unit`

Start listening for incoming TLS connections.

### `accept(): TTransport`

Accept a TLS connection from the server socket.

**Returns:**
- `TTransport` - a TTransport object representing the TLS connection

**Throws:**
- `TTransportException` - if the connection cannot be accepted

### `close(): Unit`

Close the TLS server socket.

### `interrupt(): Unit`

Interrupt the TLS server socket (closes it).

### `isClosed(): Bool`

Check if the TLS server socket is closed.

**Returns:**
- `Bool` - true if the socket is closed, false otherwise

### `getServerSocket(): TcpServerSocket`

Get the underlying server socket.

**Returns:**
- `TcpServerSocket` - the underlying TcpServerSocket instance

## Features

- **TLS/SSL encryption**: Secure communication using TLS
- **TLS handshake**: Automatic handshake with configurable timeout
- **Socket configuration**: Full control over socket options
- **Error handling**: Graceful cleanup on connection failures
- **Timeout support**: Handshake, read, and write timeouts

## Usage Examples

### Basic SSL Server

```cangjie
import stdx.net.tls.TlsServerConfig
import stdx.net.tls.CertificateAndKey

// Load certificate and key
let certAndKey = CertificateAndKey.fromFiles(
    certPath: "/path/to/cert.pem",
    keyPath: "/path/to/key.pem"
)

// Create TLS configuration
let tlsConfig = TlsServerConfig()
    .setCertificateAndKey(certAndKey)

// Create server socket
let tcpSocket = TcpServerSocket(bindAt: IPSocketAddress("0.0.0.0", 9443))

// Configure transport
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .clientTimeout(30_000)
    .socketNoDelay(true)

// Create SSL server socket
let serverTransport = TSSLServerSocket(tcpSocket, tlsConfig, args)

// Start listening
serverTransport.listen()

// Accept connections
while (!serverTransport.isClosed()) {
    let clientTransport = serverTransport.accept()
    // Handle client...
}
```

### Complete Server Example

```cangjie
main() {
    // Load TLS certificate and key
    let certAndKey = CertificateAndKey.fromFiles(
        certPath: "/etc/ssl/server-cert.pem",
        keyPath: "/etc/ssl/server-key.pem"
    )
    
    // Create TLS server configuration
    let tlsConfig = TlsServerConfig()
        .setCertificateAndKey(certAndKey)
        .setMinTlsVersion(TlsVersion.TLS_1_2)  // Minimum TLS 1.2
        .setCipherSuites([
            "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384",
            "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256"
        ])
    
    // Create TCP server socket
    let tcpSocket = TcpServerSocket(bindAt: IPSocketAddress("0.0.0.0", 9443))
    
    // Configure SSL transport arguments
    let sslArgs = TSSLServerSocketTransportArgs()
        .bindAddr(IPSocketAddress("0.0.0.0", 9443))
        .backlog(100)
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
    
    // Create SSL server transport
    let serverTransport = TSSLServerSocket(tcpSocket, tlsConfig, sslArgs)
    
    // Configure Thrift server
    let serverArgs = ServerArgs(serverTransport)
        .setProcessor({ _ => MyServiceProcessor(MyServiceImpl()) })
        .setTransport({ t => TFramedTransport(t) })
        .setProtocol({ t => TBinaryProtocol(t) })
    
    // Start server
    let server = TSimpleServer(serverArgs)
    println("Starting SSL server on port 9443...")
    server.serve()
}
```

### With Client Authentication

```cangjie
// Configure mutual TLS (client authentication)
let certAndKey = CertificateAndKey.fromFiles(
    certPath: "/etc/ssl/server-cert.pem",
    keyPath: "/etc/ssl/server-key.pem"
)

let caCert = Certificate.fromFile("/etc/ssl/ca-cert.pem")

let tlsConfig = TlsServerConfig()
    .setCertificateAndKey(certAndKey)
    .setClientCertificateAuthority(caCert)
    .setRequireClientCertificate(true)  // Require client auth

let serverTransport = TSSLServerSocket(tcpSocket, tlsConfig, args)
```

### With Custom Timeouts

```cangjie
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .clientTimeout(15_000)  // 15s handshake timeout
    .socketReadTimeout(Duration.seconds(30))
    .socketWriteTimeout(Duration.seconds(30))

let serverTransport = TSSLServerSocket(tcpSocket, tlsConfig, args)
```

### Production Configuration

```cangjie
// Certificate and key
let certAndKey = CertificateAndKey.fromFiles(
    certPath: "/etc/ssl/certs/server.pem",
    keyPath: "/etc/ssl/private/server-key.pem"
)

// Strict TLS configuration
let tlsConfig = TlsServerConfig()
    .setCertificateAndKey(certAndKey)
    .setMinTlsVersion(TlsVersion.TLS_1_3)  // TLS 1.3 only
    .setMaxTlsVersion(TlsVersion.TLS_1_3)
    .setCipherSuites([
        "TLS_AES_256_GCM_SHA384",
        "TLS_AES_128_GCM_SHA256"
    ])

// Socket configuration
let args = TSSLServerSocketTransportArgs()
    .bindAddr(IPSocketAddress("0.0.0.0", 9443))
    .backlog(200)
    .clientTimeout(30_000)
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

let tcpSocket = TcpServerSocket(bindAt: IPSocketAddress("0.0.0.0", 9443))
let serverTransport = TSSLServerSocket(tcpSocket, tlsConfig, args)
```

## TLS Handshake Process

```cangjie
// When accept() is called:

// 1. Accept TCP connection
let tcpSocket = serverSocket.accept()

// 2. Configure socket options
configureSocket(tcpSocket)

// 3. Create TLS socket
let tlsSocket = TlsSocket.server(tcpSocket, serverConfig: tlsConfig)

// 4. Perform TLS handshake
let handshakeTimeout = if (clientTimeout > 0) {
    Duration.millisecond * clientTimeout
} else {
    Duration.second * 30  // Default 30s
}
tlsSocket.handshake(timeout: handshakeTimeout)

// 5. Set read/write timeouts
tlsSocket.readTimeout = socketReadTimeout
tlsSocket.writeTimeout = socketWriteTimeout

// 6. Return SSL transport
return TSSLSocketTransport(tcpSocket, tlsSocket)
```

## Error Handling

### Connection Acceptance Errors

```cangjie
try {
    let clientTransport = serverTransport.accept()
    // Process client...
} catch (e: TTransportException) {
    println("Failed to accept connection: ${e.message}")
    // Continue accepting other clients
}
```

### TLS Handshake Errors

```cangjie
// Handshake errors are caught and converted to TTransportException
try {
    let client = serverTransport.accept()
} catch (e: TTransportException) {
    if (e.message.contains("handshake")) {
        println("TLS handshake failed: ${e.message}")
        // Possible causes:
        // - Client doesn't support required TLS version
        // - Certificate validation failed
        // - Handshake timeout
        // - Protocol error
    }
}
```

### Resource Cleanup

The accept() method ensures proper cleanup on errors:

```cangjie
// On error:
try {
    tlsSocket?.close()  // Close TLS socket first
} finally {
    tcpSocket?.close()  // Then close TCP socket
}
```

## Socket Configuration

All socket options are applied to accepted connections:

```cangjie
private func configureSocket(socket: TcpSocket) {
    // Keep-alive
    if (let Some(config) <- args.getSocketKeepAliveConfig()) {
        socket.keepAlive = config
    }
    
    // Linger
    if (let Some(linger) <- args.getSocketLinger()) {
        socket.linger = linger
    }
    
    // TCP_NODELAY
    socket.noDelay = args.getSocketNoDelay()
    
    // Timeouts (applied before TLS handshake)
    if (let Some(timeout) <- args.getSocketReadTimeout()) {
        socket.readTimeout = timeout
    }
    if (let Some(timeout) <- args.getSocketWriteTimeout()) {
        socket.writeTimeout = timeout
    }
    
    // Buffer sizes
    if (let Some(size) <- args.getSocketReceiveBufferSize()) {
        socket.receiveBufferSize = size
    }
    if (let Some(size) <- args.getSocketSendBufferSize()) {
        socket.sendBufferSize = size
    }
}
```

## Certificate Management

### Loading Certificates

```cangjie
// From files
let certAndKey = CertificateAndKey.fromFiles(
    certPath: "/path/to/cert.pem",
    keyPath: "/path/to/key.pem"
)

// From strings
let certAndKey = CertificateAndKey.fromStrings(
    certPem: certString,
    keyPem: keyString
)
```

### Certificate Rotation

```cangjie
// For certificate rotation, create new server
func rotateCertificates() {
    // Stop old server
    oldServer.stop()
    
    // Load new certificates
    let newCertAndKey = CertificateAndKey.fromFiles(
        certPath: "/etc/ssl/new-cert.pem",
        keyPath: "/etc/ssl/new-key.pem"
    )
    
    let newTlsConfig = TlsServerConfig()
        .setCertificateAndKey(newCertAndKey)
    
    // Create new server transport
    let newServerTransport = TSSLServerSocket(
        TcpServerSocket(bindAt: address),
        newTlsConfig,
        args
    )
    
    // Start new server
    let newServer = TSimpleServer(ServerArgs(newServerTransport)...)
    newServer.serve()
}
```

## Security Best Practices

1. **Use TLS 1.2 or higher**: Disable older protocols
2. **Select strong cipher suites**: Use modern, secure ciphers
3. **Validate certificates**: Ensure proper certificate chain
4. **Set handshake timeout**: Prevent slowloris attacks
5. **Enable keep-alive**: Detect dead connections
6. **Use strong keys**: At least 2048-bit RSA or 256-bit ECC
7. **Monitor for expiry**: Rotate certificates before expiration
8. **Consider client auth**: For sensitive services

## TLS Configuration Examples

### Minimum TLS 1.2

```cangjie
let tlsConfig = TlsServerConfig()
    .setCertificateAndKey(certAndKey)
    .setMinTlsVersion(TlsVersion.TLS_1_2)
```

### TLS 1.3 Only

```cangjie
let tlsConfig = TlsServerConfig()
    .setCertificateAndKey(certAndKey)
    .setMinTlsVersion(TlsVersion.TLS_1_3)
    .setMaxTlsVersion(TlsVersion.TLS_1_3)
```

### Custom Cipher Suites

```cangjie
let tlsConfig = TlsServerConfig()
    .setCertificateAndKey(certAndKey)
    .setCipherSuites([
        "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384",
        "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256",
        "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384",
        "TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256"
    ])
```

## Performance Considerations

- **TLS overhead**: Encryption adds latency and CPU usage
- **Handshake cost**: Initial handshake is expensive
- **Connection reuse**: Prefer persistent connections
- **Buffer sizes**: Larger buffers can improve throughput
- **TCP_NODELAY**: Usually recommended for RPC
- **Cipher selection**: Some ciphers are faster than others

## Comparison with TServerSocket

```cangjie
// Non-SSL
let plainSocket = TServerSocket(9090)
// - No encryption
// - Lower latency
// - Less CPU usage
// - Not secure over network

// SSL
let sslSocket = TSSLServerSocket(tcpSocket, tlsConfig, args)
// - Encrypted communication
// - Higher latency (TLS handshake)
// - More CPU usage (encryption)
// - Secure over network
// - Requires certificates
```

## Testing

### Test SSL Server

```cangjie
@Test
func testSSLServer() {
    // Create test certificate
    let certAndKey = createTestCertificate()
    
    let tlsConfig = TlsServerConfig()
        .setCertificateAndKey(certAndKey)
    
    let tcpSocket = TcpServerSocket(
        bindAt: IPSocketAddress("127.0.0.1", 9443)
    )
    
    let args = TSSLServerSocketTransportArgs()
        .bindAddr(IPSocketAddress("127.0.0.1", 9443))
    
    let serverTransport = TSSLServerSocket(tcpSocket, tlsConfig, args)
    
    serverTransport.listen()
    assert(!serverTransport.isClosed())
    
    serverTransport.close()
    assert(serverTransport.isClosed())
}
```

## Common Issues

### Handshake Timeout

```cangjie
// Problem: Handshake takes too long
// Solution: Increase clientTimeout
let args = TSSLServerSocketTransportArgs()
    .clientTimeout(60_000)  // Increase to 60s
```

### Certificate Not Found

```cangjie
// Problem: Certificate file not found
// Solution: Check file paths and permissions
try {
    let certAndKey = CertificateAndKey.fromFiles(
        certPath: "/etc/ssl/cert.pem",
        keyPath: "/etc/ssl/key.pem"
    )
} catch (e: Exception) {
    println("Failed to load certificate: ${e.message}")
    // Check file exists and is readable
}
```

### Protocol Version Mismatch

```cangjie
// Problem: Client doesn't support required TLS version
// Solution: Allow older versions or update clients
let tlsConfig = TlsServerConfig()
    .setCertificateAndKey(certAndKey)
    .setMinTlsVersion(TlsVersion.TLS_1_2)  // Allow TLS 1.2+
```

## Notes

- Implements TServerTransport interface
- Wraps TcpServerSocket with TLS encryption
- Performs automatic TLS handshake on accept
- Default handshake timeout is 30 seconds
- Applies socket configuration to each accepted connection
- Creates TSSLSocketTransport for clients
- Ensures resource cleanup on errors
- interrupt() is equivalent to close()
- Requires valid TLS certificate and key
- Supports TLS 1.2 and TLS 1.3
- Compatible with all Thrift server implementations
- Thread-safe for accept operations
- Certificate must be PEM format
- Private key must be unencrypted or password-protected
- Can enforce client certificate authentication

