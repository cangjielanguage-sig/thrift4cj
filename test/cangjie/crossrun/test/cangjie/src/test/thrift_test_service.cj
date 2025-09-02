package thrift.test

import std.collection.HashMap
import std.collection.HashSet
import std.collection.ArrayList

/**
 * ThriftTestService interface
 * Comprehensive test service with various data types and operations
 */
public interface ThriftTestService {
    /**
     * Prints "testVoid()" and returns nothing.
     */
    func testVoid(): Unit

    /**
     * Prints 'testString("%s")' with thing as '%s'
     * @param string thing - the string to print
     * @return string - returns the string 'thing'
     * 
     * @param thing
     */
    func testString(thing: String): String

    /**
     * Prints 'testBool("%s")' where '%s' with thing as 'true' or 'false'
     * @param bool  thing - the bool data to print
     * @return bool  - returns the bool 'thing'
     * 
     * @param thing
     */
    func testBool(thing: Bool): Bool

    /**
     * Prints 'testByte("%d")' with thing as '%d'
     * The types i8 and byte are synonyms, use of i8 is encouraged, byte still exists for the sake of compatibility.
     * @param byte thing - the i8/byte to print
     * @return i8 - returns the i8/byte 'thing'
     * 
     * @param thing
     */
    func testByte(thing: Int8): Int8

    /**
     * Prints 'testI32("%d")' with thing as '%d'
     * @param i32 thing - the i32 to print
     * @return i32 - returns the i32 'thing'
     * 
     * @param thing
     */
    func testI32(thing: Int32): Int32

    /**
     * Prints 'testI64("%d")' with thing as '%d'
     * @param i64 thing - the i64 to print
     * @return i64 - returns the i64 'thing'
     * 
     * @param thing
     */
    func testI64(thing: Int64): Int64

    /**
     * Prints 'testDouble("%f")' with thing as '%f'
     * @param double thing - the double to print
     * @return double - returns the double 'thing'
     * 
     * @param thing
     */
    func testDouble(thing: Float64): Float64

    /**
     * Prints 'testBinary("%s")' where '%s' is a hex-formatted string of thing's data
     * @param binary  thing - the binary data to print
     * @return binary  - returns the binary 'thing'
     * 
     * @param thing
     */
    func testBinary(thing: Array<Int8>): Array<Int8>

    /**
     * Prints 'testUuid("%s")' where '%s' is the uuid given. Note that the uuid byte order should be correct.
     * @param uuid  thing - the uuid to print
     * @return uuid  - returns the uuid 'thing'
     * 
     * @param thing
     */
    func testUuid(thing: String): String

    /**
     * Prints 'testStruct("{%s}")' where thing has been formatted into a string of comma separated values
     * @param Xtruct thing - the Xtruct to print
     * @return Xtruct - returns the Xtruct 'thing'
     * 
     * @param thing
     */
    func testStruct(thing: Xtruct): Xtruct

    /**
     * Prints 'testMap("{%s")' where thing has been formatted into a string of 'key => value' pairs
     *  separated by commas and new lines
     * @param map<i32,i32> thing - the map<i32,i32> to print
     * @return map<i32,i32> - returns the map<i32,i32> 'thing'
     * 
     * @param thing
     */
    func testMap(thing: HashMap<Int32, Int32>): HashMap<Int32, Int32>

    /**
     * Prints 'testStringMap("{%s}")' where thing has been formatted into a string of 'key => value' pairs
     *  separated by commas and new lines
     * @param map<string,string> thing - the map<string,string> to print
     * @return map<string,string> - returns the map<string,string> 'thing'
     * 
     * @param thing
     */
    func testStringMap(thing: HashMap<String, String>): HashMap<String, String>

    /**
     * Prints 'testSet("{%s}")' where thing has been formatted into a string of values
     *  separated by commas and new lines
     * @param set<i32> thing - the set<i32> to print
     * @return set<i32> - returns the set<i32> 'thing'
     * 
     * @param thing
     */
    func testSet(thing: HashSet<Int32>): HashSet<Int32>

    /**
     * Prints 'testList("{%s}")' where thing has been formatted into a string of values
     *  separated by commas and new lines
     * @param list<i32> thing - the list<i32> to print
     * @return list<i32> - returns the list<i32> 'thing'
     * 
     * @param thing
     */
    func testList(thing: ArrayList<Int32>): ArrayList<Int32>

    /**
     * Prints 'testEnum("%d")' where thing has been formatted into its numeric value
     * @param Numberz thing - the Numberz to print
     * @return Numberz - returns the Numberz 'thing'
     * 
     * @param thing
     */
    func testEnum(thing: Numberz): Numberz

    /**
     * Prints 'testTypedef("%d")' with thing as '%d'
     * @param UserId thing - the UserId to print
     * @return UserId - returns the UserId 'thing'
     * 
     * @param thing
     */
    func testTypedef(thing: Int64): Int64

    /**
     * Prints 'testMapMap("%d")' with hello as '%d'
     * @param i32 hello - the i32 to print
     * @return map<i32,map<i32,i32>> - returns a dictionary with these values:
     *   {-4 => {-4 => -4, -3 => -3, -2 => -2, -1 => -1, }, 4 => {1 => 1, 2 => 2, 3 => 3, 4 => 4, }, }
     * 
     * @param hello
     */
    func testMapMap(hello: Int32): HashMap<Int32, HashMap<Int32, Int32>>

    /**
     * So you think you've got this all worked out, eh?
     * 
     * Creates a map with these values and prints it out:
     *   { 1 => { 2 => argument,
     *            3 => argument,
     *          },
     *     2 => { 6 => <empty Insanity struct>, },
     *   }
     * @return map<UserId, map<Numberz,Insanity>> - a map with the above values
     * 
     * @param argument
     */
    func testInsanity(argument: Insanity): HashMap<Int64, HashMap<Numberz, Insanity>>

    /**
     * Prints 'testMulti()'
     * @param i8 arg0 -
     * @param i32 arg1 -
     * @param i64 arg2 -
     * @param map<i16, string> arg3 -
     * @param Numberz arg4 -
     * @param UserId arg5 -
     * @return Xtruct - returns an Xtruct with string_thing = "Hello2, byte_thing = arg0, i32_thing = arg1
     *    and i64_thing = arg2
     * 
     * @param arg0
     * @param arg1
     * @param arg2
     * @param arg3
     * @param arg4
     * @param arg5
     */
    func testMulti(arg0: Int8, arg1: Int32, arg2: Int64, arg3: HashMap<Int16, String>, arg4: Numberz, arg5: Int64): Xtruct

    /**
     * Print 'testException(%s)' with arg as '%s'
     * @param string arg - a string indication what type of exception to throw
     * if arg == "Xception" throw Xception with errorCode = 1001 and message = arg
     * else if arg == "TException" throw TException
     * else do not throw anything
     * 
     * @param arg
     */
    func testException(arg: String): Unit

    /**
     * Print 'testMultiException(%s, %s)' with arg0 as '%s' and arg1 as '%s'
     * @param string arg - a string indicating what type of exception to throw
     * if arg0 == "Xception" throw Xception with errorCode = 1001 and message = "This is an Xception"
     * else if arg0 == "Xception2" throw Xception2 with errorCode = 2002 and struct_thing.string_thing = "This is an Xception2"
     * else do not throw anything
     * @return Xtruct - an Xtruct with string_thing = arg1
     * 
     * @param arg0
     * @param arg1
     */
    func testMultiException(arg0: String, arg1: String): Xtruct

    /**
     * Print 'testOneway(%d): Sleeping...' with secondsToSleep as '%d'
     * sleep 'secondsToSleep'
     * Print 'testOneway(%d): done sleeping!' with secondsToSleep as '%d'
     * @param i32 secondsToSleep - the number of seconds to sleep
     * 
     * @param secondsToSleep
     */
    func testOneway(secondsToSleep: Int32): Unit
}
