package thrift

import std.argopt.parseArguments
import std.argopt.ArgumentParseException
import std.argopt.ArgumentSpec
import std.argopt.ArgumentMode
import std.collection.HashMap
import std.convert.Parsable
import std.env.exit
import std.net.TcpSocket
import thrift.test.TestServer
import thrift.test.TestClient
import thrift.test.TestPerfClient
import thrift.test.CommandLineArgs
import std.env.getStdOut
import stdx.log.LogLevel
import stdx.log.Logger
import stdx.log.getGlobalLogger
import stdx.log.setGlobalLogger
import stdx.logger.SimpleLogger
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
    let logger = SimpleLogger(getStdOut())
    logger.level = LogLevel.DEBUG
    setGlobalLogger(logger)

    try {
        let cmdArgs = CommandLineArgs(args)
        // Check for help
        if (cmdArgs.help) {
            printUsage("help")
            return 0
        }

        if (cmdArgs.isServer()) {
            TestServer().run(cmdArgs)
        } else if (cmdArgs.isClient()) {
            TestClient().run(cmdArgs)
        } else if (cmdArgs.isPerfClient()) {
            TestPerfClient().run(cmdArgs)
        } else {
            printUsage("Invalid run type: ${cmdArgs.runType}")
        }
    } catch (e: ArgumentParseException) {
        printUsage(e.message)
    }
    return 0
}

func printUsage(errorMessage: String) {
    println("ERROR: ${errorMessage}")
    println("")
    println("USAGE:")
    println("  thrift4cj_crosstest")
    println("    --type server|client")
    println("    --host <hostname> default: 127.0.0.1")
    println("    --port <port-number> default: 9090")
    println("    --testloops <number of tests> default 1 (applicable only for client type)")
    println("    --timeout <socket timeout> default 30s")
    println("    --protocol <binary|compact|json|multi|multic|multij> default: binary")
    println("    --transport <buffered|framed|http|fastframed|zlib> default: buffered")
    println("    --ssl use SSL")
    println("    --zlib use Zlib transport")
    println("    --client use HTTP client (applicable only for client type)")
    println("    --help produce help message")
    println("    --multithreading use multiple threads (applicable only for client type)")
    exit(1)
}
