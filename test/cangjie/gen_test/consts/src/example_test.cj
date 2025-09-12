package gen_test

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.HashSet
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import gen_test.consts.* // cjlint-ignore !G.PKG.01 // Avoid using the wildcard '*' in the import declaration 'gen_test.consts'.
import thrift4cj.* // cjlint-ignore !G.PKG.01 // Avoid using the wildcard '*' in the import declaration

@Test
class ExampleConstantsTest {
    @TestCase
    func testPrimitiveConstants(): Unit {
        @Assert(FEATURE_ENABLED, true)
        @Assert(TINY_NUMBER, Int8(127))
        @Assert(SMALL_NUMBER, Int16(32767))
        @Assert(MAX_USERS, Int32(100))
        @Assert(BIG_NUMBER, Int64(9223372036854775807))
        @Assert(PI, Float64(3.141593))
        @Assert(APP_NAME, "CalculatorService")
        @Assert(SECRET_KEY, Data("secretkey123"))
    }

    @TestCase
    func testEnumConstant(): Unit {
        @Assert(DEFAULT_STATUS, Thrift_Status.ACTIVE)
    }

    @TestCase
    func testCollectionConstants(): Unit {
        @Assert(LUCKY_NUMBERS, TList<Int32>([Int32(7), Int32(13), Int32(21), Int32(42)]))
        @Assert(SUPPORTED_LANGUAGES, TList<String>(["English", "Chinese", "Japanese"]))
        @Assert(VALID_EXTENSIONS, TSet<String>(["jpg", "png", "gif", "webp"]))
        @Assert(PRIME_NUMBERS, TSet<Int32>([Int32(2), Int32(3), Int32(5), Int32(7), Int32(11), Int32(13)]))
    }

    @TestCase
    func testMapAndNestedConstants(): Unit {
        @Assert(ERROR_CODES.get("SUCCESS"), Some(0i32))
        @Assert(ERROR_CODES.get("NOT_FOUND"), Some(404i32))
        @Assert(CONFIG_DEFAULTS.get("host"), Some("localhost"))
        @Assert(CONFIG_DEFAULTS.get("protocol"), Some("https"))
        @Assert(STATUS_MESSAGES.get(2), Some("Completed"))

        // nested
        // Validate the entire nested matrix to avoid list indexing API differences
        @Assert(
            MATRIX_2D,
            TList<TList<Int32>>([
                TList<Int32>([Int32(1), Int32(2), Int32(3)]),
                TList<Int32>([Int32(4), Int32(5), Int32(6)]),
                TList<Int32>([Int32(7), Int32(8), Int32(9)])
            ])
        )
        @Assert(GROUPS.get("admins").getOrThrow(), TList<String>(["alice", "bob"]))
    }
}
