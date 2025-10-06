package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TCompactProtocol;
import org.apache.thrift.protocol.TJSONProtocol;
import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.AutoExpandingBufferReadTransport;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;

public class CompactProtocolBenchmarkJob extends AbstractProtocolReadWriteJob<TJSONProtocol> {

    public CompactProtocolBenchmarkJob() {
        super();
    }

    @Override
    protected TProtocol createWriteProtocolInstance(AutoExpandingBufferWriteTransport writeTransport) {
        try {
            return new TCompactProtocol.Factory().getProtocol(writeTransport);
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }

    @Override
    protected TProtocol createReadProtocolInstance(AutoExpandingBufferReadTransport readTransport) {
        try {
            return new TCompactProtocol.Factory().getProtocol(readTransport);
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }
}
