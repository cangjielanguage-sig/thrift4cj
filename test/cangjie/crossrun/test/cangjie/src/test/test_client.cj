// test_client.cj - Migrated from Java to Cangjie
// This is a Thrift test client migrated to Cangjie programming language

package thrift.test

import std.collection.HashMap
import std.collection.HashSet
import std.collection.ArrayList
import std.convert.Parsable
import std.env.exit
import std.time.MonoTime
import std.net.TcpSocket
import std.math.abs
import thrift4cj.TTransport
import thrift4cj.Data
import thrift4cj.TMap
import thrift4cj.TSet
import thrift4cj.TList
import thrift4cj.UUID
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
import thrift4cj.THttpClientTransportFactory
import thrift4cj.THttpClientTransport
import thrift4cj.TServerTransport

// Error constants
const ERR_BASETYPES: Int32 = 1
const ERR_STRUCTS: Int32 = 2
const ERR_CONTAINERS: Int32 = 4
const ERR_EXCEPTIONS: Int32 = 8
const ERR_PROTOCOLS: Int32 = 16
const ERR_UNKNOWN: Int32 = 64

public class TestClient {
    public func run(args: Array<String>): Unit {
        var host: String = "localhost"
        var port: UInt16 = 9090
        var numTests: Int32 = 1
        var protocol_type: String = "binary"
        var transport_type: String = "buffered"
        var ssl: Bool = false
        var http_client: Bool = false
        var socketTimeout: Int32 = 1000

        // Parse command line arguments
        for (i in 0..args.size) {
            let arg = args[i]
            if (arg.startsWith("--host=")) {
                host = arg[7..]
            } else if (arg.startsWith("--port=")) {
                port = UInt16.parse(arg[7..])
            } else if (arg.startsWith("--n=") || arg.startsWith("--testloops=")) {
                numTests = Int32.parse(arg[arg.indexOf("=").getOrThrow() + 1..])
            } else if (arg.startsWith("--timeout=")) {
                socketTimeout = Int32.parse(arg[10..])
            } else if (arg.startsWith("--protocol=")) {
                protocol_type = arg[11..]
            } else if (arg.startsWith("--transport=")) {
                transport_type = arg[12..]
            } else if (arg == "--ssl") {
                ssl = true
            } else if (arg == "--client") {
                http_client = true
            } else if (arg == "--help") {
                println("Allowed options:")
                println("  --help\t\t\tProduce help message")
                println("  --host=arg (=" + host + ")\tHost to connect")
                println("  --port=arg (=" + port.toString() + ")\tPort number to connect")
                println("  --transport=arg (=" + transport_type + ")\n\t\t\t\tTransport: buffered, framed, http")
                println(
                    "  --protocol=arg (=" + protocol_type + ")\tProtocol: binary, compact, json, multi, multic, multij")
                println("  --ssl\t\t\tEncrypted Transport using SSL")
                println("  --testloops[--n]=arg (=" + numTests.toString() + ")\tNumber of Tests")
                exit(0)
            }
        }

        // Validate protocol and transport types
        match (protocol_type) {
            case "binary" => true
            case "compact" => true
            case "json" => true
            case "multi" => true
            case "multic" => true
            case "multij" => true
            case _ =>
                println("Error: Unknown protocol type! " + protocol_type)
                exit(Int64(ERR_UNKNOWN))
        }

        match (transport_type) {
            case "buffered" => true
            case "framed" => true
            case "http" => true
            case _ =>
                println("Error: Unknown transport type! " + transport_type)
                exit(Int64(ERR_UNKNOWN))
        }

        if (transport_type == "http" && ssl == true) {
            println("Error: SSL is not supported over http.")
            exit(Int64(ERR_UNKNOWN))
        }

        // Setup transport
        let transport: TTransport = if (transport_type == "http") {
            let url: String = "http://" + host + ":" + port.toString() + "/test/service"
            let httpClientTransportFactory = THttpClientTransportFactory(url: url)
            THttpClientTransport(httpClientTransportFactory)
        } else {
            let notFramedTransport: TTransport = if (ssl) {
                TSSLTransportFactory.getClientSocket(host, port)
            } else {
                let tcpSocket = TcpSocket(host, port)
                TSocket(tcpSocket, socketTimeout)
            }
            if (transport_type == "framed") {
                TFramedTransport(transport: notFramedTransport)
            } else {
                notFramedTransport
            }
        }

        // Setup protocol
        var tProtocol2: ?TProtocol = None

        var tProtocol: TProtocol = if (protocol_type == "json" || protocol_type == "multij") {
            TJSONProtocol(transport)
        } else if (protocol_type == "compact" || protocol_type == "multic") {
            TCompactProtocol(transport)
        } else {
            TBinaryProtocol(transport)
        }

        if (protocol_type.startsWith("multi")) {
            tProtocol2 = TMultiplexedProtocol(tProtocol, "SecondService")
            tProtocol = TMultiplexedProtocol(tProtocol, "ThriftTest")
        }

        // Run tests
        let testClient = ThriftTestClient(tProtocol)
        let insane = Insanity()

        var timeMin: Int64 = 0
        var timeMax: Int64 = 0
        var timeTot: Int64 = 0
        var returnCode: Int32 = 0

        for (test in 0..numTests) {
            // CONNECT TEST
            println("Test #" + (test + 1).toString() + ", " + "connect " + host + ":" + port.toString())

            if (!transport.isOpen()) {
                try {
                    transport.open()
                } catch (e: TTransportException) {
                    println("Connect failed: TTransportException")
                    exit(Int64(ERR_UNKNOWN))
                }
            }

            let start: MonoTime = MonoTime.now()

            // VOID TEST
            try {
                print("testVoid()")
                testClient.testVoid()
                print(" = void\n")
            } catch (e: TApplicationException) {
                returnCode |= ERR_BASETYPES
            }

            // STRING TEST
            print("testString(\"Test\")")
            let s: String = testClient.testString("Test")
            print(" = \"" + s + "\"\n")
            if (s != "Test") {
                returnCode |= ERR_BASETYPES
                println("*** FAILURE ***\n")
            }

            // UUID TEST
            println("testUuid(\"00112233-4455-6677-8899-aabbccddeeff\")")
            let uuid: UUID = testClient.testUuid(UUID("00112233-4455-6677-8899-aabbccddeeff"))
            print(" = \"" + uuid.toString() + "\"\n")
            if (uuid != UUID("00112233-4455-6677-8899-aabbccddeeff")) {
                returnCode |= ERR_BASETYPES
                println("*** FAILURE ***\n")
            }

            // Multiplexed test
            if (protocol_type.startsWith("multi")) {
                if (let Some(prot2) <- tProtocol2) {
                    let secondClient = SecondServiceClient(tProtocol2.getOrThrow())
                    print("secondtestString(\"Test2\")")
                    let s2: String = secondClient.secondtestString("Test2")
                    print(" = \"" + s2 + "\"\n")
                    if (s2 != "testString(\"Test2\")") {
                        returnCode |= ERR_PROTOCOLS
                        println("*** FAILURE ***\n")
                    }
                }
            }

            // BYTE TEST
            print("testByte(1)")
            let i8: Int8 = testClient.testByte(1)
            print(" = " + i8.toString() + "\n")
            if (i8 != 1) {
                returnCode |= ERR_BASETYPES
                println("*** FAILURE ***\n")
            }

            // I32 TEST
            print("testI32(-1)")
            let i32: Int32 = testClient.testI32(-1)
            print(" = " + i32.toString() + "\n")
            if (i32 != -1) {
                returnCode |= ERR_BASETYPES
                println("*** FAILURE ***\n")
            }

            // I64 TEST
            print("testI64(-34359738368)")
            let i64: Int64 = testClient.testI64(-34359738368)
            print(" = " + i64.toString() + "\n")
            if (i64 != -34359738368) {
                returnCode |= ERR_BASETYPES
                println("*** FAILURE ***\n")
            }

            // DOUBLE TEST
            print("testDouble(-5.325098235)")
            let dub: Float64 = testClient.testDouble(-5.325098235)
            print(" = " + dub.toString() + "\n")
            if (abs(dub - (-5.325098235)) > 0.001) {
                returnCode |= ERR_BASETYPES
                println("*** FAILURE ***\n")
            }

            // BINARY TEST
            try {
                print("testBinary(-128...127) = ")
                let data: Array<Byte> = getBytesData()
                let bin: Array<Byte> = testClient.testBinary(data)
                print("{")
                var first: Bool = true
                for (i in 0..bin.size) {
                    if (first) {
                        first = false
                    } else {
                        print(", ")
                    }
                    print(bin[i].toString())
                }
                println("}")
                if (data != bin) {
                    returnCode |= ERR_BASETYPES
                    println("*** FAILURE ***\n")
                }
            } catch (e: Exception) {
                returnCode |= ERR_BASETYPES
                println("\n*** FAILURE ***\n")
            }

            // STRUCT TEST
            print("testStruct({\"Zero\", 1, -3, -5})")
            let out: Xtruct = Xtruct()
            out.string_thing = "Zero"
            out.byte_thing = 1
            out.i32_thing = -3
            out.i64_thing = -5
            let result: Xtruct = testClient.testStruct(out)
            print(
                " = {\"" + result.string_thing + "\"," + result.byte_thing.toString() + ", " +
                    result.i32_thing.toString() + ", " + result.i64_thing.toString() + "}\n")
            if (result != out) {
                returnCode |= ERR_STRUCTS
                println("*** FAILURE ***\n")
            }

            // MAP TEST
            let mapout: HashMap<Int32, Int32> = HashMap<Int32, Int32>()
            for (i in 0..5) {
                mapout.add(Int32(i), Int32(i - 10))
            }
            print("testMap({")
            var first: Bool = true
            for (key in mapout.keys()) {
                if (first) {
                    first = false
                } else {
                    print(", ")
                }
                print(key.toString() + " => " + mapout.get(key).toString())
            }
            print("})")
            let mapin: TMap<Int32, Int32> = testClient.testMap(TMap<Int32, Int32>(mapout))
            print(" = {")
            first = true
            for (key in mapin.getStorage().keys()) {
                if (first) {
                    first = false
                } else {
                    print(", ")
                }
                print(key.toString() + " => " + mapout.get(key).toString())
            }
            print("}\n")
            if (mapout != mapin.getStorage()) {
                returnCode |= ERR_CONTAINERS
                println("*** FAILURE ***\n")
            }

            // SET TEST
            let setout: HashSet<Int32> = HashSet<Int32>()
            for (i in -2..3) {
                setout.add(Int32(i))
            }
            print("testSet({")
            first = true
            for (elem in setout) {
                if (first) {
                    first = false
                } else {
                    print(", ")
                }
                print(elem.toString())
            }
            print("})")
            let setin: TSet<Int32> = testClient.testSet(TSet<Int32>(setout))
            print(" = {")
            first = true
            for (elem in setin.getStorage()) {
                if (first) {
                    first = false
                } else {
                    print(", ")
                }
                print(elem.toString())
            }
            print("}\n")
            if (setout != setin.getStorage()) {
                returnCode |= ERR_CONTAINERS
                println("*** FAILURE ***\n")
            }

            // LIST TEST
            let listout: ArrayList<Int32> = ArrayList<Int32>()
            for (i in -2..3) {
                listout.add(Int32(i))
            }
            print("testList({")
            first = true
            for (elem in listout) {
                if (first) {
                    first = false
                } else {
                    print(", ")
                }
                print(elem.toString())
            }
            print("})")
            let listin: TList<Int32> = testClient.testList(TList<Int32>(listout))
            print(" = {")
            first = true
            for (elem in listin.getStorage()) {
                if (first) {
                    first = false
                } else {
                    print(", ")
                }
                print(elem.toString())
            }
            print("}\n")
            if (listout != listin.getStorage()) {
                returnCode |= ERR_CONTAINERS
                println("*** FAILURE ***\n")
            }

            // ENUM TEST
            print("testEnum(ONE)")
            var ret: Numberz = testClient.testEnum(Numberz.ONE)
            print(" = " + ret.toString() + "\n")
            if (ret != Numberz.ONE) {
                returnCode |= ERR_STRUCTS
                println("*** FAILURE ***\n")
            }

            print("testEnum(TWO)")
            ret = testClient.testEnum(Numberz.TWO)
            print(" = " + ret.toString() + "\n")
            if (ret != Numberz.TWO) {
                returnCode |= ERR_STRUCTS
                println("*** FAILURE ***\n")
            }

            print("testEnum(THREE)")
            ret = testClient.testEnum(Numberz.THREE)
            print(" = " + ret.toString() + "\n")
            if (ret != Numberz.THREE) {
                returnCode |= ERR_STRUCTS
                println("*** FAILURE ***\n")
            }

            print("testEnum(FIVE)")
            ret = testClient.testEnum(Numberz.FIVE)
            print(" = " + ret.toString() + "\n")
            if (ret != Numberz.FIVE) {
                returnCode |= ERR_STRUCTS
                println("*** FAILURE ***\n")
            }

            print("testEnum(EIGHT)")
            ret = testClient.testEnum(Numberz.EIGHT)
            print(" = " + ret.toString() + "\n")
            if (ret != Numberz.EIGHT) {
                returnCode |= ERR_STRUCTS
                println("*** FAILURE ***\n")
            }

            // TYPEDEF TEST
            print("testTypedef(309858235082523)")
            let uid: Int64 = testClient.testTypedef(309858235082523)
            print(" = " + uid.toString() + "\n")
            if (uid != 309858235082523) {
                returnCode |= ERR_BASETYPES
                println("*** FAILURE ***\n")
            }

            // ONEWAY TEST
            print("testOneway(3)...")
            let startOneway: MonoTime = MonoTime.now()
            testClient.testOneway(3)
            let onewayElapsedMillis: Int64 = (MonoTime.now() - startOneway).toMilliseconds()
            if (onewayElapsedMillis > 200) {
                println("Oneway test took too long to execute failed: took " + onewayElapsedMillis.toString() + "ms")
                println("oneway calls are 'fire and forget' and therefore should not cause blocking.")
                println("Some transports (HTTP) have a required response, and typically this failure")
                println("means the transport response was delayed until after the execution")
                println("of the RPC.  The server should post the transport response immediately and")
                println("before executing the RPC.")
                println("*** FAILURE ***")
                returnCode |= ERR_BASETYPES
            } else {
                println("Success - fire and forget only took " + onewayElapsedMillis.toString() + "ms")
            }

            let stop: MonoTime = MonoTime.now()
            let tot: Int64 = (stop - start).toNanoseconds()

            println("Total time: " + (tot / 1000).toString() + "us")

            if (timeMin == 0 || tot < timeMin) {
                timeMin = tot
            }
            if (tot > timeMax) {
                timeMax = tot
            }
            timeTot += tot

            transport.close()
        }

        let timeAvg: Int64 = timeTot / Int64(numTests)

        println("Min time: " + (timeMin / 1000).toString() + "us")
        println("Max time: " + (timeMax / 1000).toString() + "us")
        println("Avg time: " + (timeAvg / 1000).toString() + "us")

        exit(Int64(returnCode))
    }

    func getBytesData(): Data {
        let data: Data = Data(256) {_ => 0}
        for (i in 0..256) {
            data[i] = UInt8(i)
        }
        return data
    }
}
