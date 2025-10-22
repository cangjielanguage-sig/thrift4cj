package tutorial

import std.argopt.parseArguments
import std.argopt.ArgumentParseException
import std.argopt.ArgumentSpec
import std.argopt.ArgumentMode
import std.collection.HashMap
import std.convert.Parsable
import std.env.exit
import std.fs.Path
import std.fs.File
import std.fs.exists
import std.net.TcpSocket
import std.net.IPSocketAddress
import stdx.log.LogLevel
import stdx.net.http.Server
import stdx.net.http.ServerBuilder
import stdx.net.http.HttpContext
import stdx.net.http.HttpRequestDistributor
import stdx.net.http.HttpRequestHandler
import stdx.crypto.x509.X509Certificate
import stdx.crypto.x509.PrivateKey
import stdx.net.tls.TlsServerConfig
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.TlsSocket
import stdx.net.tls.CertificateVerifyMode
import thrift4cj.ServerArgs
import thrift4cj.TBinaryProtocol
import thrift4cj.TCompactProtocol
import thrift4cj.TException
import thrift4cj.THttpClientTransport
import thrift4cj.THttpClientTransportFactory
import thrift4cj.THttpServerHandler
import thrift4cj.TSSLTransportFactory
import thrift4cj.TSSLServerSocketTransportArgs
import thrift4cj.ServerSocketTransportArgs
import thrift4cj.TProcessor
import thrift4cj.TServerSocket
import thrift4cj.TServerTransport
import thrift4cj.TSimpleServer
import thrift4cj.TSocket
import thrift4cj.TTransport

enum ProtocolType {
    | Socket
    | Http
}

enum RunType {
    | Server(ProtocolType)
    | Client(ProtocolType)
}

//cjlint-ignore -start !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
const ARG_TYPE_NAME = "type"
const ARG_HOST_NAME = "host"
const ARG_PORT_NAME = "port"
const ARG_SECURE_NAME = "secure"
//cjlint-ignore -end !G.VAR.02

/*
 * This application demonstrates Cangjie Thrift service.
 * Application can start as "client" or as "server"
 *
 * Run via "cjpm run":
 * cjpm run --run-args="--type server --host 127.0.0.1 --port 9090"
 * cjpm run --run-args="--type client --host 127.0.0.1 --port 9090"
 *
 * Run executable:
 * cjpm build && ./target/release/bin/main --type server --host 127.0.0.1 --port 9090
 * cjpm build && ./target/release/bin/main --type client --host 127.0.0.1 --port 9090
 */
main(args: Array<String>): Int64 {
    try {
        var result = parseArguments(args,
            [Long(ARG_TYPE_NAME, RequiredValue), Long(ARG_HOST_NAME, RequiredValue), Long(ARG_PORT_NAME, RequiredValue),
                Long(ARG_SECURE_NAME, OptionalValue)])
        let secure = if (let Some(secureValue) <- result.options.get(ARG_SECURE_NAME)) {
            true
        } else {
            false
        }

        if (let Some(argRunType) <- result.options.get(ARG_TYPE_NAME)) {
            if (let Some(argHost) <- result.options.get(ARG_HOST_NAME)) {
                if (let Some(argPort) <- result.options.get(ARG_PORT_NAME)) {
                    runServerOrClient(getRunType(argRunType), getHostname(argHost), getPort(argPort), secure)
                } else {
                    printUsage("--${ARG_HOST_NAME} is the required argument")
                }
            } else {
                printUsage("--${ARG_HOST_NAME} is the required argument")
            }
        } else {
            printUsage("--${ARG_TYPE_NAME} is the required argument")
        }
    } catch (e: ArgumentParseException) {
        printUsage(e.message)
    }

    return 0
}

func runServerOrClient(runType: RunType, host: String, port: UInt16, secure: Bool) {
    match (runType) {
        case RunType.Server(protocolType: ProtocolType) =>
            let processor = Thrift_CalculatorProcessor(CalculatorHandler())

            match (protocolType) {
                case ProtocolType.Http => runHttpServer(processor, host, port)
                case ProtocolType.Socket => runSocketServer(processor, host, port, secure)
            }
        case RunType.Client(ProtocolType.Http) => runHttpClient(host, port)
        case RunType.Client(ProtocolType.Socket) => runSocketClient(host, port, secure)
    }
}

func runClient(client: Thrift_CalculatorClient) {
    // Test the Calculator service
    println("Testing ping()...")
    client.ping()

    println("Testing add()...")
    println("1+1=${client.add(1, 1)}")

    println("Testing divide()...")
    let work = Thrift_Work()
    work.setOp(Thrift_Operation.DIVIDE)
    work.setNum1(1)
    work.setNum2(0)

    try {
        let quotient = client.calculate(1, work)
        println("Whoa we can divide by 0")
    } catch (io: Thrift_InvalidOperation) { //cjlint-ignore !G.VAR.02 // Prefer variable 'io' to follow the principle of minimizing scope.
        println("Invalid operation: ${io.getWhy()}")
    }

    work.setOp(Thrift_Operation.SUBTRACT)
    work.setNum1(15)
    work.setNum2(10)

    try {
        println("15-10=${client.calculate(1, work)}")
    } catch (io: Thrift_InvalidOperation) { //cjlint-ignore !G.VAR.02 // Prefer variable 'io' to follow the principle of minimizing scope.
        println("Invalid operation: ${io.getWhy()}")
    }

    println("Testing getStruct()...")
    println("Struct: ${client.getStruct(1).toString()}")

    println("Testing zip()...")
    client.zip()
}

func runSocketServer(processor: TProcessor, host: String, port: UInt16, secure: Bool) {
    try {
        let serverTransport: TServerTransport = if (secure) {
            let (certs, key) = loadServerCredentials()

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
        let serverArgs = ServerArgs(serverTransport)

        // Configure the server args for the Calculator service
        serverArgs.setProcessor {
            transport => processor
        }

        serverArgs.setInputProtocol {
            transport => TBinaryProtocol(transport)
        }
        serverArgs.setOutputProtocol {
            transport => TBinaryProtocol(transport)
        }
        let server = TSimpleServer(serverArgs)

        println("Starting the simple server on ${host}:${port}...")
        server.serve()
    } catch (ex: Exception) {
        ex.printStackTrace()
    }
}

func runSocketClient(host: String, port: UInt16, secure: Bool) {
    try {
        println("Connecting to ${host}:${port}...")
        let transport: TTransport = if (secure) {
            let clientConfig = buildTlsClientConfig(host)
            TSSLTransportFactory.getClientSocket(host, port, 5000, clientConfig)
        } else {
            let tcpSocket = TcpSocket(host, port)
            TSocket(tcpSocket, 5000)
        }
        println("Connected to ${host}:${port}...")
        transport.open()
        let protocol = TBinaryProtocol(transport)

        runClient(Thrift_CalculatorClient(protocol))

        transport.close()
    } catch (ex: TException) {
        ex.printStackTrace()
    }
}

func runHttpServer(processor: TProcessor, host: String, port: UInt16) {
    try {
        let server = ServerBuilder().addr(host).port(port).build()
        server.distributor.register(
            "/rpc",
            THttpServerHandler(
                processor,
                protocolFactory: {t => TCompactProtocol(t)}
            )
        )
        server.logger.level = LogLevel.ERROR
        println("Starting HTTP server on ${host}:${port} (path: /rpc)...")
        server.serve()
    } catch (ex: Exception) {
        ex.printStackTrace()
    }
}

func runHttpClient(host: String, port: UInt16) {
    try {
        println("Connecting HTTP to ${host}:${port}/rpc ...")
        let url = "http://${host}:${port}/rpc"
        let factory = THttpClientTransportFactory(url: url)
        let transport = THttpClientTransport(factory)
        let protocol = TCompactProtocol(transport)

        runClient(Thrift_CalculatorClient(protocol))

        transport.close()
    } catch (ex: TException) {
        ex.printStackTrace()
    }
}

/**
 * @throws IllegalArgumentException if no server cert/key found
 */
private func loadServerCredentials(): (Array<X509Certificate>, PrivateKey) {
    let certPath = Path("../../test/keys/server.crt")
    let keyPath = Path("../../test/keys/server.key")
    if (!exists(certPath) || !exists(keyPath)) {
        throw IllegalArgumentException("Test cert/key files not found")
    }
    let certPem = String.fromUtf8(File.readFrom(certPath))
    let keyPem = String.fromUtf8(File.readFrom(keyPath))
    let certs = X509Certificate.decodeFromPem(certPem)
    let key = PrivateKey.decodeFromPem(keyPem)
    (certs, key)
}

/**
 * @throws IllegalArgumentException if no client cert/key found
 */
private func loadClientCredentials(): (Array<X509Certificate>, PrivateKey) {
    let certPath = Path("../../test/keys/client.crt")
    let keyPath = Path("../../test/keys/client.key")
    if (!exists(certPath) || !exists(keyPath)) {
        throw IllegalArgumentException("Test cert/key files not found")
    }
    let certPem = String.fromUtf8(File.readFrom(certPath))
    let keyPem = String.fromUtf8(File.readFrom(keyPath))
    let certs = X509Certificate.decodeFromPem(certPem)
    let key = PrivateKey.decodeFromPem(keyPem)
    (certs, key)
}

private func buildTlsClientConfig(host: String): TlsClientConfig {
    let (certs, _) = loadServerCredentials()
    var clientConfig = TlsClientConfig()
    clientConfig.verifyMode = CertificateVerifyMode.CustomCA(certs)
    let (clientCerts, clientKey) = loadClientCredentials()
    clientConfig.clientCertificate = (clientCerts, clientKey)
    clientConfig.domain = Some(host)
    clientConfig
}

func printUsage(errorMessage: String) {
    println("ERROR: ${errorMessage}")
    println("")
    println("USAGE:")
    println(
        "  thrift4cj_tutorial --type <server|client|http-server|http-client> --host <hostname> --port <port-number>")
    println("    --type server|client or --type http-server|http-client")
    println("    --host localhost|any other hostname")
    println("    --port port number")
    println("    --secure use TLS")
    println("")
    exit(1)
}

func getRunType(argType: String): RunType {
    match (argType.toAsciiLower()) {
        case "server" => return RunType.Server(ProtocolType.Socket)
        case "client" => return RunType.Client(ProtocolType.Socket)
        case "http-server" => return RunType.Server(ProtocolType.Http)
        case "http-client" => return RunType.Client(ProtocolType.Http)
        case _ => printUsage("Type should be either \"server\" or \"client\", but got \"${argType}\"")
    }
}

func getHostname(argHostname: String): String {
    if (argHostname.size == 0) {
        printUsage("Hostname should not be empty")
    }
    return argHostname
}

func getPort(argPort: String): UInt16 {
    if (argPort.size == 0) {
        printUsage("Port argument should not be empty")
    }
    if (let Some(port) <- UInt16.tryParse(argPort)) {
        return port
    } else {
        printUsage("Port argument should be a number, but got \"${argPort}\"")
    }
}
