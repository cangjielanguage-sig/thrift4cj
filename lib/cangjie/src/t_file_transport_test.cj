package thrift4cj

import std.fs.File
import std.fs.OpenMode
import std.fs.Path
import std.io.SeekPosition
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
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class TFileTransportTest {
    @TestCase
    func writeThenReadRoundtrip(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            let data = "hello".toArray()
            tr.write(data)
            // rewind and read back
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            let read = tr.read(5)
            @Expect(data, read)
        }
    }

    @TestCase
    func readAllThrowsOnShortFile(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            tr.write("abc".toArray())
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            @AssertThrows[TTransportException]({
                _ = tr.readAll(5)
            })
        }
    }

    @TestCase
    func readOnEmptyReturnsEmpty(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            let read = tr.read(1)
            @Assert(0, read.size)
        }
    }

    @TestCase
    func closeClosesUnderlying(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            tr.close()
            @Expect(true, !tr.isOpen())
        }
    }

    @TestCase
    func constructorWithFilename(): Unit {
        @AssertThrows[TTransportException]({
            let tr = TFileTransport("/tmp/nonexistent/path/file.txt")
        })
    }

    @TestCase
    func constructorWithFilenameSuccess(): Unit {
        // Test successful filename constructor
        let filename = "./target/test_file_transport.tmp"
        let tr = TFileTransport(filename)
        @Expect(true, tr.isOpen())
        tr.close()
        // Clean up the test file
        try {
            let cleanupFile = File(filename, OpenMode.ReadWrite)
            cleanupFile.close()
        } catch (_: Exception) {}
    }

    @TestCase
    func readWithZeroSize(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            tr.write("hello".toArray())
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            let read = tr.read(0)
            @Assert(0, read.size)
        }
    }

    @TestCase
    func readWithNegativeSize(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            tr.write("hello".toArray())
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            let read = tr.read(-1)
            @Assert(0, read.size)
        }
    }

    @TestCase
    func writeEmptyData(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            tr.write(Data())
            // Should not throw, just return
            @Expect(true, tr.isOpen())
        }
    }

    @TestCase
    func flushMethod(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            tr.write("hello".toArray())
            tr.flush()
            // flush should not throw, just complete
            @Expect(true, tr.isOpen())
        }
    }

    @TestCase
    func readWithExceptionHandling(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            tr.write("hello".toArray())
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            // Close the file to cause read exception
            tmp.close()
            let read = tr.read(5)
            @Assert(0, read.size)
        }
    }

    @TestCase
    func writeWithExceptionHandling(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            // Close the file to cause write exception
            tmp.close()
            @AssertThrows[TTransportException]({
                tr.write("hello".toArray())
            })
        }
    }

    @TestCase
    func flushWithExceptionHandling(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            // Close the file to cause flush exception
            tmp.close()
            tr.flush()
            // Should not throw, just silently handle exception
            @Expect(true, !tr.isOpen())
        }
    }

    @TestCase
    func readPartialData(): Unit {
        try (tmp = File.createTemp(Path("target"))) {
            let tr = TFileTransport(tmp)
            tr.write("hello".toArray())
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            let read = tr.read(3)
            @Assert(3, read.size)
            @Expect("hel".toArray(), read)
        }
    }

    @TestCase
    func testMaxMessageSize(): Unit {
        // Test with custom configuration
        let config = TConfiguration()
        config.setMaxMessageSize(1000)

        try (tmp = File.createTemp(Path("target"))) {
            let transport = TFileTransport(config, tmp)
            let maxSize = transport.getConfiguration().getMaxMessageSize()
            @Assert(maxSize, 1000)

            // Test that we can write data up to max size
            let largeData = Array<UInt8>(maxSize) {i => UInt8(i % 256)}
            transport.write(largeData)

            // Test that reading beyond max size throws exception
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            let exception = @ExpectThrows[TTransportException]({ 
                transport.read(Int32(maxSize + 1)) 
            })
            @Assert(exception.getOrThrow().getType(), TTransportException.MESSAGE_SIZE_LIMIT)
        }
    }

    @TestCase
    func testConstructorWithFileAndConfiguration(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(500)
        config.setMaxFrameSize(100)

        try (tmp = File.createTemp(Path("target"))) {
            let transport = TFileTransport(config, tmp)
            @Assert(transport.getConfiguration().getMaxMessageSize(), 500)
            @Assert(transport.getConfiguration().getMaxFrameSize(), 100)
            @Assert(transport.isOpen(), true)
        }
    }

    @TestCase
    func testConstructorWithFilenameAndConfiguration(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(1000)
        config.setMaxFrameSize(200)

        let filename = "test_config_file.tmp"
        try {
            let transport = TFileTransport(config, filename)
            @Assert(transport.getConfiguration().getMaxMessageSize(), 1000)
            @Assert(transport.getConfiguration().getMaxFrameSize(), 200)
            @Assert(transport.isOpen(), true)

            // Clean up
            transport.close()
            let cleanupFile = File(filename, OpenMode.ReadWrite)
            cleanupFile.close()
        } catch (_: Exception) {
            // File might not exist, that's OK for this test
        }
    }
}
