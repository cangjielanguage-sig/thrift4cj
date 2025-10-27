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
import std.unittest.failExpect
import std.unittest.testmacro.Assert
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class TEndpointTransportTest {
    @TestCase
    func resetConsumedToDefaultOnZero(): Unit {
        let cfg = TConfiguration(100, 100)
        let tr = DummyEndpointTransport(config: cfg)
        tr.updateKnownMessageSize(50)
        // size == 0 resets to default(max)
        tr.updateKnownMessageSize(0)
        tr.ensureReadBytesAvailable(100)
    }

    @TestCase
    func ensureReadBytesAvailableThrowsOnOverconsume(): Unit {
        let cfg = TConfiguration(10, 100)
        let tr = DummyEndpointTransport(config: cfg)
        @ExpectThrows[TTransportException]({ tr.ensureReadBytesAvailable(11) })
    }

    @TestCase
    func updateKnownMessageSizePreservesConsumed(): Unit {
        let cfg = TConfiguration(20, 100)
        let tr = DummyEndpointTransport(config: cfg)
        tr.consume(5)
        tr.updateKnownMessageSize(15)
        tr.ensureReadBytesAvailable(10)
        @ExpectThrows[TTransportException]({ tr.ensureReadBytesAvailable(11) })
        @Assert(10_i64, tr.remaining())
        @Assert(15_i64, tr.known())
    }

    @TestCase
    func countConsumedThrowsWhenExceeded(): Unit {
        let cfg = TConfiguration(5, 100)
        let tr = DummyEndpointTransport(config: cfg)
        @ExpectThrows[TTransportException]({ tr.consume(6) })
    }

    @TestCase
    func getConfigurationAndFrameSizeAccessors(): Unit {
        let cfg = TConfiguration(100, 200)
        let tr = DummyEndpointTransport(config: cfg)
        // getters
        @Assert(200, tr.getMaxFrameSize())
        // setter updates underlying config
        tr.setMaxFrameSize(300)
        @Assert(300, tr.getMaxFrameSize())
        // getConfiguration returns the same config instance with updated values
        let got = tr.getConfiguration()
        @Assert(100, got.getMaxMessageSize())
        @Assert(300, got.getMaxFrameSize())
    }

    @TestCase
    func resetConsumedMessageSizeThrowsOnGrow(): Unit {
        let cfg = TConfiguration(100, 100)
        let tr = DummyEndpointTransport(config: cfg)
        tr.updateKnownMessageSize(50)
        @ExpectThrows[TTransportException]({ tr.resetTo(60_i64) })
    }
}

private class DummyEndpointTransport <: TEndpointTransport {
    public init(config!: ?TConfiguration = None) {
        super(config: config)
    }

    public override func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        0
    }

    public override func write(_: Data): Unit {}

    public override func flush(): Unit {}

    // Test helpers to access/provoke protected behavior
    public func consume(numBytes: Int64): Unit {
        countConsumedMessageBytes(numBytes)
    }
    public func remaining(): Int64 {
        remainingMessageSize
    }
    public func known(): Int64 {
        knownMessageSize
    }

    public func resetTo(newSize: Int64): Unit {
        resetConsumedMessageSize(newSize)
    }
}
