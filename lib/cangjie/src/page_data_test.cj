package thrift4cj

import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class PageDataTest {
    @TestCase
    public func testDefaultConstructor(): Unit {
        // Test constructor with arraySize only
        let pageData = PageData(1024)

        @Assert(0, pageData.readPosition)
        @Assert(0, pageData.writePosition)
        @Assert(1024, pageData.storage.size)

        // Verify storage is initialized with zeros
        for (i in 0..pageData.storage.size) {
            @Assert(0u8, pageData.storage[i])
        }
    }

    @TestCase
    public func testConstructorWithArray(): Unit {
        // Test constructor with arraySize and initial array
        let initialArray = [1u8, 2u8, 3u8, 4u8, 5u8]
        let pageData = PageData(1024, initialArray)

        @Assert(0, pageData.readPosition)
        @Assert(5, pageData.writePosition)
        @Assert(1024, pageData.storage.size)

        // Verify initial data was copied correctly
        for (i in 0..5) {
            @Assert(initialArray[i], pageData.storage[i])
        }

        // Verify remaining storage is zeroed
        for (i in 5..pageData.storage.size) {
            @Assert(0u8, pageData.storage[i])
        }
    }

    @TestCase
    public func testConstructorWithArrayExactSize(): Unit {
        // Test constructor when arraySize equals array.size
        let initialArray = [1u8, 2u8, 3u8]
        let pageData = PageData(3, initialArray)

        @Assert(0, pageData.readPosition)
        @Assert(3, pageData.writePosition)
        @Assert(3, pageData.storage.size)

        // Verify all data was copied correctly
        for (i in 0..3) {
            @Assert(initialArray[i], pageData.storage[i])
        }
    }

    @TestCase
    public func testConstructorWithArraySizeTooSmall(): Unit {
        // Test constructor when arraySize is less than array.size - should throw exception
        let initialArray = [1u8, 2u8, 3u8, 4u8, 5u8]

        let ex = @ExpectThrows[IllegalArgumentException]({
            PageData(3, initialArray)
        })
    }

    @TestCase
    public func testReset(): Unit {
        // Test reset functionality
        let initialArray = [1u8, 2u8, 3u8, 4u8, 5u8]
        let pageData = PageData(1024, initialArray)

        // Verify initial state
        @Assert(0, pageData.readPosition)
        @Assert(5, pageData.writePosition)

        // Reset and verify
        pageData.reset()
        @Assert(0, pageData.readPosition)
        @Assert(0, pageData.writePosition)

        // Verify storage data is still there (reset only affects positions)
        for (i in 0..5) {
            @Assert(initialArray[i], pageData.storage[i])
        }
    }

    @TestCase
    public func testPositionTracking(): Unit {
        // Test that positions can be modified independently
        let pageData = PageData(1024)

        // Modify positions
        pageData.readPosition = 10
        pageData.writePosition = 20

        @Assert(10, pageData.readPosition)
        @Assert(20, pageData.writePosition)

        // Reset and verify
        pageData.reset()
        @Assert(0, pageData.readPosition)
        @Assert(0, pageData.writePosition)
    }

    @TestCase
    public func testStorageAccess(): Unit {
        // Test that storage can be accessed and modified
        let pageData = PageData(1024)

        // Write some data to storage
        pageData.storage[0] = 42u8
        pageData.storage[100] = 255u8
        pageData.storage[1023] = 128u8

        @Assert(42u8, pageData.storage[0])
        @Assert(255u8, pageData.storage[100])
        @Assert(128u8, pageData.storage[1023])

        // Verify other positions are still zero
        @Assert(0u8, pageData.storage[1])
        @Assert(0u8, pageData.storage[99])
        @Assert(0u8, pageData.storage[1022])
    }

    @TestCase
    public func testEmptyArrayConstructor(): Unit {
        // Test constructor with empty array
        let emptyArray = Array<Byte>()
        let pageData = PageData(1024, emptyArray)

        @Assert(0, pageData.readPosition)
        @Assert(0, pageData.writePosition)
        @Assert(1024, pageData.storage.size)

        // Verify all storage is zeroed
        for (i in 0..pageData.storage.size) {
            @Assert(0u8, pageData.storage[i])
        }
    }

    @TestCase
    public func testLargeArrayConstructor(): Unit {
        // Test constructor with large array
        let largeArray = Array<Byte>(1000, repeat: 42u8)
        let pageData = PageData(2000, largeArray)

        @Assert(0, pageData.readPosition)
        @Assert(1000, pageData.writePosition)
        @Assert(2000, pageData.storage.size)

        // Verify data was copied correctly
        for (i in 0..1000) {
            @Assert(42u8, pageData.storage[i])
        }

        // Verify remaining storage is zeroed
        for (i in 1000..2000) {
            @Assert(0u8, pageData.storage[i])
        }
    }

    @TestCase
    public func testZeroSizeConstructor(): Unit {
        // Test constructor with zero arraySize
        let pageData = PageData(0)

        @Assert(0, pageData.readPosition)
        @Assert(0, pageData.writePosition)
        @Assert(0, pageData.storage.size)
    }

    @TestCase
    public func testZeroSizeWithEmptyArray(): Unit {
        // Test constructor with zero arraySize and empty array
        let emptyArray = Array<Byte>()
        let pageData = PageData(0, emptyArray)

        @Assert(0, pageData.readPosition)
        @Assert(0, pageData.writePosition)
        @Assert(0, pageData.storage.size)
    }

    @TestCase
    public func testMultipleResets(): Unit {
        // Test multiple reset calls
        let initialArray = [1u8, 2u8, 3u8]
        let pageData = PageData(1024, initialArray)

        // Modify positions
        pageData.readPosition = 50
        pageData.writePosition = 100

        // First reset
        pageData.reset()
        @Assert(0, pageData.readPosition)
        @Assert(0, pageData.writePosition)

        // Modify again
        pageData.readPosition = 200
        pageData.writePosition = 300

        // Second reset
        pageData.reset()
        @Assert(0, pageData.readPosition)
        @Assert(0, pageData.writePosition)
    }

    @TestCase
    public func testStorageModificationAfterReset(): Unit {
        // Test that storage can be modified after reset
        let pageData = PageData(1024)

        // Write some data
        pageData.storage[0] = 100u8
        pageData.writePosition = 1

        // Reset
        pageData.reset()

        // Verify positions are reset but storage is unchanged
        @Assert(0, pageData.readPosition)
        @Assert(0, pageData.writePosition)
        @Assert(100u8, pageData.storage[0])

        // Write new data
        pageData.storage[1] = 200u8
        pageData.writePosition = 2

        @Assert(200u8, pageData.storage[1])
        @Assert(2, pageData.writePosition)
    }
}
