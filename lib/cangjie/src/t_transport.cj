package thrift4cj

interface TTransport {

    // Required
    func read(size: Int): Array<Byte>
    func write(data: Array<Byte>): Unit
    func flush(): Unit

    func isOpen(): Bool {
        true
    }
    func open(): Unit {}
    func close(): Unit {}

    /**
     * Read all data from the transport into a buffer.
     *
     * @param size The number of bytes to read.
     * @return A buffer containing the read data.
     * @throws TTransportException If there is an error reading from the transport.
    */
    func readAll(size: Int): Array<Byte> {
        var buff = Array<Byte>()
        var have = 0
        while (have < size) {
            let chunk = this.read(size - have)
            have += chunk.size
            buff.concat(chunk)
            if (chunk.size == 0) {
                throw TTransportError(ErrorCode.EndOfFile)
            }
        }
        buff
    }
}

interface TAsyncTransport <: TTransport {
    func flush(completion: (TAsyncTransport, ?TException) -> Unit): Unit
}

interface TAsyncTransportFactory {
    func newTransport(): TTransport
}
