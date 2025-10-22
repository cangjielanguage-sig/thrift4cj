package thrift4cj

/**
 * @brief Protocol-independent decorator that allows a client to communicate with a multiplexing Thrift server
 * Prepends the service name to the function name for CALL and ONEWAY messages,
 * enabling clients to communicate with servers that use TMultiplexedProcessor.
 * Note: Not used by servers. On the server, use TMultiplexedProcessor.
 */
public open class TMultiplexedProtocol <: TWrappedProtocol {
    /**
     * @brief The service name to prepend to function names
     */
    public var serviceName: String

    /**
     * @brief Create a multiplexed protocol with a specific service name
     * @param concreteProtocol The underlying protocol to wrap
     * @param serviceName The service name to prepend to function names
     */
    public init(concreteProtocol: TProtocol, serviceName: String) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        super(concreteProtocol)
        this.serviceName = serviceName
    }

    /**
     * @brief Create a multiplexed protocol without a service name
     * @param concreteProtocol The underlying protocol to wrap
     */
    public init(concreteProtocol: TProtocol) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        super(concreteProtocol)
        this.serviceName = ""
    }

    /**
     * @brief Write message begin with service name prefix for CALL and ONEWAY messages
     * @param name The function name
     * @param messageType The message type
     * @param sequenceID The sequence ID
     */
    public override func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        match (messageType) {
            case TMessageType.CALL | TMessageType.ONEWAY =>
                var serviceFunction = this.serviceName
                if (this.serviceName != "") {
                    serviceFunction += ":"
                }
                serviceFunction += name
                super.writeMessageBegin(serviceFunction, messageType, sequenceID)

            case _ => super.writeMessageBegin(name, messageType, sequenceID)
        }
    }
}
