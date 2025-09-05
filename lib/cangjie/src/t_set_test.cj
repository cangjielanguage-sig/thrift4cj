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
import std.collection.HashSet
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class TSetTest {
    @TestCase
    func basicCrud(): Unit {
        let set = TSet<Int32>()
        @Expect(TType.SET, TSet<Int32>.thriftType())
        @Assert(0, set.size)

        let e1 = 1_i32
        let e2 = 2_i32

        @Expect(false, set.contains(e1))
        let added1 = set.add(e1)
        @Expect(true, added1)
        @Assert(1, set.size)
        @Expect(true, set.contains(e1))

        // Adding duplicate should not change size
        let addedAgain = set.add(e1)
        @Expect(false, addedAgain)
        @Assert(1, set.size)

        // Add another
        @Expect(true, set.add(e2))
        @Assert(2, set.size)

        // Remove existing
        @Expect(true, set.remove(e1))
        @Assert(1, set.size)
        @Expect(false, set.contains(e1))

        // Remove non-existing
        @Expect(false, set.remove(e1))
        @Assert(1, set.size)
    }

    @TestCase
    func clearAndIterate(): Unit {
        let set = TSet<Int32>()
        for (i in 0..5) {
            set.add(Int32(i))
        }
        @Assert(5, set.size)

        var count = 0
        var sum: Int32 = 0
        for (e in set.iterator()) {
            count += 1
            sum += e
        }
        @Assert(set.size, count)
        // 0 + 1 + 2 + 3 + 4 = 10
        @Assert(10, sum)

        set.clear()
        @Assert(0, set.size)
    }

    @TestCase
    func constructorsAndBulkAdd(): Unit {
        let elems: Array<Int32> = [1, 2, 2]
        let fromElements = TSet<Int32>(elems)
        @Assert(2, fromElements.size)

        let withCapacity = TSet<Int32>(Int64(8))
        withCapacity.add(all: elems)
        @Assert(2, withCapacity.size)
        @Expect(true, withCapacity.contains(1))
    }

    @TestCase
    func thriftReadWriteRoundtrip(): Unit {
        let original = TSet<Int32>()
        original.add(7)
        original.add(9)

        let proto = mock<TProtocol>()

        @On(proto.writeSetBegin(Matchers.any(), Matchers.eq(2_i32))).returns()
        @On(proto.writeInt32(Matchers.eq(7_i32))).returns()
        @On(proto.writeInt32(Matchers.eq(9_i32))).returns()
        @On(proto.writeSetEnd()).returns()

        original.write(proto)

        @On(proto.readSetBegin()).returns((TType.I32, Int32(2)))
        @On(proto.readInt32()).returnsConsecutively([Int32(7), Int32(9)])
        @On(proto.readSetEnd()).returns()

        let decoded = TSet<Int32>.read(proto)
        @Assert(2, decoded.size)
        @Expect(true, decoded.contains(7))
        @Expect(true, decoded.contains(9))
    }

    @TestCase
    func hashCodeAndEquality(): Unit {
        // empty hashCode branch
        let empty = TSet<Int32>()
        @Assert(0, empty.hashCode())

        // non-empty hashCode branch
        let s1 = TSet<Int32>()
        s1.add(1)
        s1.add(2)
        let h = s1.hashCode()
        @Expect(true, h == h)

        // equality true (same elements)
        let s2 = TSet<Int32>()
        s2.add(2)
        s2.add(1)
        @Expect(true, s1 == s2)

        // equality false (same size, different contents)
        let s3 = TSet<Int32>()
        s3.add(1)
        s3.add(3)
        @Expect(false, s1 == s3)

        // equality false (different sizes)
        let s4 = TSet<Int32>()
        s4.add(1)
        @Expect(false, s1 == s4)

        // order-independence for hashCode
        let s5 = TSet<Int32>()
        s5.add(2)
        s5.add(1)
        @Assert(h, s5.hashCode())
    }

    @TestCase
    func throwsOnWrongElementType(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readSetBegin()).returns((TType.STRING, Int32(1)))

        let e = @ExpectThrows[TException]({ TSet<Int32>.read(proto) })
        @Assert("Unexpected TSet Element Type", e.getOrThrow().message)
    }

    @TestCase
    func testToString(): Unit {
        let s = TSet<Int32>()
        s.add(7)
        s.add(9)
        @Assert("TSet[size=2]", s.toString())
    }

    @TestCase
    func testCompareAndEquals(): Unit {
        let bigger = TSet<Int32>()
        bigger.add(1)
        bigger.add(2)

        let smaller = TSet<Int32>()
        smaller.add(1)

        @Assert(Ordering.GT, bigger.compare(smaller))
        @Assert(Ordering.LT, smaller.compare(bigger))
        @Assert(Ordering.EQ, bigger.compare(bigger))
        @Assert(Ordering.EQ, smaller.compare(smaller))
        @Assert(false, bigger != bigger)
        @Assert(true, bigger != smaller)
        @Assert(true, smaller != bigger)
        @Assert(false, smaller != smaller)
    }

    @TestCase
    func constructorWithHashSet(): Unit {
        let hashSet = HashSet<Int32>()
        hashSet.add(1)
        hashSet.add(2)
        hashSet.add(3)

        let tSet = TSet<Int32>(hashSet)
        @Assert(3, tSet.size)
        @Expect(true, tSet.contains(1))
        @Expect(true, tSet.contains(2))
        @Expect(true, tSet.contains(3))
    }

    @TestCase
    func constructorWithEmptyHashSet(): Unit {
        let emptyHashSet = HashSet<Int32>()
        let tSet = TSet<Int32>(emptyHashSet)
        @Assert(0, tSet.size)
        @Expect(false, tSet.contains(1))
    }

    @TestCase
    func getStorageMethod(): Unit {
        let tSet = TSet<Int32>()
        tSet.add(1)
        tSet.add(2)

        let storage = tSet.getStorage()
        @Assert(2, storage.size)
        @Expect(true, storage.contains(1))
        @Expect(true, storage.contains(2))
    }

    @TestCase
    func getStorageWithEmptySet(): Unit {
        let tSet = TSet<Int32>()
        let storage = tSet.getStorage()
        @Assert(0, storage.size)
        @Expect(false, storage.contains(1))
    }

    @TestCase
    func getStorageReturnsSameInstance(): Unit {
        let tSet = TSet<Int32>()
        tSet.add(1)

        let storage1 = tSet.getStorage()
        let storage2 = tSet.getStorage()

        // They should be the same instance
        @Expect(true, refEq(storage1, storage2))

        // Modifying the returned storage should affect the TSet
        storage1.add(2)
        @Assert(2, tSet.size)
        @Expect(true, tSet.contains(2))
    }
}
