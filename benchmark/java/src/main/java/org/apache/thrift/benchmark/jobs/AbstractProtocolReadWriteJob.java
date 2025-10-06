package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.AutoExpandingBufferReadTransport;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;
import org.apache.thrift.transport.TTransport;
import org.apache.thrift.transport.TTransportException;

public abstract class AbstractProtocolReadWriteJob<T extends TProtocol> implements BenchmarkJob {

    private static final int BUFFER_SIZE = 1024 * 1024; // 1Mb
    private static final int STRUCTURES_LENGTH = 10;

    private final AutoExpandingBufferWriteTransport writeTransport;
    private final AutoExpandingBufferReadTransport readTransport;
    private final WriteTransportReader writeTransportReader;

    private final TProtocol writeProtocol;
    private final TProtocol readProtocol;

    private final GeoLocation[] locationsToWrite = new GeoLocation[STRUCTURES_LENGTH];

    protected AbstractProtocolReadWriteJob() {
        try {
            writeTransport = new AutoExpandingBufferWriteTransport(new TConfiguration(), BUFFER_SIZE, 0);
            writeTransportReader = new WriteTransportReader(writeTransport);
            readTransport = new AutoExpandingBufferReadTransport(new TConfiguration(), BUFFER_SIZE);
            writeProtocol = createWriteProtocolInstance(writeTransport);
            readProtocol = createReadProtocolInstance(readTransport);

            for (int i = 0; i < locationsToWrite.length; i++) {
                GeoLocation locationBJ = new GeoLocation(39.9042, 116.4074);
                locationBJ.setCity("Beijing" + i);
                locationBJ.setCountryCode(CountryCode.CN);
                locationsToWrite[i] = locationBJ;
            }
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }

    @Override
    public void runIteration() {
        for (int k = 0; k < 100; k++) {
            try {
                int lengthBeforeWrite = writeTransport.getLength();
                for (GeoLocation geoLocation : locationsToWrite) {
                    geoLocation.write(writeProtocol);
                }

                readTransport.fill(writeTransportReader, writeTransportReader.getLengthToRead());

                // for readTransport, we need skip last (already read) bytes and seek to actual, recently wrritten data
                readTransport.consumeBuffer(lengthBeforeWrite);

                for (int i = 0; i < locationsToWrite.length; i++) {
                    GeoLocation location = new GeoLocation();
                    location.read(readProtocol);
                }
            } catch (Throwable t) {
                throw new RuntimeException(t);
            }
        }
    }

    abstract protected TProtocol createWriteProtocolInstance(AutoExpandingBufferWriteTransport writeTransport);

    abstract protected TProtocol createReadProtocolInstance(AutoExpandingBufferReadTransport readTransport);

    private static class WriteTransportReader extends TTransport {

        private AutoExpandingBufferWriteTransport writeTransport;

        WriteTransportReader(AutoExpandingBufferWriteTransport writeTransport) {
            this.writeTransport = writeTransport;
        }

        public int getLengthToRead() {
            return writeTransport.getLength();
        }

        @Override
        public boolean isOpen() {
            return writeTransport.isOpen();
        }

        @Override
        public void open() throws TTransportException {
        }

        @Override
        public void close() {
        }

        @Override
        public int read(byte[] buf, int off, int len) throws TTransportException {
            System.arraycopy(writeTransport.getBuf().array(), 0, buf, off, len);
            return len;
        }

        @Override
        public void write(byte[] buf, int off, int len) throws TTransportException {
        }

        @Override
        public TConfiguration getConfiguration() {
            return writeTransport.getConfiguration();
        }

        @Override
        public void updateKnownMessageSize(long size) throws TTransportException {
            throw new UnsupportedOperationException("updateKnownMessageSize should not be needed");
        }

        @Override
        public void checkReadBytesAvailable(long numBytes) throws TTransportException {
            throw new UnsupportedOperationException("checkReadBytesAvailable should not be needed");
        }
    }
}
