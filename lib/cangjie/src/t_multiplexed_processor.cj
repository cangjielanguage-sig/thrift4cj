package thrift4cj

import std.collection.HashMap

/**
 * @brief TMultiplexedProcessor allows a single server to provide multiple services
 * Dispatches to a service-specific processor based on the `Service:Function` name
 * embedded in the message name for CALL and ONEWAY messages. This enables a single
 * Thrift server to handle multiple services by routing requests based on the
 * service name prefix in the message name.
 */
public class TMultiplexedProcessor <: TProcessor {
    private var processors: HashMap<String, TProcessor>
    private var defaultProcessor: ?TProcessor

    /**
     * @brief Create a multiplexed processor with an optional default processor
     * @param defaultProcessor Optional default processor to use when no service-specific processor is found
     */
    public init(defaultProcessor!: ?TProcessor = None) {
        this.processors = HashMap<String, TProcessor>()
        this.defaultProcessor = defaultProcessor
    }

    /**
     * @brief Register a default processor for handling requests without service prefix
     * @param processor The processor to use as default
     */
    public func registerDefault(processor: TProcessor): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this.defaultProcessor = Some(processor)
    }

    /**
     * @brief Register a processor for a specific service
     * @param processor The processor to handle requests for the service
     * @param service The service name to register the processor for
     */
    public func register(processor: TProcessor, service: String): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this.processors.add(service, processor)
    }

    /**
     * @brief Process a Thrift message by routing it to the appropriate service processor
     * @param inProtocol Input protocol for reading the message
     * @param outProtocol Output protocol for writing the response
     * @throws TException if the message type is incompatible or if no processor is found
     */
    public func process(inProtocol: TProtocol, outProtocol: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (fullName, messageType, sequenceID) = inProtocol.readMessageBegin()

        // Validate message type using numeric code to avoid enum equality
        let mt = messageType.toInt32()
        if (!(mt == 1 || mt == 4)) {
            throw TException("Incompatible message type")
        }

        // Find the first ':' separator in the fullName
        var sepIndex = -1
        let n = fullName.size
        for (i in 0..n) {
            if (fullName[i..(i + 1)] == ":") {
                sepIndex = i
                break
            }
        }

        if (sepIndex >= 0) {
            let serviceName = fullName[0..sepIndex]

            match (this.processors.get(serviceName)) {
                case Some(proc) =>
                    let messageName = fullName[(sepIndex + 1)..n]
                    proc.process(
                        StoredMessage((messageName, messageType, sequenceID), inProtocol),
                        outProtocol
                    )
                case None => throw TException("Missing processor for service '${serviceName}'")
            }
        } else {
            match (this.defaultProcessor) {
                case Some(proc) => proc.process(
                    StoredMessage((fullName, messageType, sequenceID), inProtocol),
                    outProtocol
                )
                case None => throw TException("Missing default processor")
            }
        }
    }
}

/**
 * @brief A protocol wrapper that returns a pre-stored message tuple on readMessageBegin
 * This class delegates all other behavior to the wrapped protocol instance while
 * providing a pre-stored message tuple for readMessageBegin calls. Used internally
 * by TMultiplexedProcessor to route messages to specific service processors.
 */
class StoredMessage <: TWrappedProtocol {
    private let message: (String, TMessageType, Int32)

    /**
     * @brief Create a StoredMessage wrapper with a pre-stored message tuple
     * @param message The pre-stored message tuple (name, type, sequenceID)
     * @param proto The protocol to wrap and delegate other operations to
     */
    init(message: (String, TMessageType, Int32), proto: TProtocol) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        super(proto)
        this.message = message
    }

    // Reading Methods
    /**
     * @brief Return the pre-stored message tuple instead of reading from protocol
     * @return The pre-stored message tuple (name, type, sequenceID)
     */
    public func readMessageBegin(): (String, TMessageType, Int32) {
        this.message
    }
}
