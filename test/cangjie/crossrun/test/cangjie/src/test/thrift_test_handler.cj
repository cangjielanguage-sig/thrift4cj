package thrift.test

import std.collection.HashMap
import std.collection.HashSet
import std.collection.ArrayList
import std.time.MonoTime
import thrift4cj.TException
import thrift4cj.UUID
import thrift4cj.TMap
import thrift4cj.TSet
import thrift4cj.TList
import thrift4cj.TSerializable
import thrift4cj.TServiceClient
import thrift4cj.TProtocol
import thrift4cj.TType
import thrift4cj.TField
import thrift4cj.TProtocolUtil
import thrift4cj.TBaseProcessor
import thrift4cj.ProcessFunction
import thrift4cj.TApplicationException
import thrift4cj.TException
import thrift4cj.TMessageType
import thrift4cj.Data


/**
 * ThriftTestHandler implements the ThriftTest interface
 */
public class ThriftTestHandler <: ThriftTest {
    public init() {}

    // Sleep delay constant (in milliseconds)
    static const SLEEP_DELAY: Int32 = 1000

    public func testVoid(): Unit {
        print("testVoid()\n")
    }

    public func testString(thing: String): String {
        print("testString(\"" + thing + "\")\n")
        return thing
    }

    public func testBool(thing: Bool): Bool {
        print("testBool(" + thing.toString() + ")\n")
        return thing
    }

    public func testByte(thing: Int8): Int8 {
        print("testByte(" + thing.toString() + ")\n")
        return thing
    }

    public func testI32(thing: Int32): Int32 {
        print("testI32(" + thing.toString() + ")\n")
        return thing
    }

    public func testI64(thing: Int64): Int64 {
        print("testI64(" + thing.toString() + ")\n")
        return thing
    }

    public func testDouble(thing: Float64): Float64 {
        print("testDouble(" + thing.toString() + ")\n")
        return thing
    }

    public func testBinary(thing: Data): Data {
        let sb = StringBuilder()
        let limit = min(1024, thing.size) // limit output to keep the log size sane

        for (i in 0..limit) {
            let byte = thing[i]
            sb.append(String.format("%02X ", byte))
        }

        if (thing.size > limit) {
            sb.append("...") // indicate we have more data
        }

        print("testBinary(" + sb.toString() + ")\n")
        return thing
    }

    public func testUuid(thing: UUID): UUID {
        println("testUuid(" + thing.toString() + ")")
        return thing
    }

    public func testStruct(thing: Xtruct): Xtruct {
        print(
            "testStruct({\"" + thing.string_thing + "\", " + thing.byte_thing.toString() + ", " +
                thing.i32_thing.toString() + ", " + thing.i64_thing.toString() + "})\n")
        return thing
    }

    public func testNest(nest: Xtruct2): Xtruct2 {
        let thing = nest.struct_thing
        print(
            "testNest({" + nest.byte_thing.toString() + ", {\"" + thing.string_thing + "\", " +
                thing.byte_thing.toString() + ", " + thing.i32_thing.toString() + ", " + thing.i64_thing.toString() +
                "}, " + nest.i32_thing.toString() + "})\n")
        return nest
    }

    public func testMap(thing: TMap<Int32, Int32>): TMap<Int32, Int32> {
        print("testMap({")
        print(thing.toString())
        print("})\n")
        return thing
    }

    public func testStringMap(thing: TMap<String, String>): TMap<String, String> {
        print("testStringMap({")
        print(thing.toString())
        print("})\n")
        return thing
    }

    public func testSet(thing: TSet<Int32>): TSet<Int32> {
        print("testSet({")
        var first = true
        for (elem in thing) {
            if (first) {
                first = false
            } else {
                print(", ")
            }
            print(elem.toString())
        }
        print("})\n")
        return thing
    }

    public func testList(thing: TList<Int32>): TList<Int32> {
        print("testList({")
        var first = true
        for (elem in thing) {
            if (first) {
                first = false
            } else {
                print(", ")
            }
            print(elem.toString())
        }
        print("})\n")
        return thing
    }

    public func testEnum(thing: Numberz): Numberz {
        print("testEnum(" + thing.toString() + ")\n")
        return thing
    }

    public func testTypedef(thing: UserId): UserId {
        print("testTypedef(" + thing.toString() + ")\n")
        return thing
    }

    public func testMapMap(hello: Int32): TMap<Int32, TMap<Int32, Int32>> {
        print("testMapMap(" + hello.toString() + ")\n")
        let mapmap: TMap<Int32, TMap<Int32, Int32>> = TMap<Int32, TMap<Int32, Int32>>()

        let pos: TMap<Int32, Int32> = TMap<Int32, Int32>()
        let neg: TMap<Int32, Int32> = TMap<Int32, Int32>()

        for (i in 1..5) {
            pos.add(i, i)
            neg.add(-i, -i)
        }

        mapmap.add(4, pos)
        mapmap.add(-4, neg)

        return mapmap
    }

    public func testInsanity(argument: Insanity): TMap<UserId, TMap<Numberz, Insanity>> {
        print("testInsanity()\n")

        let first_map: TMap<Numberz, Insanity> = TMap<Numberz, Insanity>()
        let second_map: TMap<Numberz, Insanity> = TMap<Numberz, Insanity>()

        first_map.add(Numberz.TWO, argument)
        first_map.add(Numberz.THREE, argument)

        let looney = Insanity(TMap<Numberz, Int64>(), TList<Xtruct>())
        second_map.add(Numberz.SIX, looney)

        let insane: TMap<UserId, TMap<Numberz, Insanity>> = TMap<UserId, TMap<Numberz, Insanity>>()
        insane.add(1, first_map)
        insane.add(2, second_map)

        return insane
    }

    public func testMulti(arg0: Int8, arg1: Int32, arg2: Int64, arg3: TMap<Int16, String>, arg4: Numberz, arg5: UserId): Xtruct {
        print("testMulti()\n")

        let hello = Xtruct()
        hello.string_thing = "Hello2"
        hello.byte_thing = arg0
        hello.i32_thing = arg1
        hello.i64_thing = arg2
        return hello
    }

    public func testException(arg: String): Unit {
        print("testException(" + arg + ")\n")
        if (arg == "Xception") {
            let x = Xception()
            x.errorCode = 1001
            x.message = arg
            throw x
        } else if (arg == "TException") {
            // Unspecified exception should yield a TApplicationException on client side
            throw TException(arg)
        } else {
            let result = Xtruct()
            result.string_thing = arg
        }
    }

    public func testMultiException(arg0: String, arg1: String): Xtruct {
        print("testMultiException(" + arg0 + ", " + arg1 + ")\n")
        if (arg0 == "Xception") {
            let x = Xception()
            x.errorCode = 1001
            x.message = "This is an Xception"
            throw x
        } else if (arg0 == "Xception2") {
            let x = Xception2()
            x.errorCode = 2002
            x.struct_thing = Xtruct()
            x.struct_thing.string_thing = "This is an Xception2"
            throw x
        }

        let result = Xtruct()
        result.string_thing = arg1
        return result
    }

    public func testOneway(secondsToSleep: Int32): Unit {
        println("testOneway(" + secondsToSleep.toString() + ") => sleeping...")
        try {
            // Sleep for the specified number of seconds
            // Note: In a real implementation, this would use a proper sleep function
            // For now, we'll just simulate the delay
            let sleepTime = secondsToSleep * SLEEP_DELAY
            // System.sleep(sleepTime) // This would be the actual sleep call
            println("Done sleeping!")
        } catch (ex: Exception) {
            throw TException("Sleep interrupted: " + ex.toString())
        }
    }
}
