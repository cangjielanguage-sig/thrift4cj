package org.apache.thrift.benchmark.jobs;

import org.apache.thrift.protocol.TProtocol;
import org.apache.thrift.transport.AutoExpandingBufferReadTransport;
import org.apache.thrift.transport.AutoExpandingBufferWriteTransport;
import org.apache.thrift.transport.TTransport;

public class ProtocolWriteReadBenchmarkJob extends ProtocolBasedBenchmarkJob {

    private final TProtocol readProtocol;

    private final TTransport writeTransport;
    private final TTransport readTransport;
    private final WriteTransportReader writeTransportReader;

    private final boolean printDetails;
    private final int numberOfBatches;
    private final int numberOfRecordsToWrite;
    private final int numberOfRecordsToRead;

    private final GeoLocation record = new GeoLocation(39.9042, 116.4074);

    private final IterationProgressLogger batchDetailsLogger;

    private final IterationProgressLogger writeRecordLogger;

    private final IterationProgressLogger readRecordLogger;

    private final boolean isNullTransport;

    public ProtocolWriteReadBenchmarkJob(TProtocol writeProtocol, TProtocol readProtocol, Config config) {
        super(writeProtocol);
        isNullTransport = writeProtocol.getTransport() instanceof NullTransport;
        record.setCountryCode(CountryCode.CN);
        record.setCity("Beijing");

        printDetails = config.printDetails();
        batchDetailsLogger = printDetails
                ? new IterationProgressLoggerImpl("Executing batch %1$d of batch %2$d")
                : new IterationProgressLoggerStub();

        writeRecordLogger = printDetails
                ? new IterationProgressLoggerImpl("Writing record %1$d of %2$d")
                : new IterationProgressLoggerStub();

        readRecordLogger = printDetails
                ? new IterationProgressLoggerImpl("Reading record %1$d of %2$d")
                : new IterationProgressLoggerStub();


        this.readProtocol = readProtocol;
        this.numberOfBatches = config.numberOfBatches();
        this.numberOfRecordsToWrite = config.numberOfRecordsToWrite();
        this.numberOfRecordsToRead = config.numberOfRecordsToRead();

        if (!isNullTransport && this.numberOfRecordsToWrite < this.numberOfRecordsToRead) {
            throw new IllegalArgumentException("Number of read operations should be less or equal to the number of write operations");
        }

        writeTransport = writeProtocol.getTransport();
        readTransport = readProtocol.getTransport();
        if (isNullTransport) {
            if (writeTransport != readTransport) {
                throw new IllegalArgumentException("writeTransport and readTransport MUST be the same instance when NullTransport is used");
            }
            preGenerateDataForNullTransport();
            writeTransportReader = null;
        } else {
            // We unable to use generic "TTransport" interface methods, we stuck to "AutoExpandingBufferWriteTransport" and
            // "AutoExpandingBufferReadTransport" implementation classes, because these implementations introduce their OWN methods
            // which are NOT part of "TTransport" interface: AutoExpandingBufferWriteTransport.getLength() and
            // AutoExpandingBufferReadTransport.fill(...)
            writeTransportReader = new WriteTransportReader((AutoExpandingBufferWriteTransport) writeTransport);
        }
    }

    public void preGenerateDataForNullTransport() {
        try {
            for (int recordIndex = 0; recordIndex < numberOfRecordsToRead; recordIndex++) {
                record.write(writeProtocol);
            }
            // after calling "NullableTransport.close()", the "write(...)" method would not perform any performance-heavy actions
            writeProtocol.getTransport().close();
        } catch (Throwable t) {
            throw new RuntimeException(t);
        }
    }

    @Override
    public void runIteration() {
        for (int batchIndex = 0; batchIndex < numberOfBatches; batchIndex++) {
            batchDetailsLogger.printProgressInfo(batchIndex + 1, numberOfBatches);

            try {
                int lengthBeforeWrite = 0;
                if (!isNullTransport) {
                    lengthBeforeWrite = ((AutoExpandingBufferWriteTransport) writeTransport).getLength();
                }

                for (int recordIndex = 0; recordIndex < numberOfRecordsToWrite; recordIndex++) {
                    writeRecordLogger.printProgressInfo(recordIndex + 1, numberOfRecordsToWrite);
                    record.write(writeProtocol);
                }

                if (isNullTransport) {
                    readProtocol.getTransport().open();
                } else {
                    int lengthAfterWrite = ((AutoExpandingBufferWriteTransport) writeTransport).getLength();
                    int delta = lengthAfterWrite - lengthBeforeWrite;
                    // Read only the newly written bytes from the write transport into the read transport
                    writeTransportReader.setWindow(lengthBeforeWrite, delta);
                    ((AutoExpandingBufferReadTransport) readTransport).fill(writeTransportReader, writeTransportReader.getLengthToRead());
                }

                for (int recordIndex = 0; recordIndex < numberOfRecordsToRead; recordIndex++) {
                    readRecordLogger.printProgressInfo(recordIndex + 1, numberOfRecordsToRead);
                    GeoLocation location = new GeoLocation();
                    location.read(readProtocol);
                }

                if (!isNullTransport) {
                    ((AutoExpandingBufferWriteTransport) writeTransport).reset();
                }
            } catch (Throwable t) {
                throw new RuntimeException(t);
            }
        }
    }

    public String getBenchmarkName() {
        return "Protocol write/read";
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
