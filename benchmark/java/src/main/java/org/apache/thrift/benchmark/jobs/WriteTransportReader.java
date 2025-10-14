package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;
import org.apache.thrift.transport.TTransport;
import org.apache.thrift.transport.TTransportException;

public class WriteTransportReader extends TTransport {

    private final AutoExpandingBufferWriteTransport writeTransport;
    private int windowOffset;
    private int windowRemaining;
    private int windowCursor;

    WriteTransportReader(AutoExpandingBufferWriteTransport writeTransport) {
        this.writeTransport = writeTransport;
        this.windowOffset = 0;
        this.windowRemaining = 0;
        this.windowCursor = 0;
    }

    public int getLengthToRead() {
        return windowRemaining;
    }

    void setWindow(int offset, int length) {
        this.windowOffset = offset;
        this.windowRemaining = length;
        this.windowCursor = 0;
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
        if (len <= 0) {
            return 0;
        }
        if (windowRemaining <= 0) {
            return 0;
        }

        int toCopy = Math.min(len, windowRemaining);
        int srcPos = windowOffset + windowCursor;
        System.arraycopy(writeTransport.getBuf().array(), srcPos, buf, off, toCopy);
        windowCursor += toCopy;
        windowRemaining -= toCopy;
        return toCopy;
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
