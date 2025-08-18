package thrift4cj

import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertCaughtUnexpectedE
import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.failExpect
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Matchers
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.Called
import std.unittest.mock.mockmacro.On
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class TSerializableTest {
    @TestCase
    func thriftTypeMappings(): Unit {
        @Expect(TType.BOOL, Bool.thriftType())
        @Expect(TType.BYTE, Byte.thriftType())
        @Expect(TType.I16, Int16.thriftType())
        @Expect(TType.I32, Int32.thriftType())
        @Expect(TType.I64, Int64.thriftType())
        @Expect(TType.DOUBLE, Float64.thriftType())
        @Expect(TType.STRING, String.thriftType())
        @Expect(TType.UUID, UUID.thriftType())
    }

    @TestCase
    func readDelegatesToProtocol(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readBool()).returns(true)
        @On(proto.readByte()).returns(7_u8)
        @On(proto.readInt16()).returns(Int16(123))
        @On(proto.readInt32()).returns(Int32(456))
        @On(proto.readInt64()).returns(789_i64)
        @On(proto.readFloat64()).returns(1.5)
        @On(proto.readString()).returns("abc")
        // cjlint-ignore -start !G.OTH.02
        @On(proto.readBinary()).returns(UUID("00112233-4455-6677-8899-aabbccddeeff").getBytes())
        // cjlint-ignore -end !G.OTH.02

        @Expect(true, Bool.read(proto))
        @Assert(7_u8, Byte.read(proto))
        @Assert(Int16(123), Int16.read(proto))
        @Assert(Int32(456), Int32.read(proto))
        @Assert(789_i64, Int64.read(proto))
        @Expect(1.5, Float64.read(proto))
        @Assert("abc", String.read(proto))
        // cjlint-ignore -start !G.OTH.02
        @Assert(UUID("00112233-4455-6677-8899-aabbccddeeff"), UUID.read(proto))
        // cjlint-ignore -end !G.OTH.02
    }

    @TestCase
    func writeDelegatesToProtocol(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.writeBool(Matchers.eq(true))).returns()
        @On(proto.writeByte(Matchers.eq(7_u8))).returns()
        @On(proto.writeInt16(Matchers.eq(Int16(123)))).returns()
        @On(proto.writeInt32(Matchers.eq(Int32(456)))).returns()
        @On(proto.writeInt64(Matchers.eq(789_i64))).returns()
        @On(proto.writeFloat64(Matchers.eq(1.5))).returns()
        @On(proto.writeString(Matchers.eq("abc"))).returns()

        // cjlint-ignore -start !G.OTH.02
        let u = UUID("00112233-4455-6677-8899-aabbccddeeff")
        // cjlint-ignore -end !G.OTH.02
        @On(proto.writeBinary(Matchers.eq(u.getBytes()))).returns()

        true.write(proto)
        let b: Byte = 7_u8
        b.write(proto)
        Int16(123).write(proto)
        Int32(456).write(proto)
        Int64(789).write(proto)
        Float64(1.5).write(proto)
        "abc".write(proto)
        u.write(proto)

        Verify.that(@Called(proto.writeBool(Matchers.eq(true))))
        Verify.that(@Called(proto.writeByte(Matchers.eq(b))))
        Verify.that(@Called(proto.writeInt16(Matchers.eq(Int16(123)))))
        Verify.that(@Called(proto.writeInt32(Matchers.eq(Int32(456)))))
        Verify.that(@Called(proto.writeInt64(Matchers.eq(789_i64))))
        Verify.that(@Called(proto.writeFloat64(Matchers.eq(1.5))))
        Verify.that(@Called(proto.writeString(Matchers.eq("abc"))))
        Verify.that(@Called(proto.writeBinary(Matchers.eq(u.getBytes()))))
    }
}
