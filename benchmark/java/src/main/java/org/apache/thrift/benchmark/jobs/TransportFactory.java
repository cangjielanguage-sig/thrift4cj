package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.TConfiguration;
import org.apache.thrift.transport.AutoExpandingBufferReadTransport;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;
import org.apache.thrift.transport.TTransport;
import org.apache.thrift.transport.TTransportException;

public class TransportFactory {

    public static TTransport createTransportForReadProtocol(int pageSize) {
        try {
            return new AutoExpandingBufferReadTransport(new TConfiguration(), pageSize);
        } catch (TTransportException e) {
            throw new RuntimeException(e);
        }
    }

    public static TTransport createTransportForWriteProtocol(int pageSize) {
        try {
            return new AutoExpandingBufferWriteTransport(new TConfiguration(), pageSize, 0);
        } catch (TTransportException e) {
            throw new RuntimeException(e);
        }
    }
}
