package thrift4cj

public interface TProtocol {

    // Reading Methods
    func readMessageBegin(): (String, TMessageType, Int32)
    func readMessageEnd(): Unit
    func readStructBegin(): String
    func readStructEnd(): Unit
    func readFieldBegin(): TField
    func readFieldEnd(): Unit
    /**
     * Read the beginning of a map
     *
     * @return (key type, value type, size)
     */
    func readMapBegin(): (TType, TType, Int32)
    func readMapEnd(): Unit
    /**
     * Read the beginning of a set
     *
     * @return (element type, size)
     */
    func readSetBegin(): (TType, Int32)
    func readSetEnd(): Unit
    func readListBegin(): (TType, Int32)
    func readListEnd(): Unit

    // Basic type reading methods
    func readBool(): Bool
    func readBinary(): Data
    func readByte(): Byte
    func readInt16(): Int16
    func readInt32(): Int32
    func readInt64(): Int64
    func readFloat64(): Float64
    func readString(): String
    func readMessageType(): TMessageType
    func readUuid(): UUID

    // Writing methods
    func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit
    func writeMessageEnd(): Unit
    func writeStructBegin(name: String): Unit
    func writeStructEnd(): Unit
    func writeFieldBegin(field: TField): Unit
    func writeFieldStop(): Unit
    func writeFieldEnd(): Unit
    func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit
    func writeMapEnd(): Unit
    func writeSetBegin(elementType: TType, size: Int32): Unit
    func writeSetEnd(): Unit
    func writeListBegin(elementType: TType, size: Int32): Unit
    func writeListEnd(): Unit

    // Basic type writing methods
    func writeBool(value: Bool): Unit
    func writeByte(value: Byte): Unit
    func writeInt16(value: Int16): Unit
    func writeInt32(value: Int32): Unit
    func writeInt64(value: Int64): Unit
    func writeFloat64(value: Float64): Unit
    func writeString(value: String): Unit
    func writeBinary(data: Data): Unit
    func writeUuid(uuid: UUID): Unit

    /**
     * Get the underlying transport associated with this protocol.
     * This allows access to transport-specific operations like flush().
     *
     * @return the underlying TTransport instance
     */
    func getTransport(): TTransport

    /**
     * Check if there are enough bytes available to read a map
     */
    func checkReadBytesAvailable<KEY, VALUE>(map: TMap<KEY, VALUE>): Unit where KEY <: TSerializable<KEY> & Hashable & Equatable<KEY>,
        VALUE <: TSerializable<VALUE> & Hashable & Equatable<VALUE>

    /**
     * Check if there are enough bytes available to read a list
     */
    func checkReadBytesAvailable<T>(list: TList<T>): Unit where T <: TSerializable<T> & Hashable & Equatable<T>

    /**
     * Check if there are enough bytes available to read a set
     */
    func checkReadBytesAvailable<T>(set: TSet<T>): Unit where T <: TSerializable<T> & Hashable & Equatable<T>

    /**
     * Return min serialized size in bytes
     *
     * @param type Returns the minimum amount of bytes needed to store the smallest possible instance
     *     of TType.
     * @return min serialized size
     * @throws TException when error happens
     */
    func getMinSerializedSize(dataType: Byte): Int32
}
