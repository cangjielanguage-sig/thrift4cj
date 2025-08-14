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
class TSetTest {
    @TestCase
    func basicCrud(): Unit {
        let set = TSet<TestElem>()
        @Assert(0, set.size)

        let e1 = TestElem(1)
        let e2 = TestElem(2)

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
        let set = TSet<TestElem>()
        for (i in 0..5) {
            set.add(TestElem(Int32(i)))
        }
        @Assert(5, set.size)

        var count = 0
        var sum: Int32 = 0
        for (e in set.iterator()) {
            count += 1
            sum += e.id
        }
        @Assert(set.size, count)
        // 0 + 1 + 2 + 3 + 4 = 10
        @Assert(10, sum)

        set.clear()
        @Assert(0, set.size)
    }

    @TestCase
    func constructorsAndBulkAdd(): Unit {
        let elems: Array<TestElem> = [TestElem(1), TestElem(2), TestElem(2)]
        let fromElements = TSet<TestElem>(elems)
        @Assert(2, fromElements.size)

        let withCapacity = TSet<TestElem>(Int64(8))
        withCapacity.add(all: elems)
        @Assert(2, withCapacity.size)
        @Expect(true, withCapacity.contains(TestElem(1)))
    }

    @TestCase
    func thriftReadWriteRoundtrip(): Unit {
        let original = TSet<TestElem>()
        original.add(TestElem(7))
        original.add(TestElem(9))

        let proto = mock<TProtocol>()

        @On(proto.writeSetBegin(Matchers.any(), Matchers.eq(2_i32))).returns()
        @On(proto.write(Matchers.eq(7_i32))).returns()
        @On(proto.write(Matchers.eq(9_i32))).returns()
        @On(proto.writeSetEnd()).returns()

        TSet<TestElem>.write(original, proto)

        @On(proto.readSetBegin()).returns((TType.I32, Int32(2)))
        @On(proto.readInt32()).returnsConsecutively([Int32(7), Int32(9)])
        @On(proto.readSetEnd()).returns()

        let decoded = TSet<TestElem>.read(proto)
        @Assert(2, decoded.size)
        @Expect(true, decoded.contains(TestElem(7)))
        @Expect(true, decoded.contains(TestElem(9)))
    }

    @TestCase
    func throwsOnWrongElementType(): Unit {
        let proto = mock<TProtocol>()
        @On(proto.readSetBegin()).returns((TType.STRING, Int32(1)))

        let e = @ExpectThrows[TException]({ TSet<TestElem>.read(proto) })
        @Assert("Unexpected TSet Element Type", e.getOrThrow().message)
    }
}

private class TestElem <: Equatable<TestElem> & Hashable & TSerializable<TestElem> {
    let id: Int32

    init(id: Int32) {
        this.id = id
    }

    public operator func ==(rhs: TestElem): Bool {
        this.id == rhs.id
    }

    public func hashCode(): Int64 {
        Int64(this.id)
    }

    public static func thriftType(): TType {
        TType.I32
    }
    public static func read(proto: TProtocol): TestElem {
        let _x: Int32 = proto.readInt32()
        TestElem(_x)
    }
    public static func write(value: TestElem, proto: TProtocol): Unit {
        proto.write(value.id)
    }
}
