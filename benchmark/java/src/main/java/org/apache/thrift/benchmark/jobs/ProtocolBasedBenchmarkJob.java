package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TProtocol;

public abstract class ProtocolBasedBenchmarkJob implements BenchmarkJob {

    protected final TProtocol writeProtocol;

    public ProtocolBasedBenchmarkJob(TProtocol writeProtocol) {
        this.writeProtocol = writeProtocol;
    }

    public String getProtocolName() {
        return writeProtocol.getClass().getSimpleName();
    }

    public String getTransportName() {
        return writeProtocol.getTransport().getClass().getSimpleName();
    }
}
