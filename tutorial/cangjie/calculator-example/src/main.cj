package thrift4cj_tutorial

import std.env.exit
import std.convert.Parsable
import std.argopt.parseArguments
import std.argopt.ArgumentParseException
import std.argopt.ArgumentSpec
import std.argopt.ArgumentMode
import thrift4cj.TSimpleServer
import thrift4cj.TServerSocket
import thrift4cj.ServerArgs
import thrift4cj.TSocket
import thrift4cj.TBinaryProtocol
import thrift4cj.TException
import std.net.TcpSocket

enum RunType {
    | Server
    | Client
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
        case RunType.Server => runServer(host, port)
        case RunType.Client => runClient(host, port)
    }
}

func runServer(host: String, port: UInt16) {
    try {
        let handler = CalculatorHandler()
        let processor = CalculatorProcessor(handler)

        let serverTransport = TServerSocket(Int32(port))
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

func runClient(host: String, port: UInt16) {
    try {
        println("Connecting to ${host}:${port}...")
        let socket = TcpSocket(host, port)
        println("Connected to ${host}:${port}...")
        let transport = TSocket(socket)
        transport.open()
        let protocol = TBinaryProtocol(transport)
        let client = CalculatorClient(protocol)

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

        // let log = client.getStruct(1)
        // if (let Some(value) <- log.getValue()) {
        //     println("Check log: ${value}")
        // } else {
        //     println("Check log: no value")
        // }

        transport.close()
    } catch (ex: TException) {
        ex.printStackTrace()
    }
}

func printUsage(errorMessage: String) {
    println("ERROR: ${errorMessage}")
    println("")
    println("USAGE:")
    println("  thrift4cj_tutorial --type <server|client> --host <hostname> --port <port-number>")
    println("    --type server|client")
    println("    --host localhost|any other hostname")
    println("    --port port number")
    println("")
    exit(1)
}

func getRunType(argType: String): RunType {
    match (argType.toAsciiLower()) {
        case "server" => return RunType.Server
        case "client" => return RunType.Client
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
