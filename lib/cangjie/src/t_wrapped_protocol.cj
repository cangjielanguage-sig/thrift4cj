package thrift4cj

/**
 * @brief Generic wrapper that implements TProtocol by delegating to a concrete protocol instance
 * Useful for subclassing protocols and overriding selected methods.
 * Provides a decorator pattern implementation that allows extending
 * existing protocol functionality without modifying the original implementation.
 */
public open class TWrappedProtocol <: TProtocol {
    private var concreteProtocol: TProtocol

    /**
     * @brief Create a wrapper around an existing concrete TProtocol implementation
     * @param concreteProtocol The concrete protocol instance to wrap
     */
    public init(concreteProtocol: TProtocol) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this.concreteProtocol = concreteProtocol
    }

    /**
     * @brief Get the underlying transport
     * @return The transport used by the wrapped protocol
     */
    public func getTransport(): TTransport { //cjlint-ignore !G.ITF.04 // The return type of function is interface, please avoid directly using interface as return type, and Try to constrain the generic type by interface as return type.
        concreteProtocol.getTransport()
    }

    // Read methods

    /**
     * @brief Read message begin marker
     * @return Tuple of (message name, message type, sequence ID)
     */
    public open func readMessageBegin(): (String, TMessageType, Int32) {
        concreteProtocol.readMessageBegin()
    }

    /**
     * @brief Read message end marker
     */
    public func readMessageEnd(): Unit {
        concreteProtocol.readMessageEnd()
    }

    /**
     * @brief Read struct begin marker
     * @return Struct name
     */
    public func readStructBegin(): String {
        concreteProtocol.readStructBegin()
    }

    /**
     * @brief Read struct end marker
     */
    public func readStructEnd(): Unit {
        concreteProtocol.readStructEnd()
    }

    /**
     * @brief Read field begin marker
     * @return Field information
     */
    public func readFieldBegin(): TField {
        concreteProtocol.readFieldBegin()
    }

    /**
     * @brief Read field end marker
     */
    public func readFieldEnd(): Unit {
        concreteProtocol.readFieldEnd()
    }

    /**
     * @brief Read map begin marker
     * @return Tuple of (key type, value type, size)
     */
    public func readMapBegin(): (TType, TType, Int32) {
        concreteProtocol.readMapBegin()
    }

    /**
     * @brief Read map end marker
     */
    public func readMapEnd(): Unit {
        concreteProtocol.readMapEnd()
    }

    /**
     * @brief Read set begin marker
     * @return Tuple of (element type, size)
     */
    public func readSetBegin(): (TType, Int32) {
        concreteProtocol.readSetBegin()
    }

    /**
     * @brief Read set end marker
     */
    public func readSetEnd(): Unit {
        concreteProtocol.readSetEnd()
    }

    /**
     * @brief Read list begin marker
     * @return Tuple of (element type, size)
     */
    public func readListBegin(): (TType, Int32) {
        concreteProtocol.readListBegin()
    }

    /**
     * @brief Read list end marker
     */
    public func readListEnd(): Unit {
        concreteProtocol.readListEnd()
    }

    // Basic type reading methods
    /**
     * @brief Read a boolean value
     * @return Boolean value
     */
    public func readBool(): Bool {
        concreteProtocol.readBool()
    }

    /**
     * @brief Read a byte value
     * @return Byte value
     */
    public func readByte(): Byte {
        concreteProtocol.readByte()
    }

    /**
     * @brief Read a 16-bit integer value
     * @return Int16 value
     */
    public func readInt16(): Int16 {
        concreteProtocol.readInt16()
    }

    /**
     * @brief Read a 32-bit integer value
     * @return Int32 value
     */
    public func readInt32(): Int32 {
        concreteProtocol.readInt32()
    }

    /**
     * @brief Read a 64-bit integer value
     * @return Int64 value
     */
    public func readInt64(): Int64 {
        concreteProtocol.readInt64()
    }

    /**
     * @brief Read a 64-bit floating point value
     * @return Float64 value
     */
    public func readFloat64(): Float64 {
        concreteProtocol.readFloat64()
    }

    /**
     * @brief Read a string value
     * @return String value
     */
    public func readString(): String {
        concreteProtocol.readString()
    }

    /**
     * @brief Read binary data
     * @return Data value
     */
    public func readBinary(): Data {
        concreteProtocol.readBinary()
    }

    /**
     * @brief Read message type
     * @return Message type
     */
    public func readMessageType(): TMessageType {
        concreteProtocol.readMessageType()
    }

    /**
     * @brief Read a UUID value
     * @return UUID value
     */
    public func readUuid(): UUID {
        concreteProtocol.readUuid()
    }

    // Write methods

    /**
     * @brief Write message begin marker
     * @param name Message name
     * @param messageType Message type
     * @param sequenceID Sequence ID
     */
    public open func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        concreteProtocol.writeMessageBegin(name, messageType, sequenceID)
    }

    /**
     * @brief Write message end marker
     */
    public func writeMessageEnd(): Unit {
        concreteProtocol.writeMessageEnd()
    }

    /**
     * @brief Write struct begin marker
     * @param name Struct name
     */
    public func writeStructBegin(name: String): Unit {
        concreteProtocol.writeStructBegin(name)
    }

    /**
     * @brief Write struct end marker
     */
    public func writeStructEnd(): Unit {
        concreteProtocol.writeStructEnd()
    }

    /**
     * @brief Write field begin marker
     * @param field Field information
     */
    public func writeFieldBegin(field: TField): Unit {
        concreteProtocol.writeFieldBegin(field)
    }

    /**
     * @brief Write field stop marker
     */
    public func writeFieldStop(): Unit {
        concreteProtocol.writeFieldStop()
    }

    /**
     * @brief Write field end marker
     */
    public func writeFieldEnd(): Unit {
        concreteProtocol.writeFieldEnd()
    }

    /**
     * @brief Write map begin marker
     * @param keyType Key type
     * @param valueType Value type
     * @param size Map size
     */
    public func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit {
        concreteProtocol.writeMapBegin(keyType, valueType, size)
    }

    /**
     * @brief Write map end marker
     */
    public func writeMapEnd(): Unit {
        concreteProtocol.writeMapEnd()
    }

    /**
     * @brief Write set begin marker
     * @param elementType Element type
     * @param size Set size
     */
    public func writeSetBegin(elementType: TType, size: Int32): Unit {
        concreteProtocol.writeSetBegin(elementType, size)
    }

    /**
     * @brief Write set end marker
     */
    public func writeSetEnd(): Unit {
        concreteProtocol.writeSetEnd()
    }

    /**
     * @brief Write list begin marker
     * @param elementType Element type
     * @param size List size
     */
    public func writeListBegin(elementType: TType, size: Int32): Unit {
        concreteProtocol.writeListBegin(elementType, size)
    }

    /**
     * @brief Write list end marker
     */
    public func writeListEnd(): Unit {
        concreteProtocol.writeListEnd()
    }

    // Basic type writing methods
    /**
     * @brief Write a boolean value
     * @param value Boolean value to write
     */
    public func writeBool(value: Bool): Unit {
        concreteProtocol.writeBool(value)
    }

    /**
     * @brief Write a byte value
     * @param value Byte value to write
     */
    public func writeByte(value: Byte): Unit {
        concreteProtocol.writeByte(value)
    }

    /**
     * @brief Write a 16-bit integer value
     * @param value Int16 value to write
     */
    public func writeInt16(value: Int16): Unit {
        concreteProtocol.writeInt16(value)
    }

    /**
     * @brief Write a 32-bit integer value
     * @param value Int32 value to write
     */
    public func writeInt32(value: Int32): Unit {
        concreteProtocol.writeInt32(value)
    }

    /**
     * @brief Write a 64-bit integer value
     * @param value Int64 value to write
     */
    public func writeInt64(value: Int64): Unit {
        concreteProtocol.writeInt64(value)
    }

    /**
     * @brief Write a 64-bit floating point value
     * @param value Float64 value to write
     */
    public func writeFloat64(value: Float64): Unit {
        concreteProtocol.writeFloat64(value)
    }

    /**
     * @brief Write a string value
     * @param value String value to write
     */
    public func writeString(value: String): Unit {
        concreteProtocol.writeString(value)
    }

    /**
     * @brief Write binary data
     * @param data Data to write
     */
    public func writeBinary(data: Data): Unit {
        concreteProtocol.writeBinary(data)
    }

    /**
     * @brief Write a UUID value
     * @param uuid UUID value to write
     */
    public func writeUuid(uuid: UUID): Unit {
        concreteProtocol.writeUuid(uuid)
    }

    /**
     * @brief Get minimum serialized size for a data type
     * @param dataType The data type to check
     * @return Minimum serialized size in bytes
     */
    public func getMinSerializedSize(dataType: TType): Int32 {
        concreteProtocol.getMinSerializedSize(dataType)
    }
}
