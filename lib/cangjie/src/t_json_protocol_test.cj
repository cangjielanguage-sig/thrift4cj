package thrift4cj

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Matchers
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.On
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Fail

@Test
class TJSONProtocolTest {
    private var transport: TByteArrayTransport
    private var protocol: TJSONProtocol

    init() {
        transport = TByteArrayTransport()
        protocol = TJSONProtocol(transport)
    }

    private func resetWithString(json: String): Unit {
        transport.setBuffer(json.toData())
        // create a fresh protocol so lookahead reader state is reset
        protocol = TJSONProtocol(transport)
    }

    @TestCase
    func testWriteAndReadPrimitives(): Unit {
        transport.clear()
        protocol.writeBool(true)
        @Assert(protocol.readBool(), true)

        protocol.writeBool(false)
        @Assert(protocol.readBool(), false)

        protocol.writeByte(42u8)
        @Assert(protocol.readByte(), 42u8)

        protocol.writeInt16(12345i16)
        @Assert(protocol.readInt16(), 12345i16)

        protocol.writeInt32(123456789i32)
        @Assert(protocol.readInt32(), 123456789i32)

        protocol.writeInt64(1234567890123456789i64)
        @Assert(protocol.readInt64(), 1234567890123456789i64)

        protocol.writeFloat64(3.14159)
        @Assert(protocol.readFloat64(), 3.14159)

        protocol.writeString("Hello, JSON Thrift!")
        @Assert(protocol.readString(), "Hello, JSON Thrift!")
    }

    @TestCase
    func testStringEscapesRoundtrip(): Unit {
        transport.clear()
        // Build a string with special characters: \" \\ / \b \f \n \r \t and control 0x01
        var bytes: Data = Data()
        bytes = bytes.concat([65u8])
        bytes = bytes.concat([0x22u8]) // '"'
        bytes = bytes.concat([0x5Cu8]) // '\\'
        bytes = bytes.concat([0x2Fu8]) // '/'
        bytes = bytes.concat([0x08u8]) // \b
        bytes = bytes.concat([0x0Cu8]) // \f
        bytes = bytes.concat([0x0Au8]) // \n
        bytes = bytes.concat([0x0Du8]) // \r
        bytes = bytes.concat([0x09u8]) // \t
        bytes = bytes.concat([0x01u8]) // control
        bytes = bytes.concat([66u8])
        let original = String.fromUtf8(bytes)

        protocol.writeString(original)
        let decoded = protocol.readString()
        @Assert(decoded, original)
    }

    @TestCase
    func testUnicodeRoundtrip(): Unit {
        transport.clear()
        // "é" (U+00E9) and 😀 (U+1F600)
        let eAcute = String.fromUtf8([0xC3u8, 0xA9u8])
        let smile = String.fromUtf8([0xF0u8, 0x9Fu8, 0x98u8, 0x80u8])
        let original = eAcute + smile
        protocol.writeString(original)
        @Assert(protocol.readString(), original)
    }

    @TestCase
    func testBinaryBase64Roundtrip(): Unit {
        transport.clear()
        let data: Data = Data(0u8, 1u8, 2u8, 3u8, 254u8, 255u8)
        protocol.writeBinary(data)
        let got = protocol.readBinary()
        @Assert(got.size, data.size)
        @Assert(got, data)
    }

    @TestCase
    func testInvalidBase64(): Unit {
        // Method should not throw an error. THere is no checks when read base64
        resetWithString(##""$#$#""##)
        let data = protocol.readBinary()
        @Assert(data.size, 3)
    }

    @TestCase
    func testReadMessageBeginEnd(): Unit {
        transport.clear()
        protocol.writeMessageBegin("method", TMessageType.CALL, 7i32)
        protocol.writeMessageEnd()

        let (name, mtype, seq) = protocol.readMessageBegin()
        @Assert(name, "method")
        @Assert(mtype, TMessageType.CALL)
        @Assert(seq, 7i32)
        protocol.readMessageEnd()
    }

    @TestCase
    func testStructFieldsRoundtrip(): Unit {
        transport.clear()
        protocol.writeMessageBegin("svc", TMessageType.CALL, 1i32)
        protocol.writeStructBegin("S")

        let f1 = TField("f1", TType.STRING, 1i16)
        protocol.writeFieldBegin(f1)
        protocol.writeString("value1")
        protocol.writeFieldEnd()

        let f2 = TField("f2", TType.I32, 2i16)
        protocol.writeFieldBegin(f2)
        protocol.writeInt32(42i32)
        protocol.writeFieldEnd()

        let f3 = TField("f3", TType.BOOL, 3i16)
        protocol.writeFieldBegin(f3)
        protocol.writeBool(true)
        protocol.writeFieldEnd()

        protocol.writeStructEnd()
        protocol.writeMessageEnd()

        let (_, _, _) = protocol.readMessageBegin()
        @Assert(protocol.readStructBegin(), String.empty)

        let rf1 = protocol.readFieldBegin()
        @Assert(rf1.fieldType, TType.STRING)
        @Assert(rf1.id, 1i16)
        @Assert(protocol.readString(), "value1")
        protocol.readFieldEnd()

        let rf2 = protocol.readFieldBegin()
        @Assert(rf2.fieldType, TType.I32)
        @Assert(rf2.id, 2i16)
        @Assert(protocol.readInt32(), 42i32)
        protocol.readFieldEnd()

        let rf3 = protocol.readFieldBegin()
        @Assert(rf3.fieldType, TType.BOOL)
        @Assert(rf3.id, 3i16)
        @Assert(protocol.readBool(), true)
        protocol.readFieldEnd()

        let stop = protocol.readFieldBegin()
        @Assert(stop.fieldType, TType.STOP)
        protocol.readStructEnd()
        protocol.readMessageEnd()
    }

    @TestCase
    func testListSetMapRoundtrip(): Unit {
        transport.clear()

        // Map {1:"one", 2:"two"}
        protocol.writeMapBegin(TType.I32, TType.STRING, 2i32)
        protocol.writeInt32(1i32);
        protocol.writeString("one")
        protocol.writeInt32(2i32);
        protocol.writeString("two")
        protocol.writeMapEnd()

        // List [10,20,30]
        protocol.writeListBegin(TType.I32, 3i32)
        protocol.writeInt32(10i32)
        protocol.writeInt32(20i32)
        protocol.writeInt32(30i32)
        protocol.writeListEnd()

        // Set {7,8}
        protocol.writeSetBegin(TType.I32, 2i32)
        protocol.writeInt32(7i32)
        protocol.writeInt32(8i32)
        protocol.writeSetEnd()

        // Read Map
        let (kt, vt, mcount) = protocol.readMapBegin()
        @Assert(kt, TType.I32)
        @Assert(vt, TType.STRING)
        @Assert(mcount, 2i32)
        @Assert(protocol.readInt32(), 1i32)
        @Assert(protocol.readString(), "one")
        @Assert(protocol.readInt32(), 2i32)
        @Assert(protocol.readString(), "two")
        protocol.readMapEnd()

        // Read List
        let (lt, lcount) = protocol.readListBegin()
        @Assert(lt, TType.I32)
        @Assert(lcount, 3i32)
        @Assert(protocol.readInt32(), 10i32)
        @Assert(protocol.readInt32(), 20i32)
        @Assert(protocol.readInt32(), 30i32)
        protocol.readListEnd()

        // Read Set
        let (st, scount) = protocol.readSetBegin()
        @Assert(st, TType.I32)
        @Assert(scount, 2i32)
        @Assert(protocol.readInt32(), 7i32)
        @Assert(protocol.readInt32(), 8i32)
        protocol.readSetEnd()
    }

    @TestCase
    func testQuotedAndUnquotedNumbers(): Unit {
        resetWithString(##""12345""##)
        @Assert(protocol.readInt32(), 12345i32)
        resetWithString("-6789")
        @Assert(protocol.readInt32(), -6789i32)
        resetWithString(##""3.14""##)
        @Assert(protocol.readFloat64(), 3.14)
        resetWithString("2.5e2")
        @Assert(protocol.readFloat64(), 250.0)
    }

    @TestCase
    func testInvalidMessageType(): Unit {
        // [1, "x", 9, 7]
        resetWithString(##"[1,"x",9,7]"##)
        let ex = @ExpectThrows[TProtocolException]({ protocol.readMessageBegin() })
        @Assert(ex.getOrThrow().message.contains("Invalid message type"))
    }

    @TestCase
    func testInvalidTypeNameInField(): Unit {
        // {"1": {"zzz": 0}}
        resetWithString(##"{"1":{"zzz":0}}"##)
        @Assert(protocol.readStructBegin(), String.empty)
        let ex = @ExpectThrows[TProtocolException]({ protocol.readFieldBegin() })
        @Assert(ex.getOrThrow().message.contains("Unrecognized type name"))
    }

    @TestCase
    func testUnexpectedSyntaxChar(): Unit {
        resetWithString("{")
        let ex = @ExpectThrows[TProtocolException]({ protocol.readMessageBegin() })
        @Assert(ex.getOrThrow().message.contains("Unexpected character"))
    }

    @TestCase
    func testUnicodeEscapesAndSurrogates(): Unit {
        // "\u00E9" => é
        resetWithString(##""\u00E9""##)
        let eAcute = String.fromUtf8([0xC3u8, 0xA9u8])
        @Assert(protocol.readString(), eAcute)

        // Surrogate pair: \uD83D\uDE00 => 😀
        resetWithString(##""\uD83D\uDE00""##)
        let smile = String.fromUtf8([0xF0u8, 0x9Fu8, 0x98u8, 0x80u8])
        @Assert(protocol.readString(), smile)

        // Unexpected high surrogate
        resetWithString(##""\uD83D\uD83D""##)
        let ex1 = @ExpectThrows[TProtocolException]({ protocol.readString() })
        @Assert(ex1.getOrThrow().message.contains("Unexpected high surrogate"))

        // Unexpected low surrogate
        resetWithString(##""\uDE00""##)
        let ex2 = @ExpectThrows[TProtocolException]({ protocol.readString() })
        @Assert(ex2.getOrThrow().message.contains("Unexpected low surrogate"))

        // Expected low surrogate (missing second half)
        resetWithString(##""\uD83D""##)
        let ex3 = @ExpectThrows[TProtocolException]({ protocol.readString() })
        @Assert(ex3.getOrThrow().message.contains("Expected low surrogate"))
    }

    @TestCase
    func testReadMessageTypeStandalone(): Unit {
        resetWithString(##"2"##)
        @Assert(protocol.readMessageType(), TMessageType.REPLY)
    }

    @TestCase
    func testReadMessageTypeAll(): Unit {
        resetWithString(##"3"##)
        @Assert(protocol.readMessageType(), TMessageType.EXCEPTION)
        resetWithString(##"4"##)
        @Assert(protocol.readMessageType(), TMessageType.ONEWAY)
    }

    @TestCase
    func testGetTransportAndWriteFieldStop(): Unit {
        transport.clear()
        let tr = protocol.getTransport()
        tr.write([0x20u8].toData())
        @Assert(transport.getSize(), 1)
        protocol.writeFieldStop()
        @Assert(true)
    }

    @TestCase
    func testBadVersionThrows(): Unit {
        // [2] -> bad version
        resetWithString(##"[2]"##)
        let ex = @ExpectThrows[TProtocolException]({ protocol.readMessageBegin() })
        @Assert(ex.getOrThrow().message.contains("Bad version"))
    }

    @TestCase
    func testInvalidUnicodeEscape(): Unit {
        // "\u00G0" -> invalid hex digit
        resetWithString(##""\u00G0""##)
        let ex = @ExpectThrows[TProtocolException]({ protocol.readString() })
        @Assert(ex.getOrThrow().message.contains("Invalid unicode escape"))
    }

    @TestCase
    func testLowercaseHexUnicode(): Unit {
        // "\u00fa" => ú
        resetWithString(##""\u00fa""##)
        let uAcute = String.fromUtf8([0xC3u8, 0xBAu8])
        @Assert(protocol.readString(), uAcute)
    }

    @TestCase
    func testWriteDoubleKeyQuotes(): Unit {
        transport.clear()
        // map<double,string> with one entry { 1.5 : "a" }
        protocol.writeMapBegin(TType.DOUBLE, TType.STRING, 1i32)
        protocol.writeFloat64(1.5)
        protocol.writeString("a")
        protocol.writeMapEnd()

        let (kt, vt, cnt) = protocol.readMapBegin()
        @Assert(kt, TType.DOUBLE)
        @Assert(vt, TType.STRING)
        @Assert(cnt, 1i32)
        @Assert(protocol.readFloat64(), 1.5)
        @Assert(protocol.readString(), "a")
        protocol.readMapEnd()
    }

    @TestCase
    func testTypeNameMappings(): Unit {
        // Exercise various type name branches
        resetWithString(##"["i16","i64",0,{}]"##)
        let (k1, v1, c1) = protocol.readMapBegin()
        @Assert(k1, TType.I16)
        @Assert(v1, TType.I64)
        @Assert(c1, 0i32)
        protocol.readMapEnd()

        resetWithString(##"["dbl","rec",0,{}]"##)
        let (k2, v2, c2) = protocol.readMapBegin()
        @Assert(k2, TType.DOUBLE)
        @Assert(v2, TType.STRUCT)
        @Assert(c2, 0i32)
        protocol.readMapEnd()

        resetWithString(##"["map","lst",0,{}]"##)
        let (k3, v3, c3) = protocol.readMapBegin()
        @Assert(k3, TType.MAP)
        @Assert(v3, TType.LIST)
        @Assert(c3, 0i32)
        protocol.readMapEnd()

        resetWithString(##"["set","str",0,{}]"##)
        let (k4, v4, c4) = protocol.readMapBegin()
        @Assert(k4, TType.SET)
        @Assert(v4, TType.STRING)
        @Assert(c4, 0i32)
        protocol.readMapEnd()
    }

    @TestCase
    func testTypeToTypeNameUnknownThrows(): Unit {
        transport.clear()
        protocol.writeStructBegin("S")
        let badField = TField("bad", TType.STOP, 9i16)
        let ex = @ExpectThrows[TProtocolException]({ protocol.writeFieldBegin(badField) })
        @Assert(ex.getOrThrow().message.contains("Unrecognized type"))
        // Context may be mid-object; close struct to keep protocol state sane for any later tests
        // (no further assertions needed here)
    }

    @TestCase
    func testTypeToTypeNameCoverage(): Unit {
        transport.clear()
        // Exercise mapping for BYTE, I16, I64, STRUCT, MAP, LIST, SET on write path
        protocol.writeMapBegin(TType.BYTE, TType.I16, 0i32)
        protocol.writeMapEnd()
        protocol.writeMapBegin(TType.I64, TType.STRUCT, 0i32)
        protocol.writeMapEnd()
        protocol.writeMapBegin(TType.MAP, TType.LIST, 0i32)
        protocol.writeMapEnd()
        protocol.writeMapBegin(TType.SET, TType.STRING, 0i32)
        protocol.writeMapEnd()

        // Now read back the four map headers
        var kt: TType
        var vt: TType
        var c: Int32
        (kt, vt, c) = protocol.readMapBegin()
        @Assert(kt, TType.BYTE)
        @Assert(vt, TType.I16)
        @Assert(c, 0i32)
        protocol.readMapEnd()
        (kt, vt, c) = protocol.readMapBegin()
        @Assert(kt, TType.I64)
        @Assert(vt, TType.STRUCT)
        @Assert(c, 0i32)
        protocol.readMapEnd()
        (kt, vt, c) = protocol.readMapBegin()
        @Assert(kt, TType.MAP)
        @Assert(vt, TType.LIST)
        @Assert(c, 0i32)
        protocol.readMapEnd()
        (kt, vt, c) = protocol.readMapBegin()
        @Assert(kt, TType.SET)
        @Assert(vt, TType.STRING)
        @Assert(c, 0i32)
        protocol.readMapEnd()
    }

    @TestCase
    func testEscapedSlashDecode(): Unit {
        resetWithString(##""a\/b""##)
        @Assert(protocol.readString(), "a/b")
    }

    @TestCase
    func testUnknownBackslashEscapeFallsBack(): Unit {
        // Non-standard JSON escape; our parser maps unknown escapes to the char itself
        resetWithString(##""\q""##)
        @Assert(protocol.readString(), "q")
    }

    @TestCase
    func testUnicodeUtf8EncodeBranches(): Unit {
        // 2-byte path (<= 0x7FF)
        resetWithString(##""\u07FF""##)
        let twoByte = String.fromUtf8([0xDFu8, 0xBFu8])
        @Assert(protocol.readString(), twoByte)

        // 3-byte path (<= 0xFFFF)
        resetWithString(##""\u20AC""##) // Euro sign
        let threeByte = String.fromUtf8([0xE2u8, 0x82u8, 0xACu8])
        @Assert(protocol.readString(), threeByte)
    }

    @TestCase
    func testGetMinSerializedSizeAllCases(): Unit {
        // Verify all branches
        @Assert(protocol.getMinSerializedSize(TType.STOP), 0)
        @Assert(protocol.getMinSerializedSize(TType.VOID), 0)
        @Assert(protocol.getMinSerializedSize(TType.BOOL), 1)
        @Assert(protocol.getMinSerializedSize(TType.BYTE), 1)
        @Assert(protocol.getMinSerializedSize(TType.DOUBLE), 1)
        @Assert(protocol.getMinSerializedSize(TType.I16), 1)
        @Assert(protocol.getMinSerializedSize(TType.I32), 1)
        @Assert(protocol.getMinSerializedSize(TType.I64), 1)
        @Assert(protocol.getMinSerializedSize(TType.STRING), 2)
        @Assert(protocol.getMinSerializedSize(TType.STRUCT), 2)
        @Assert(protocol.getMinSerializedSize(TType.MAP), 2)
        @Assert(protocol.getMinSerializedSize(TType.SET), 2)
        @Assert(protocol.getMinSerializedSize(TType.LIST), 2)
        @Assert(protocol.getMinSerializedSize(TType.UUID), 2)
        @Assert(protocol.getMinSerializedSize(TType.STOP) >= 0) // default case
    }

    @TestCase
    func testEOFOnReadStringTriggersReaderReadEOF(): Unit {
        // Use mocked transport that returns empty data from readAll(1)
        let fake = mock<TTransport>()
        @On(fake.readAll(Matchers.any(), Matchers.any(), Matchers.any())).returns(0)
        let proto = TJSONProtocol(fake)
        let ex = @ExpectThrows[TProtocolException]({ proto.readString() })
        @Assert(ex.getOrThrow().message.contains("EOF"))
    }

    @TestCase
    func testEOFOnReadInt32TriggersReaderPeekEOF(): Unit {
        // Use mocked transport that returns empty data from readAll(1)
        let fake = mock<TTransport>()
        @On(fake.readAll(Matchers.any(), Matchers.any(), Matchers.any())).returns(0)
        let proto = TJSONProtocol(fake)
        let ex = @ExpectThrows[TProtocolException]({ proto.readInt32() })
        @Assert(ex.getOrThrow().message.contains("EOF"))
    }

    @TestCase
    func testPopContextNoneBranchViaWriteListEnd(): Unit {
        // Calling listEnd at base context triggers popContext None branch
        transport.clear()
        protocol.writeListEnd()
        @Assert(true)
    }

    @TestCase
    func testEnsureReadBytesAvailableShims(): Unit {
        protocol.ensureReadBytesAvailable(TType.MAP, TMap<Int32, String>().size)
        protocol.ensureReadBytesAvailable(TType.LIST, TList<String>().size)
        protocol.ensureReadBytesAvailable(TType.SET, TSet<String>().size)
        @Assert(true)
    }

    @TestCase
    func testHexLowerNibbleEscapeRoundtrip(): Unit {
        transport.clear()
        // Byte 0x1F => hi=1 (0..9), lo=0xF (>=10), ensures byteToHexLower's 'else' branch is taken
        let s = String.fromUtf8([0x1Fu8])
        protocol.writeString(s)
        @Assert(protocol.readString(), s)
    }

    @TestCase
    func testUuidRoundtrip(): Unit {
        transport.clear()
        // cjlint-ignore -start !G.OTH.02
        let u = UUID("00112233-4455-6677-8899-aabbccddeeff")
        // cjlint-ignore -end !G.OTH.02
        protocol.writeUuid(u)
        // Check raw JSON
        let json1 = String.fromUtf8(transport.getBuffer())
        // cjlint-ignore -start !G.OTH.02
        @Assert(json1, ##""00112233-4455-6677-8899-aabbccddeeff""##)
        // cjlint-ignore -end !G.OTH.02
        let back = protocol.readUuid()
        @Assert(back, u)
    }

    @TestCase
    func testUuidFieldRoundtrip(): Unit {
        transport.clear()
        // cjlint-ignore -start !G.OTH.02
        let u = UUID("00112233-4455-6677-8899-aabbccddeeff")
        // cjlint-ignore -end !G.OTH.02
        protocol.writeStructBegin("S")
        let f = TField("id", TType.UUID, 1i16)
        protocol.writeFieldBegin(f)
        protocol.writeUuid(u)
        protocol.writeFieldEnd()
        protocol.writeStructEnd()

        // Check raw JSON
        let json = String.fromUtf8(transport.getBuffer())
        // cjlint-ignore -start !G.OTH.02
        @Assert(json, ##"{"1":{"uid":"00112233-4455-6677-8899-aabbccddeeff"}}"##)
        // cjlint-ignore -end !G.OTH.02
        @Assert(protocol.readStructBegin(), String.empty)
        let rf = protocol.readFieldBegin()
        @Assert(rf.fieldType, TType.UUID)
        @Assert(rf.id, 1i16)
        @Assert(protocol.readUuid(), u)
        protocol.readFieldEnd()
        protocol.readStructEnd()
    }

    @TestCase
    func testUuidContainersRoundtrip(): Unit {
        transport.clear()
        // Two UUIDs
        // cjlint-ignore -start !G.OTH.02
        let u1 = UUID("00112233-4455-6677-8899-aabbccddeeff")
        let u2 = UUID("ffffffff-eeee-dddd-cccc-bbbb00000000")
        // cjlint-ignore -end !G.OTH.02

        // Map<UUID,UUID> with one entry
        protocol.writeMapBegin(TType.UUID, TType.UUID, 1i32)
        protocol.writeUuid(u1)
        protocol.writeUuid(u2)
        protocol.writeMapEnd()

        // List<UUID> with two entries
        protocol.writeListBegin(TType.UUID, 2i32)
        protocol.writeUuid(u1)
        protocol.writeUuid(u2)
        protocol.writeListEnd()

        // Set<UUID> with two entries
        protocol.writeSetBegin(TType.UUID, 2i32)
        protocol.writeUuid(u1)
        protocol.writeUuid(u2)
        protocol.writeSetEnd()

        // Check raw JSON for concatenated map + list + set
        let jsonAll = String.fromUtf8(transport.getBuffer())
        // cjlint-ignore -start !G.OTH.02
        let expectMap = ##"["uid","uid",1,{"00112233-4455-6677-8899-aabbccddeeff":"ffffffff-eeee-dddd-cccc-bbbb00000000"}]"##
        let expectList = ##"["uid",2,"00112233-4455-6677-8899-aabbccddeeff","ffffffff-eeee-dddd-cccc-bbbb00000000"]"##
        let expectSet = ##"["uid",2,"00112233-4455-6677-8899-aabbccddeeff","ffffffff-eeee-dddd-cccc-bbbb00000000"]"##
        // cjlint-ignore -end !G.OTH.02
        @Assert(jsonAll, expectMap + expectList + expectSet)

        // Read back map
        let (kt, vt, mc) = protocol.readMapBegin()
        @Assert(kt, TType.UUID)
        @Assert(vt, TType.UUID)
        @Assert(mc, 1i32)
        @Assert(protocol.readUuid(), u1)
        @Assert(protocol.readUuid(), u2)
        protocol.readMapEnd()

        // Read back list
        let (lt, lc) = protocol.readListBegin()
        @Assert(lt, TType.UUID)
        @Assert(lc, 2i32)
        @Assert(protocol.readUuid(), u1)
        @Assert(protocol.readUuid(), u2)
        protocol.readListEnd()

        // Read back set
        let (st, sc) = protocol.readSetBegin()
        @Assert(st, TType.UUID)
        @Assert(sc, 2i32)
        @Assert(protocol.readUuid(), u1)
        @Assert(protocol.readUuid(), u2)
        protocol.readSetEnd()
    }

    @TestCase
    func testFullJsonRoundtripAllTypes(): Unit {
        transport.clear()

        let u = UUID("00112233-4455-6677-8899-aabbccddeeff") // cjlint-ignore !G.OTH.02 // 00112233 is sensitive information is hard-coded in the program

        // Write all types into one message/struct
        protocol.writeMessageBegin("all", TMessageType.CALL, 1i32)
        protocol.writeStructBegin("S")

        // 1: BOOL
        writeSimpleField(protocol, TField("b", TType.BOOL, 1i16), true)

        // 2: BYTE
        writeSimpleField(protocol, TField("by", TType.BYTE, 2i16), 42u8)

        // 3: I16
        writeSimpleField(protocol, TField("i16", TType.I16, 3i16), 12345i16)

        // 4: I32
        writeSimpleField(protocol, TField("i32", TType.I32, 4i16), -6789i32)

        // 5: I64
        writeSimpleField(protocol, TField("i64", TType.I64, 5i16), 1234567890123456789i64)

        // 6: DOUBLE
        writeSimpleField(protocol, TField("dbl", TType.DOUBLE, 6i16), 3.5)

        // 7: STRING
        writeSimpleField(protocol, TField("str", TType.STRING, 7i16), "str")

        // 8: BINARY (encoded as base64 string value)
        writeSimpleField(protocol, TField("bin", TType.STRING, 8i16), [0u8, 255u8, 254u8, 127u8].toData())

        // 9: STRUCT (nested)
        protocol.writeFieldBegin(TField("rec", TType.STRUCT, 9i16))
        protocol.writeStructBegin("N")
        writeSimpleField(protocol, TField("s", TType.STRING, 1i16), "x")
        protocol.writeStructEnd()
        protocol.writeFieldEnd()

        // 10: MAP<string, i32>
        protocol.writeFieldBegin(TField("map", TType.MAP, 10i16))
        protocol.writeMapBegin(TType.STRING, TType.I32, 1i32)
        protocol.writeString("k")
        protocol.writeInt32(42i32)
        protocol.writeMapEnd()
        protocol.writeFieldEnd()

        // 11: SET<i16>
        protocol.writeFieldBegin(TField("set", TType.SET, 11i16))
        protocol.writeSetBegin(TType.I16, 2i32)
        protocol.writeInt16(7i16)
        protocol.writeInt16(8i16)
        protocol.writeSetEnd()
        protocol.writeFieldEnd()

        // 12: LIST<double>
        protocol.writeFieldBegin(TField("lst", TType.LIST, 12i16))
        protocol.writeListBegin(TType.DOUBLE, 2i32)
        protocol.writeFloat64(1.25)
        protocol.writeFloat64(-2.5)
        protocol.writeListEnd()
        protocol.writeFieldEnd()

        // 13: UUID
        writeSimpleField(protocol, TField("uuid", TType.UUID, 13i16), u, writer: {
            value => protocol.writeUuid(value)
        })

        protocol.writeStructEnd()
        protocol.writeMessageEnd()

        // Verify raw JSON
        let actual = String.fromUtf8(transport.getBuffer())
        let expected = ##"[1,"all",1,1,{"1":{"tf":1},"2":{"i8":42},"3":{"i16":12345},"4":{"i32":-6789},"5":{"i64":1234567890123456789},"6":{"dbl":3.500000},"7":{"str":"str"},"8":{"str":"AP/+fw"},"9":{"rec":{"1":{"str":"x"}}},"10":{"map":["str","i32",1,{"k":42}]},"11":{"set":["i16",2,7,8]},"12":{"lst":["dbl",2,1.250000,-2.500000]},"13":{"uid":"00112233-4455-6677-8899-aabbccddeeff"}}]"## // cjlint-ignore !G.OTH.02 // 00112233 is sensitive information is hard-coded in the program
        @Assert(expected, actual)

        readJsonFieldsAndAssert(protocol, u)
    }

    private func readJsonFieldsAndAssert(protocol: TProtocol, u: UUID) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (mname, mtype, mseq) = protocol.readMessageBegin()
        @Assert(mname, "all")
        @Assert(mtype, TMessageType.CALL)
        @Assert(mseq, 1)
        @Assert(protocol.readStructBegin(), String.empty)

        readSimpleFieldAndAssert(protocol, TType.BOOL, 1, true)
        readSimpleFieldAndAssert(protocol, TType.BYTE, 2, 42u8)
        readSimpleFieldAndAssert(protocol, TType.I16, 3, 12345i16)
        readSimpleFieldAndAssert(protocol, TType.I32, 4, -6789i32)
        readSimpleFieldAndAssert(protocol, TType.I64, 5, 1234567890123456789i64)
        readSimpleFieldAndAssert(protocol, TType.DOUBLE, 6, 3.5)
        readSimpleFieldAndAssert(protocol, TType.STRING, 7, "str")
        readSimpleFieldAndAssert(protocol, TType.STRING, 8, [0u8, 255u8, 254u8, 127u8].toData())

        let f = protocol.readFieldBegin()
        @Assert(f.fieldType, TType.STRUCT)
        @Assert(f.id, 9i16)
        @Assert(protocol.readStructBegin(), String.empty)
        let nf = protocol.readFieldBegin()
        @Assert(nf.fieldType, TType.STRING)
        @Assert(nf.id, 1i16)
        @Assert(protocol.readString(), "x")
        protocol.readFieldEnd()
        let nstop = protocol.readFieldBegin()
        @Assert(nstop.fieldType, TType.STOP)
        protocol.readStructEnd()
        protocol.readFieldEnd()

        readJsonMapAndAssert(10i16, (TType.STRING, TType.I32), [("k", 42i32)])
        readJsonSetAndAssert(11i16, TType.I16, [7i16, 8i16])
        readJsonListAndAssert(12i16, TType.DOUBLE, [1.25, -2.5])
        readSimpleFieldAndAssert(protocol, TType.UUID, 13i16, u, reader: {=> protocol.readUuid()})

        let stop = protocol.readFieldBegin()
        @Assert(stop.fieldType, TType.STOP)
        protocol.readStructEnd()
        protocol.readMessageEnd()
    }

    private func readJsonMapAndAssert<K, V>(id: Int16, kvType: (TType, TType), expected: Array<(K, V)>,
        keyReader!: ?(() -> K) = None, valueReader!: ?(() -> V) = None): Unit where K <: TSerializable<K>,
        V <: TSerializable<V> {
        let field = protocol.readFieldBegin()
        @Assert(field.fieldType, TType.MAP)
        @Assert(field.id, id)

        let (keyType, valueType, mapSize) = protocol.readMapBegin()
        @Assert(keyType, kvType[0])
        @Assert(valueType, kvType[1])
        @Assert(Int64(mapSize), expected.size)

        for (i in 0..expected.size) {
            assertFieldValue(protocol, expected[i][0], reader: keyReader)
            assertFieldValue(protocol, expected[i][1], reader: valueReader)
        }

        protocol.readMapEnd()
        protocol.readFieldEnd()
    }

    private func readJsonSetAndAssert<T>(id: Int16, ttype: TType, expected: Array<T>, reader!: ?(() -> T) = None): Unit where T <: TSerializable<T> {
        let field = protocol.readFieldBegin()
        @Assert(field.fieldType, TType.SET)
        @Assert(field.id, id)
        let (setType, setSize) = protocol.readSetBegin()
        @Assert(setType, ttype)
        @Assert(Int64(setSize), expected.size)
        for (i in 0..expected.size) {
            assertFieldValue(protocol, expected[i], reader: reader)
        }
        protocol.readSetEnd()
        protocol.readFieldEnd()
    }

    private func readJsonListAndAssert<T>(id: Int16, ttype: TType, expected: Array<T>, reader!: ?(() -> T) = None): Unit where T <: TSerializable<T> {
        let field = protocol.readFieldBegin()
        @Assert(field.fieldType, TType.LIST)
        @Assert(field.id, id)
        let (listType, listSize) = protocol.readListBegin()
        @Assert(listType, ttype)
        @Assert(Int64(listSize), expected.size)
        for (i in 0..expected.size) {
            assertFieldValue(protocol, expected[i], reader: reader)
        }
        protocol.readListEnd()
        protocol.readFieldEnd()
    }

    @TestCase
    func testStructRestore(): Unit {
        let json = "[1,\"testBinary\",2,8,{\"0\":{\"str\":\"gIGCg4SFhoeIiYqLjI2Oj5CRkpOUlZaXmJmam5ydnp+goaKjpKWmp6ipqqusra6vsLGys7S1tre4ubq7vL2+v8DBwsPExcbHyMnKy8zNzs/Q0dLT1NXW19jZ2tvc3d7f4OHi4+Tl5ufo6err7O3u7/Dx8vP09fb3+Pn6+/z9/v8AAQIDBAUGBwgJCgsMDQ4PEBESExQVFhcYGRobHB0eHyAhIiMkJSYnKCkqKywtLi8wMTIzNDU2Nzg5Ojs8PT4/QEFCQ0RFRkdISUpLTE1OT1BRUlNUVVZXWFlaW1xdXl9gYWJjZGVmZ2hpamtsbW5vcHFyc3R1dnd4eXp7fH1+fw\"}}]"
        let data = json.toData()
        let proto = TJSONProtocol(TByteArrayTransport(data))
        proto.readMessageBegin()
        let result = TestBinaryResult.read(proto)

        @Assert(result.success.isSome(), true)
        for (i in 0..256) {
            if (i < 128) {
                @Assert(result.success.getOrThrow().toArray()[i], UInt8(i + 128))
            } else {
                @Assert(result.success.getOrThrow().toArray()[i], UInt8(i - 128))
            }
        }
    }
    // cjlint-ignore -end !G.FUN.01
}

class TestBinaryResult <: TSerializable<TestBinaryResult> & Comparable<TestBinaryResult> & Hashable {
    public var success: ?Data = None

    public init() {}

    public init(success: ?Data) {
        this.success = success
    }

    public init(other: TestBinaryResult) {
        this.success = other.success
    }

    public func getSuccess(): ?Data {
        success
    }

    public func setSuccess(success: ?Data): TestBinaryResult {
        this.success = success
        this
    }

    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): TestBinaryResult { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let result = TestBinaryResult()
        iprot.readStructBegin()

        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }

            match (field.id) {
                case 0i16 =>
                    if (field.fieldType == TType.STRING) {
                        result.success = iprot.readBinary()
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType)
                    }

                case _ => TProtocolUtil.skip(iprot, field.fieldType)
            }

            iprot.readFieldEnd()
        }

        iprot.readStructEnd()
        result.validate()
        result
    }

    public func write(oprot: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        validate()

        oprot.writeStructBegin("testBinary_result")

        if (success.isSome()) {
            if (let Some(value) <- success) {
                oprot.writeFieldBegin(TField("success", TType.STRING, 0i16))
                oprot.writeBinary(value)

                oprot.writeFieldEnd()
            }
        }

        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public func validate(): Unit {
    }

    public func toString(): String {
        let sb = StringBuilder()
        sb.append("testBinary_result(")

        sb.append("success:")
        if (success.isSome()) {
            if (let Some(value) <- success) {
                sb.append("<binary>")
            }
        } else {
            sb.append("null")
        }

        sb.append(")")
        sb.toString()
    }

    public operator func !=(other: TestBinaryResult): Bool { //cjlint-ignore !G.OPR.01 // Avoid overloading the operator '!=' that violates usage habits.
        !refEq(this, other)
    }

    public operator func ==(other: TestBinaryResult): Bool {
        match ((success, other.success)) {
            case (None, None) => ()
            case (Some(lv), Some(rv)) =>
                if (!(lv == rv)) {
                    return false
                }
            case _ => return false
        }

        true
    }

    public func compare(other: TestBinaryResult): Ordering {
        if (refEq(this, other)) {
            return Ordering.EQ
        }
        Ordering.LT
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()

        if (let Some(v) <- success) {
            hasher.write(v.hashCode())
        }

        hasher.finish()
    }
}
