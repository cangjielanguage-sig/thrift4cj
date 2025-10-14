package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.AutoExpandingBufferReadTransport;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;

public abstract class BenchmarkProtocolJob implements BenchmarkJob {

    private final TProtocol writeProtocol;
    private final TProtocol readProtocol;

    private final AutoExpandingBufferWriteTransport writeTransport;
    private final AutoExpandingBufferReadTransport readTransport;
    private final WriteTransportReader writeTransportReader;

    private final int numberOfBatches;
    private final int numberOfRecordsToWrite;
    private final int numberOfRecordsToRead;

    private final GeoLocation record = new GeoLocation(39.9042, 116.4074);

    private final IterationProgressLogger batchDetailsLogger = Config.printDetails
            ? new IterationProgressLoggerImpl("Executing batch %1$d of batch %2$d")
            : new IterationProgressLoggerStub();

    private final IterationProgressLogger writeRecordLogger = Config.printDetails
            ? new IterationProgressLoggerImpl("Writing record %1$d of %2$d")
            : new IterationProgressLoggerStub();

    private final IterationProgressLogger readRecordLogger = Config.printDetails
            ? new IterationProgressLoggerImpl("Reading record %1$d of %2$d")
            : new IterationProgressLoggerStub();

    public BenchmarkProtocolJob(TProtocol writeProtocol, TProtocol readProtocol, int numberOfBatches,
                                int numberOfRecordsToWrite, int numberOfRecordsToRead) {
        record.setCountryCode(CountryCode.CN);
        this.writeProtocol = writeProtocol;
        this.readProtocol = readProtocol;
        this.numberOfBatches = numberOfBatches;
        if (numberOfRecordsToRead > numberOfRecordsToWrite) {
            throw new IllegalArgumentException("number of read operations should be less or equal to the number of write operations");
        }
        this.numberOfRecordsToWrite = numberOfRecordsToWrite;
        this.numberOfRecordsToRead = numberOfRecordsToRead;

        // We unable to use generic "TTransport" interface methods, we stuck to "AutoExpandingBufferWriteTransport" and
        // "AutoExpandingBufferReadTransport" implementation classes, because these implementations introduce their OWN methods
        // which are NOT part of "TTransport" interface: AutoExpandingBufferWriteTransport.getLength() and
        // AutoExpandingBufferReadTransport.fill(...)
        writeTransport = (AutoExpandingBufferWriteTransport) writeProtocol.getTransport();
        readTransport = (AutoExpandingBufferReadTransport) readProtocol.getTransport();
        writeTransportReader = new WriteTransportReader(writeTransport);
    }

    @Override
    public void runIteration() {
        for (int batchIndex = 0; batchIndex < numberOfBatches; batchIndex++) {
            batchDetailsLogger.printProgressInfo(batchIndex + 1, numberOfBatches);


            try {
                int lengthBeforeWrite = writeTransport.getLength();
                for (int recordIndex = 0; recordIndex < numberOfRecordsToWrite; recordIndex++) {
                    writeRecordLogger.printProgressInfo(recordIndex + 1, numberOfRecordsToWrite);
                    record.write(writeProtocol);
                }

                int lengthAfterWrite = writeTransport.getLength();
                int delta = lengthAfterWrite - lengthBeforeWrite;

                // Read only the newly written bytes from the write transport into the read transport
                writeTransportReader.setWindow(lengthBeforeWrite, delta);
                readTransport.fill(writeTransportReader, writeTransportReader.getLengthToRead());

                GeoLocation location = new GeoLocation();
                for (int recordIndex = 0; recordIndex < numberOfRecordsToRead; recordIndex++) {
                    readRecordLogger.printProgressInfo(recordIndex + 1, numberOfRecordsToRead);
                    location.read(readProtocol);
                }

                writeTransport.reset();
            } catch (Throwable t) {
                throw new RuntimeException(t);
            }
        }
    }

    interface IterationProgressLogger {
        void printProgressInfo(int currentIndex, int totalAmount);
    }

    static class IterationProgressLoggerImpl implements IterationProgressLogger {

        private final String logLineTemplate;

        IterationProgressLoggerImpl(String logLineTemplate) {
            this.logLineTemplate = logLineTemplate;
        }

        public void printProgressInfo(int currentIndex, int totalAmount) {
            System.out.println(String.format(logLineTemplate, currentIndex, totalAmount));
        }
    }

    static class IterationProgressLoggerStub implements IterationProgressLogger {

        IterationProgressLoggerStub() {
        }

        public void printProgressInfo(int currentIndex, int totalAmount) {
        }
    }
}
