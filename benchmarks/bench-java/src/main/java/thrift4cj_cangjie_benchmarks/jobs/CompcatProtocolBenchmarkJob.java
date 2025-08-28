package thrift4cj_cangjie_benchmarks.jobs;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.protocol.TBinaryProtocol;
import org.apache.thrift.protocol.TCompactProtocol;
import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;
import org.apache.thrift.transport.TTransport;


public class CompcatProtocolBenchmarkJob implements BenchmarkJob {

    private final TTransport transport;
    private final TProtocol protocol;

    private final GeoLocation locationBJ;

    public CompcatProtocolBenchmarkJob() {
        try {
            transport = new AutoExpandingBufferWriteTransport(new TConfiguration(), 1024*1024, 1024);
            protocol = new TCompactProtocol.Factory().getProtocol(transport);
            locationBJ = new GeoLocation(39.9042, 116.4074);
            locationBJ.setCity("Beijing");
            locationBJ.setCountryCode(CountryCode.CN);
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }

    @Override
    public void runIteration() {
        try {
            locationBJ.write(protocol);
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }
}