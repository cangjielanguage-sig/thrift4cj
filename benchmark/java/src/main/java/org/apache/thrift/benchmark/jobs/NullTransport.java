package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.transport.TEndpointTransport;
import org.apache.thrift.transport.TTransportException;

public class NullTransport extends TEndpointTransport {

    private byte[] serializedData;
    private int readPos = 0;
    private int writePos = 0;
    private boolean accumulateWrittenData = true;

    public NullTransport(TConfiguration config, int bufferSize) throws TTransportException {
        super(config);
        this.serializedData  = new byte[bufferSize];
    }

    public void reset() {
        readPos = 0;
        writePos = 0;
        accumulateWrittenData = true;
    }

    @Override
    public boolean isOpen() {
        return true;
    }

    @Override
    public void open() throws TTransportException {
        readPos = 0;
    }

    @Override
    public void close() {
        accumulateWrittenData = false;
    }

    @Override
    public int read(byte[] buf, int off, int len) throws TTransportException {
        if (getBytesRemainingInBuffer() == 0) {
            return -1;
        }
        int bytesAmountToRead = len > getBytesRemainingInBuffer() ? getBytesRemainingInBuffer() : len;
        System.arraycopy(serializedData, readPos, buf, off, bytesAmountToRead);
        consumeBuffer(bytesAmountToRead);
        return len;
    }

    @Override
    public void write(byte[] buf, int off, int len) {
        if (accumulateWrittenData) {
            System.arraycopy(buf, off, serializedData, writePos, len);
            writePos += len;
        }
    }

    public byte[] getBuffer() {
        return serializedData;
    }

    public int getBufferPosition() {
        return readPos;
    }

    public int getBytesRemainingInBuffer() {
        return serializedData.length - readPos;
    }

    public void consumeBuffer(int len) {
        readPos += len;
    }
}
