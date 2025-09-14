package thrift4cj

public interface TTransport <: Resource {
    func read(size: Int32): Data
    func write(data: Data): Unit
    func flush(): Unit

    func isOpen(): Bool {
        true
    }
    func isClosed(): Bool {
        !isOpen()
    }
    func open(): Unit {}
    func close(): Unit {}

    /**
     * Read all data from the transport into a buffer.
     *
     * @param size The number of bytes to read.
     * @return A buffer containing the read data.
     * @throws TTransportError If there is an error reading from the transport.
     */
    func readAll(size: Int32): Data {
        var buff: Data = Data()
        var have: Int32 = 0
        while (have < size) {
            let chunk = this.read(size - have)
            if (Int32(chunk.size) <= 0) {
                throw TTransportException(TTransportException.END_OF_FILE, "Not enough bytes available")
            }
            have += Int32(chunk.size)
            buff = buff.concat(chunk)
        }
        buff
    }

    func ensureReadBytesAvailable(size: Int64): Unit {}
}

public interface TAsyncTransport <: TTransport {
    func flush(completion: (TAsyncTransport, ?TTransportException) -> Unit): Unit
}

public interface TAsyncTransportFactory {
    func newTransport(): TTransport
}
