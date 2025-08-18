package thrift4cj

import std.collection.HashMap

/**
 * TMultiplexedProcessor allows a single server to provide multiple services by
 * dispatching to a service-specific processor based on the `Service:Function` name
 * embedded in the message name for CALL and ONEWAY messages.
 */
public class MultiplexedProcessor <: TProcessor {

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
            let messageName = fullName[(sepIndex + 1)..n]

            match (this.processors.get(serviceName)) {
                case Some(proc) => proc.process(StoredMessage((messageName, messageType, sequenceID), inProtocol), outProtocol)
                case None => throw TException("Missing processor for service '${serviceName}'")
            }
        } else {
            match (this.defaultProcessor) {
                case Some(proc) => proc.process(inProtocol, outProtocol)
                case None => throw TException("Missing default processor")
            }
        }
    }
}

/**
 * A protocol wrapper that returns a pre-stored message tuple on readMessageBegin,
 * delegating all other behavior to the wrapped protocol instance.
 */
class StoredMessage <: TProtocol {
    private let message: (String, TMessageType, Int32)
    private let proto: TProtocol

    init(message: (String, TMessageType, Int32), proto: TProtocol) {
        this.message = message
        this.proto = proto
    }

    // Reading Methods
    public func readMessageBegin(): (String, TMessageType, Int32) { this.message }
    public func readMessageEnd(): Unit { this.proto.readMessageEnd() }
    public func readStructBegin(): String { this.proto.readStructBegin() }
    public func readStructEnd(): Unit { this.proto.readStructEnd() }
    public func readFieldBegin(): (String, TType, Int32) { this.proto.readFieldBegin() }
    public func readFieldEnd(): Unit { this.proto.readFieldEnd() }
    public func readMapBegin(): (TType, TType, Int32) { this.proto.readMapBegin() }
    public func readMapEnd(): Unit { this.proto.readMapEnd() }
    public func readSetBegin(): (TType, Int32) { this.proto.readSetBegin() }
    public func readSetEnd(): Unit { this.proto.readSetEnd() }
    public func readListBegin(): (TType, Int32) { this.proto.readListBegin() }
    public func readListEnd(): Unit { this.proto.readListEnd() }
    public func read<T>(): T { this.proto.read() }

    // Writing methods
    public func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        this.proto.writeMessageBegin(name, messageType, sequenceID)
    }
    public func writeMessageEnd(): Unit { this.proto.writeMessageEnd() }
    public func writeStructBegin(name: String): Unit { this.proto.writeStructBegin(name) }
    public func writeStructEnd(): Unit { this.proto.writeStructEnd() }
    public func writeFieldBegin(name: String, fieldType: TType, fieldID: Int32): Unit {
        this.proto.writeFieldBegin(name, fieldType, fieldID)
    }
    public func writeFieldStop(): Unit { this.proto.writeFieldStop() }
    public func writeFieldEnd(): Unit { this.proto.writeFieldEnd() }
    public func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit {
        this.proto.writeMapBegin(keyType, valueType, size)
    }
    public func writeMapEnd(): Unit { this.proto.writeMapEnd() }
    public func writeSetBegin(elementType: TType, size: Int32): Unit { this.proto.writeSetBegin(elementType, size) }
    public func writeSetEnd(): Unit { this.proto.writeSetEnd() }
    public func writeListBegin(elementType: TType, size: Int32): Unit { this.proto.writeListBegin(elementType, size) }
    public func writeListEnd(): Unit { this.proto.writeListEnd() }
    public func write<T>(value: T): Unit { this.proto.write(value) }
}


