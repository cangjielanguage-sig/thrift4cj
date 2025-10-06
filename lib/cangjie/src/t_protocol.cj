package thrift4cj

/**
 * @brief Core Thrift protocol interface for reading and writing data.
 * Defines the contract for serializing and deserializing Thrift types
 * to/from the underlying transport layer.
 */
public interface TProtocol {

    // Reading Methods
    /**
     * @brief Read the beginning of a message.
     * @return Tuple containing (message name, message type, sequence ID)
     * @throws TProtocolException on protocol errors
     */
    func readMessageBegin(): (String, TMessageType, Int32)
    /**
     * @brief Read the end of a message.
     */
    func readMessageEnd(): Unit
    /**
     * @brief Read the beginning of a struct.
     * @return The struct name (may be empty for some protocols)
     */
    func readStructBegin(): String
    /**
     * @brief Read the end of a struct.
     */
    func readStructEnd(): Unit
    /**
     * @brief Read the beginning of a field.
     * @return TField containing field information (name, type, ID)
     */
    func readFieldBegin(): TField
    /**
     * @brief Read the end of a field.
     */
    func readFieldEnd(): Unit
    /**
     * Read the beginning of a map
     *
     * @return (key type, value type, size)
     */
    func readMapBegin(): (TType, TType, Int32)
    func readMapEnd(): Unit
    /**
     * @brief Read the beginning of a set.
     * @return Tuple containing (element type, size)
     */
    func readSetBegin(): (TType, Int32)
    /**
     * @brief Read the end of a set.
     */
    func readSetEnd(): Unit
    /**
     * @brief Read the beginning of a list.
     * @return Tuple containing (element type, size)
     */
    func readListBegin(): (TType, Int32)
    /**
     * @brief Read the end of a list.
     */
    func readListEnd(): Unit

    // Basic type reading methods
    /**
     * @brief Read a boolean value.
     * @return The boolean value
     */
    func readBool(): Bool
    /**
     * @brief Read binary data.
     * @return The binary data as a Data object
     */
    func readBinary(): Data
    /**
     * @brief Read a byte value.
     * @return The byte value
     */
    func readByte(): Byte
    /**
     * @brief Read a signed 8-bit integer.
     * @return The signed 8-bit integer value
     */
    func readInt8(): Int8 {
        IntUtils.uint8ToInt8(readByte())
    }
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
    func writeInt8(value: Int8): Unit {
        writeByte(IntUtils.int8ToUInt8(value))
    }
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
    func ensureReadBytesAvailable(keyType: TType, valueType: TType, count: Int64): Unit {
        let elemSize = getMinSerializedSize(keyType) + getMinSerializedSize(valueType)
        let size = Int64(elemSize) * count
        getTransport().ensureReadBytesAvailable(size)
    }

    /**
     * Check if there are enough bytes available to read a set or a list
     */
    func ensureReadBytesAvailable(elementType: TType, count: Int64): Unit {
        let size = Int64(getMinSerializedSize(elementType)) * count
        getTransport().ensureReadBytesAvailable(size)
    }

    /**
     * Return min serialized size in bytes
     *
     * @param type Returns the minimum amount of bytes needed to store the smallest possible instance
     *     of TType.
     * @return min serialized size
     * @throws TException when error happens
     */
    func getMinSerializedSize(dataType: TType): Int32

    func writeFieldBool(id: Int16, name: String, value: Bool): Unit {
        this.writeFieldBegin(TField(name, TType.BOOL, id))
        this.writeBool(value)
        this.writeFieldEnd()
    }

    func writeFieldBool(id: Int16, name: String, value: ?Bool): Unit {
        if (let Some(value) <- value) {
            writeFieldBool(id, name, value)
        }
    }

    func writeFieldByte(id: Int16, name: String, value: Byte): Unit {
        this.writeFieldBegin(TField(name, TType.BYTE, id))
        this.writeByte(value)
        this.writeFieldEnd()
    }

    func writeFieldByte(id: Int16, name: String, value: ?Byte): Unit {
        if (let Some(value) <- value) {
            writeFieldByte(id, name, value)
        }
    }

    func writeFieldInt16(id: Int16, name: String, value: Int16): Unit {
        this.writeFieldBegin(TField(name, TType.I16, id))
        this.writeInt16(value)
        this.writeFieldEnd()
    }

    func writeFieldInt16(id: Int16, name: String, value: ?Int16): Unit {
        if (let Some(value) <- value) {
            writeFieldInt16(id, name, value)
        }
    }

    func writeFieldInt32(id: Int16, name: String, value: Int32): Unit {
        this.writeFieldBegin(TField(name, TType.I32, id))
        this.writeInt32(value)
        this.writeFieldEnd()
    }

    func writeFieldInt32(id: Int16, name: String, value: ?Int32): Unit {
        if (let Some(value) <- value) {
            writeFieldInt32(id, name, value)
        }
    }

    func writeFieldInt64(id: Int16, name: String, value: Int64): Unit {
        this.writeFieldBegin(TField(name, TType.I64, id))
        this.writeInt64(value)
        this.writeFieldEnd()
    }

    func writeFieldInt64(id: Int16, name: String, value: ?Int64): Unit {
        if (let Some(value) <- value) {
            writeFieldInt64(id, name, value)
        }
    }

    func writeFieldFloat64(id: Int16, name: String, value: Float64): Unit {
        this.writeFieldBegin(TField(name, TType.DOUBLE, id))
        this.writeFloat64(value)
        this.writeFieldEnd()
    }

    func writeFieldFloat64(id: Int16, name: String, value: ?Float64): Unit {
        if (let Some(value) <- value) {
            writeFieldFloat64(id, name, value)
        }
    }

    func writeFieldString(id: Int16, name: String, value: String): Unit {
        this.writeFieldBegin(TField(name, TType.STRING, id))
        this.writeString(value)
        this.writeFieldEnd()
    }

    func writeFieldString(id: Int16, name: String, value: ?String): Unit {
        if (let Some(value) <- value) {
            writeFieldString(id, name, value)
        }
    }

    func writeFieldEnum<T>(id: Int16, name: String, value: T): Unit where T <: TEnum<T> {
        this.writeFieldBegin(TField(name, TType.I32, id))
        this.writeInt32(value.rawValue)
        this.writeFieldEnd()
    }

    func writeFieldEnum<T>(id: Int16, name: String, value: ?T): Unit where T <: TEnum<T> {
        if (let Some(value) <- value) {
            writeFieldEnum(id, name, value)
        }
    }

    func writeFieldBinary(id: Int16, name: String, value: Data): Unit {
        this.writeFieldBegin(TField(name, TType.STRING, id))
        this.writeBinary(value)
        this.writeFieldEnd()
    }

    func writeFieldBinary(id: Int16, name: String, value: ?Data): Unit {
        if (let Some(value) <- value) {
            writeFieldBinary(id, name, value)
        }
    }

    func writeFieldUuid(id: Int16, name: String, value: UUID): Unit {
        this.writeFieldBegin(TField(name, TType.UUID, id))
        this.writeUuid(value)
        this.writeFieldEnd()
    }

    func writeFieldUuid(id: Int16, name: String, value: ?UUID): Unit {
        if (let Some(value) <- value) {
            writeFieldUuid(id, name, value)
        }
    }
}
