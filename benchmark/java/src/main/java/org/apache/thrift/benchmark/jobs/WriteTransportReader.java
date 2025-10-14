package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;
import org.apache.thrift.transport.TTransport;
import org.apache.thrift.transport.TTransportException;

public class WriteTransportReader extends TTransport {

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
