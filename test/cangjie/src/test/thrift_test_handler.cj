package thrift.test

import std.collection.HashMap
import std.collection.HashSet
import std.collection.ArrayList
import std.time.MonoTime
import std.convert.Formattable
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
public class ThriftTestHandler <: Thrift_ThriftTest {
    public init() {}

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
            sb.append(byte.format("#X"))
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

    public func testStruct(thing: Thrift_Xtruct): Thrift_Xtruct {
        print(
            "testStruct({\"" + (thing.f_string_thing ?? "") + "\", " + thing.f_byte_thing.toString() + ", " +
                thing.f_i32_thing.toString() + ", " + thing.f_i64_thing.toString() + "})\n")
        return thing
    }

    public func testNest(nest: Thrift_Xtruct2): Thrift_Xtruct2 {
        let thing = nest.f_struct_thing
        print(
            "testNest({" + nest.f_byte_thing.toString() + ", {\"" + (thing?.f_string_thing ?? "").toString() + "\", " +
                (thing?.f_byte_thing ?? 0).toString() + ", " + (thing?.f_i32_thing ?? 0).toString() + ", " +
                (thing?.f_i64_thing ?? 0).toString().toString() + "}, " + nest.f_i32_thing.toString() + "})\n")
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
        for (elem in thing.getStorage()) {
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
        for (elem in thing.getStorage()) {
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

    public func testEnum(thing: Thrift_Numberz): Thrift_Numberz {
        print("testEnum(" + thing.toString() + ")\n")
        return thing
    }

    public func testTypedef(thing: Thrift_UserId): Thrift_UserId {
        print("testTypedef(" + thing.toString() + ")\n")
        return thing
    }

    public func testMapMap(hello: Int32): TMap<Int32, TMap<Int32, Int32>> {
        print("testMapMap(" + hello.toString() + ")\n")
        let mapmap: TMap<Int32, TMap<Int32, Int32>> = TMap<Int32, TMap<Int32, Int32>>()

        let pos: TMap<Int32, Int32> = TMap<Int32, Int32>()
        let neg: TMap<Int32, Int32> = TMap<Int32, Int32>()

        for (i in 1..5) {
            pos.add(Int32(i), Int32(i))
            neg.add(Int32(-i), Int32(-i))
        }

        mapmap.add(Int32(4), pos)
        mapmap.add(Int32(-4), neg)

        return mapmap
    }

    public func testInsanity(argument: Thrift_Insanity): TMap<Thrift_UserId, TMap<Thrift_Numberz, Thrift_Insanity>> {
        print("testInsanity()\n")

        let first_map: TMap<Thrift_Numberz, Thrift_Insanity> = TMap<Thrift_Numberz, Thrift_Insanity>()
        let second_map: TMap<Thrift_Numberz, Thrift_Insanity> = TMap<Thrift_Numberz, Thrift_Insanity>()

        first_map.add(Thrift_Numberz.TWO, argument)
        first_map.add(Thrift_Numberz.THREE, argument)

        let looney = Thrift_Insanity(TMap<Thrift_Numberz, Int64>(), TList<Thrift_Xtruct>())
        second_map.add(Thrift_Numberz.SIX, looney)

        let insane: TMap<Thrift_UserId, TMap<Thrift_Numberz, Thrift_Insanity>> = TMap<Thrift_UserId, TMap<Thrift_Numberz,
                Thrift_Insanity>>()
        insane.add(1, first_map)
        insane.add(2, second_map)

        return insane
    }

    public func testMulti( //cjlint-ignore !G.FUN.01 // The function 'testMulti' is recommended to have no more than 5 parameters.
        arg0: Int8,
        arg1: Int32,
        arg2: Int64,
        _ /* arg3 */ : TMap<Int16, String>,
        _ /* arg4 */ : Thrift_Numberz,
        _ /* arg5 */ : Thrift_UserId
    ): Thrift_Xtruct {
        print("testMulti()\n")

        let hello = Thrift_Xtruct()
        hello.f_string_thing = "Hello2"
        hello.f_byte_thing = arg0
        hello.f_i32_thing = arg1
        hello.f_i64_thing = arg2
        return hello
    }

    /**
     * @throws TException if got an exception on client side
     */
    public func testException(arg: String): Unit {
        print("testException(" + arg + ")\n")
        if (arg == "Xception") {
            let x = Thrift_Xception(1001, arg)
            throw x
        } else if (arg == "TException") {
            // Unspecified exception should yield a TApplicationException on client side
            throw TException(arg)
        } else {
            let result = Thrift_Xtruct()
            result.f_string_thing = arg
        }
    }

    public func testMultiException(arg0: String, arg1: String): Thrift_Xtruct {
        print("testMultiException(" + arg0 + ", " + arg1 + ")\n")
        if (arg0 == "Xception") {
            let x = Thrift_Xception(1001, "This is an ${arg0}")
            throw x
        } else if (arg0 == "Xception2") {
            let x = Thrift_Xception2()
            x.f_errorCode = 2002
            x.f_struct_thing = Thrift_Xtruct()
            x.f_struct_thing?.f_string_thing = "This is an ${arg0}"
            throw x
        }

        let result = Thrift_Xtruct()
        result.f_string_thing = arg1
        return result
    }

    /**
     * @throws TException if sleep was interrupted
     */
    public func testOneway(secondsToSleep: Int32): Unit {
        println("testOneway(" + secondsToSleep.toString() + ") => sleeping...")
        try {
            // Sleep for the specified number of seconds
            // Note: In a real implementation, this would use a proper sleep function
            // For now, we'll just simulate the delay
            sleep(Duration.second * Int64(secondsToSleep)) // This would be the actual sleep call
            println("Done sleeping!")
        } catch (ex: Exception) {
            throw TException("Sleep interrupted: " + ex.toString())
        }
    }
}
