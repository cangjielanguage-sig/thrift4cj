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
import std.collection.ArrayList

@Test
class TListTest {
    @TestCase
    func testThriftType(): Unit {
        @Expect(TType.LIST, TList<Int32>.thriftType())
    }

    @TestCase
    func testInit(): Unit {
        let list = TList<Int32>()
        @Assert(0, list.size)
    }

    @TestCase
    func testAddContainsClear(): Unit {
        let list = TList<Int32>()

        let e1 = 1_i32
        let e2 = 2_i32
        let e3 = 1_i32

        @Expect(false, list.contains(e1))
        @Expect(false, list.contains(e2))
        @Expect(false, list.contains(e3))

        list.add(e1)
        @Assert(1, list.size)
        @Expect(true, list.contains(e1))
        @Expect(false, list.contains(e2))
        @Expect(true, list.contains(e3))

        list.add(e2)
        @Assert(2, list.size)
        @Expect(true, list.contains(e1))
        @Expect(true, list.contains(e2))
        @Expect(true, list.contains(e3))

        list.add(e3)
        @Assert(3, list.size)
        @Expect(true, list.contains(e1))
        @Expect(true, list.contains(e2))
        @Expect(true, list.contains(e3))

        list.clear()
        @Assert(0, list.size)
        @Expect(false, list.contains(e1))
        @Expect(false, list.contains(e2))
        @Expect(false, list.contains(e3))
    }

    @TestCase
    func constructorsAndBulkAdd(): Unit {
        let elems: Array<Int32> = [1, 2, 1]
        let fromElements = TList<Int32>(elems)
        @Assert(3, fromElements.size)

        let withCapacity = TList<Int32>(Int64(8))
        withCapacity.add(all: elems)
        @Assert(3, withCapacity.size)
        @Expect(true, withCapacity.contains(1))
        @Expect(true, withCapacity.contains(2))
    }

    @TestCase
    func thriftReadWrite(): Unit {
        let original = TList<Int32>()
        original.add(7)
        original.add(9)
        original.add(7)

        let proto = mock<TProtocol>()

        @On(proto.writeListBegin(Matchers.any(), Matchers.eq(3_i32))).returns()
        @On(proto.writeInt32(Matchers.eq(7_i32))).returns()
        @On(proto.writeInt32(Matchers.eq(9_i32))).returns()
        @On(proto.writeListEnd()).returns()

        original.write(proto)

        @On(proto.readListBegin()).returns((TType.I32, Int32(3)))
        @On(proto.readInt32()).returnsConsecutively([Int32(7), Int32(9), Int32(7)])
        @On(proto.readListEnd()).returns()

        let decoded = TList<Int32>.read(proto)
        @Assert(3, decoded.size)
        @Expect(true, decoded.contains(7))
        @Expect(true, decoded.contains(9))
        @Expect(true, decoded.contains(7))
    }

    @TestCase
    func throwsOnWrongElementType(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readListBegin()).returns((TType.STRING, Int32(1)))

        let e = @ExpectThrows[TException]({ TList<Int32>.read(proto) })
        @Assert("Unexpected TList Element Type", e.getOrThrow().message)
    }

    @TestCase
    func testHashCode(): Unit {
        let tlist = TList<Int32>([3, 1, 5])
        @Assert(-7046029254386353124, tlist.hashCode())
    }

    @TestCase
    func testEquality(): Unit {
        let tlist = TList<Int32>([3, 1, 5])
        @Assert(true, tlist == TList<Int32>([3, 1, 5]))
        @Assert(false, tlist == TList<Int32>([1, 3, 5]))
        @Assert(false, tlist == TList<Int32>([3, 1, 5, 6]))
    }

    @TestCase
    func testToString(): Unit {
        let lst = TList<Int32>()
        lst.add(7)
        lst.add(9)
        lst.add(7)
        @Assert("TList[size=3]", lst.toString())
    }

    @TestCase
    func testCompareAndEquals(): Unit {
        let bigger = TList<Int32>([1, 2, 3])
        let smaller = TList<Int32>([1])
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
    func constructorWithArrayList(): Unit {
        let arrayList = ArrayList<Int32>()
        arrayList.add(1)
        arrayList.add(2)
        arrayList.add(3)

        let tList = TList<Int32>(arrayList)
        @Assert(3, tList.size)
        @Expect(true, tList.contains(1))
        @Expect(true, tList.contains(2))
        @Expect(true, tList.contains(3))
    }

    @TestCase
    func constructorWithEmptyArrayList(): Unit {
        let emptyArrayList = ArrayList<Int32>()
        let tList = TList<Int32>(emptyArrayList)
        @Assert(0, tList.size)
        @Expect(false, tList.contains(1))
    }

    @TestCase
    func getStorageMethod(): Unit {
        let tList = TList<Int32>()
        tList.add(1)
        tList.add(2)

        let storage = tList.getStorage()
        @Assert(2, storage.size)
        @Expect(true, storage.contains(1))
        @Expect(true, storage.contains(2))
    }

    @TestCase
    func getStorageWithEmptyList(): Unit {
        let tList = TList<Int32>()
        let storage = tList.getStorage()
        @Assert(0, storage.size)
        @Expect(false, storage.contains(1))
    }

    @TestCase
    func getStorageReturnsSameInstance(): Unit {
        let tList = TList<Int32>()
        tList.add(1)

        let storage1 = tList.getStorage()
        let storage2 = tList.getStorage()

        // They should be the same instance
        @Expect(true, refEq(storage1, storage2))

        // Modifying the returned storage should affect the TList
        storage1.add(2)
        @Assert(2, tList.size)
        @Expect(true, tList.contains(2))
    }
}
