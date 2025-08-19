package thrift4cj

/**
 * Generic wrapper that implements {@link TProtocol} by delegating to a concrete protocol instance.
 * Useful for subclassing protocols and overriding selected methods.
 */
open class TWrappedProtocol <: TProtocol {
    private var concreteProtocol: TProtocol

    /**
     * Create a wrapper around an existing concrete {@link TProtocol} implementation.
     */
    public init(concreteProtocol: TProtocol) {
        this.concreteProtocol = concreteProtocol
    }

    public func getTransport(): TTransport {
        this.concreteProtocol.getTransport()
    }

    // Read methods
    public open func readMessageBegin(): (String, TMessageType, Int32) {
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

    public func readFieldBegin(): TField {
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

    // Basic type reading methods
    public func readBool(): Bool {
        this.concreteProtocol.readBool()
    }

    public func readByte(): Byte {
        this.concreteProtocol.readByte()
    }

    public func readInt16(): Int16 {
        this.concreteProtocol.readInt16()
    }

    public func readInt32(): Int32 {
        this.concreteProtocol.readInt32()
    }

    public func readInt64(): Int64 {
        this.concreteProtocol.readInt64()
    }

    public func readFloat64(): Float64 {
        this.concreteProtocol.readFloat64()
    }

    public func readString(): String {
        this.concreteProtocol.readString()
    }

    public func readBinary(): Data {
        this.concreteProtocol.readBinary()
    }

    public func readMessageType(): TMessageType {
        this.concreteProtocol.readMessageType()
    }

    public func readUuid(): UUID {
        this.concreteProtocol.readUuid()
    }

    // Write methods
    public open func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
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

    public func writeFieldBegin(field: TField): Unit {
        this.concreteProtocol.writeFieldBegin(field)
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

    // Basic type writing methods
    public func writeBool(value: Bool): Unit {
        this.concreteProtocol.writeBool(value)
    }

    public func writeByte(value: Byte): Unit {
        this.concreteProtocol.writeByte(value)
    }

    public func writeInt16(value: Int16): Unit {
        this.concreteProtocol.writeInt16(value)
    }

    public func writeInt32(value: Int32): Unit {
        this.concreteProtocol.writeInt32(value)
    }

    public func writeInt64(value: Int64): Unit {
        this.concreteProtocol.writeInt64(value)
    }

    public func writeFloat64(value: Float64): Unit {
        this.concreteProtocol.writeFloat64(value)
    }

    public func writeString(value: String): Unit {
        this.concreteProtocol.writeString(value)
    }

    public func writeBinary(data: Data): Unit {
        this.concreteProtocol.writeBinary(data)
    }

    public func writeUuid(uuid: UUID): Unit {
        this.concreteProtocol.writeUuid(uuid)
    }

    // Utility methods
    public func checkReadBytesAvailable<KEY, VALUE>(map: TMap<KEY, VALUE>): Unit where KEY <: TSerializable<KEY> & Hashable & Equatable<KEY>,
        VALUE <: TSerializable<VALUE> & Hashable & Equatable<VALUE> {
        this.concreteProtocol.checkReadBytesAvailable(map)
    }

    public func checkReadBytesAvailable<T>(list: TList<T>): Unit where T <: TSerializable<T> & Hashable & Equatable<T> {
        this.concreteProtocol.checkReadBytesAvailable(list)
    }

    public func checkReadBytesAvailable<T>(set: TSet<T>): Unit where T <: TSerializable<T> & Hashable & Equatable<T> {
        this.concreteProtocol.checkReadBytesAvailable(set)
    }

    public func getMinSerializedSize(dataType: Byte): Int32 {
        this.concreteProtocol.getMinSerializedSize(dataType)
    }
}
