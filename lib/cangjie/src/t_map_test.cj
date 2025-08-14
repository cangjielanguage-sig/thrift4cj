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
class TMapTest {
    @TestCase
    func basicCrud(): Unit {
        let map = TMap<TestKey, TestVal>()
        @Assert(0, map.size)

        let k1 = TestKey(1)
        let v1 = TestVal("a")
        let v2 = TestVal("b")

        let prev = map.add(k1, v1)
        @Expect(true, prev.isNone())
        @Assert(1, map.size)
        @Expect(true, map.contains(k1))

        let prev2 = map.add(k1, v2)
        @Expect(false, prev2.isNone())
        @Assert(1, map.size)

        let rem = map.remove(k1)
        match (rem) {
            case Some(x) => @Assert(v2, x)
            case None => @Fail("remove should return Some")
        }
        @Expect(false, map.contains(k1))
        @Expect(true, map.get(k1).isNone())
        @Assert(0, map.size)
    }

    @TestCase
    func clearAndIterate(): Unit {
        let map = TMap<TestKey, TestVal>()
        for (i in 0..5) {
            map.add(TestKey(Int32(i)), TestVal("v${i}"))
        }
        @Assert(5, map.size)

        var count = 0
        var seenSum: Int32 = 0
        for ((k, _v) in map.iterator()) {
            count += 1
            seenSum += k.id
        }
        @Assert(map.size, count)
        // 0 + 1 + 2 + 3 + 4 = 10
        @Assert(10, seenSum)

        map.clear()
        @Assert(0, map.size)
    }

    @TestCase
    func constructorsAndBulkAdd(): Unit {
        let pairs: Array<(TestKey, TestVal)> = [
            (TestKey(1), TestVal("a")),
            (TestKey(2), TestVal("b"))
        ]
        let fromElements = TMap<TestKey, TestVal>(pairs)
        @Assert(2, fromElements.size)
        @Expect(true, fromElements.contains(TestKey(1)))

        var withCapacity = TMap<TestKey, TestVal>(Int64(16))
        @Assert(0, withCapacity.size)
        withCapacity.add(all: pairs)
        @Assert(2, withCapacity.size)
        @Expect(false, withCapacity.get(TestKey(2)).isNone())
    }

    @TestCase
    func thriftReadWriteRoundtrip(): Unit {
        let original = TMap<TestKey, TestVal>()
        original.add(TestKey(10), TestVal("x"))
        original.add(TestKey(20), TestVal("y"))

        let proto = mock<TProtocol>()

        @On(proto.writeMapBegin(Matchers.any(), Matchers.any(), Matchers.eq(2_i32))).returns()
        @On(proto.write(Matchers.eq(10_i32))).returns()
        @On(proto.write(Matchers.eq("x"))).returns()
        @On(proto.write(Matchers.eq(20_i32))).returns()
        @On(proto.write(Matchers.eq("y"))).returns()
        @On(proto.writeMapEnd()).returns()

        TMap<TestKey, TestVal>.write(original, proto)

        @On(proto.readMapBegin()).returns((TType.I32, TType.STRING, Int32(2)))
        @On(proto.readInt32()).returnsConsecutively([Int32(10), Int32(20)])
        @On(proto.readString()).returnsConsecutively(["x", "y"])
        @On(proto.readMapEnd()).returns()

        let decoded = TMap<TestKey, TestVal>.read(proto)
        @Assert(2, decoded.size)
        @Expect(true, decoded.contains(TestKey(10)))
        @Expect(true, decoded.contains(TestKey(20)))
    }

    @TestCase
    func throwsOnWrongKeyType(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readMapBegin()).returns((TType.STRING, TType.STRING, Int32(1)))

        let e = @ExpectThrows[TException]({ TMap<TestKey, TestVal>.read(proto) })
        @Assert("Unexpected TMap Key Type", e.getOrThrow().message)
    }

    @TestCase
    func throwsOnWrongValueType(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readMapBegin()).returns((TType.I32, TType.I32, Int32(1)))

        let e = @ExpectThrows[TException]({ TMap<TestKey, TestVal>.read(proto) })
        @Assert("Unexpected TMap Value Type", e.getOrThrow().message)
    }
}

private class TestKey <: Equatable<TestKey> & Hashable & TSerializable<TestKey> {
    let id: Int32

    init(id: Int32) {
        this.id = id
    }

    public operator func ==(rhs: TestKey): Bool {
        this.id == rhs.id
    }

    public func hashCode(): Int64 {
        Int64(this.id)
    }

    public static func thriftType(): TType {
        TType.I32
    }
    public static func read(proto: TProtocol): TestKey {
        TestKey(proto.readInt32())
    }
    public static func write(value: TestKey, proto: TProtocol): Unit {
        proto.write(value.id)
    }
}

private class TestVal <: Equatable<TestVal> & TSerializable<TestVal> {
    let data: String

    init(data: String) {
        this.data = data
    }

    public operator func ==(rhs: TestVal): Bool {
        this.data == rhs.data
    }

    public static func thriftType(): TType {
        TType.STRING
    }
    public static func read(proto: TProtocol): TestVal {
        TestVal(proto.readString())
    }
    public static func write(value: TestVal, proto: TProtocol): Unit {
        proto.write(value.data)
    }
}
