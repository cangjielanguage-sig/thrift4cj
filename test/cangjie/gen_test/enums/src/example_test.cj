package gen_test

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
import gen_test.enums.* // cjlint-ignore !G.PKG.01 // Avoid using the wildcard '*' in the import declaration 'gen_test.consts'.

@Test
class ExampleEnumsTest {
    @TestCase
    func testEnumRawValues(): Unit {
        @Assert(Thrift_fb_status.DEAD.rawValue, 0)
        @Assert(Thrift_fb_status.ALIVE.rawValue, 2)
        @Assert(Thrift_fb_status.WARNING.rawValue, 5)
    }

    @TestCase
    func testFindByValue(): Unit {
        let alive = Thrift_fb_status.findByValue(2)
        @Assert(alive, Some(Thrift_fb_status.ALIVE))
        @Assert(Thrift_fb_status.findByValue(99), None)
    }
}
