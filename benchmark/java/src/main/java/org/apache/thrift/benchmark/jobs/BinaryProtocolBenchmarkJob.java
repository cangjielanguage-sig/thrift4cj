package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TBinaryProtocol;
import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.AutoExpandingBufferReadTransport;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;

public class BinaryProtocolBenchmarkJob extends AbstractProtocolReadWriteJob<TBinaryProtocol> {

    public BinaryProtocolBenchmarkJob() {
        super();
    }

    @Override
    protected TProtocol createWriteProtocolInstance(AutoExpandingBufferWriteTransport writeTransport) {
        try {
            return new TBinaryProtocol(writeTransport);
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }

    @Override
    protected TProtocol createReadProtocolInstance(AutoExpandingBufferReadTransport readTransport) {
        try {
            return new TBinaryProtocol(readTransport);
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }
}
