package thrift4cj

import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.failExpect
import std.unittest.mock.StubMode
import std.unittest.mock.mock
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.collection.HashMap

public enum Numberz <: TEnum<Numberz> {
    | ONE
    | TWO
    | THREE
    | FIVE
    | SIX
    | EIGHT

    /**
     * Find the enum type by its integer value, as defined in the Thrift IDL.
     * @return None if the value is not found.
     */
    public static func findByValue(value: Int32): ?Numberz {
        match (value) {
            case 1 => Some(ONE)
            case 2 => Some(TWO)
            case 3 => Some(THREE)
            case 5 => Some(FIVE)
            case 6 => Some(SIX)
            case 8 => Some(EIGHT)
            case _ => None
        }
    }

    // TEnum implementation
    public override prop rawValue: Int32 {
        get() {
            match (this) {
                case ONE => 1
                case TWO => 2
                case THREE => 3
                case FIVE => 5
                case SIX => 6
                case EIGHT => 8
            }
        }
    }

    // toString method for debugging
    public func toString(): String {
        match (this) {
            case ONE => "ONE"
            case TWO => "TWO"
            case THREE => "THREE"
            case FIVE => "FIVE"
            case SIX => "SIX"
            case EIGHT => "EIGHT"
        }
    }
}

public class Xtruct <: TStruct<Xtruct> {
    public var string_thing: String

    public var byte_thing: Int8

    public var i32_thing: Int32

    public var i64_thing: Int64

    public init() {
        string_thing = ""
        byte_thing = 0
        i32_thing = 0
        i64_thing = 0
    }

    public init(string_thing: String, byte_thing: Int8, i32_thing: Int32, i64_thing: Int64) {
        this.string_thing = string_thing
        this.byte_thing = byte_thing
        this.i32_thing = i32_thing
        this.i64_thing = i64_thing
    }

    /**
     * @brief Copy constructor - creates a new instance by copying all fields from another instance
     * @param other The Xtruct instance to copy from
     */
    public init(other: Xtruct) {
        string_thing = other.string_thing
        byte_thing = other.byte_thing
        i32_thing = other.i32_thing
        i64_thing = other.i64_thing
    }

    /**
     * @brief Creates a deep copy of this struct instance
     * @return new Xtruct instance with copied field values
     */
    public func deepCopy(): Xtruct {
        Xtruct(this)
    }

    // Getters and setters

    /**
     * @brief Gets the value of string_thing
     * @return the current value of string_thing
     */
    public func getStringThing(): String {
        string_thing
    }

    /**
     * @brief Sets the value of string_thing
     * @param string_thing the new value to set
     * @return this instance
     */
    public func setStringThing(thing: String): Xtruct {
        string_thing = thing
        this
    }

    /**
     * @brief Gets the value of byte_thing
     * @return the current value of byte_thing
     */
    public func getByteThing(): Int8 {
        byte_thing
    }

    /**
     * @brief Sets the value of byte_thing
     * @param byte_thing the new value to set
     * @return this instance
     */
    public func setByteThing(thing: Int8): Xtruct {
        byte_thing = thing
        this
    }

    /**
     * @brief Gets the value of i32_thing
     * @return the current value of i32_thing
     */
    public func getI32Thing(): Int32 {
        i32_thing
    }

    /**
     * @brief Sets the value of i32_thing
     * @param i32_thing the new value to set
     * @return this instance
     */
    public func setI32Thing(thing: Int32): Xtruct {
        i32_thing = thing
        this
    }

    /**
     * @brief Gets the value of i64_thing
     * @return the current value of i64_thing
     */
    public func getI64Thing(): Int64 {
        i64_thing
    }

    /**
     * @brief Sets the value of i64_thing
     * @param i64_thing the new value to set
     * @return this instance
     */
    public func setI64Thing(thing: Int64): Xtruct {
        i64_thing = thing
        this
    }

    /**
     * @brief Compares this Xtruct instance with another for equality
     * @param other The Xtruct instance to compare with
     * @return true if all fields are equal, false otherwise
     */
    public operator func ==(other: Xtruct): Bool { //cjlint-ignore !G.OPR.01 // Avoid overloading the operator '==' that violates usage habits.
        if (refEq(this, other)) {
            return true
        }

        if (string_thing != other.string_thing) {
            return false
        }
        if (byte_thing != other.byte_thing) {
            return false
        }
        if (i32_thing != other.i32_thing) {
            return false
        }
        if (i64_thing != other.i64_thing) {
            return false
        }

        true
    }

    /**
     * @brief Computes hash code for this Xtruct instance
     * @return hash code based on all field values
     */
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(string_thing.hashCode())
        hasher.write(byte_thing.hashCode())
        hasher.write(i32_thing.hashCode())
        hasher.write(i64_thing.hashCode())
        hasher.finish()
    }

    /**
     * @brief Compares this Xtruct instance with another for ordering
     * @param other The Xtruct instance to compare with
     * @return Ordering result (EQ, LT, or GT)
     */
    public func compare(other: Xtruct): Ordering {
        if (refEq(this, other)) {
            return Ordering.EQ
        }
        var compareResult: Ordering = Ordering.EQ
        compareResult = string_thing.compare(other.string_thing)

        if (compareResult != Ordering.EQ) {
            return compareResult
        }
        compareResult = byte_thing.compare(other.byte_thing)

        if (compareResult != Ordering.EQ) {
            return compareResult
        }
        compareResult = i32_thing.compare(other.i32_thing)

        if (compareResult != Ordering.EQ) {
            return compareResult
        }
        compareResult = i64_thing.compare(other.i64_thing)

        if (compareResult != Ordering.EQ) {
            return compareResult
        }
        Ordering.EQ
    }
    /**
     * @brief Returns a string representation of this Xtruct instance
     * @return string representation for debugging purposes
     */
    public func toString(): String {
        let sb = StringBuilder()
        sb.append("Xtruct(")
        sb.append("string_thing:")
        sb.append(string_thing.toString())
        sb.append(", ")
        sb.append("byte_thing:")
        sb.append(byte_thing.toString())
        sb.append(", ")
        sb.append("i32_thing:")
        sb.append(i32_thing.toString())
        sb.append(", ")
        sb.append("i64_thing:")
        sb.append(i64_thing.toString())

        sb.append(")")
        sb.toString()
    }

    public func validate(): Unit {
    }

    /**
     * @brief Reads a Xtruct instance from the protocol
     * @param protocol The protocol to read from
     * @return new Xtruct instance with data from protocol
     * @throws TProtocolException if required field is missing
     */
    public static func read(protocol: TProtocol): Xtruct { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        var string_thing: ?String = None
        var byte_thing: ?Int8 = None
        var i32_thing: ?Int32 = None
        var i64_thing: ?Int64 = None

        protocol.readStructBegin()
        while (true) {
            let field = protocol.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }

            match (field.id) {
                case 1 =>
                    if (field.fieldType == TType.STRING) {
                        string_thing = protocol.readString()
                    } else {
                        TProtocolUtil.skip(protocol, field.fieldType)
                    }
                case 4 =>
                    if (field.fieldType == TType.BYTE) {
                        byte_thing = protocol.readInt8()
                    } else {
                        TProtocolUtil.skip(protocol, field.fieldType)
                    }
                case 9 =>
                    if (field.fieldType == TType.I32) {
                        i32_thing = protocol.readInt32()
                    } else {
                        TProtocolUtil.skip(protocol, field.fieldType)
                    }
                case 11 =>
                    if (field.fieldType == TType.I64) {
                        i64_thing = protocol.readInt64()
                    } else {
                        TProtocolUtil.skip(protocol, field.fieldType)
                    }
                case _ => TProtocolUtil.skip(protocol, field.fieldType)
            }
            protocol.readFieldEnd()
        }
        protocol.readStructEnd()

        Xtruct(
            string_thing.getOrDefault({=> throw TProtocolException("Required field 'string_thing' is missing")}),
            byte_thing.getOrDefault({=> throw TProtocolException("Required field 'byte_thing' is missing")}),
            i32_thing.getOrDefault({=> throw TProtocolException("Required field 'i32_thing' is missing")}),
            i64_thing.getOrDefault({=> throw TProtocolException("Required field 'i64_thing' is missing")})
        )
    }

    /**
     * @brief Writes this Xtruct instance to the protocol
     * @param protocol The protocol to write to
     */
    public func write(protocol: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        protocol.writeStructBegin("Xtruct")
        protocol.writeFieldString(1, "string_thing", string_thing)
        protocol.writeFieldByte(4, "byte_thing", UInt8(byte_thing))
        protocol.writeFieldInt32(9, "i32_thing", i32_thing)
        protocol.writeFieldInt64(11, "i64_thing", i64_thing)
        protocol.writeFieldStop()
        protocol.writeStructEnd()
    }
}

public class Insanity <: TStruct<Insanity> {
    public var userMap: TMap<Numberz, Int64>

    public var xtructs: TList<Xtruct>

    public init() {
        userMap = TMap<Numberz, Int64>()
        xtructs = TList<Xtruct>()
    }

    public init(userMap: TMap<Numberz, Int64>, xtructs: TList<Xtruct>) {
        this.userMap = userMap
        this.xtructs = xtructs
    }

    /**
     * @brief Copy constructor - creates a new instance by copying all fields from another instance
     * @param other The Insanity instance to copy from
     */
    public init(other: Insanity) {
        userMap = other.userMap
        xtructs = other.xtructs
    }

    /**
     * @brief Creates a deep copy of this struct instance
     * @return new Insanity instance with copied field values
     */
    public func deepCopy(): Insanity {
        Insanity(this)
    }

    // Getters and setters

    /**
     * @brief Gets the value of userMap
     * @return the current value of userMap
     */
    public func getUserMap(): TMap<Numberz, Int64> {
        userMap
    }

    /**
     * @brief Sets the value of userMap
     * @param userMap the new value to set
     * @return this instance
     */
    public func setUserMap(map: TMap<Numberz, Int64>): Insanity {
        userMap = map
        this
    }

    /**
     * @brief Gets the value of xtructs
     * @return the current value of xtructs
     */
    public func getXtructs(): TList<Xtruct> {
        xtructs
    }

    /**
     * @brief Sets the value of xtructs
     * @param xtructs the new value to set
     * @return this instance
     */
    public func setXtructs(list: TList<Xtruct>): Insanity {
        xtructs = list
        this
    }

    /**
     * @brief Compares this Insanity instance with another for equality
     * @param other The Insanity instance to compare with
     * @return true if all fields are equal, false otherwise
     */
    public operator func ==(other: Insanity): Bool { //cjlint-ignore !G.OPR.01 // Avoid overloading the operator '==' that violates usage habits.
        if (refEq(this, other)) {
            return true
        }

        if (userMap != other.userMap) {
            return false
        }
        if (xtructs != other.xtructs) {
            return false
        }

        true
    }

    /**
     * @brief Computes hash code for this Insanity instance
     * @return hash code based on all field values
     */
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(userMap.hashCode())
        hasher.write(xtructs.hashCode())
        hasher.finish()
    }

    /**
     * @brief Compares this Insanity instance with another for ordering
     * @param other The Insanity instance to compare with
     * @return Ordering result (EQ, LT, or GT)
     */
    public func compare(other: Insanity): Ordering {
        if (refEq(this, other)) {
            return Ordering.EQ
        }
        var compareResult: Ordering = Ordering.EQ
        compareResult = userMap.compare(other.userMap)

        if (compareResult != Ordering.EQ) {
            return compareResult
        }
        compareResult = xtructs.compare(other.xtructs)

        if (compareResult != Ordering.EQ) {
            return compareResult
        }
        Ordering.EQ
    }
    /**
     * @brief Returns a string representation of this Insanity instance
     * @return string representation for debugging purposes
     */
    public func toString(): String {
        let sb = StringBuilder()
        sb.append("Insanity(")
        sb.append("userMap:")
        sb.append(userMap.toString())
        sb.append(", ")
        sb.append("xtructs:")
        sb.append(xtructs.toString())

        sb.append(")")
        sb.toString()
    }

    public func validate(): Unit {
    }

    /**
     * @brief Reads a Insanity instance from the protocol
     * @param protocol The protocol to read from
     * @return new Insanity instance with data from protocol
     * @throws TProtocolException if required field is missing
     */
    public static func read(protocol: TProtocol): Insanity { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        var userMap: ?TMap<Numberz, Int64> = None
        var xtructs: ?TList<Xtruct> = None

        protocol.readStructBegin()
        while (true) {
            let field = protocol.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }

            match (field.id) {
                case 1 =>
                    if (field.fieldType == TType.MAP) {
                        userMap = TMap<Numberz, Int64>.read(protocol)
                    } else {
                        TProtocolUtil.skip(protocol, field.fieldType)
                    }
                case 2 =>
                    if (field.fieldType == TType.LIST) {
                        xtructs = TList<Xtruct>.read(protocol)
                    } else {
                        TProtocolUtil.skip(protocol, field.fieldType)
                    }
                case _ => TProtocolUtil.skip(protocol, field.fieldType)
            }
            protocol.readFieldEnd()
        }
        protocol.readStructEnd()

        Insanity(
            userMap.getOrDefault({=> throw TProtocolException("Required field 'userMap' is missing")}),
            xtructs.getOrDefault({=> throw TProtocolException("Required field 'xtructs' is missing")})
        )
    }

    /**
     * @brief Writes this Insanity instance to the protocol
     * @param protocol The protocol to write to
     */
    public func write(protocol: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        protocol.writeStructBegin("Insanity")
        protocol.writeFieldBegin(TField("userMap", TType.MAP, 1))
        userMap.write(protocol)
        protocol.writeFieldEnd()
        protocol.writeFieldBegin(TField("xtructs", TType.LIST, 2))
        xtructs.write(protocol)
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()
    }
}

public class TestUnionWithDefaultMethods <: TUnion<TestUnionWithDefaultMethods> {
    public init(structName: String) {
        super(structName)
    }

    protected func getFieldMap(): HashMap<Int16, TField> {
        return HashMap<Int16, TField>()
    }

    // cjlint-ignore -start !G.ITF.04
    protected func writeAny(_ /* protocol */ : TProtocol, _ /* value */ : Any): Unit {
    }
    // cjlint-ignore -end !G.ITF.04

    public func hashCode(): Int64 {
        return 0
    }

    public func compare(_ /* other */ : TestUnionWithDefaultMethods): Ordering {
        return Ordering.EQ
    }
}

// Test implementation of TUnion for testing purposes
public class SomeUnion <: TUnion<SomeUnion> {
    private let fieldMap: HashMap<Int16, TField>
    public init(structName: String) {
        super(structName)
        fieldMap = createFieldMap()
    }

    protected func getFieldMap(): HashMap<Int16, TField> {
        fieldMap
    }

    /**
     * @throws TException if the current field is not map_thing
     */
    public func getMapThing(): TMap<Numberz, Int64> {
        if (currentField.id == 1) {
            if (let Some(v) <- (value as TMap<Numberz, Int64>)) {
                return v
            }
        }
        throw TException("can not get map_thing field currently holding ${currentField.name}")
    }

    public func setMapThing(map_thing: TMap<Numberz, Int64>): Unit {
        value = map_thing
        currentField = fieldMap[1]
    }

    /**
     * @throws TException if the current field is not string_thing
     */
    public func getStringThing(): String {
        if (currentField.id == 2) {
            if (let Some(v) <- (value as String)) {
                return v
            }
        }
        throw TException("can not get string_thing field currently holding ${currentField.name}")
    }

    public func setStringThing(string_thing: String): Unit {
        value = string_thing
        currentField = fieldMap[2]
    }

    /**
     * @throws TException if the current field is not i32_thing
     */
    public func getI32Thing(): Int32 {
        if (currentField.id == 3) {
            if (let Some(v) <- (value as Int32)) {
                return v
            }
        }
        throw TException("can not get i32_thing field currently holding ${currentField.name}")
    }

    public func setI32Thing(i32_thing: Int32): Unit {
        value = i32_thing
        currentField = fieldMap[3]
    }

    /**
     * @throws TException if the current field is not xtruct_thing
     */
    public func getXtructThing(): Xtruct {
        if (currentField.id == 4) {
            if (let Some(v) <- (value as Xtruct)) {
                return v
            }
        }
        throw TException("can not get xtruct_thing field currently holding ${currentField.name}")
    }

    public func setXtructThing(xtruct_thing: Xtruct): Unit {
        value = xtruct_thing
        currentField = fieldMap[4]
    }

    /**
     * @throws TException if the current field is not insanity_thing
     */
    public func getInsanityThing(): Insanity {
        if (currentField.id == 5) {
            if (let Some(v) <- (value as Insanity)) {
                return v
            }
        }
        throw TException("can not get insanity_thing field currently holding ${currentField.name}")
    }

    public func setInsanityThing(insanity_thing: Insanity): Unit {
        value = insanity_thing
        currentField = fieldMap[5]
    }

    private static func createFieldMap(): HashMap<Int16, TField> {
        let fieldMap = HashMap<Int16, TField>()
        fieldMap.add(1, TField("map_thing", TType.MAP, 1))
        fieldMap.add(2, TField("string_thing", TType.STRING, 2))
        fieldMap.add(3, TField("i32_thing", TType.I32, 3))
        fieldMap.add(4, TField("xtruct_thing", TType.STRUCT, 4))
        fieldMap.add(5, TField("insanity_thing", TType.STRUCT, 5))
        fieldMap
    }

    /**
     * @throws TException if the value is not a supported type
     */
    protected func writeAny(protocol: TProtocol, value: Any): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        match {
            case value is TMap<Numberz, Int64> => (value as TMap<Numberz, Int64>)?.write(protocol)
            case value is String => (value as String)?.write(protocol)
            case value is Int32 => (value as Int32)?.write(protocol)
            case value is TStruct<Xtruct> => (value as TStruct<Xtruct>)?.write(protocol)
            case value is TStruct<Insanity> => (value as TStruct<Insanity>)?.write(protocol)
            case _ => throw TException("Unsupported value type: ${currentField}")
        }
    }

    /**
     * @throws TProtocolException if more than one field is present
     */
    public static func read(protocol: TProtocol): SomeUnion { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        var map_thing: ?TMap<Numberz, Int64> = None
        var string_thing: ?String = None
        var i32_thing: ?Int32 = None
        var xtruct_thing: ?Xtruct = None
        var insanity_thing: ?Insanity = None
        let structName = protocol.readStructBegin()
        while (true) {
            let field = protocol.readFieldBegin()
            match (field.id) {
                case 1 where field.fieldType == TType.MAP => map_thing = TMap<Numberz, Int64>.read(protocol)
                case 2 where field.fieldType == TType.STRING => string_thing = protocol.readString()
                case 3 where field.fieldType == TType.I32 => i32_thing = protocol.readInt32()
                case 4 where field.fieldType == TType.STRUCT => xtruct_thing = Xtruct.read(protocol)
                case 5 where field.fieldType == TType.STRUCT => insanity_thing = Insanity.read(protocol)
                case _ where field.fieldType == TType.STOP => break
                case _ => TProtocolUtil.skip(protocol, field.fieldType)
            }
            protocol.readFieldEnd()
        }
        protocol.readStructEnd()

        // Validate only one field is present
        var presentCount = 0
        var result = SomeUnion(structName)
        if (let Some(map_thing) <- map_thing) {
            result.setMapThing(map_thing)
            presentCount++
        }
        if (let Some(string_thing) <- string_thing) {
            result.setStringThing(string_thing)
            presentCount++
        }
        if (let Some(i32_thing) <- i32_thing) {
            result.setI32Thing(i32_thing)
            presentCount++
        }
        if (let Some(xtruct_thing) <- xtruct_thing) {
            result.setXtructThing(xtruct_thing)
            presentCount++
        }
        if (let Some(insanity_thing) <- insanity_thing) {
            result.setInsanityThing(insanity_thing)
            presentCount++
        }
        if (presentCount != 1) {
            throw TProtocolException("Only one field can be present in the union")
        }
        result
    }

    public operator func ==(other: SomeUnion): Bool {
        if (refEq(this, other)) {
            return true
        }
        // Different active fields -> not equal; avoid accessing wrong accessors
        if (currentField.id != other.currentField.id) {
            return false
        }
        match {
            case currentField.id == 1 => getMapThing() == other.getMapThing()
            case currentField.id == 2 => getStringThing() == other.getStringThing()
            case currentField.id == 3 => getI32Thing() == other.getI32Thing()
            case currentField.id == 4 => getXtructThing() == other.getXtructThing()
            case currentField.id == 5 => getInsanityThing() == other.getInsanityThing()
            case _ => false
        }
    }

    public func hashCode(): Int64 {
        match {
            case currentField.id == 1 => getMapThing().hashCode()
            case currentField.id == 2 => getStringThing().hashCode()
            case currentField.id == 3 => getI32Thing().hashCode()
            case currentField.id == 4 => getXtructThing().hashCode()
            case currentField.id == 5 => getInsanityThing().hashCode()
            case _ => 0
        }
    }

    public func compare(other: SomeUnion): Ordering {
        if (refEq(this, other)) {
            return Ordering.EQ
        }
        if (let Some(otherUnion) <- (other as SomeUnion)) {
            let compareResult = currentField.id.compare(otherUnion.currentField.id)
            if (compareResult != Ordering.EQ) {
                return compareResult
            }
            return match {
                case currentField.id == 1 => getMapThing().compare(otherUnion.getMapThing())
                case currentField.id == 2 => getStringThing().compare(otherUnion.getStringThing())
                case currentField.id == 3 => getI32Thing().compare(otherUnion.getI32Thing())
                case currentField.id == 4 => getXtructThing().compare(otherUnion.getXtructThing())
                case currentField.id == 5 => getInsanityThing().compare(otherUnion.getInsanityThing())
                case _ => Ordering.EQ
            }
        }
        Ordering.LT
    }
}

@Test
class TUnionTest {
    private let protocol: TBinaryProtocol

    public init() {
        protocol = TBinaryProtocol(TMemoryBufferTransport())
    }

    @TestCase
    public func testDefaultRead(): Unit {
        let testProto = mock<TProtocol>(StubMode.ReturnsDefaults)

        let e = @ExpectThrows[TException]({ TestUnionWithDefaultMethods.read(testProto) })
        @Assert(e.getOrThrow().message.contains("Not implemented. Use read from subclass instead."))
    }

    @TestCase
    public func testGetStructName(): Unit {
        let testUnionWithDefaultMethods = TestUnionWithDefaultMethods("TestUnionName")
        @Assert("TestUnionName", testUnionWithDefaultMethods.getStructName())
    }

    @TestCase
    public func testCurrentField(): Unit {
        let testUnionWithDefaultMethods = TestUnionWithDefaultMethods("TestUnionName")
        let currentField = testUnionWithDefaultMethods.getCurrentField()
        @Assert(String.empty, currentField.name)
        @Assert(TType.STRING, currentField.fieldType)
        @Assert(0, currentField.id)
    }

    @TestCase
    public func testThriftType(): Unit {
        @Assert(TType.STRUCT, TestUnionWithDefaultMethods.thriftType())
    }

    @TestCase
    public func testDefaultConstructor(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setStringThing(String.empty)
        @Assert("SomeUnion", union.structName)
        @Assert(String.empty, union.getStringThing())
        @Assert(TType.STRING, union.currentField.fieldType)
        @Assert(2, union.currentField.id)
    }

    @TestCase
    public func testParameterizedConstructor(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setStringThing("testValue")
        @Assert("testValue", union.getStringThing())
        @Assert(TType.STRING, union.currentField.fieldType)
        @Assert(2, union.currentField.id)
    }

    @TestCase
    public func testParameterizedConstructorWithIntValue(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setI32Thing(42i32)
        @Assert(42i32, union.getI32Thing())
    }

    @TestCase
    public func testEqualitySameInstance(): Unit {
        let union = SomeUnion("SomeUnion")
        @Assert(union == union)
    }

    @TestCase
    public func testEqualitySameValues(): Unit {
        let union1 = SomeUnion("SomeUnion")
        union1.setStringThing("test")
        let union2 = SomeUnion("SomeUnion")
        union2.setStringThing("test")
        @Assert(union1 == union2)
    }

    @TestCase
    public func testEqualityDifferentValues(): Unit {
        let union1 = SomeUnion("SomeUnion")
        union1.setStringThing("test")
        let union2 = SomeUnion("SomeUnion")
        union2.setStringThing("t")
        @Assert(union1 != union2)
    }

    @TestCase
    public func testEqualityDifferentFields(): Unit {
        let union1 = SomeUnion("SomeUnion")
        union1.setStringThing("test")
        let union2 = SomeUnion("SomeUnion")
        union2.setI32Thing(42i32)
        @Assert(union1 != union2)
    }

    @TestCase
    public func testHashCodeConsistency(): Unit {
        let union1 = SomeUnion("SomeUnion")
        union1.setStringThing("test")
        let union2 = SomeUnion("SomeUnion")
        union2.setStringThing("test")

        let hash1 = union1.hashCode()
        let hash2 = union2.hashCode()

        @Assert(hash1, hash2)
    }

    @TestCase
    public func testHashCodeDifferentValues(): Unit {
        let union1 = SomeUnion("SomeUnion")
        union1.setStringThing("test")
        let union2 = SomeUnion("SomeUnion")
        union2.setStringThing("t")

        let hash1 = union1.hashCode()
        let hash2 = union2.hashCode()

        @Assert(hash1 != hash2)
    }

    @TestCase
    public func testWriteStringValue(): Unit {
        let union = SomeUnion("StringUnion")
        union.setStringThing("hello")

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteIntValue(): Unit {
        let union = SomeUnion("IntUnion")
        union.setI32Thing(42i32)

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testCompareSameValues(): Unit {
        let union1 = SomeUnion("Test")
        let union2 = SomeUnion("Test")
        union1.setStringThing("test")
        union2.setStringThing("test")
        @Assert(Ordering.EQ, union1.compare(union2))
    }

    @TestCase
    public func testCompareDifferentValues(): Unit {
        let union1 = SomeUnion("Test")
        let union2 = SomeUnion("Test")
        union1.setStringThing("a")
        union2.setStringThing("b")

        @Assert(Ordering.LT, union1.compare(union2))
    }

    @TestCase
    public func testCompareDifferentFields(): Unit {
        let union1 = SomeUnion("Test")
        union1.setStringThing("a")
        let union2 = SomeUnion("Test")
        union2.setI32Thing(42i32)

        @Assert(Ordering.LT, union1.compare(union2))
    }

    @TestCase
    public func testGetFieldMap(): Unit {
        let union = SomeUnion("SomeUnion")
        let fieldMap = union.getFieldMap()

        @Assert(5, fieldMap.size)
        @Assert(true, fieldMap.contains(1))
        @Assert(true, fieldMap.contains(2))
        @Assert(true, fieldMap.contains(3))
        @Assert(true, fieldMap.contains(4))
        @Assert(true, fieldMap.contains(5))

        let mapField = fieldMap.get(1).getOrThrow()
        @Assert("map_thing", mapField.name)
        @Assert(TType.MAP, mapField.fieldType)
        @Assert(1, mapField.id)

        let stringField = fieldMap.get(2).getOrThrow()
        @Assert("string_thing", stringField.name)
        @Assert(TType.STRING, stringField.fieldType)
        @Assert(2, stringField.id)
    }

    @TestCase
    public func testSetAndGetStringThing(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setStringThing("hello world")

        @Assert("hello world", union.getStringThing())
        @Assert(2, union.currentField.id)
        @Assert("string_thing", union.currentField.name)
        @Assert(TType.STRING, union.currentField.fieldType)
    }

    @TestCase
    public func testSetAndGetI32Thing(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setI32Thing(42i32)

        @Assert(42i32, union.getI32Thing())
        @Assert(3, union.currentField.id)
        @Assert("i32_thing", union.currentField.name)
        @Assert(TType.I32, union.currentField.fieldType)
    }

    @TestCase
    public func testSetAndGetMapThing(): Unit {
        let union = SomeUnion("SomeUnion")
        let map = TMap<Numberz, Int64>()
        map.add(Numberz.ONE, 100i64)
        map.add(Numberz.TWO, 200i64)
        union.setMapThing(map)

        let retrievedMap = union.getMapThing()
        @Assert(2, retrievedMap.size)
        @Assert(100i64, retrievedMap.get(Numberz.ONE).getOrThrow())
        @Assert(200i64, retrievedMap.get(Numberz.TWO).getOrThrow())
        @Assert(1, union.currentField.id)
        @Assert("map_thing", union.currentField.name)
        @Assert(TType.MAP, union.currentField.fieldType)
    }

    @TestCase
    public func testSetAndGetXtructThing(): Unit {
        let union = SomeUnion("SomeUnion")
        let xtruct = Xtruct("test", 42i8, 123i32, 456i64)
        union.setXtructThing(xtruct)

        let retrievedXtruct = union.getXtructThing()
        @Assert("test", retrievedXtruct.getStringThing())
        @Assert(42i8, retrievedXtruct.getByteThing())
        @Assert(123i32, retrievedXtruct.getI32Thing())
        @Assert(456i64, retrievedXtruct.getI64Thing())
        @Assert(4, union.currentField.id)
        @Assert("xtruct_thing", union.currentField.name)
        @Assert(TType.STRUCT, union.currentField.fieldType)
    }

    @TestCase
    public func testSetAndGetInsanityThing(): Unit {
        let union = SomeUnion("SomeUnion")
        let map = TMap<Numberz, Int64>()
        map.add(Numberz.ONE, 100i64)
        let xtructs = TList<Xtruct>()
        xtructs.add(Xtruct("test", 42i8, 123i32, 456i64))
        let insanity = Insanity(map, xtructs)
        union.setInsanityThing(insanity)

        let retrievedInsanity = union.getInsanityThing()
        @Assert(1, retrievedInsanity.getUserMap().size)
        @Assert(1, retrievedInsanity.getXtructs().size)
        @Assert(5, union.currentField.id)
        @Assert("insanity_thing", union.currentField.name)
        @Assert(TType.STRUCT, union.currentField.fieldType)
    }

    @TestCase
    public func testGetWrongFieldThrowsException(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setStringThing("hello")

        let e = @ExpectThrows[TException]({ union.getMapThing() })
        @Assert(e.getOrThrow().message.contains("can not get map_thing field currently holding string_thing"))
    }

    @TestCase
    public func testEqualityWithSameFieldValues(): Unit {
        let union1 = SomeUnion("SomeUnion")
        let union2 = SomeUnion("SomeUnion")

        union1.setStringThing("hello")
        union2.setStringThing("hello")

        @Assert(union1 == union2)
    }

    @TestCase
    public func testEqualityWithDifferentFieldValues(): Unit {
        let union1 = SomeUnion("SomeUnion")
        let union2 = SomeUnion("SomeUnion")

        union1.setStringThing("hello")
        union2.setStringThing("world")

        @Assert(union1 != union2)
    }

    @TestCase
    public func testEqualityWithDifferentFieldTypes(): Unit {
        let union1 = SomeUnion("SomeUnion")
        let union2 = SomeUnion("SomeUnion")

        union1.setStringThing("hello")
        union2.setI32Thing(42i32)

        @Assert(union1 != union2)
    }

    @TestCase
    public func testCompareWithSameFieldValues(): Unit {
        let union1 = SomeUnion("SomeUnion")
        let union2 = SomeUnion("SomeUnion")

        union1.setStringThing("hello")
        union2.setStringThing("hello")

        @Assert(Ordering.EQ, union1.compare(union2))
    }

    @TestCase
    public func testCompareWithDifferentFieldValues(): Unit {
        let union1 = SomeUnion("SomeUnion")
        let union2 = SomeUnion("SomeUnion")

        union1.setStringThing("a")
        union2.setStringThing("b")

        @Assert(Ordering.LT, union1.compare(union2))
    }

    @TestCase
    public func testCompareWithDifferentFieldTypes(): Unit {
        let union1 = SomeUnion("SomeUnion")
        let union2 = SomeUnion("SomeUnion")

        union1.setStringThing("hello") // field id 2
        union2.setI32Thing(42i32) // field id 3

        @Assert(Ordering.LT, union1.compare(union2)) // field id 2 < field id 3
    }

    @TestCase
    public func testWriteStringThing(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setStringThing("hello world")

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteI32Thing(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setI32Thing(42i32)

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteMapThing(): Unit {
        let union = SomeUnion("SomeUnion")
        let map = TMap<Numberz, Int64>()
        map.add(Numberz.ONE, 100i64)
        union.setMapThing(map)

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteXtructThing(): Unit {
        let union = SomeUnion("SomeUnion")
        let xtruct = Xtruct("test", 42i8, 123i32, 456i64)
        union.setXtructThing(xtruct)

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteInsanityThing(): Unit {
        let union = SomeUnion("SomeUnion")
        let map = TMap<Numberz, Int64>()
        map.add(Numberz.ONE, 100i64)
        let xtructs = TList<Xtruct>()
        xtructs.add(Xtruct("test", 42i8, 123i32, 456i64))
        let insanity = Insanity(map, xtructs)
        union.setInsanityThing(insanity)

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithEmptyString(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setStringThing("")

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithZeroInt(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setI32Thing(0i32)

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithNegativeInt(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setI32Thing(-42i32)

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithLargeString(): Unit {
        let largeString = "a" * 1000
        let union = SomeUnion("SomeUnion")
        union.setStringThing(largeString)

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithMaxInt32(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setI32Thing(2147483647i32)

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteWithMinInt32(): Unit {
        let union = SomeUnion("SomeUnion")
        union.setI32Thing(-2147483648i32)

        // This should not throw an exception
        union.write(protocol)
    }

    @TestCase
    public func testWriteAndReadStringThing(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        originalUnion.setStringThing("hello world")

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert("hello world", readUnion.getStringThing())
        @Assert(2, readUnion.currentField.id)
        @Assert("string_thing", readUnion.currentField.name)
        @Assert(TType.STRING, readUnion.currentField.fieldType)
    }

    @TestCase
    public func testWriteAndReadI32Thing(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        originalUnion.setI32Thing(42i32)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(42i32, readUnion.getI32Thing())
        @Assert(3, readUnion.currentField.id)
        @Assert(TType.I32, readUnion.currentField.fieldType)
    }

    @TestCase
    public func testWriteAndReadMapThing(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        let map = TMap<Numberz, Int64>()
        map.add(Numberz.ONE, 100i64)
        map.add(Numberz.TWO, 200i64)
        map.add(Numberz.THREE, 300i64)
        originalUnion.setMapThing(map)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(1, readUnion.currentField.id)
        @Assert("map_thing", readUnion.currentField.name)
        @Assert(TType.MAP, readUnion.currentField.fieldType)

        let readMap = readUnion.getMapThing()
        @Assert(3, readMap.size)
        @Assert(100i64, readMap.get(Numberz.ONE).getOrThrow())
        @Assert(200i64, readMap.get(Numberz.TWO).getOrThrow())
        @Assert(300i64, readMap.get(Numberz.THREE).getOrThrow())
    }

    @TestCase
    public func testWriteAndReadXtructThing(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        let xtruct = Xtruct("test string", 42i8, 123i32, 456i64)
        originalUnion.setXtructThing(xtruct)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(4, readUnion.currentField.id)
        @Assert("xtruct_thing", readUnion.currentField.name)
        @Assert(TType.STRUCT, readUnion.currentField.fieldType)

        let readXtruct = readUnion.getXtructThing()
        @Assert("test string", readXtruct.getStringThing())
        @Assert(42i8, readXtruct.getByteThing())
        @Assert(123i32, readXtruct.getI32Thing())
        @Assert(456i64, readXtruct.getI64Thing())
    }

    @TestCase
    public func testWriteAndReadInsanityThing(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        let map = TMap<Numberz, Int64>()
        map.add(Numberz.ONE, 100i64)
        map.add(Numberz.FIVE, 500i64)
        let xtructs = TList<Xtruct>()
        xtructs.add(Xtruct("first", 1i8, 10i32, 100i64))
        xtructs.add(Xtruct("second", 2i8, 20i32, 200i64))
        let insanity = Insanity(map, xtructs)
        originalUnion.setInsanityThing(insanity)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(5, readUnion.currentField.id)
        @Assert("insanity_thing", readUnion.currentField.name)
        @Assert(TType.STRUCT, readUnion.currentField.fieldType)

        let readInsanity = readUnion.getInsanityThing()
        @Assert(2, readInsanity.getUserMap().size)
        @Assert(2, readInsanity.getXtructs().size)
        @Assert(100i64, readInsanity.getUserMap().get(Numberz.ONE).getOrThrow())
        @Assert(500i64, readInsanity.getUserMap().get(Numberz.FIVE).getOrThrow())
    }

    @TestCase
    public func testWriteAndReadEmptyString(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        originalUnion.setStringThing("")

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert("", readUnion.getStringThing())
        @Assert(2, readUnion.currentField.id)
        @Assert("string_thing", readUnion.currentField.name)
        @Assert(TType.STRING, readUnion.currentField.fieldType)
    }

    @TestCase
    public func testWriteAndReadZeroInt(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        originalUnion.setI32Thing(0i32)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(0i32, readUnion.getI32Thing())
        @Assert(3, readUnion.currentField.id)
        @Assert(TType.I32, readUnion.currentField.fieldType)
    }

    @TestCase
    public func testWriteAndReadNegativeInt(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        originalUnion.setI32Thing(-42i32)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(-42i32, readUnion.getI32Thing())
        @Assert(3, readUnion.currentField.id)
        @Assert(TType.I32, readUnion.currentField.fieldType)
    }

    @TestCase
    public func testWriteAndReadMaxInt32(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        originalUnion.setI32Thing(2147483647i32)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(2147483647i32, readUnion.getI32Thing())
        @Assert(3, readUnion.currentField.id)
        @Assert(TType.I32, readUnion.currentField.fieldType)
    }

    @TestCase
    public func testWriteAndReadMinInt32(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        originalUnion.setI32Thing(-2147483648i32)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(-2147483648i32, readUnion.getI32Thing())
        @Assert(3, readUnion.currentField.id)
        @Assert(TType.I32, readUnion.currentField.fieldType)
    }

    @TestCase
    public func testWriteAndReadLargeString(): Unit {
        let transport = TByteArrayTransport()

        let largeString = "a" * 1000
        let originalUnion = SomeUnion("TestUnion")
        originalUnion.setStringThing(largeString)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(largeString, readUnion.getStringThing())
        @Assert(2, readUnion.currentField.id)
        @Assert("string_thing", readUnion.currentField.name)
        @Assert(TType.STRING, readUnion.currentField.fieldType)
    }

    @TestCase
    public func testWriteAndReadEmptyMap(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        let map = TMap<Numberz, Int64>()
        originalUnion.setMapThing(map)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(1, readUnion.currentField.id)
        @Assert("map_thing", readUnion.currentField.name)
        @Assert(TType.MAP, readUnion.currentField.fieldType)

        let readMap = readUnion.getMapThing()
        @Assert(0, readMap.size)
    }

    @TestCase
    public func testWriteAndReadEmptyXtruct(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        let xtruct = Xtruct()
        originalUnion.setXtructThing(xtruct)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(4, readUnion.currentField.id)
        @Assert("xtruct_thing", readUnion.currentField.name)
        @Assert(TType.STRUCT, readUnion.currentField.fieldType)

        let readXtruct = readUnion.getXtructThing()
        @Assert("", readXtruct.getStringThing())
        @Assert(0i8, readXtruct.getByteThing())
        @Assert(0i32, readXtruct.getI32Thing())
        @Assert(0i64, readXtruct.getI64Thing())
    }

    @TestCase
    public func testWriteAndReadEmptyInsanity(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        let map = TMap<Numberz, Int64>()
        let xtructs = TList<Xtruct>()
        let insanity = Insanity(map, xtructs)
        originalUnion.setInsanityThing(insanity)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(5, readUnion.currentField.id)
        @Assert("insanity_thing", readUnion.currentField.name)
        @Assert(TType.STRUCT, readUnion.currentField.fieldType)

        let readInsanity = readUnion.getInsanityThing()
        @Assert(0, readInsanity.getUserMap().size)
        @Assert(0, readInsanity.getXtructs().size)
    }

    @TestCase
    public func testWriteAndReadRoundTripEquality(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        originalUnion.setStringThing("round trip test")

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        // Test equality
        @Assert(originalUnion == readUnion)
        @Assert(Ordering.EQ, originalUnion.compare(readUnion))
        @Assert(originalUnion.hashCode(), readUnion.hashCode())
    }

    @TestCase
    public func testUnionOnlyKeepsLastSetField(): Unit {
        let union = SomeUnion("TestUnion")

        // Set string field first
        union.setStringThing("first value")
        @Assert("first value", union.getStringThing())
        @Assert(2, union.currentField.id)
        @Assert("string_thing", union.currentField.name)

        // Set int field - should replace string field
        union.setI32Thing(42i32)
        @Assert(42i32, union.getI32Thing())
        @Assert(3, union.currentField.id)
        @Assert("i32_thing", union.currentField.name)

        // Try to get string field - should throw exception
        @ExpectThrows[TException]({ union.getStringThing() })

        // Set map field - should replace int field
        let map = TMap<Numberz, Int64>()
        map.add(Numberz.ONE, 100i64)
        union.setMapThing(map)
        @Assert(1, union.currentField.id)
        @Assert("map_thing", union.currentField.name)

        // Try to get int field - should throw exception
        @ExpectThrows[TException]({ union.getI32Thing() })
    }

    @TestCase
    public func testWriteAndReadMultipleFieldsSequentially(): Unit {
        let transport = TByteArrayTransport()

        // Test string field
        let stringUnion = SomeUnion("TestUnion")
        stringUnion.setStringThing("test string")

        let proto = TBinaryProtocol(transport)
        stringUnion.write(proto)

        let readStringUnion = SomeUnion.read(proto)
        @Assert("test string", readStringUnion.getStringThing())

        // Reset transport for next test
        let transport2 = TByteArrayTransport()
        let protocol2 = TBinaryProtocol(transport2)

        // Test int field
        let intUnion = SomeUnion("TestUnion")
        intUnion.setI32Thing(123i32)
        intUnion.write(protocol2)

        let readIntUnion = SomeUnion.read(protocol2)
        @Assert(123i32, readIntUnion.getI32Thing())
    }

    @TestCase
    public func testWriteAndReadComplexNestedStructures(): Unit {
        let transport = TByteArrayTransport()

        let originalUnion = SomeUnion("TestUnion")
        let map = TMap<Numberz, Int64>()
        map.add(Numberz.ONE, 1i64)
        map.add(Numberz.TWO, 2i64)
        map.add(Numberz.THREE, 3i64)
        map.add(Numberz.FIVE, 5i64)
        map.add(Numberz.SIX, 6i64)
        map.add(Numberz.EIGHT, 8i64)

        let xtructs = TList<Xtruct>()
        xtructs.add(Xtruct("first", 1i8, 10i32, 100i64))
        xtructs.add(Xtruct("second", 2i8, 20i32, 200i64))
        xtructs.add(Xtruct("third", 3i8, 30i32, 300i64))

        let insanity = Insanity(map, xtructs)
        originalUnion.setInsanityThing(insanity)

        let proto = TBinaryProtocol(transport)
        // Write to protocol
        originalUnion.write(proto)

        // Read from protocol
        let readUnion = SomeUnion.read(proto)

        @Assert(String.empty, readUnion.structName)
        @Assert(5, readUnion.currentField.id)
        @Assert("insanity_thing", readUnion.currentField.name)
        @Assert(TType.STRUCT, readUnion.currentField.fieldType)

        let readInsanity = readUnion.getInsanityThing()
        @Assert(6, readInsanity.getUserMap().size)
        @Assert(3, readInsanity.getXtructs().size)

        // Verify map contents
        @Assert(1i64, readInsanity.getUserMap().get(Numberz.ONE).getOrThrow())
        @Assert(2i64, readInsanity.getUserMap().get(Numberz.TWO).getOrThrow())
        @Assert(3i64, readInsanity.getUserMap().get(Numberz.THREE).getOrThrow())
        @Assert(5i64, readInsanity.getUserMap().get(Numberz.FIVE).getOrThrow())
        @Assert(6i64, readInsanity.getUserMap().get(Numberz.SIX).getOrThrow())
        @Assert(8i64, readInsanity.getUserMap().get(Numberz.EIGHT).getOrThrow())

        // Verify xtructs contents
        let readXtructs = readInsanity.getXtructs()
        @Assert(3, readXtructs.size)
    }

    @TestCase
    public func testUnionFieldReplacementWithProtocol(): Unit {
        let transport = TByteArrayTransport()

        let union = SomeUnion("TestUnion")

        // Set string field and write/read
        union.setStringThing("initial string")

        let proto = TBinaryProtocol(transport)
        union.write(proto)
        let readUnion1 = SomeUnion.read(proto)
        @Assert("initial string", readUnion1.getStringThing())
        @Assert(2, readUnion1.currentField.id)

        // Reset transport
        let transport2 = TByteArrayTransport()
        let protocol2 = TBinaryProtocol(transport2)

        // Set int field and write/read
        union.setI32Thing(42i32)
        union.write(protocol2)
        let readUnion2 = SomeUnion.read(protocol2)
        @Assert(42i32, readUnion2.getI32Thing())
        @Assert(3, readUnion2.currentField.id)

        // Verify that string field is no longer accessible
        @ExpectThrows[TException]({ readUnion2.getStringThing() })
    }

    @TestCase
    public func testUnionFieldReplacementSequence(): Unit {
        let union = SomeUnion("TestUnion")

        // Test sequence: string -> int -> map -> struct -> complex struct
        union.setStringThing("step 1")
        @Assert("step 1", union.getStringThing())
        @Assert(2, union.currentField.id)

        union.setI32Thing(123i32)
        @Assert(123i32, union.getI32Thing())
        @Assert(3, union.currentField.id)
        @ExpectThrows[TException]({ union.getStringThing() })

        let map = TMap<Numberz, Int64>()
        map.add(Numberz.ONE, 1i64)
        union.setMapThing(map)
        @Assert(1, union.currentField.id)
        @Assert("map_thing", union.currentField.name)
        @ExpectThrows[TException]({ union.getI32Thing() })

        let xtruct = Xtruct("test", 42i8, 123i32, 456i64)
        union.setXtructThing(xtruct)
        @Assert(4, union.currentField.id)
        @Assert("xtruct_thing", union.currentField.name)
        @ExpectThrows[TException]({ union.getMapThing() })

        let insanity = Insanity(TMap<Numberz, Int64>(), TList<Xtruct>())
        union.setInsanityThing(insanity)
        @Assert(5, union.currentField.id)
        @Assert("insanity_thing", union.currentField.name)
        @ExpectThrows[TException]({ union.getXtructThing() })
    }

    @TestCase
    public func testUnionEqualityAfterFieldReplacement(): Unit {
        let union1 = SomeUnion("TestUnion")
        let union2 = SomeUnion("TestUnion")

        // Set same field in both unions
        union1.setStringThing("test")
        union2.setStringThing("test")
        @Assert(union1 == union2)

        // Replace field in union1 with different value
        union1.setStringThing("different")
        @Assert(union1 != union2)

        // Replace field in union2 with same value as union1
        union2.setStringThing("different")
        @Assert(union1 == union2)

        // Replace field in union1 with different field type
        union1.setI32Thing(42i32)
        @Assert(union1 != union2)

        // Replace field in union2 with same field type and value
        union2.setI32Thing(42i32)
        @Assert(union1 == union2)
    }

    @TestCase
    public func testUnionHashCodeAfterFieldReplacement(): Unit {
        let union1 = SomeUnion("TestUnion")
        let union2 = SomeUnion("TestUnion")

        // Set same field in both unions
        union1.setStringThing("test")
        union2.setStringThing("test")
        @Assert(union1.hashCode(), union2.hashCode())

        // Replace field in union1 with different value
        union1.setStringThing("different")
        @Assert(union1.hashCode() != union2.hashCode())

        // Replace field in union2 with same value as union1
        union2.setStringThing("different")
        @Assert(union1.hashCode(), union2.hashCode())

        // Replace field in union1 with different field type
        union1.setI32Thing(42i32)
        @Assert(union1.hashCode() != union2.hashCode())

        // Replace field in union2 with same field type and value
        union2.setI32Thing(42i32)
        @Assert(union1.hashCode(), union2.hashCode())
    }
}
