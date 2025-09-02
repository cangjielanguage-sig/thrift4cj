package gen_test.enums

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

@Test
class ExampleEnumsTest {
    @TestCase
    func testEnumRawValues(): Unit {
        @Assert(fb_status.DEAD.rawValue, 0)
        @Assert(fb_status.ALIVE.rawValue, 2)
        @Assert(fb_status.WARNING.rawValue, 5)
    }

    @TestCase
    func testFindByValue(): Unit {
        let alive = fb_status.findByValue(2)
        @Assert(alive, Some(fb_status.ALIVE))
        @Assert(fb_status.findByValue(99), None)
    }
}
