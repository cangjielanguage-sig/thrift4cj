package thrift_benchmark_cangjie.jobs

import thrift4cj.TProtocol
import thrift4cj.TByteArrayTransport

public abstract class AbstractProtocolReadWriteJob<T> <: BenchmarkJob where T <: TProtocol {

    private static const BUFFER_SIZE = 1024 * 1024 // internal buffer size: 1 Mb
    private static const STRUCTURES_LENGTH = 10

    protected let transport = TByteArrayTransport(BUFFER_SIZE)

    protected var writeProtocolOpt: ?T = Option<T>.None
    protected var readProtocolOpt: ?T = Option<T>.None

    protected let locationsToWrite = Array<Thrift_GeoLocation>(STRUCTURES_LENGTH,
        {i => Thrift_GeoLocation(39.9042, 116.4074, "Beijing${i}", Thrift_CountryCode.CN)})

    public override func runIteration(): Unit {
        for (k in 0..100) {
            let writeProtocol = writeProtocolOpt.getOrThrow()
            for (i in 0..locationsToWrite.size) {
                locationsToWrite[i].write(writeProtocol)
            }

            let readProtocol = readProtocolOpt.getOrThrow()
            for (i in 0..locationsToWrite.size) {
                Thrift_GeoLocation.read(readProtocol)
            }
        }
    }

    open protected func createWriteReadProtocolInstances(): (T, T)
}