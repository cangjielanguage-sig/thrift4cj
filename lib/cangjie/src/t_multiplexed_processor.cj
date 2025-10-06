package thrift4cj

import std.collection.HashMap

/**
 * TMultiplexedProcessor allows a single server to provide multiple services by
 * dispatching to a service-specific processor based on the `Service:Function` name
 * embedded in the message name for CALL and ONEWAY messages.
 */
public class TMultiplexedProcessor <: TProcessor {
    private var processors: HashMap<String, TProcessor>
    private var defaultProcessor: ?TProcessor

    public init(defaultProcessor!: ?TProcessor = None) {
        this.processors = HashMap<String, TProcessor>()
        this.defaultProcessor = defaultProcessor
    }

    public func registerDefault(processor: TProcessor): Unit {
        this.defaultProcessor = Some(processor)
    }

    public func register(processor: TProcessor, service: String): Unit {
        this.processors.add(service, processor)
    }

    /**
     * @throws TException if the message type is incompatible
     */
    public func process(inProtocol: TProtocol, outProtocol: TProtocol): Unit {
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
 * A protocol wrapper that returns a pre-stored message tuple on readMessageBegin,
 * delegating all other behavior to the wrapped protocol instance.
 */
class StoredMessage <: TWrappedProtocol {
    private let message: (String, TMessageType, Int32)

    init(message: (String, TMessageType, Int32), proto: TProtocol) {
        super(proto)
        this.message = message
    }

    // Reading Methods
    public func readMessageBegin(): (String, TMessageType, Int32) {
        this.message
    }
}
