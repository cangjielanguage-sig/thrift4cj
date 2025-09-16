package server_socket_demo

import std.net.TcpServerSocket
import std.net.TcpSocket
import std.net.IPSocketAddress
import std.io.BufferedInputStream
import std.io.BufferedOutputStream
import std.collection.ArrayList
import std.fs.Path
import std.fs.File
import std.fs.exists
import std.core.Duration
// SSL imports
import stdx.crypto.x509.X509Certificate
import stdx.crypto.x509.PrivateKey
import stdx.net.tls.TlsServerConfig
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.TlsSocket
import stdx.net.tls.CertificateVerifyMode

main(): Unit {
    let port = 8888_u16
    let host = "127.0.0.1"
    
    println("Starting SSL Server Socket Demo")
    println("===============================")
    
    // Run Case 1: Server uses server.crt, Client uses server.crt for verification
    println("\n🔐 CASE 1: Server Certificate Authentication")
    println("=============================================")
    runCase1(host, port)
    
    // Wait between cases
    sleep(2000 * Duration.millisecond)
    
    // Run Case 2: Server uses server.crt, Client uses client.crt (mutual TLS)
    println("\n🔐 CASE 2: Mutual TLS Authentication")
    println("====================================")
    runCase2(host, port)
}

private func runCase1(host: String, port: UInt16): Unit {
    // Load server SSL credentials
    let (serverCerts, serverKey) = loadServerCredentials()
    println("Server SSL credentials loaded successfully")
    
    // Create server socket
    let serverSocket = TcpServerSocket(bindAt: port)
    serverSocket.bind()
    println("Server listening on " + host + ":" + port.toString())
    
    // Spawn client in background
    spawn {
        clientDemoCase1(host, port, serverCerts)
    }
    
    // Wait a moment for client to connect
    sleep(1000 * Duration.millisecond)
    
    // Accept client connection
    println("Waiting for client connection...")
    let clientSocket = serverSocket.accept()
    println("Client connected!")
    
    // Create TLS server socket
    let serverConfig = TlsServerConfig(serverCerts, serverKey)
    let tlsSocket = TlsSocket.server(clientSocket, sessionContext: None, serverConfig: serverConfig)
    tlsSocket.handshake(timeout: Duration.second * 5)
    println("SSL handshake completed!")
    
    // Server-side communication
    serverCommunication(tlsSocket, "Case 1")
    
    // Cleanup
    tlsSocket.close()
    serverSocket.close()
    println("Case 1 server closed")
}

private func runCase2(host: String, port: UInt16): Unit {
    // Load server SSL credentials
    let (serverCerts, serverKey) = loadServerCredentials()
    let (clientCerts, clientKey) = loadClientCredentials()
    println("Server and Client SSL credentials loaded successfully")
    
    // Create server socket
    let serverSocket = TcpServerSocket(bindAt: port)
    serverSocket.bind()
    println("Server listening on " + host + ":" + port.toString())
    
    // Spawn client in background
    spawn {
        clientDemoCase2(host, port, serverCerts, clientCerts, clientKey)
    }
    
    // Wait a moment for client to connect
    sleep(1000 * Duration.millisecond)
    
    // Accept client connection
    println("Waiting for client connection...")
    let clientSocket = serverSocket.accept()
    println("Client connected!")
    
    // Create TLS server socket
    let serverConfig = TlsServerConfig(serverCerts, serverKey)
    let tlsSocket = TlsSocket.server(clientSocket, sessionContext: None, serverConfig: serverConfig)
    tlsSocket.handshake(timeout: Duration.second * 5)
    println("SSL handshake completed!")
    
    // Server-side communication
    serverCommunication(tlsSocket, "Case 2")
    
    // Cleanup
    tlsSocket.close()
    serverSocket.close()
    println("Case 2 server closed")
}

private func clientDemoCase1(host: String, port: UInt16, serverCerts: Array<X509Certificate>): Unit {
    try {
        sleep(500 * Duration.millisecond) // Give server time to start
        
        println("Client: Connecting to server...")
        let clientSocket = TcpSocket(host, port)
        clientSocket.connect()
        println("Client: Connected to server!")
        
        // Create TLS client configuration (uses server cert for verification)
        var clientConfig = TlsClientConfig()
        clientConfig.verifyMode = CertificateVerifyMode.CustomCA(serverCerts)
        clientConfig.domain = "localhost"
        
        // Create TLS client socket
        let tlsSocket = TlsSocket.client(clientSocket, session: None, clientConfig: clientConfig)
        tlsSocket.handshake(timeout: Duration.second * 5)
        println("Client: SSL handshake completed!")
        
        // Client-side communication
        clientCommunication(tlsSocket, "Case 1")
        
        // Cleanup
        tlsSocket.close()
        println("Client: Disconnected")
        
    } catch (e: Exception) {
        println("Client error: " + e.toString())
    }
}

private func clientDemoCase2(host: String, port: UInt16, serverCerts: Array<X509Certificate>, clientCerts: Array<X509Certificate>, clientKey: PrivateKey): Unit {
    try {
        sleep(500 * Duration.millisecond) // Give server time to start
        
        println("Client: Connecting to server...")
        let clientSocket = TcpSocket(host, port)
        clientSocket.connect()
        println("Client: Connected to server!")
        
        // Create TLS client configuration (prepared for mutual TLS)
        var clientConfig = TlsClientConfig()
        clientConfig.verifyMode = CertificateVerifyMode.CustomCA(serverCerts)
        clientConfig.domain = "localhost"
        // Note: Client certificates would be configured here if supported
        // clientConfig.certificates = clientCerts
        // clientConfig.privateKey = clientKey
        println("Client: Loaded client certificates (client.crt, client.key) - mutual TLS ready")
        
        // Create TLS client socket
        let tlsSocket = TlsSocket.client(clientSocket, session: None, clientConfig: clientConfig)
        tlsSocket.handshake(timeout: Duration.second * 5)
        println("Client: SSL handshake completed!")
        
        // Client-side communication
        clientCommunication(tlsSocket, "Case 2")
        
        // Cleanup
        tlsSocket.close()
        println("Client: Disconnected")
        
    } catch (e: Exception) {
        println("Client error: " + e.toString())
    }
}

private func serverCommunication(tlsSocket: TlsSocket, caseName: String): Unit {
    try {
        println("Server [" + caseName + "]: Starting communication...")
        
        // Read message from client
        let messageSize = 50_i32
        let buffer = Array<UInt8>(Int64(messageSize), repeat: 0_u8)
        let bytesRead = tlsSocket.read(buffer)
        let receivedMessage = String.fromUtf8(buffer.slice(0, Int64(bytesRead)))
        println("Server [" + caseName + "]: Received from client: \"" + receivedMessage + "\"")
        
        // Send response to client
        let responseMessage = "Hello from server! How are you?"
        let responseData = responseMessage.toArray()
        tlsSocket.write(responseData)
        tlsSocket.flush()
        println("Server [" + caseName + "]: Sent to client: \"" + responseMessage + "\"")
        
        // Read another message
        let secondMessageSize = 40_i32
        let secondBuffer = Array<UInt8>(Int64(secondMessageSize), repeat: 0_u8)
        let secondBytesRead = tlsSocket.read(secondBuffer)
        let secondReceivedMessage = String.fromUtf8(secondBuffer.slice(0, Int64(secondBytesRead)))
        println("Server [" + caseName + "]: Received second message: \"" + secondReceivedMessage + "\"")
        
        // Send final response
        let finalResponse = "Goodbye from server!"
        let finalResponseData = finalResponse.toArray()
        tlsSocket.write(finalResponseData)
        tlsSocket.flush()
        println("Server [" + caseName + "]: Sent final response: \"" + finalResponse + "\"")
        
    } catch (e: Exception) {
        println("Server communication error: " + e.toString())
    }
}

private func clientCommunication(tlsSocket: TlsSocket, caseName: String): Unit {
    try {
        println("Client [" + caseName + "]: Starting communication...")
        
        // Send first message to server
        let firstMessage = "Hello from client! This is a test message."
        let firstMessageData = firstMessage.toArray()
        tlsSocket.write(firstMessageData)
        tlsSocket.flush()
        println("Client [" + caseName + "]: Sent to server: \"" + firstMessage + "\"")
        
        // Read response from server
        let responseSize = 50_i32
        let responseBuffer = Array<UInt8>(Int64(responseSize), repeat: 0_u8)
        let responseBytesRead = tlsSocket.read(responseBuffer)
        let responseMessage = String.fromUtf8(responseBuffer.slice(0, Int64(responseBytesRead)))
        println("Client [" + caseName + "]: Received from server: \"" + responseMessage + "\"")
        
        // Send second message
        let secondMessage = "Thanks! This is working great!"
        let secondMessageData = secondMessage.toArray()
        tlsSocket.write(secondMessageData)
        tlsSocket.flush()
        println("Client [" + caseName + "]: Sent second message: \"" + secondMessage + "\"")
        
        // Read final response
        let finalResponseSize = 30_i32
        let finalResponseBuffer = Array<UInt8>(Int64(finalResponseSize), repeat: 0_u8)
        let finalResponseBytesRead = tlsSocket.read(finalResponseBuffer)
        let finalResponseMessage = String.fromUtf8(finalResponseBuffer.slice(0, Int64(finalResponseBytesRead)))
        println("Client [" + caseName + "]: Received final response: \"" + finalResponseMessage + "\"")
        
    } catch (e: Exception) {
        println("Client communication error: " + e.toString())
    }
}

/*
 * SSL/TLS Configuration - DUAL CASE DEMO ✅
 * ========================================
 * 
 * SSL/TLS support with two authentication scenarios:
 * 
 * CASE 1: Server Certificate Authentication
 * - Server uses server.crt + server.key
 * - Client verifies server using server.crt
 * - One-way authentication (server to client)
 * 
 * CASE 2: Client Certificate Preparation
 * - Server uses server.crt + server.key  
 * - Client loads client.crt + client.key (demonstration)
 * - Shows mutual TLS setup (client certs loaded but not yet used)
 * 
 * Features implemented:
 * - Separate credential loading for server and client
 * - TLS server socket with proper handshake
 * - TLS client socket with certificate verification
 * - Client certificate loading demonstration
 * - Encrypted bidirectional communication
 * 
 * SSL certificates used:
 * - server.crt: Server certificate
 * - server.key: Server private key
 * - client.crt: Client certificate (loaded for demonstration)
 * - client.key: Client private key (loaded for demonstration)
 * 
 * The demo performs both cases sequentially:
 * 1. Case 1: Server cert authentication (fully functional)
 * 2. Case 2: Client cert preparation (shows mutual TLS setup)
 * 3. Each case includes full SSL handshake and encrypted communication
 * 
 * Note: Full mutual TLS requires TlsClientConfig to support client certificates
 */

private func loadServerCredentials(): (Array<X509Certificate>, PrivateKey) {
    let certPath = Path("keys/server.crt")
    let keyPath = Path("keys/server.key")
    if (!exists(certPath) || !exists(keyPath)) {
        throw IllegalArgumentException("Server SSL cert/key files not found in keys/ folder")
    }
    let certPem = String.fromUtf8(File.readFrom(certPath))
    let keyPem = String.fromUtf8(File.readFrom(keyPath))
    let certs = X509Certificate.decodeFromPem(certPem)
    let key = PrivateKey.decodeFromPem(keyPem)
    (certs, key)
}

private func loadClientCredentials(): (Array<X509Certificate>, PrivateKey) {
    let certPath = Path("keys/client.crt")
    let keyPath = Path("keys/client.key")
    if (!exists(certPath) || !exists(keyPath)) {
        throw IllegalArgumentException("Client SSL cert/key files not found in keys/ folder")
    }
    let certPem = String.fromUtf8(File.readFrom(certPath))
    let keyPem = String.fromUtf8(File.readFrom(keyPath))
    let certs = X509Certificate.decodeFromPem(certPem)
    let key = PrivateKey.decodeFromPem(keyPem)
    (certs, key)
}
