package thrift4cj

/**
 * Generic wrapper that implements {@link TProtocol} by delegating to a concrete protocol instance.
 * Useful for subclassing protocols and overriding selected methods.
 */
open class TWrappedProtocol<Protocol> <: TProtocol where Protocol <: TProtocol {

    private var concreteProtocol: Protocol

    /**
     * Create a wrapper around an existing concrete {@link TProtocol} implementation.
     */
    public init(concreteProtocol: Protocol) {
        this.concreteProtocol = concreteProtocol
    }

    // Read methods
    public func readMessageBegin(): (String, TMessageType, Int32) {
        this.concreteProtocol.readMessageBegin()
    }

    public func readMessageEnd(): Unit {
        this.concreteProtocol.readMessageEnd()
    }

    public func readStructBegin(): String {
        this.concreteProtocol.readStructBegin()
    }

    public func readStructEnd(): Unit {
        this.concreteProtocol.readStructEnd()
    }

    public func readFieldBegin(): (String, TType, Int32) {
        this.concreteProtocol.readFieldBegin()
    }

    public func readFieldEnd(): Unit {
        this.concreteProtocol.readFieldEnd()
    }

    public func readMapBegin(): (TType, TType, Int32) {
        this.concreteProtocol.readMapBegin()
    }

    public func readMapEnd(): Unit {
        this.concreteProtocol.readMapEnd()
    }

    public func readSetBegin(): (TType, Int32) {
        this.concreteProtocol.readSetBegin()
    }

    public func readSetEnd(): Unit {
        this.concreteProtocol.readSetEnd()
    }

    public func readListBegin(): (TType, Int32) {
        this.concreteProtocol.readListBegin()
    }

    public func readListEnd(): Unit {
        this.concreteProtocol.readListEnd()
    }

    public func read<T>(): T {
        this.concreteProtocol.read()
    }

    // Write methods
    open public func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        this.concreteProtocol.writeMessageBegin(name, messageType, sequenceID)
    }

    public func writeMessageEnd(): Unit {
        this.concreteProtocol.writeMessageEnd()
    }

    public func writeStructBegin(name: String): Unit {
        this.concreteProtocol.writeStructBegin(name)
    }

    public func writeStructEnd(): Unit {
        this.concreteProtocol.writeStructEnd()
    }

    public func writeFieldBegin(name: String, fieldType: TType, fieldID: Int32): Unit {
        this.concreteProtocol.writeFieldBegin(name, fieldType, fieldID)
    }

    public func writeFieldStop(): Unit {
        this.concreteProtocol.writeFieldStop()
    }

    public func writeFieldEnd(): Unit {
        this.concreteProtocol.writeFieldEnd()
    }

    public func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit {
        this.concreteProtocol.writeMapBegin(keyType, valueType, size)
    }

    public func writeMapEnd(): Unit {
        this.concreteProtocol.writeMapEnd()
    }

    public func writeSetBegin(elementType: TType, size: Int32): Unit {
        this.concreteProtocol.writeSetBegin(elementType, size)
    }

    public func writeSetEnd(): Unit {
        this.concreteProtocol.writeSetEnd()
    }

    public func writeListBegin(elementType: TType, size: Int32): Unit {
        this.concreteProtocol.writeListBegin(elementType, size)
    }

    public func writeListEnd(): Unit {
        this.concreteProtocol.writeListEnd()
    }

    public func write<T>(value: T): Unit {
        this.concreteProtocol.write(value)
    }
}


