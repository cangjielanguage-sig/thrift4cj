package thrift4cj

/**
 * Protocol-independent decorator that allows a client to communicate with a
 * multiplexing Thrift server by prepending the service name to the function
 * name for CALL and ONEWAY messages.
 *
 * Note: Not used by servers. On the server, use TMultiplexedProcessor.
 */
open class TMultiplexedProtocol<P> <: TWrappedProtocol<P> where P <: TProtocol {

    public var serviceName: String

    public init(concreteProtocol: P, serviceName: String) {
        super(concreteProtocol)
        this.serviceName = serviceName
    }

    public init(concreteProtocol: P) {
        super(concreteProtocol)
        this.serviceName = ""
    }

    override public func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        match (messageType) {
            case TMessageType.CALL | TMessageType.ONEWAY =>
                var serviceFunction = this.serviceName
                if (this.serviceName != "") {
                    serviceFunction += ":"
                }
                serviceFunction += name
                super.writeMessageBegin(serviceFunction, messageType, sequenceID)
            
            case _ =>
                super.writeMessageBegin(name, messageType, sequenceID)
        }
    }
}


