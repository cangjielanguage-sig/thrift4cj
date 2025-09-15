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
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Matchers
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.On
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.HashMap

@Test
class TMapTest {
    @TestCase
    func basicCrud(): Unit {
        let map = TMap<Int32, String>()
        @Expect(TType.MAP, TMap<Int32, String>.thriftType())
        @Assert(0, map.size)

        let k1 = 1_i32
        let v1 = "a"
        let v2 = "b"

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
        let map = TMap<Int32, String>()
        for (i in 0..5) {
            map.add(Int32(i), "v${i}")
        }
        @Assert(5, map.size)

        var count = 0
        var seenSum: Int32 = 0
        for ((k, _v) in map.iterator()) {
            count += 1
            seenSum += k
        }
        @Assert(map.size, count)
        // 0 + 1 + 2 + 3 + 4 = 10
        @Assert(10, seenSum)

        map.clear()
        @Assert(0, map.size)
    }

    @TestCase
    func constructorsAndBulkAdd(): Unit {
        let pairs: Array<(Int32, String)> = [
            (1, "a"),
            (2, "b")
        ]
        let fromElements = TMap<Int32, String>(pairs)
        @Assert(2, fromElements.size)
        @Expect(true, fromElements.contains(1))

        var withCapacity = TMap<Int32, String>(Int64(16))
        @Assert(0, withCapacity.size)
        withCapacity.add(all: pairs)
        @Assert(2, withCapacity.size)
        @Expect(false, withCapacity.get(2).isNone())
    }

    @TestCase
    func constructorWithHashMap(): Unit {
        let hashMap = HashMap<Int32, String>()
        hashMap.add(1, "a")
        hashMap.add(2, "b")
        hashMap.add(3, "c")

        let tMap = TMap<Int32, String>(hashMap)
        @Assert(3, tMap.size)
        @Expect(true, tMap.contains(1))
        @Expect(true, tMap.contains(2))
        @Expect(true, tMap.contains(3))
    }

    @TestCase
    func constructorWithEmptyHashMap(): Unit {
        let emptyHashMap = HashMap<Int32, String>()
        let tMap = TMap<Int32, String>(emptyHashMap)
        @Assert(0, tMap.size)
        @Expect(false, tMap.contains(1))
    }

    @TestCase
    func getStorageMethod(): Unit {
        let tMap = TMap<Int32, String>()
        tMap.add(1, "a")
        tMap.add(2, "b")

        let storage = tMap.getStorage()
        @Assert(2, storage.size)
        @Expect(true, storage.contains(1))
        @Expect(true, storage.contains(2))
        @Expect(false, storage.get(1).isNone())
        @Expect(false, storage.get(2).isNone())
    }

    @TestCase
    func getStorageWithEmptyMap(): Unit {
        let tMap = TMap<Int32, String>()
        let storage = tMap.getStorage()
        @Assert(0, storage.size)
        @Expect(false, storage.contains(1))
    }

    @TestCase
    func getStorageReturnsSameInstance(): Unit {
        let tMap = TMap<Int32, String>()
        tMap.add(1, "a")

        let storage1 = tMap.getStorage()
        let storage2 = tMap.getStorage()

        // They should be the same instance
        @Expect(true, refEq(storage1, storage2))

        // Modifying the returned storage should affect the TMap
        storage1.add(2, "b")
        @Assert(2, tMap.size)
        @Expect(true, tMap.contains(2))
    }

    @TestCase
    func thriftReadWriteRoundtrip(): Unit {
        let original = TMap<Int32, String>()
        original.add(10, "x")
        original.add(20, "y")

        let proto = mock<TProtocol>()

        @On(proto.writeMapBegin(Matchers.any(), Matchers.any(), Matchers.eq(2_i32))).returns()
        @On(proto.writeInt32(Matchers.eq(10_i32))).returns()
        @On(proto.writeString(Matchers.eq("x"))).returns()
        @On(proto.writeInt32(Matchers.eq(20_i32))).returns()
        @On(proto.writeString(Matchers.eq("y"))).returns()
        @On(proto.writeMapEnd()).returns()

        original.write(proto)

        @On(proto.readMapBegin()).returns((TType.I32, TType.STRING, Int32(2)))
        @On(proto.readInt32()).returnsConsecutively([Int32(10), Int32(20)])
        @On(proto.readString()).returnsConsecutively(["x", "y"])
        @On(proto.readMapEnd()).returns()

        let decoded = TMap<Int32, String>.read(proto)
        @Assert(2, decoded.size)
        @Expect(true, decoded.contains(10))
        @Expect(true, decoded.contains(20))
    }

    @TestCase
    func hashCodeAndEquality(): Unit {
        // empty hashCode branch
        let empty = TMap<Int32, String>()
        @Assert(0, empty.hashCode())

        // non-empty hashCode branch
        let m1 = TMap<Int32, String>()
        m1.add(1, "a")
        m1.add(2, "b")
        let h = m1.hashCode()
        @Expect(true, h == h)

        // equality true (same entries)
        let m2 = TMap<Int32, String>()
        m2.add(2, "b")
        m2.add(1, "a")
        @Expect(true, m1 == m2)

        // equality false (same size, different values)
        let m3 = TMap<Int32, String>()
        m3.add(1, "x")
        m3.add(2, "b")
        @Expect(false, m1 == m3)

        // equality false (different sizes)
        let m4 = TMap<Int32, String>()
        m4.add(1, "a")
        @Expect(false, m1 == m4)

        // order-independence for hashCode
        let m5 = TMap<Int32, String>()
        m5.add(2, "b")
        m5.add(1, "a")
        @Assert(h, m5.hashCode())
    }

    @TestCase
    func throwsOnWrongKeyType(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readMapBegin()).returns((TType.STRING, TType.STRING, Int32(1)))

        let e = @ExpectThrows[TException]({ TMap<Int32, String>.read(proto) })
        @Assert(true, e.getOrThrow().message.contains("Unexpected TMap Key Type"))
    }

    @TestCase
    func doNotThrowsOnWrongKeyTypeIfMapIsEmpty(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readMapBegin()).returns((TType.STRING, TType.STRING, Int32(0)))

        let map = TMap<Int32, String>.read(proto)
        @Assert(0, map.size)
    }

    @TestCase
    func throwsOnWrongValueType(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readMapBegin()).returns((TType.I32, TType.I32, Int32(1)))

        let e = @ExpectThrows[TException]({ TMap<Int32, String>.read(proto) })
        @Assert(true, e.getOrThrow().message.contains("Unexpected TMap Value Type"))
    }

    @TestCase
    func doNotThrowsOnWrongValueTypeIfMapIsEmpty(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readMapBegin()).returns((TType.I32, TType.I32, Int32(0)))

        let map = TMap<Int32, String>.read(proto)
        @Assert(0, map.size)
    }

    @TestCase
    func testToString(): Unit {
        let m = TMap<Int32, String>()
        m.add(10, "x")
        m.add(20, "y")
        @Assert("TMap[size=2]", m.toString())
    }

    @TestCase
    func testCompareAndEquals(): Unit {
        let bigger = TMap<Int32, String>()
        bigger.add(1, "a")
        bigger.add(2, "b")

        let smaller = TMap<Int32, String>()
        smaller.add(1, "a")

        @Assert(Ordering.GT, bigger.compare(smaller))
        @Assert(Ordering.LT, smaller.compare(bigger))
        @Assert(Ordering.EQ, bigger.compare(bigger))
        @Assert(Ordering.EQ, smaller.compare(smaller))
        @Assert(false, bigger != bigger)
        @Assert(true, bigger != smaller)
        @Assert(true, smaller != bigger)
        @Assert(false, smaller != smaller)
    }
}
