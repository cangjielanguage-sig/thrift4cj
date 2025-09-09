package thrift4cj

/**
 * A TServiceClient is used to communicate with a TService implementation across protocols and
 * transports.
 */
public abstract class TServiceClient {
    protected let iprot: TProtocol
    protected let oprot: TProtocol
    protected var seqid: Int32 = 0

    public init(prot: TProtocol) {
        this.iprot = prot
        this.oprot = prot
    }

    public init(iprot: TProtocol, oprot: TProtocol) {
        this.iprot = iprot
        this.oprot = oprot
    }

    /**
     * Get the TProtocol being used as the input (read) protocol.
     *
     * @return the TProtocol being used as the input (read) protocol.
     */
    public func getInputProtocol(): TProtocol {
        this.iprot
    }

    /**
     * Get the TProtocol being used as the output (write) protocol.
     *
     * @return the TProtocol being used as the output (write) protocol.
     */
    public func getOutputProtocol(): TProtocol {
        this.oprot
    }

    protected func sendBase<T>(methodName: String, args: TSerializable<T>): Unit where T <: TSerializable<T> {
        sendBase(methodName, args, TMessageType.CALL)
    }

    protected func sendBaseOneway<T>(methodName: String, args: TSerializable<T>): Unit where T <: TSerializable<T> {
        sendBase(methodName, args, TMessageType.ONEWAY)
    }

    private func sendBase<T>(methodName: String, args: TSerializable<T>, messageType: TMessageType): Unit where T <: TSerializable<T> {
        this.seqid++
        this.oprot.writeMessageBegin(methodName, messageType, this.seqid)
        args.write(this.oprot)
        this.oprot.writeMessageEnd()
        // Flush the transport to ensure data is sent immediately
        this.oprot.getTransport().flush()
    }

    protected func receiveBase<T>(creator: (TProtocol) -> T, methodName: String): T where T <: TSerializable<T> {
        let (name, messageType, sequenceID) = this.iprot.readMessageBegin()
        if (messageType == TMessageType.EXCEPTION) {
            let x = TApplicationException.readFrom(this.iprot)
            this.iprot.readMessageEnd()
            throw x
        }
        if (sequenceID != this.seqid) {
            throw TApplicationException(TApplicationException.BAD_SEQUENCE_ID,
                "${methodName} failed: out of sequence response: expected ${this.seqid} but got ${sequenceID}")
        }
        let response = creator(this.iprot)
        iprot.readMessageEnd()
        response
    }
}
