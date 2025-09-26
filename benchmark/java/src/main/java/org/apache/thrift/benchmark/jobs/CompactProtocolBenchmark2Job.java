package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.protocol.TBinaryProtocol;
import org.apache.thrift.protocol.TCompactProtocol;
import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;
import org.apache.thrift.transport.TTransport;

public class CompactProtocolBenchmark2Job implements BenchmarkJob {

    private final TTransport transport;
    private final TProtocol protocol;

    private long i64value = 2000000000;

    public CompactProtocolBenchmark2Job() {
        try {
            transport = new AutoExpandingBufferWriteTransport(new TConfiguration(), 1024*1024, 1024);
            protocol = new TCompactProtocol.Factory().getProtocol(transport);
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }

    @Override
    public void runIteration() {
        try {
            protocol.writeI64(i64value);
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }
}
