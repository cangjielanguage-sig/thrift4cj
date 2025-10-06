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
        iprot
    }

    /**
     * Get the TProtocol being used as the output (write) protocol.
     *
     * @return the TProtocol being used as the output (write) protocol.
     */
    public func getOutputProtocol(): TProtocol {
        oprot
    }

    protected func sendBase<T>(methodName: String, args: TSerializable<T>): Unit where T <: TSerializable<T> {
        sendBase(methodName, args, TMessageType.CALL)
    }

    protected func sendBaseOneway<T>(methodName: String, args: TSerializable<T>): Unit where T <: TSerializable<T> {
        sendBase(methodName, args, TMessageType.ONEWAY)
    }

    private func sendBase<T>(methodName: String, args: TSerializable<T>, messageType: TMessageType): Unit where T <: TSerializable<T> {
        seqid++
        oprot.writeMessageBegin(methodName, messageType, seqid)
        args.write(oprot)
        oprot.writeMessageEnd()
        let transport = oprot.getTransport()
        transport.flush()
    }

    /**
     * Receive a base response from the server.
     *
     * @param creator the creator function for the response
     * @param methodName the name of the method
     * @return the response
     * @throws TApplicationException if the response is an exception
     * @throws TApplicationException if the response is out of sequence
     */
    protected func receiveBase<T>(creator: (TProtocol) -> T, methodName: String): T where T <: TSerializable<T> {
        let (name, messageType, sequenceID) = iprot.readMessageBegin()
        if (messageType == TMessageType.EXCEPTION) {
            let exception = TApplicationException.readFrom(iprot)
            iprot.readMessageEnd()
            throw exception
        }
        if (seqid != sequenceID) {
            throw TApplicationException(
                TApplicationException.BAD_SEQUENCE_ID,
                "${methodName} failed: out of sequence response: expected ${seqid} but got ${sequenceID}"
            )
        }
        let response = creator(iprot)
        iprot.readMessageEnd()
        response
    }
}
