package thrift4cj

/**
 * @brief A TServiceClient is used to communicate with a TService implementation across protocols and transports
 * This abstract base class provides the foundation for Thrift service clients,
 * handling protocol communication, message sequencing, and error handling.
 */
public abstract class TServiceClient {
    protected let iprot: TProtocol
    protected let oprot: TProtocol
    protected var seqid: Int32 = 0

    /**
     * @brief Create a service client with the same protocol for input and output
     * @param prot The protocol to use for both input and output
     */
    public init(prot: TProtocol) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this.iprot = prot
        this.oprot = prot
    }

    /**
     * @brief Create a service client with separate input and output protocols
     * @param iprot The input protocol for reading responses
     * @param oprot The output protocol for sending requests
     */
    public init(iprot: TProtocol, oprot: TProtocol) { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this.iprot = iprot
        this.oprot = oprot
    }

    /**
     * @brief Get the TProtocol being used as the input (read) protocol.
     * @return the TProtocol being used as the input (read) protocol.
     */
    public func getInputProtocol(): TProtocol { //cjlint-ignore !G.ITF.04 // The return type of function is interface, please avoid directly using interface as return type, and Try to constrain the generic type by interface as return type.
        iprot
    }

    /**
     * @brief Get the TProtocol being used as the output (write) protocol.
     * @return the TProtocol being used as the output (write) protocol.
     */
    public func getOutputProtocol(): TProtocol { //cjlint-ignore !G.ITF.04 // The return type of function is interface, please avoid directly using interface as return type, and Try to constrain the generic type by interface as return type.
        oprot
    }

    protected func sendBase<T>(methodName: String, args: TSerializable<T>): Unit where T <: TSerializable<T> { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        sendBase(methodName, args, TMessageType.CALL)
    }

    protected func sendBaseOneway<T>(methodName: String, args: TSerializable<T>): Unit where T <: TSerializable<T> { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        sendBase(methodName, args, TMessageType.ONEWAY)
    }

    private func sendBase<T>(methodName: String, args: TSerializable<T>, messageType: TMessageType): Unit where T <: TSerializable<T> { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        seqid++
        oprot.writeMessageBegin(methodName, messageType, seqid)
        args.write(oprot)
        oprot.writeMessageEnd()
        let transport = oprot.getTransport()
        transport.flush()
    }

    /**
     * @brief Receive a base response from the server.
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
