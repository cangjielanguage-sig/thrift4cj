package thrift4cj_cangjie_benchmarks.jobs;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;
import org.apache.thrift.transport.TTransport;
import org.apache.thrift.protocol.TBinaryProtocol;
import org.apache.thrift.protocol.TProtocol;


public class BinaryProtocolByteWriteBenchmarkJob implements BenchmarkJob {

    private final TTransport transport;
    private final TProtocol protocol;
    private final byte[] bytebuf = new byte[32];

    public BinaryProtocolByteWriteBenchmarkJob() {
        try {
            transport = new AutoExpandingBufferWriteTransport(new TConfiguration(), 1024*1024, 1024);
            protocol = new TBinaryProtocol(transport);
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
        for (byte i = 0; i < 32; i++) {
            bytebuf[i] = i;
        }
    }

    @Override
    public void runIteration() {
        try {
            for (byte i = 0; i < bytebuf.length; i++) {
                protocol.writeByte(bytebuf[i]);
            }
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }
}
