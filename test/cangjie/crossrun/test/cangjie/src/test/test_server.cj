// test_server.cj - Migrated from Java to Cangjie
// This is a Thrift test server migrated to Cangjie programming language

package thrift.test

import std.collection.HashMap
import std.collection.HashSet
import std.collection.ArrayList
import std.convert.Parsable
import std.env.exit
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
import thrift4cj.TServerSocket
import thrift4cj.TSimpleServer
import thrift4cj.MultiplexedProcessor

main(args: Array<String>): Unit {
    var port: Int32 = 9090
    var ssl: Bool = false
    var zlib: Bool = false
    var transport_type: String = "buffered"
    var protocol_type: String = "binary"
    var server_type: String = "thread-pool"
    var domain_socket: String = ""
    var string_limit: Int32 = -1
    var container_limit: Int32 = -1

    // Parse command line arguments
    for (i in 0..args.size) {
        let arg = args[i]
        if (arg.startsWith("--port=")) {
            port = Int32.parse(arg[7..])
        } else if (arg.startsWith("--server-type=")) {
            server_type = arg[14..].trimAscii()
        } else if (arg.startsWith("--protocol=")) {
            protocol_type = arg[11..].trimAscii()
        } else if (arg.startsWith("--transport=")) {
            transport_type = arg[12..].trimAscii()
        } else if (arg == "--ssl") {
            ssl = true
        } else if (arg == "--zlib") {
            zlib = true
        } else if (arg.startsWith("--string-limit=")) {
            string_limit = Int32.parse(arg[15..])
        } else if (arg.startsWith("--container-limit=")) {
            container_limit = Int32.parse(arg[18..])
        } else if (arg == "--help") {
            println("Allowed options:")
            println("  --help\t\t\tProduce help message")
            println("  --port=arg (=" + port.toString() + ")\tPort number to connect")
            println("  --transport=arg (=" + transport_type + ")\n\t\t\t\tTransport: buffered, framed, fastframed, zlib")
            println("  --protocol=arg (=" + protocol_type + ")\tProtocol: binary, compact, json, multi, multic, multij")
            println("  --ssl\t\t\tEncrypted Transport using SSL")
            println("  --zlib\t\t\tCompressed Transport using Zlib")
            println("  --server-type=arg (=" + server_type + ")\n\t\t\t\tType of server: simple, thread-pool, nonblocking, threaded-selector")
            println("  --string-limit=arg (=" + string_limit.toString() + ")\tString read length limit")
            println("  --container-limit=arg (=" + container_limit.toString() + ")\tContainer read length limit")
            exit(0)
        }
    }

    // Validate server type
    if (server_type != "simple") {
        println("Error: Unknown server type! " + server_type)
        exit(1)
    }

    // Validate protocol type
    if (protocol_type != "binary" && protocol_type != "compact" && protocol_type != "json" && 
        protocol_type != "multi" && protocol_type != "multic" && protocol_type != "multij") {
        println("Error: Unknown protocol type! " + protocol_type)
        exit(1)
    }

    // Validate transport type
    if (transport_type != "buffered" && transport_type != "framed") {
        println("Error: Unknown transport type! " + transport_type)
        exit(1)
    }

    // Processors
    let testHandler: TestHandler = TestHandler()
    let testProcessor: ThriftTest.Processor = ThriftTest.Processor(testHandler)

    let secondHandler: SecondHandler = SecondHandler()
    let secondProcessor: SecondService.Processor = SecondService.Processor(secondHandler)

    // Protocol factory
    var tProtocolFactory: TProtocolFactory
    if (protocol_type == "json" || protocol_type == "multij") {
        tProtocolFactory = TJSONProtocol.Factory()
    } else if (protocol_type == "compact" || protocol_type == "multic") {
        tProtocolFactory = TCompactProtocol.Factory(string_limit, container_limit)
    } else { // also covers multi and binary
        tProtocolFactory = TBinaryProtocol.Factory(string_limit, container_limit)
    }

    // Transport factory
    var tTransportFactory: (TTransport) -> TTransport
    if (transport_type == "framed") {
        tTransportFactory = TFramedTransport.Factory()
    } else {
        tTransportFactory = TTransportFactory()
    }

    // If we are multiplexing services in one server...
    let multiplexedProcessor: MultiplexedProcessor = MultiplexedProcessor()
    multiplexedProcessor.registerDefault(testProcessor)
    multiplexedProcessor.register(testProcessor, "ThriftTest")
    multiplexedProcessor.register(secondProcessor, "SecondService")

    // SSL socket
    var tServerSocket: TServerSocket
    if (ssl) {
        tServerSocket = TSSLTransportFactory.getServerSocket(port, 0)
    } else {
        tServerSocket = TServerSocket(port)
    }

    // Simple Server
    let tServerArgs: TServer.Args = TServer.Args(tServerSocket)
    if (protocol_type.startsWith("multi")) {
        tServerArgs.processor(multiplexedProcessor)
    } else {
        tServerArgs.processor(testProcessor)
    }
    tServerArgs.protocolFactory(tProtocolFactory)
    tServerArgs.transportFactory(tTransportFactory)
    let serverEngine: TServer = TSimpleServer(tServerArgs)

    // Run it
    println("Starting the " + (if (ssl) "ssl server" else "server") + " [" + protocol_type + "/" + transport_type + "/" + server_type + "] on " + (if (domain_socket == "") ("port " + port.toString()) else ("unix socket " + domain_socket)))
    serverEngine.serve()

    println("done.")
}

// TestHandler implementation
public class TestHandler {
    func testVoid(): Unit {
        // Implementation for testVoid
    }

    func testString(thing: String): String {
        return thing
    }

    func testBool(thing: Bool): Bool {
        return thing
    }

    func testByte(thing: Int8): Int8 {
        return thing
    }

    func testI32(thing: Int32): Int32 {
        return thing
    }

    func testI64(thing: Int64): Int64 {
        return thing
    }

    func testDouble(thing: Float64): Float64 {
        return thing
    }

    func testBinary(thing: Array<Int8>): Array<Int8> {
        return thing
    }

    func testUuid(thing: String): String {
        return thing
    }

    func testStruct(thing: Xtruct): Xtruct {
        return thing
    }

    func testMap(thing: HashMap<Int32, Int32>): HashMap<Int32, Int32> {
        return thing
    }

    func testStringMap(thing: HashMap<String, String>): HashMap<String, String> {
        return thing
    }

    func testSet(thing: HashSet<Int32>): HashSet<Int32> {
        return thing
    }

    func testList(thing: ArrayList<Int32>): ArrayList<Int32> {
        return thing
    }

    func testEnum(thing: Numberz): Numberz {
        return thing
    }

    func testTypedef(thing: Int64): Int64 {
        return thing
    }

    func testMapMap(hello: Int32): HashMap<Int32, HashMap<Int32, Int32>> {
        let result: HashMap<Int32, HashMap<Int32, Int32>> = HashMap<Int32, HashMap<Int32, Int32>>()
        let map1: HashMap<Int32, Int32> = HashMap<Int32, Int32>()
        let map2: HashMap<Int32, Int32> = HashMap<Int32, Int32>()
        
        map1.add(1, 1)
        map1.add(2, 2)
        map1.add(3, 3)
        map1.add(4, 4)
        
        map2.add(-1, -1)
        map2.add(-2, -2)
        map2.add(-3, -3)
        map2.add(-4, -4)
        
        result.add(4, map1)
        result.add(-4, map2)
        
        return result
    }

    func testInsanity(argument: Insanity): HashMap<Int64, HashMap<Numberz, Insanity>> {
        let result: HashMap<Int64, HashMap<Numberz, Insanity>> = HashMap<Int64, HashMap<Numberz, Insanity>>()
        let map1: HashMap<Numberz, Insanity> = HashMap<Numberz, Insanity>()
        let map2: HashMap<Numberz, Insanity> = HashMap<Numberz, Insanity>()
        
        map1.add(Numberz.TWO, argument)
        map1.add(Numberz.THREE, argument)
        
        let emptyInsanity: Insanity = Insanity()
        map2.add(Numberz.SIX, emptyInsanity)
        
        result.add(1, map1)
        result.add(2, map2)
        
        return result
    }

    func testMulti(arg0: Int8, arg1: Int32, arg2: Int64, arg3: HashMap<Int16, String>, arg4: Numberz, arg5: Int64): Xtruct {
        let result: Xtruct = Xtruct()
        result.string_thing = "Hello2"
        result.byte_thing = arg0
        result.i32_thing = arg1
        result.i64_thing = arg2
        return result
    }

    func testException(arg: String): Unit {
        if (arg == "Xception") {
            let x: Xception = Xception()
            x.errorCode = 1001
            x.message = "Xception"
            throw x
        } else if (arg == "TException") {
            throw TException("TException")
        } else if (arg == "success") {
            // Do nothing, return normally
        } else {
            // Do nothing, return normally
        }
    }

    func testMultiException(arg0: String, arg1: String): Xtruct {
        if (arg0 == "Xception") {
            let x: Xception = Xception()
            x.errorCode = 1001
            x.message = arg1
            throw x
        } else if (arg0 == "Xception2") {
            let x2: Xtruct = Xtruct()
            x2.string_thing = "This is an Xception2"
            x2.byte_thing = 0
            x2.i32_thing = 0
            x2.i64_thing = 0
            
            let x: Xception2 = Xception2()
            x.errorCode = 2002
            x.struct_thing = x2
            throw x
        } else if (arg0 == "success") {
            let result: Xtruct = Xtruct()
            result.string_thing = arg1
            result.byte_thing = 0
            result.i32_thing = 0
            result.i64_thing = 0
            return result
        } else {
            let result: Xtruct = Xtruct()
            result.string_thing = arg1
            result.byte_thing = 0
            result.i32_thing = 0
            result.i64_thing = 0
            return result
        }
    }

    func testOneway(secondsToSleep: Int32): Unit {
        // Oneway call - just sleep for the specified time
        // In a real implementation, this would use a sleep function
        // For now, we'll just return immediately
    }
}

// SecondHandler implementation
public class SecondHandler {
    func secondtestString(thing: String): String {
        return "testString(\"" + thing + "\")"
    }
}
