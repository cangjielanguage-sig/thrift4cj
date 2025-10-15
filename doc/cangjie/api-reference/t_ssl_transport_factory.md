# TSSLTransportFactory

Factory helpers for creating TLS client and server transports. Provides convenient methods for creating SSL/TLS encrypted Thrift transports for both client and server scenarios. Handles certificate management, configuration, and error handling for secure communications.

## Class Declaration

```cangjie
public class TSSLTransportFactory
```

## Important Notes

- **Certificate verification**: Caller must explicitly configure certificate verification via `TlsClientConfig.verifyMode` (e.g., CustomCA or TrustAll). There is no global CA store
- **Error handling**: On connection or handshake failures, this factory throws `TTransportException.NOT_OPEN` with a concise message (e.g., "Connect error")
- **Utility class**: Private constructor - all methods are static

## Client Socket Methods

### Basic Client Socket

#### `getClientSocket(host: String, port: UInt16): TSSLSocketTransport`

Create a TLS transport with default config and no timeout. The returned transport will use config from defaultClientConfig(). Caller should then set verifyMode as needed.

**Parameters:**
- `host: String` - the hostname or IP address to connect to
- `port: UInt16` - the port number to connect to

**Returns:**
- `TSSLSocketTransport` - a configured TLS socket transport

#### `getClientSocket(host: String, port: UInt16, timeoutMillis: Int32): TSSLSocketTransport`

Create a TLS transport with timeout and default config.

**Parameters:**
- `host: String` - the hostname or IP address to connect to
- `port: UInt16` - the port number to connect to
- `timeoutMillis: Int32` - connection timeout in milliseconds

**Returns:**
- `TSSLSocketTransport` - a configured TLS socket transport

### Custom Configuration

#### `getClientSocket(host: String, port: UInt16, timeoutMillis: Int32, params: TlsClientConfig): TSSLSocketTransport`

Create a TLS transport with a provided TlsClientConfig. The config must define verifyMode explicitly. If cfg.domain is None, it will be set to host for SNI.

**Parameters:**
- `host: String` - the hostname or IP address to connect to
- `port: UInt16` - the port number to connect to
- `timeoutMillis: Int32` - connection timeout in milliseconds
- `params: TlsClientConfig` - TLS client configuration

**Returns:**
- `TSSLSocketTransport` - a configured TLS socket transport

**Throws:**
- `TTransportException` - on connection or TLS handshake failures (NOT_OPEN)

### With Certificate Validation

#### `getClientSocketWithCerts(host: String, port: UInt16, timeoutMillis: Int32, caCerts: Array<X509Certificate>): TSSLSocketTransport`

Build a client transport using a provided CA certificate chain. The certificates are used as CustomCA to validate the server.

**Parameters:**
- `host: String` - the hostname or IP address to connect to
- `port: UInt16` - the port number to connect to
- `timeoutMillis: Int32` - connection timeout in milliseconds
- `caCerts: Array<X509Certificate>` - array of CA certificates for server validation

**Returns:**
- `TSSLSocketTransport` - a configured TLS socket transport with custom CA validation

#### `getClientSocketWithCaPem(host: String, port: UInt16, timeoutMillis: Int32, caPemPath: String): TSSLSocketTransport`

Load CA certificates from a PEM file and create a client transport. The PEM should contain one or more CERTIFICATE entries.

**Parameters:**
- `host: String` - the hostname or IP address to connect to
- `port: UInt16` - the port number to connect to
- `timeoutMillis: Int32` - connection timeout in milliseconds
- `caPemPath: String` - path to the PEM file containing CA certificates

**Returns:**
- `TSSLSocketTransport` - a configured TLS socket transport with CA validation

**Throws:**
- `IllegalArgumentException` - if the PEM file is not found or contains no certificates

### Testing Only

#### `getClientSocketTrustAll(host: String, port: UInt16, timeoutMillis: Int32): TSSLSocketTransport`

Create a client transport that trusts all certificates (testing only). Do not use in production.

**Parameters:**
- `host: String` - the hostname or IP address to connect to
- `port: UInt16` - the port number to connect to
- `timeoutMillis: Int32` - connection timeout in milliseconds

**Returns:**
- `TSSLSocketTransport` - a configured TLS socket transport with trust-all validation

## Server Socket Methods

### Basic Server Socket

#### `getServerSocket(port: UInt16, serverConfig: TlsServerConfig): TSSLServerSocket`

Get a SSL wrapped TServerSocket bound to the specified port with default TLS server config.

**Parameters:**
- `port: UInt16` - server port to bind to
- `serverConfig: TlsServerConfig` - TLS server configuration

**Returns:**
- `TSSLServerSocket` - a SSL wrapped TServerSocket

**Throws:**
- `TTransportException` - when failed to create server socket

### With Interface Address

#### `getServerSocket(port: UInt16, serverConfig: TlsServerConfig, ifAddress: ?IPSocketAddress): TSSLServerSocket`

Get a SSL wrapped TServerSocket bound to the specified port and interface.

**Parameters:**
- `port: UInt16` - server port to bind to
- `serverConfig: TlsServerConfig` - TLS server configuration
- `ifAddress: ?IPSocketAddress` - interface address to bind to

**Returns:**
- `TSSLServerSocket` - a SSL wrapped TServerSocket

**Throws:**
- `TTransportException` - when failed to create server socket

### With Custom Parameters

#### `getServerSocket(port: UInt16, serverConfig: TlsServerConfig, ifAddress: ?IPSocketAddress, params: TSSLServerSocketTransportArgs): TSSLServerSocket`

Get a configured SSL wrapped TServerSocket with custom transport parameters. TSSLTransportParameters are used to set the values for socket configuration and other settings.

**Parameters:**
- `port: UInt16` - server port to bind to
- `serverConfig: TlsServerConfig` - TLS server configuration
- `ifAddress: ?IPSocketAddress` - interface address to bind to
- `params: TSSLServerSocketTransportArgs` - SSL transport parameters for socket configuration

**Returns:**
- `TSSLServerSocket` - a SSL wrapped TServerSocket

**Throws:**
- `TTransportException` - when failed to create server socket

## Usage Examples

### Basic Client Connection

```cangjie
// Simplest client (default config, no timeout)
let transport = TSSLTransportFactory.getClientSocket("localhost", 9443)

// With timeout
let transport = TSSLTransportFactory.getClientSocket("localhost", 9443, 5000)

// Use transport
let protocol = TBinaryProtocol(transport)
let client = MyServiceClient(protocol)
```

### Client with CA Certificate

```cangjie
// From PEM file
let transport = TSSLTransportFactory.getClientSocketWithCaPem(
    host: "api.example.com",
    port: 9443,
    timeoutMillis: 10_000,
    caPemPath: "/etc/ssl/certs/ca-bundle.crt"
)

// Use transport
let protocol = TBinaryProtocol(transport)
let client = MyServiceClient(protocol)
```

### Client with Custom Configuration

```cangjie
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.CertificateVerifyMode
import stdx.crypto.x509.X509Certificate

// Load CA certificates
let caCerts = [
    X509Certificate.decodeFromPem(caPem1),
    X509Certificate.decodeFromPem(caPem2)
]

// Create custom config
let tlsConfig = TlsClientConfig()
tlsConfig.verifyMode = CertificateVerifyMode.CustomCA(caCerts)
tlsConfig.domain = "api.example.com"
tlsConfig.minTlsVersion = TlsVersion.TLS_1_2

// Create transport
let transport = TSSLTransportFactory.getClientSocket(
    host: "api.example.com",
    port: 9443,
    timeoutMillis: 10_000,
    params: tlsConfig
)
```

### Client for Testing (Trust All)

```cangjie
// WARNING: Only for testing! INSECURE!
let transport = TSSLTransportFactory.getClientSocketTrustAll(
    host: "localhost",
    port: 9443,
    timeoutMillis: 5000
)

// Use for testing only
let protocol = TBinaryProtocol(transport)
let client = MyServiceClient(protocol)
```

### Basic Server

```cangjie
import stdx.net.tls.TlsServerConfig
import stdx.crypto.x509.CertificateAndKey

// Load server certificate and key
let certAndKey = CertificateAndKey.fromPem(certPem, keyPem)

// Create TLS server config
let tlsConfig = TlsServerConfig()
tlsConfig.certificates = [certAndKey]

// Create server socket
let serverTransport = TSSLTransportFactory.getServerSocket(9443, tlsConfig)

// Use with Thrift server
let serverArgs = ServerArgs(serverTransport)
    .setProcessor({ _ => processor })
    .setProtocol({ t => TBinaryProtocol(t) })

let server = TSimpleServer(serverArgs)
server.serve()
```

### Server with Custom Interface

```cangjie
import std.net.IPSocketAddress

let tlsConfig = TlsServerConfig()
tlsConfig.certificates = [certAndKey]

// Bind to specific interface
let bindAddr = IPSocketAddress("0.0.0.0", 9443)

let serverTransport = TSSLTransportFactory.getServerSocket(
    port: 9443,
    serverConfig: tlsConfig,
    ifAddress: bindAddr
)
```

### Server with Full Configuration

```cangjie
// TLS configuration
let tlsConfig = TlsServerConfig()
tlsConfig.certificates = [certAndKey]
tlsConfig.minTlsVersion = TlsVersion.TLS_1_2

// Socket configuration
let sslParams = TSSLServerSocketTransportArgs()
    .backlog(100)
    .clientTimeout(60_000)
    .socketNoDelay(true)
    .socketKeepAliveConfig(SocketKeepAliveConfig(
        enabled: true,
        idleTime: 120_000,
        interval: 30_000,
        count: 3
    ))

// Create server
let serverTransport = TSSLTransportFactory.getServerSocket(
    port: 9443,
    serverConfig: tlsConfig,
    ifAddress: IPSocketAddress("0.0.0.0", 9443),
    params: sslParams
)
```

## Common Patterns

### Client Connection with Retry

```cangjie
func connectWithRetry(host: String, port: UInt16, maxRetries: Int32 = 3): TSSLSocketTransport {
    var retries = 0
    
    while (retries < maxRetries) {
        try {
            return TSSLTransportFactory.getClientSocketWithCaPem(
                host: host,
                port: port,
                timeoutMillis: 5000,
                caPemPath: "/etc/ssl/certs/ca.pem"
            )
        } catch (e: TTransportException) {
            retries++
            if (retries >= maxRetries) {
                throw e
            }
            println("Connection failed, retrying (${retries}/${maxRetries})...")
            Thread.sleep(1000 * retries)
        }
    }
    
    throw Exception("Failed to connect")
}
```

### Development vs Production

```cangjie
// Development (trust all)
func createDevTransport(): TSSLSocketTransport {
    TSSLTransportFactory.getClientSocketTrustAll(
        host: "localhost",
        port: 9443,
        timeoutMillis: 5000
    )
}

// Production (with CA validation)
func createProdTransport(): TSSLSocketTransport {
    TSSLTransportFactory.getClientSocketWithCaPem(
        host: "api.production.com",
        port: 9443,
        timeoutMillis: 10_000,
        caPemPath: "/etc/ssl/certs/ca-bundle.crt"
    )
}

// Usage
let transport = if (isProduction) {
    createProdTransport()
} else {
    createDevTransport()
}
```

### Multi-Server Setup

```cangjie
// Create multiple SSL servers on different ports
let tlsConfig = TlsServerConfig()
tlsConfig.certificates = [certAndKey]

// API server
let apiServer = TSSLTransportFactory.getServerSocket(9443, tlsConfig)

// Admin server
let adminServer = TSSLTransportFactory.getServerSocket(9444, tlsConfig)

// Metrics server
let metricsServer = TSSLTransportFactory.getServerSocket(9445, tlsConfig)
```

## Certificate Loading

### From PEM File

```cangjie
// Load CA certificates from file
let transport = TSSLTransportFactory.getClientSocketWithCaPem(
    host: "api.example.com",
    port: 9443,
    timeoutMillis: 10_000,
    caPemPath: "/path/to/ca-bundle.pem"
)
```

### From X509Certificate Objects

```cangjie
import stdx.crypto.x509.X509Certificate

// Parse certificates manually
let cert1 = X509Certificate.decodeFromPem(pemString1)
let cert2 = X509Certificate.decodeFromPem(pemString2)

let caCerts = [cert1, cert2]

// Create transport with certificates
let transport = TSSLTransportFactory.getClientSocketWithCerts(
    host: "api.example.com",
    port: 9443,
    timeoutMillis: 10_000,
    caCerts: caCerts
)
```

## Error Handling

### Connection Errors

```cangjie
try {
    let transport = TSSLTransportFactory.getClientSocket("localhost", 9443, 5000)
} catch (e: TTransportException) {
    if (e.getType() == TTransportException.NOT_OPEN) {
        println("Connection failed: ${e.message}")
        // Could be network error, timeout, or TLS handshake failure
    }
}
```

### Certificate Loading Errors

```cangjie
try {
    let transport = TSSLTransportFactory.getClientSocketWithCaPem(
        host: "localhost",
        port: 9443,
        timeoutMillis: 5000,
        caPemPath: "/nonexistent/ca.pem"
    )
} catch (e: IllegalArgumentException) {
    println("Certificate error: ${e.message}")
    // File not found or no certificates in PEM
}
```

### Server Creation Errors

```cangjie
try {
    let serverTransport = TSSLTransportFactory.getServerSocket(9443, tlsConfig)
} catch (e: TTransportException) {
    println("Failed to create server: ${e.message}")
    // Port already in use, permission denied, etc.
}
```

## Best Practices

1. **Production**: Always use CA validation (never TrustAll)
2. **Testing**: Use TrustAll only in development/testing
3. **Timeouts**: Always set reasonable timeouts
4. **CA Certificates**: Keep CA bundles up to date
5. **Error Handling**: Handle connection and certificate errors
6. **SNI**: Domain is auto-set from host if not specified
7. **Server Config**: Configure min TLS version and cipher suites
8. **Resource Cleanup**: Always close transports when done

## Security Considerations

### For Clients

```cangjie
// Good: Validate server certificate
let transport = TSSLTransportFactory.getClientSocketWithCaPem(
    host: "api.example.com",
    port: 9443,
    timeoutMillis: 10_000,
    caPemPath: "/etc/ssl/certs/ca-bundle.crt"
)

// Bad: Trust all (INSECURE!)
let transport = TSSLTransportFactory.getClientSocketTrustAll(
    host: "api.example.com",
    port: 9443,
    timeoutMillis: 10_000
)
```

### For Servers

```cangjie
// Good: Modern TLS configuration
let tlsConfig = TlsServerConfig()
tlsConfig.certificates = [certAndKey]
tlsConfig.minTlsVersion = TlsVersion.TLS_1_2
tlsConfig.cipherSuites = [
    "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384",
    "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256"
]

// Consider client authentication for sensitive services
tlsConfig.requireClientCertificate = true
tlsConfig.clientCaChain = [clientCaCert]
```

## Advantages of Using Factory

1. **Convenience**: Simple API for common scenarios
2. **Error Handling**: Consistent exception handling
3. **Configuration**: Sensible defaults with customization
4. **Certificate Management**: Built-in PEM loading
5. **Testing Support**: Easy-to-use trust-all for development
6. **Consistency**: Uniform approach across codebase

## Comparison with Direct Construction

```cangjie
// Using factory (recommended)
let transport1 = TSSLTransportFactory.getClientSocketWithCaPem(
    host: "api.example.com",
    port: 9443,
    timeoutMillis: 10_000,
    caPemPath: "/etc/ssl/ca.pem"
)

// Direct construction (more verbose)
let caCerts = loadCertificatesFromPem("/etc/ssl/ca.pem")
let tlsConfig = TlsClientConfig()
tlsConfig.verifyMode = CertificateVerifyMode.CustomCA(caCerts)
tlsConfig.domain = "api.example.com"
let transport2 = TSSLSocketTransport(
    host: "api.example.com",
    port: 9443,
    timeoutMillis: 10_000,
    config: tlsConfig
)
```

## Testing

### Unit Tests

```cangjie
@Test
func testClientSocketCreation() {
    let transport = TSSLTransportFactory.getClientSocketTrustAll(
        host: "localhost",
        port: 9443,
        timeoutMillis: 1000
    )
    
    assert(transport.isOpen())
    transport.close()
    assert(!transport.isOpen())
}

@Test
func testServerSocketCreation() {
    let tlsConfig = createTestTlsConfig()
    let serverTransport = TSSLTransportFactory.getServerSocket(9443, tlsConfig)
    
    assert(!serverTransport.isClosed())
    serverTransport.close()
    assert(serverTransport.isClosed())
}
```

## Notes

- Utility class with static methods only
- Private constructor prevents instantiation
- Simplifies SSL/TLS transport creation
- Handles certificate loading and validation
- Provides sensible defaults with customization
- Trust-all mode for testing only (never production)
- Automatic SNI configuration from hostname
- Consistent error handling with TTransportException
- Supports both client and server scenarios
- PEM files must contain CERTIFICATE entries
- Server binds to localhost by default (if no address specified)
- All client methods perform handshake automatically
- Factory methods are thread-safe
- Created transports are not thread-safe

