package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.transport.TEndpointTransport;
import org.apache.thrift.transport.TTransportException;

public class NullTransport extends TEndpointTransport {

    private byte[] serializedData = new byte[0];
    private int readPos = 0;
    private boolean accumulateWrittenData = true;

    public NullTransport(TConfiguration config) throws TTransportException {
        super(config);
    }

    public void reset() {
        serializedData = new byte[0];
        readPos = 0;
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
            byte[] accumulatedData = new byte[serializedData.length + len];
            System.arraycopy(serializedData, 0, accumulatedData, 0, serializedData.length);
            System.arraycopy(buf, off, accumulatedData, serializedData.length, len);
            serializedData = accumulatedData;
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
