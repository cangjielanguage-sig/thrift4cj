package thrift4cj_cangjie_benchmarks.jobs;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;
import org.apache.thrift.transport.TTransport;
import org.apache.thrift.protocol.TBinaryProtocol;
import org.apache.thrift.protocol.TProtocol;


public class BinaryProtocolBenchmarkJob implements BenchmarkJob {

    private final TTransport transport;
    private final TProtocol protocol;

    private final GeoLocation locationBJ;

    public BinaryProtocolBenchmarkJob() {
        try {
            transport = new AutoExpandingBufferWriteTransport(new TConfiguration(), 1024*1024, 1024);
            protocol = new TBinaryProtocol(transport);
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
