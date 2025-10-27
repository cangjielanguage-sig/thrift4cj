package thrift.test

import std.collection.HashMap
import std.collection.HashSet
import std.collection.ArrayList
import std.convert.Parsable
import std.env.exit
import std.fs.Path
import std.fs.File
import std.fs.exists
import thrift4cj.TTransport
import thrift4cj.TProtocol
import thrift4cj.TSocket
import thrift4cj.TFramedTransport
import thrift4cj.TSSLTransportFactory
import thrift4cj.TBinaryProtocol
import thrift4cj.TCompactProtocol
import thrift4cj.TJSONProtocol
import thrift4cj.TMultiplexedProtocol
import thrift4cj.TException
import thrift4cj.TTransportException
import thrift4cj.TApplicationException
import thrift4cj.TServer
import thrift4cj.TServerTransport
import thrift4cj.ServerSocketTransportArgs
import thrift4cj.TSSLServerSocketTransportArgs
import thrift4cj.TServerSocket
import thrift4cj.TSimpleServer
import thrift4cj.TFastFramedTransport
import thrift4cj.TMultiplexedProcessor
import thrift4cj.ServerArgs
import stdx.crypto.x509.X509Certificate
import stdx.crypto.x509.PrivateKey
import stdx.net.tls.TlsServerConfig
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.TlsSocket
import stdx.net.tls.CertificateVerifyMode
import std.net.IPSocketAddress

public class TestServer {
    public func run(cmdArgs: CommandLineArgs): Unit {

        // Extract values from CommandLineArgs
        let port = cmdArgs.port
        let ssl = cmdArgs.ssl
        let transportType = cmdArgs.transport
        let useZlib = cmdArgs.zlib
        let protocolType = cmdArgs.protocol
        let serverType = cmdArgs.serverType
        let host = cmdArgs.host
        // Validate server type
        if (serverType != "simple") {
            println("Error: Unknown server type! " + serverType)
            exit(1)
        }

        // Validate protocol type
        if (protocolType != "binary" && protocolType != "compact" && protocolType != "json" && protocolType != "multi" &&
            protocolType != "multic" && protocolType != "multij") {
            println("Error: Unknown protocol type! " + protocolType)
            exit(1)
        }

        // Validate transport type
        if (transportType != "buffered" && transportType != "framed" && transportType != "fastframed" &&
            transportType != "zlib") {
            println("Error: Unknown transport type! " + transportType)
            exit(1)
        }

        // Processors
        let testHandler = ThriftTestHandler()
        let testProcessor = Thrift_ThriftTestProcessor(testHandler)

        let secondHandler = SecondServiceHandler()
        let secondProcessor = Thrift_SecondServiceProcessor(secondHandler)

        // Protocol factory
        let tProtocolFactory: ((TTransport) -> TProtocol) = if (protocolType == "json" || protocolType == "multij") {
            {transport => TJSONProtocol(transport)}
        } else if (protocolType == "compact" || protocolType == "multic") {
            {transport => TCompactProtocol(transport)}
        } else { // also covers multi and binary
            {transport => TBinaryProtocol(transport)}
        }

        // Transport factory
        let baseTransportFactory: ((TTransport) -> TTransport) = if (transportType == "framed") {
            {transport => TFramedTransport(transport: transport)}
        } else if (transportType == "fastframed") {
            {transport => TFastFramedTransport(transport)}
        } else if (transportType == "zlib") {
            throw IllegalStateException("ZLIB is not supported!")
        } else {
            {transport => transport}
        }

        let tTransportFactory: ((TTransport) -> TTransport) = {
            transport =>
            var wrapped = baseTransportFactory(transport)
            if (useZlib && transportType != "zlib") {
                // ZLIB wrapper support is not implemented yet.
                // See: https://gitcode.com/Cangjie-TPC/thrift4cj/issues/64 //cjlint-ignore !G.OTH.03 // https://gitcode.com/Cangjie-TPC/thrift4cj/issues/64 is public url, hard-coded in the program
                throw IllegalStateException("ZLIB is not supported!")
            }
            wrapped
        }

        // If we are multiplexing services in one server...
        let multiplexedProcessor: TMultiplexedProcessor = TMultiplexedProcessor(defaultProcessor: testProcessor)
        multiplexedProcessor.register(testProcessor, "ThriftTest")
        multiplexedProcessor.register(secondProcessor, "SecondService")

        // SSL socket
        let tServerSocket: TServerTransport = if (ssl) {
            let (certs, key) = loadTestCredentials()

            // Start TLS server using factory
            let serverConfig = TlsServerConfig(certs, key)
            let args = TSSLServerSocketTransportArgs()
                .socketReadTimeout(Duration.millisecond * 1000)
                .bindAddr(IPSocketAddress(host, port))
            TSSLTransportFactory.getServerSocket(port, serverConfig, None, args)
        } else {
            let args = ServerSocketTransportArgs()
                .socketReadTimeout(Duration.millisecond * 5000)
                .clientTimeout(5000)
                .bindAddr(IPSocketAddress(host, port))
            TServerSocket(args)
        }

        // Simple Server
        let serverArgs = ServerArgs(tServerSocket)
        if (protocolType.startsWith("multi")) {
            serverArgs.setProcessor() {transport => multiplexedProcessor}
        } else {
            serverArgs.setProcessor() {transport => testProcessor}
        }
        serverArgs.setProtocol(tProtocolFactory)
        serverArgs.setTransport(tTransportFactory)
        serverArgs.setMaxParallelRequests(768)
        let serverEngine = TSimpleServer(serverArgs)

        // Run it
        let sslServer = if (ssl) {
            "ssl server"
        } else {
            "server"
        }
        println(
            "Starting the " + sslServer + " [" + protocolType + "/" + transportType + "/" + serverType + "] on " +
                port.toString())
        serverEngine.serve()

        println("done.")
    }

    /**
     * Load test credentials
     * @throws IllegalArgumentException if test cert/key files not found
     */
    private func loadTestCredentials(): (Array<X509Certificate>, PrivateKey) {
        let certPath = Path("../keys/server.crt")
        let keyPath = Path("../keys/server.key")
        if (!exists(certPath) || !exists(keyPath)) {
            throw IllegalArgumentException("Test cert/key files not found")
        }
        let certPem = String.fromUtf8(File.readFrom(certPath))
        let keyPem = String.fromUtf8(File.readFrom(keyPath))
        let certs = X509Certificate.decodeFromPem(certPem)
        let key = PrivateKey.decodeFromPem(keyPem)
        (certs, key)
    }
}
