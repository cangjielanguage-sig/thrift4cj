// test_server.cj - Migrated from Java to Cangjie
// This is a Thrift test server migrated to Cangjie programming language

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
import thrift4cj.TServerSocket
import thrift4cj.TSimpleServer
import thrift4cj.MultiplexedProcessor
import thrift4cj.ServerArgs
import stdx.crypto.x509.X509Certificate
import stdx.crypto.x509.PrivateKey
import stdx.net.tls.TlsServerConfig
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.TlsSocket
import stdx.net.tls.CertificateVerifyMode

public class TestServer {
    public func run(args: Array<String>): Unit {
        var port: UInt16 = 9090
        var ssl: Bool = false
        var transport_type: String = "buffered"
        var protocol_type: String = "binary"
        var server_type: String = "simple"

        // Parse command line arguments
        for (i in 0..args.size) {
            let arg = args[i]
            if (arg.startsWith("--port=")) {
                port = UInt16.parse(arg[7..])
            } else if (arg.startsWith("--server-type=")) {
                server_type = arg[14..].trimAscii()
            } else if (arg.startsWith("--protocol=")) {
                protocol_type = arg[11..].trimAscii()
            } else if (arg.startsWith("--transport=")) {
                transport_type = arg[12..].trimAscii()
            } else if (arg == "--ssl") {
                ssl = true
            } else if (arg == "--help") {
                println("Allowed options:")
                println("  --help\t\t\tProduce help message")
                println("  --port=arg (=" + port.toString() + ")\tPort number to connect")
                println("  --transport=arg (=" + transport_type + ")\n\t\t\t\tTransport: buffered, framed")
                println(
                    "  --protocol=arg (=" + protocol_type + ")\tProtocol: binary, compact, json, multi, multic, multij")
                println("  --ssl\t\t\tEncrypted Transport using SSL")
                println("  --server-type=arg (=" + server_type + ")\n\t\t\t\tType of server: simple")
                exit(0)
            }
        }

        // Validate server type
        if (server_type != "simple") {
            println("Error: Unknown server type! " + server_type)
            exit(1)
        }

        // Validate protocol type
        if (protocol_type != "binary" && protocol_type != "compact" && protocol_type != "json" && protocol_type !=
            "multi" && protocol_type != "multic" && protocol_type != "multij") {
            println("Error: Unknown protocol type! " + protocol_type)
            exit(1)
        }

        // Validate transport type
        if (transport_type != "buffered" && transport_type != "framed") {
            println("Error: Unknown transport type! " + transport_type)
            exit(1)
        }

        // Processors
        let testHandler = ThriftTestHandler()
        let testProcessor = ThriftTestProcessor(testHandler)

        let secondHandler = SecondServiceHandler()
        let secondProcessor = SecondServiceProcessor(secondHandler)

        // Protocol factory
        let tProtocolFactory: ((TTransport) -> TProtocol) = if (protocol_type == "json" || protocol_type == "multij") {
            {transport => TJSONProtocol(transport)}
        } else if (protocol_type == "compact" || protocol_type == "multic") {
            {transport => TCompactProtocol(transport)}
        } else { // also covers multi and binary
            {transport => TBinaryProtocol(transport)}
        }

        // Transport factory

        let tTransportFactory: ((TTransport) -> TTransport) = if (transport_type == "framed") {
            {transport => TFramedTransport(transport: transport)}
        } else {
            {transport => transport}
        }

        // If we are multiplexing services in one server...
        let multiplexedProcessor: MultiplexedProcessor = MultiplexedProcessor()
        multiplexedProcessor.registerDefault(testProcessor)
        multiplexedProcessor.register(testProcessor, "ThriftTest")
        multiplexedProcessor.register(secondProcessor, "SecondService")

        // SSL socket

        let tServerSocket: TServerTransport = if (ssl) {
            let (certs, key) = loadTestCredentials()

            // Start TLS server using factory
            let serverConfig = TlsServerConfig(certs, key)
            TSSLTransportFactory.getServerSocket(port, serverConfig)
        } else {
            TServerSocket(port)
        }

        // Simple Server
        let serverArgs = ServerArgs(tServerSocket)
        if (protocol_type.startsWith("multi")) {
            serverArgs.setProcessor() {transport => multiplexedProcessor}
        } else {
            serverArgs.setProcessor() {transport => testProcessor}
        }
        serverArgs.setProtocol(tProtocolFactory)
        serverArgs.setTransport(tTransportFactory)
        let serverEngine = TSimpleServer(serverArgs)

        // Run it
        let sslServer = if (ssl) {
            "ssl server"
        } else {
            "server"
        }
        println(
            "Starting the " + sslServer + " [" + protocol_type + "/" + transport_type + "/" + server_type + "] on " +
                port.toString())
        serverEngine.serve()

        println("done.")
    }

    private func loadTestCredentials(): (Array<X509Certificate>, PrivateKey) {
        let certPath = Path("../../keys/server.crt")
        let keyPath = Path("../../keys/server.key")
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
