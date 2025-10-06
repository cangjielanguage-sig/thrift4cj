package thrift4cj

/**
 * Generic wrapper that implements {@link TProtocol} by delegating to a concrete protocol instance.
 * Useful for subclassing protocols and overriding selected methods.
 */
public open class TWrappedProtocol <: TProtocol {
    private var concreteProtocol: TProtocol

    /**
     * Create a wrapper around an existing concrete {@link TProtocol} implementation.
     */
    public init(concreteProtocol: TProtocol) {
        this.concreteProtocol = concreteProtocol
    }

    public func getTransport(): TTransport {
        concreteProtocol.getTransport()
    }

    // Read methods
    public open func readMessageBegin(): (String, TMessageType, Int32) {
        concreteProtocol.readMessageBegin()
    }

    public func readMessageEnd(): Unit {
        concreteProtocol.readMessageEnd()
    }

    public func readStructBegin(): String {
        concreteProtocol.readStructBegin()
    }

    public func readStructEnd(): Unit {
        concreteProtocol.readStructEnd()
    }

    public func readFieldBegin(): TField {
        concreteProtocol.readFieldBegin()
    }

    public func readFieldEnd(): Unit {
        concreteProtocol.readFieldEnd()
    }

    public func readMapBegin(): (TType, TType, Int32) {
        concreteProtocol.readMapBegin()
    }

    public func readMapEnd(): Unit {
        concreteProtocol.readMapEnd()
    }

    public func readSetBegin(): (TType, Int32) {
        concreteProtocol.readSetBegin()
    }

    public func readSetEnd(): Unit {
        concreteProtocol.readSetEnd()
    }

    public func readListBegin(): (TType, Int32) {
        concreteProtocol.readListBegin()
    }

    public func readListEnd(): Unit {
        concreteProtocol.readListEnd()
    }

    // Basic type reading methods
    public func readBool(): Bool {
        concreteProtocol.readBool()
    }

    public func readByte(): Byte {
        concreteProtocol.readByte()
    }

    public func readInt16(): Int16 {
        concreteProtocol.readInt16()
    }

    public func readInt32(): Int32 {
        concreteProtocol.readInt32()
    }

    public func readInt64(): Int64 {
        concreteProtocol.readInt64()
    }

    public func readFloat64(): Float64 {
        concreteProtocol.readFloat64()
    }

    public func readString(): String {
        concreteProtocol.readString()
    }

    public func readBinary(): Data {
        concreteProtocol.readBinary()
    }

    public func readMessageType(): TMessageType {
        concreteProtocol.readMessageType()
    }

    public func readUuid(): UUID {
        concreteProtocol.readUuid()
    }

    // Write methods
    public open func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        concreteProtocol.writeMessageBegin(name, messageType, sequenceID)
    }

    public func writeMessageEnd(): Unit {
        concreteProtocol.writeMessageEnd()
    }

    public func writeStructBegin(name: String): Unit {
        concreteProtocol.writeStructBegin(name)
    }

    public func writeStructEnd(): Unit {
        concreteProtocol.writeStructEnd()
    }

    public func writeFieldBegin(field: TField): Unit {
        concreteProtocol.writeFieldBegin(field)
    }

    public func writeFieldStop(): Unit {
        concreteProtocol.writeFieldStop()
    }

    public func writeFieldEnd(): Unit {
        concreteProtocol.writeFieldEnd()
    }

    public func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit {
        concreteProtocol.writeMapBegin(keyType, valueType, size)
    }

    public func writeMapEnd(): Unit {
        concreteProtocol.writeMapEnd()
    }

    public func writeSetBegin(elementType: TType, size: Int32): Unit {
        concreteProtocol.writeSetBegin(elementType, size)
    }

    public func writeSetEnd(): Unit {
        concreteProtocol.writeSetEnd()
    }

    public func writeListBegin(elementType: TType, size: Int32): Unit {
        concreteProtocol.writeListBegin(elementType, size)
    }

    public func writeListEnd(): Unit {
        concreteProtocol.writeListEnd()
    }

    // Basic type writing methods
    public func writeBool(value: Bool): Unit {
        concreteProtocol.writeBool(value)
    }

    public func writeByte(value: Byte): Unit {
        concreteProtocol.writeByte(value)
    }

    public func writeInt16(value: Int16): Unit {
        concreteProtocol.writeInt16(value)
    }

    public func writeInt32(value: Int32): Unit {
        concreteProtocol.writeInt32(value)
    }

    public func writeInt64(value: Int64): Unit {
        concreteProtocol.writeInt64(value)
    }

    public func writeFloat64(value: Float64): Unit {
        concreteProtocol.writeFloat64(value)
    }

    public func writeString(value: String): Unit {
        concreteProtocol.writeString(value)
    }

    public func writeBinary(data: Data): Unit {
        concreteProtocol.writeBinary(data)
    }

    public func writeUuid(uuid: UUID): Unit {
        concreteProtocol.writeUuid(uuid)
    }

    public func getMinSerializedSize(dataType: TType): Int32 {
        concreteProtocol.getMinSerializedSize(dataType)
    }
}
