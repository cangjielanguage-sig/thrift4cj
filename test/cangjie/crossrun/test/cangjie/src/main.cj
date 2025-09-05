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

    // Simple manual argument parsing
    var argRunType: Option<String> = None
    var argHost: Option<String> = None
    var argPort: Option<String> = None

    for (i in 0..args.size) {
        let arg = args[i]
        if (arg.startsWith("--type=")) {
            argRunType = Some(arg[7..])
        }
    }

    if (let Some(runType) <- argRunType) {
        if (runType == "server") {
            TestServer().run(args)
        } else if (runType == "client") {
            TestClient().run(args)
        } else {
            printUsage("Invalid run type: ${runType}")
        }
    } else {
        printUsage("--${argTypeName} is the required argument")
    }
    return 0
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
