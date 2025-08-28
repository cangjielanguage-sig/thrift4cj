package thrift4cj_tutorial

import std.argopt.parseArguments
import std.argopt.ArgumentParseException
import std.argopt.ArgumentSpec
import std.argopt.ArgumentMode
import std.collection.HashMap
import std.convert.Parsable
import std.env.exit
import std.net.TcpSocket
import stdx.log.LogLevel
import stdx.net.http.Server
import stdx.net.http.ServerBuilder
import stdx.net.http.HttpContext
import stdx.net.http.HttpRequestDistributor
import stdx.net.http.HttpRequestHandler
import thrift4cj.ServerArgs
import thrift4cj.TBinaryProtocol
import thrift4cj.TCompactProtocol
import thrift4cj.TException
import thrift4cj.THttpClientTransport
import thrift4cj.THttpClientTransportFactory
import thrift4cj.THttpServerHandler
import thrift4cj.TProcessor
import thrift4cj.TServerSocket
import thrift4cj.TSimpleServer
import thrift4cj.TSocket

enum ProtocolType {
    | Socket
    | Http
}

enum RunType {
    | Server(ProtocolType)
    | Client(ProtocolType)
}

/*
 * This application demonstrates Cangjie Thrift service.
 * Application can start as "client" or as "server"
 *
 * Run via "cjpm run":
 * cjpm run --run-args="--type server --host localhost --port 9090"
 * cjpm run --run-args="--type client --host localhost --port 9090"
 *
 * Run executable:
 * cjpm build && ./target/release/bin/main --type server --host localhost --port 9090
 * cjpm build && ./target/release/bin/main --type client --host localhost --port 9090
 */
main(args: Array<String>): Int64 {
    const argTypeName = "type"
    const argHostName = "host"
    const argPortName = "port"

    try {
        var result = parseArguments(args,
            [Long(argTypeName, RequiredValue), Long(argHostName, RequiredValue), Long(argPortName, RequiredValue)])

        if (let Some(argRunType) <- result.options.get(argTypeName)) {
            if (let Some(argHost) <- result.options.get(argHostName)) {
                if (let Some(argPort) <- result.options.get(argPortName)) {
                    runServerOrClient(getRunType(argRunType), getHostname(argHost), getPort(argPort))
                } else {
                    printUsage("--${argHostName} is the required argument")
                }
            } else {
                printUsage("--${argHostName} is the required argument")
            }
        } else {
            printUsage("--${argTypeName} is the required argument")
        }
    } catch (e: ArgumentParseException) {
        printUsage(e.message)
    }

    return 0
}

func runServerOrClient(runType: RunType, host: String, port: UInt16) {
    match (runType) {
        case RunType.Server(protocolType: ProtocolType) =>
            let processor = CalculatorProcessor(CalculatorHandler())

            match (protocolType) {
                case ProtocolType.Http => runHttpServer(processor, host, port)
                case ProtocolType.Socket => runSocketServer(processor, host, port)
            }
        case RunType.Client(ProtocolType.Http) => runHttpClient(host, port)
        case RunType.Client(ProtocolType.Socket) => runSocketClient(host, port)
    }
}

func runClient(client: CalculatorClient) {
    // Test the Calculator service
    println("Testing ping()...")
    client.ping()

    println("Testing add()...")
    let sum = client.add(1, 1)
    println("1+1=${sum}")

    println("Testing divide()...")
    let work = Work()
    work.setOp(Some(Operation.DIVIDE))
    work.setNum1(1)
    work.setNum2(0)

    try {
        let quotient = client.calculate(1, work)
        println("Whoa we can divide by 0")
    } catch (io: InvalidOperation) {
        if (let Some(why) <- io.getWhy()) {
            println("Invalid operation: ${why}")
        } else {
            println("Invalid operation: unknown reason")
        }
    }

    work.setOp(Operation.SUBTRACT)
    work.setNum1(15)
    work.setNum2(10)

    try {
        let diff = client.calculate(1, work)
        println("15-10=${diff}")
    } catch (io: InvalidOperation) {
        if (let Some(why) <- io.getWhy()) {
            println("Invalid operation: ${why}")
        } else {
            println("Invalid operation: unknown reason")
        }
    }

    println("Testing getStruct()...")
    let structure = client.getStruct(1)
    println("Struct: ${structure.toString()}")

    println("Testing zip()...")
    client.zip()
}

func runSocketServer(processor: TProcessor, host: String, port: UInt16) {
    try {
        let serverTransport = TServerSocket(port)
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

func runSocketClient(host: String, port: UInt16) {
    try {
        println("Connecting to ${host}:${port}...")
        let socket = TcpSocket(host, port)
        println("Connected to ${host}:${port}...")
        let transport = TSocket(socket)
        transport.open()
        let protocol = TBinaryProtocol(transport)

        runClient(CalculatorClient(protocol))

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

        runClient(CalculatorClient(protocol))

        transport.close()
    } catch (ex: TException) {
        ex.printStackTrace()
    }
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
