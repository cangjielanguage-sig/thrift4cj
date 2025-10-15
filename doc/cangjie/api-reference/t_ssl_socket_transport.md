# TSSLSocketTransport

TLS-backed transport that wraps a TlsSocket and adapts it to TTransport. This class provides secure transport functionality by wrapping a TlsSocket with TLS encryption. It handles TLS handshakes, connection establishment, and provides secure data transmission for Thrift protocols.

## Class Declaration

```cangjie
public class TSSLSocketTransport <: TEndpointTransport
```

## Important Notes

- **No global CA store**: Cangjie does not provide a global CA store. Configure verification per-socket via `TlsClientConfig.verifyMode` (e.g., CustomCA or TrustAll)
- **Connection failures**: Connection and handshake failures throw `TTransportException.NOT_OPEN` with messages: "Connect error" or "TLS handshake error" respectively
- **SNI domain**: SNI domain is derived from host when not provided in the client config

## Properties

### `tls: TlsSocket`

Get the underlying TLS socket.

**Returns:**
- `TlsSocket` - the TlsSocket instance used for secure communication

### `tcp: TcpSocket`

Get the underlying TCP socket.

**Returns:**
- `TcpSocket` - the TcpSocket instance used for the underlying connection

### `readTimeout: ?Duration`

Get or set the read timeout for the TLS transport.

**Returns:**
- `?Duration` - the current read timeout duration, or None if no timeout is set

### `writeTimeout: ?Duration`

Get or set the write timeout for the TLS transport.

**Returns:**
- `?Duration` - the current write timeout duration, or None if no timeout is set

## Constructors

### Client Constructor

```cangjie
public init(
    host!: String, 
    port!: UInt16, 
    timeoutMillis!: Int32 = 0, 
    config!: TlsClientConfig = TlsClientConfig()
)
```

Create a TLS client transport and perform the TLS handshake.

**Parameters:**
- `host: String` - remote hostname or IP address
- `port: UInt16` - remote port number
- `timeoutMillis: Int32` - connect/handshake timeout in milliseconds (0 means no timeout, default: 0)
- `config: TlsClientConfig` - TLS client configuration (must set verifyMode explicitly, default: TlsClientConfig())

**Throws:**
- `TTransportException.NOT_OPEN` - on connect or TLS handshake failures

### Socket Constructor

```cangjie
public init(tcp: TcpSocket, tls: TlsSocket)
```

Alternative constructor with an existing connected TlsSocket.

**Parameters:**
- `tcp: TcpSocket` - the underlying TCP socket
- `tls: TlsSocket` - the TLS socket for secure communication

## Methods

### `isOpen(): Bool`

Check if the TLS transport is open.

**Returns:**
- `Bool` - true if the transport is open, false otherwise

### `close(): Unit`

Close the TLS transport.

### `read(size: Int32): Data`

Read data from the TLS transport.

**Parameters:**
- `size: Int32` - number of bytes to read

**Returns:**
- `Data` - containing the read bytes

**Throws:**
- `TTransportException.END_OF_FILE` - when the stream closes before reading requested bytes

### `write(data: Data): Unit`

Write data to the TLS transport.

**Parameters:**
- `data: Data` - the data to write

### `flush(): Unit`

Flush any buffered data to the TLS transport.

## Usage Examples

### Basic SSL Client

```cangjie
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.VerifyMode

// Create TLS configuration
let tlsConfig = TlsClientConfig()
    .setVerifyMode(VerifyMode.TrustAll)  // For testing only!

// Connect with TLS
let transport = TSSLSocketTransport(
    host: "localhost",
    port: 9443,
    timeoutMillis: 5000,
    config: tlsConfig
)

// Transport is already connected and handshake is complete
println("Connected: ${transport.isOpen()}")

// Use with protocol
let protocol = TBinaryProtocol(transport)
let client = MyServiceClient(protocol)

// Make calls
let result = client.someMethod(args)

// Clean up
transport.close()
```

### With Certificate Verification

```cangjie
import stdx.net.tls.Certificate

// Load CA certificate
let caCert = Certificate.fromFile("/etc/ssl/certs/ca-cert.pem")

// Configure verification
let tlsConfig = TlsClientConfig()
    .setVerifyMode(VerifyMode.CustomCA)
    .addCaCertificate(caCert)
    .setDomain("example.com")  // For SNI and verification

// Connect with verification
let transport = TSSLSocketTransport(
    host: "example.com",
    port: 9443,
    timeoutMillis: 10_000,
    config: tlsConfig
)
```

### With Client Certificate (Mutual TLS)

```cangjie
import stdx.net.tls.CertificateAndKey

// Load client certificate and key
let clientCertAndKey = CertificateAndKey.fromFiles(
    certPath: "/etc/ssl/client-cert.pem",
    keyPath: "/etc/ssl/client-key.pem"
)

// Load server CA
let serverCaCert = Certificate.fromFile("/etc/ssl/ca-cert.pem")

// Configure mutual TLS
let tlsConfig = TlsClientConfig()
    .setVerifyMode(VerifyMode.CustomCA)
    .addCaCertificate(serverCaCert)
    .setCertificateAndKey(clientCertAndKey)
    .setDomain("server.example.com")

let transport = TSSLSocketTransport(
    host: "server.example.com",
    port: 9443,
    timeoutMillis: 10_000,
    config: tlsConfig
)
```

### With Timeouts

```cangjie
let tlsConfig = TlsClientConfig()
    .setVerifyMode(VerifyMode.TrustAll)

let transport = TSSLSocketTransport(
    host: "localhost",
    port: 9443,
    timeoutMillis: 5000,  // 5s connect/handshake timeout
    config: tlsConfig
)

// Set read/write timeouts
transport.readTimeout = Duration.seconds(30)
transport.writeTimeout = Duration.seconds(30)

// Use transport...
```

### Production Configuration

```cangjie
// Load CA certificates
let caCert = Certificate.fromFile("/etc/ssl/certs/ca-bundle.crt")

// Configure strict TLS
let tlsConfig = TlsClientConfig()
    .setVerifyMode(VerifyMode.CustomCA)
    .addCaCertificate(caCert)
    .setDomain("api.production.com")
    .setMinTlsVersion(TlsVersion.TLS_1_2)
    .setMaxTlsVersion(TlsVersion.TLS_1_3)
    .setCipherSuites([
        "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384",
        "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256",
        "TLS_AES_256_GCM_SHA384",
        "TLS_AES_128_GCM_SHA256"
    ])

let transport = TSSLSocketTransport(
    host: "api.production.com",
    port: 9443,
    timeoutMillis: 10_000,
    config: tlsConfig
)

transport.readTimeout = Duration.seconds(60)
transport.writeTimeout = Duration.seconds(60)
```

### Using Existing Sockets

```cangjie
// For server-side or advanced scenarios
let tcpSocket = TcpSocket("localhost", 9443)
tcpSocket.connect()

let tlsConfig = TlsClientConfig()
    .setVerifyMode(VerifyMode.TrustAll)

let tlsSocket = TlsSocket.client(tcpSocket, session: None, clientConfig: tlsConfig)
tlsSocket.handshake()

// Wrap in transport
let transport = TSSLSocketTransport(tcpSocket, tlsSocket)
```

## Connection Flow

```cangjie
// When creating TSSLSocketTransport:

// 1. Create TCP socket
let tcpSocket = TcpSocket(host, port)

// 2. Connect TCP socket
tcpSocket.connect(timeout: connectTimeout)

// 3. Set SNI domain (if not provided)
if (config.domain.isNone()) {
    config.domain = host
}

// 4. Create TLS socket
let tlsSocket = TlsSocket.client(tcpSocket, session: None, clientConfig: config)

// 5. Perform TLS handshake
tlsSocket.handshake(timeout: connectTimeout)

// 6. Transport is ready to use
```

## Error Handling

### Connection Errors

```cangjie
try {
    let transport = TSSLSocketTransport(
        host: "localhost",
        port: 9443,
        timeoutMillis: 5000,
        config: tlsConfig
    )
} catch (e: TTransportException) {
    if (e.getType() == TTransportException.NOT_OPEN) {
        println("Connection failed: ${e.message}")
        // Could be:
        // - "Connect error" - TCP connection failed
        // - "TLS handshake error" - TLS handshake failed
    }
}
```

### Read Errors

```cangjie
try {
    let data = transport.read(100)
} catch (e: TTransportException) {
    if (e.getType() == TTransportException.END_OF_FILE) {
        println("Connection closed by peer")
    }
}
```

### Certificate Verification Errors

```cangjie
try {
    let transport = TSSLSocketTransport(
        host: "untrusted.example.com",
        port: 9443,
        config: tlsConfig  // With CustomCA verification
    )
} catch (e: Exception) {
    println("Certificate verification failed: ${e.message}")
    // Possible causes:
    // - Certificate expired
    // - Hostname mismatch
    // - Self-signed certificate not in CA bundle
    // - Certificate chain invalid
}
```

### Graceful Cleanup

```cangjie
let transport: ?TSSLSocketTransport = None
try {
    transport = TSSLSocketTransport(
        host: "localhost",
        port: 9443,
        config: tlsConfig
    )
    // Use transport...
} finally {
    transport?.close()
}
```

## TLS Configuration

### Verify Modes

```cangjie
// Trust all (testing only, INSECURE!)
let config1 = TlsClientConfig()
    .setVerifyMode(VerifyMode.TrustAll)

// System CA (if available)
let config2 = TlsClientConfig()
    .setVerifyMode(VerifyMode.SystemCA)

// Custom CA (recommended for production)
let config3 = TlsClientConfig()
    .setVerifyMode(VerifyMode.CustomCA)
    .addCaCertificate(caCert)

// No verification (VERY INSECURE!)
let config4 = TlsClientConfig()
    .setVerifyMode(VerifyMode.None)
```

### TLS Version Control

```cangjie
// Minimum TLS 1.2
let config = TlsClientConfig()
    .setMinTlsVersion(TlsVersion.TLS_1_2)

// TLS 1.3 only
let config = TlsClientConfig()
    .setMinTlsVersion(TlsVersion.TLS_1_3)
    .setMaxTlsVersion(TlsVersion.TLS_1_3)
```

### SNI (Server Name Indication)

```cangjie
// Explicit domain (for SNI and verification)
let config = TlsClientConfig()
    .setDomain("api.example.com")

// Automatic (derived from host if not set)
let config = TlsClientConfig()
// domain will be set to host value automatically
```

## Security Best Practices

1. **Always verify certificates** in production (use CustomCA or SystemCA)
2. **Never use TrustAll** in production
3. **Set appropriate timeouts** to prevent hanging
4. **Use TLS 1.2 or higher** (disable older protocols)
5. **Validate hostname** matches certificate
6. **Keep CA certificates updated**
7. **Use client certificates** for mutual TLS when required
8. **Monitor for certificate expiry**

## Performance Considerations

- **Handshake cost**: TLS handshake adds latency
- **Encryption overhead**: CPU cost for encryption/decryption
- **Session resumption**: Consider implementing for repeated connections
- **Cipher selection**: Modern ciphers are faster
- **Connection reuse**: Prefer persistent connections

## Timeouts

```cangjie
let transport = TSSLSocketTransport(
    host: "localhost",
    port: 9443,
    timeoutMillis: 5000,  // Connect + handshake timeout
    config: tlsConfig
)

// Set operational timeouts
transport.readTimeout = Duration.seconds(30)   // Read operations
transport.writeTimeout = Duration.seconds(30)  // Write operations
```

### Timeout Behavior

- **connect timeout**: TCP connection timeout
- **handshake timeout**: TLS handshake timeout (same as connect)
- **read timeout**: Individual read operation timeout
- **write timeout**: Individual write operation timeout

## Thread Safety

- TSSLSocketTransport is not thread-safe
- Don't share across threads
- Create separate instance per thread
- Close from same thread that uses it

## Comparison with TSocket

```cangjie
// Plain TSocket
let plainTransport = TSocket(socket)
// - No encryption
// - Lower latency
// - Less CPU usage

// TSSLSocketTransport
let sslTransport = TSSLSocketTransport(host, port, config: tlsConfig)
// - Encrypted communication
// - Higher latency (TLS handshake)
// - More CPU usage (encryption)
// - Secure over network
// - Requires TLS configuration
```

## Common Patterns

### Retry with Backoff

```cangjie
func connectWithRetry(
    host: String,
    port: UInt16,
    tlsConfig: TlsClientConfig,
    maxRetries: Int32 = 3
): TSSLSocketTransport {
    var retries = 0
    var delay = 100
    
    while (retries < maxRetries) {
        try {
            return TSSLSocketTransport(
                host: host,
                port: port,
                timeoutMillis: 5000,
                config: tlsConfig
            )
        } catch (e: Exception) {
            retries++
            if (retries >= maxRetries) {
                throw e
            }
            println("Connection failed, retrying (${retries}/${maxRetries})...")
            Thread.sleep(delay)
            delay *= 2  // Exponential backoff
        }
    }
    
    throw Exception("Failed after ${maxRetries} retries")
}
```

### Connection Pool

```cangjie
public class SSLTransportPool {
    private let available: Queue<TSSLSocketTransport>
    private let host: String
    private let port: UInt16
    private let tlsConfig: TlsClientConfig
    
    public func acquire(): TSSLSocketTransport {
        // Try to get from pool
        if (let Some(transport) <- available.dequeue()) {
            if (transport.isOpen()) {
                return transport
            }
        }
        
        // Create new connection
        return TSSLSocketTransport(
            host: host,
            port: port,
            timeoutMillis: 5000,
            config: tlsConfig
        )
    }
    
    public func release(transport: TSSLSocketTransport): Unit {
        if (transport.isOpen()) {
            available.enqueue(transport)
        }
    }
}
```

## Testing

### Test Configuration

```cangjie
// For testing, use self-signed certificates
let testConfig = TlsClientConfig()
    .setVerifyMode(VerifyMode.TrustAll)  // Accept any certificate

let transport = TSSLSocketTransport(
    host: "localhost",
    port: 9443,
    timeoutMillis: 1000,
    config: testConfig
)

// Test operations...
transport.close()
```

## Common Issues

### Certificate Verification Failure

```cangjie
// Problem: Certificate not trusted
// Solution: Add CA certificate to config
let caCert = Certificate.fromFile("/path/to/ca.pem")
let config = TlsClientConfig()
    .setVerifyMode(VerifyMode.CustomCA)
    .addCaCertificate(caCert)
```

### Hostname Mismatch

```cangjie
// Problem: Certificate CN doesn't match hostname
// Solution: Set correct domain in config
let config = TlsClientConfig()
    .setDomain("correct.hostname.com")
```

### Handshake Timeout

```cangjie
// Problem: Handshake takes too long
// Solution: Increase timeout
let transport = TSSLSocketTransport(
    host: "slow.server.com",
    port: 9443,
    timeoutMillis: 30_000,  // 30 seconds
    config: tlsConfig
)
```

## Notes

- Extends TEndpointTransport for endpoint-based operations
- Automatically performs TLS handshake on construction
- SNI domain derived from host if not specified
- No global CA store in Cangjie (must configure explicitly)
- Logs warning if write called with empty data
- Ensures proper cleanup on connection errors
- Both TLS and TCP sockets closed together
- Read blocks until all requested bytes received
- Flush ensures data sent immediately
- Compatible with all TProtocol implementations
- Can be wrapped by TFramedTransport or other transports
- Used by clients for encrypted communication
- Thread-safe socket properties after creation
- Not thread-safe for concurrent read/write

