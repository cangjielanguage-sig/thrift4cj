package thrift4cj_tutorial

import std.env.exit
import std.convert.Parsable
import std.argopt.parseArguments
import std.argopt.ArgumentParseException
import std.argopt.ArgumentSpec
import std.argopt.ArgumentMode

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
