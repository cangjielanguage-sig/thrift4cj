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
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.env.getTempDirectory

@Test
class TFileTransportTest {
    @TestCase
    func writeThenReadRoundtrip(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            let data = "hello".toData()
            tr.write(data)
            // rewind and read back
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            let read = Array(5, repeat: 0_u8)
            let bytesRead = tr.read(read, 0, 5)
            @Expect(5_i64, bytesRead)
            @Expect(data, Data(read.slice(0, bytesRead)))
        }
    }

    @TestCase
    func readAllThrowsOnShortFile(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            tr.write("abc".toData())
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            @ExpectThrows[TTransportException]({
                tr.readAll(Array(4, repeat: 0_u8), 0, 4)
            })
        }
    }

    @TestCase
    func readOnEmptyReturnsEmpty(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            let read = Array(1, repeat: 0_u8)
            let bytesRead = tr.read(read, 0, 1)
            @Assert(0_i64, bytesRead)
        }
    }

    @TestCase
    func closeClosesUnderlying(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            tr.close()
            @Expect(true, !tr.isOpen())
        }
    }

    @TestCase
    func constructorWithFilenameThrows(): Unit {
        let ex = @ExpectThrows[TTransportException]({
            TFileTransport("/tmp/nonexistent/path/file.txt")
        })
        @Expect(TTransportException.NOT_OPEN, ex.getOrThrow().getType())
        @Expect("Failed to open file", ex.getOrThrow().message)
    }

    @TestCase
    func constructorWithFilenameAndConfigThrows(): Unit {
        let ex = @ExpectThrows[TTransportException]({
            TFileTransport(TConfiguration(), "/tmp/nonexistent/path/with/config.txt")
        })
        @Expect(TTransportException.NOT_OPEN, ex.getOrThrow().getType())
        @Expect("Failed to open file", ex.getOrThrow().message)
    }
    @TestCase
    func constructorWithPathThrows(): Unit {
        let ex = @ExpectThrows[TTransportException]({
            TFileTransport(Path("/tmp/nonexistent/path/file.txt"))
        })
        @Expect(TTransportException.NOT_OPEN, ex.getOrThrow().getType())
        @Expect("Failed to open file", ex.getOrThrow().message)
    }

    @TestCase
    func constructorWithPathAndConfigThrows(): Unit {
        let ex = @ExpectThrows[TTransportException]({
            TFileTransport(TConfiguration(), Path("/tmp/nonexistent/path/with/config.txt"))
        })
        @Expect(TTransportException.NOT_OPEN, ex.getOrThrow().getType())
        @Expect("Failed to open file", ex.getOrThrow().message)
    }

    @TestCase
    func constructorWithFilenameSuccess(): Unit {
        // Test successful filename constructor
        let filename = getTempDirectory().join("test_file_transport.tmp")
        let tr = TFileTransport(filename)
        @Expect(true, tr.isOpen())
        tr.close()
    }

    @TestCase
    func constructorWithPathSuccess(): Unit {
        let p = getTempDirectory().join("tft_path_success.tmp")
        let tr = TFileTransport(p)
        @Expect(true, tr.isOpen())
        tr.close()
    }

    @TestCase
    func readWithZeroSize(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            tr.write("hello".toData())
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            let read = Array(0, repeat: 0_u8)
            let bytesRead = tr.read(read, 0, 0)
            @Expect(0_i64, bytesRead)
        }
    }

    @TestCase
    func readWithNegativeSize(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            tr.write("hello".toData())
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            let read = Array(10, repeat: 0_u8)
            let bytesRead = tr.read(read, 0, -1)
            @Expect(0_i64, bytesRead)
        }
    }

    @TestCase
    func writeEmptyIsNoop(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            tr.write(Data())
            // Should not throw, just return
            @Expect(true, tr.isOpen())
        }
    }

    @TestCase
    func flushKeepsTransportOpen(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            tr.write("hello".toData())
            tr.flush()
            // flush should not throw, just complete
            @Expect(true, tr.isOpen())
        }
    }

    @TestCase
    func readAfterFileCloseReturnsEmpty(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            tr.write("hello".toData())
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            // Close the file to cause read exception
            tmp.close()
            let read = Array(5, repeat: 0_u8)
            let bytesRead = tr.read(read, 0, 5)
            @Assert(0_i64, bytesRead)
        }
    }

    @TestCase
    func writeAfterFileCloseThrows(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            // Close the file to cause write exception
            tmp.close()
            @AssertThrows[TTransportException]({
                tr.write("hello".toData())
            })
        }
    }

    @TestCase
    func flushAfterFileCloseClosesTransport(): Unit {
        try (tmp = File.createTemp(getTempDirectory())) {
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
        try (tmp = File.createTemp(getTempDirectory())) {
            let tr = TFileTransport(tmp)
            tr.write("hello".toData())
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            let read = Array(3, repeat: 0_u8)
            let bytesRead = tr.read(read, 0, 3)
            @Expect(3_i64, bytesRead)
            @Expect("hel".toData(), Data(read.slice(0, bytesRead)))
        }
    }

    @TestCase
    func testMaxMessageSize(): Unit {
        // Test with custom configuration
        let config = TConfiguration()
        config.setMaxMessageSize(1000)

        try (tmp = File.createTemp(getTempDirectory())) {
            let transport = TFileTransport(config, tmp)
            let maxSize = transport.getConfiguration().getMaxMessageSize()
            @Assert(maxSize, 1000)

            // Test that we can write data up to max size
            let largeData: Data = Data(maxSize) {i => UInt8(i % 256)}
            transport.write(largeData)

            // Test that reading beyond max size throws exception
            _ = tmp.seek(SeekPosition.Begin(0_i64))
            let exception = @ExpectThrows[TTransportException]({ 
                let read = Array((maxSize + 1), repeat: 0_u8)
                transport.read(read, 0, (maxSize + 1)) 
            })
            @Assert(exception.getOrThrow().getType(), TTransportException.MESSAGE_SIZE_LIMIT)
        }
    }

    @TestCase
    func testConstructorWithFileAndConfiguration(): Unit {
        let config = TConfiguration()
        config.setMaxMessageSize(500)
        config.setMaxFrameSize(100)

        try (tmp = File.createTemp(getTempDirectory())) {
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

        let filename = getTempDirectory().join("test_config_file.tmp")
        let transport = TFileTransport(config, filename)
        @Assert(transport.getConfiguration().getMaxMessageSize(), 1000)
        @Assert(transport.getConfiguration().getMaxFrameSize(), 200)
        @Assert(transport.isOpen(), true)
    }
}
