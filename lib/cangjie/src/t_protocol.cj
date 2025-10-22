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
     * @brief Read the beginning of a map
     * @return Tuple containing (key type, value type, size)
     */
    func readMapBegin(): (TType, TType, Int32)

    /**
     * @brief Read the end of a map
     */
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

    /**
     * @brief Read a signed 16-bit integer
     * @return The signed 16-bit integer value
     */
    func readInt16(): Int16

    /**
     * @brief Read a signed 32-bit integer
     * @return The signed 32-bit integer value
     */
    func readInt32(): Int32

    /**
     * @brief Read a signed 64-bit integer
     * @return The signed 64-bit integer value
     */
    func readInt64(): Int64

    /**
     * @brief Read a 64-bit floating point value
     * @return The 64-bit floating point value
     */
    func readFloat64(): Float64

    /**
     * @brief Read a string value
     * @return The string value
     */
    func readString(): String

    /**
     * @brief Read message type
     * @return The message type
     */
    func readMessageType(): TMessageType

    /**
     * @brief Read a UUID value
     * @return The UUID value
     */
    func readUuid(): UUID

    // Writing methods
    /**
     * @brief Write the beginning of a message
     * @param name The message name
     * @param messageType The message type
     * @param sequenceID The sequence ID
     */
    func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit

    /**
     * @brief Write the end of a message
     */
    func writeMessageEnd(): Unit

    /**
     * @brief Write the beginning of a struct
     * @param name The struct name
     */
    func writeStructBegin(name: String): Unit

    /**
     * @brief Write the end of a struct
     */
    func writeStructEnd(): Unit

    /**
     * @brief Write the beginning of a field
     * @param field The field information
     */
    func writeFieldBegin(field: TField): Unit

    /**
     * @brief Write field stop marker
     */
    func writeFieldStop(): Unit

    /**
     * @brief Write the end of a field
     */
    func writeFieldEnd(): Unit

    /**
     * @brief Write the beginning of a map
     * @param keyType The key type
     * @param valueType The value type
     * @param size The map size
     */
    func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit

    /**
     * @brief Write the end of a map
     */
    func writeMapEnd(): Unit

    /**
     * @brief Write the beginning of a set
     * @param elementType The element type
     * @param size The set size
     */
    func writeSetBegin(elementType: TType, size: Int32): Unit

    /**
     * @brief Write the end of a set
     */
    func writeSetEnd(): Unit

    /**
     * @brief Write the beginning of a list
     * @param elementType The element type
     * @param size The list size
     */
    func writeListBegin(elementType: TType, size: Int32): Unit

    /**
     * @brief Write the end of a list
     */
    func writeListEnd(): Unit

    // Basic type writing methods
    /**
     * @brief Write a boolean value
     * @param value The boolean value to write
     */
    func writeBool(value: Bool): Unit

    /**
     * @brief Write a byte value
     * @param value The byte value to write
     */
    func writeByte(value: Byte): Unit

    /**
     * @brief Write a signed 8-bit integer
     * @param value The signed 8-bit integer value to write
     */
    func writeInt8(value: Int8): Unit {
        writeByte(IntUtils.int8ToUInt8(value))
    }

    /**
     * @brief Write a signed 16-bit integer
     * @param value The signed 16-bit integer value to write
     */
    func writeInt16(value: Int16): Unit

    /**
     * @brief Write a signed 32-bit integer
     * @param value The signed 32-bit integer value to write
     */
    func writeInt32(value: Int32): Unit

    /**
     * @brief Write a signed 64-bit integer
     * @param value The signed 64-bit integer value to write
     */
    func writeInt64(value: Int64): Unit

    /**
     * @brief Write a 64-bit floating point value
     * @param value The 64-bit floating point value to write
     */
    func writeFloat64(value: Float64): Unit

    /**
     * @brief Write a string value
     * @param value The string value to write
     */
    func writeString(value: String): Unit

    /**
     * @brief Write binary data
     * @param data The binary data to write
     */
    func writeBinary(data: Data): Unit

    /**
     * @brief Write a UUID value
     * @param uuid The UUID value to write
     */
    func writeUuid(uuid: UUID): Unit

    /**
     * @brief Get the underlying transport associated with this protocol.
     * This allows access to transport-specific operations like flush().
     * @return the underlying TTransport instance
     */
    func getTransport(): TTransport //cjlint-ignore !G.ITF.04 // The return type of function is interface, please avoid directly using interface as return type, and Try to constrain the generic type by interface as return type.

    /**
     * @brief Check if there are enough bytes available to read a map
     * @param keyType The key type of the map
     * @param valueType The value type of the map
     * @param count The number of map entries
     */
    func ensureReadBytesAvailable(keyType: TType, valueType: TType, count: Int64): Unit {
        let elemSize = getMinSerializedSize(keyType) + getMinSerializedSize(valueType)
        let size = Int64(elemSize) * count
        getTransport().ensureReadBytesAvailable(size)
    }

    /**
     * @brief Check if there are enough bytes available to read a set or a list
     * @param elementType The element type of the set or list
     * @param count The number of elements
     */
    func ensureReadBytesAvailable(elementType: TType, count: Int64): Unit {
        let size = Int64(getMinSerializedSize(elementType)) * count
        getTransport().ensureReadBytesAvailable(size)
    }

    /**
     * @brief Return min serialized size in bytes
     * @param dataType The type to return the minimum amount of bytes needed to serialize it.
     * @return min serialized size
     */
    func getMinSerializedSize(dataType: TType): Int32

    /**
     * @brief Write a boolean field
     * @param id The field ID
     * @param name The field name
     * @param value The boolean value to write
     */
    func writeFieldBool(id: Int16, name: String, value: Bool): Unit {
        this.writeFieldBegin(TField(name, TType.BOOL, id))
        this.writeBool(value)
        this.writeFieldEnd()
    }

    /**
     * @brief Write an optional boolean field
     * @param id The field ID
     * @param name The field name
     * @param value The optional boolean value to write
     */
    func writeFieldBool(id: Int16, name: String, value: ?Bool): Unit {
        if (let Some(value) <- value) {
            writeFieldBool(id, name, value)
        }
    }

    /**
     * @brief Write a byte field
     * @param id The field ID
     * @param name The field name
     * @param value The byte value to write
     */
    func writeFieldByte(id: Int16, name: String, value: Byte): Unit {
        this.writeFieldBegin(TField(name, TType.BYTE, id))
        this.writeByte(value)
        this.writeFieldEnd()
    }

    /**
     * @brief Write an optional byte field
     * @param id The field ID
     * @param name The field name
     * @param value The optional byte value to write
     */
    func writeFieldByte(id: Int16, name: String, value: ?Byte): Unit {
        if (let Some(value) <- value) {
            writeFieldByte(id, name, value)
        }
    }

    /**
     * @brief Write a 16-bit integer field
     * @param id The field ID
     * @param name The field name
     * @param value The 16-bit integer value to write
     */
    func writeFieldInt16(id: Int16, name: String, value: Int16): Unit {
        this.writeFieldBegin(TField(name, TType.I16, id))
        this.writeInt16(value)
        this.writeFieldEnd()
    }

    /**
     * @brief Write an optional 16-bit integer field
     * @param id The field ID
     * @param name The field name
     * @param value The optional 16-bit integer value to write
     */
    func writeFieldInt16(id: Int16, name: String, value: ?Int16): Unit {
        if (let Some(value) <- value) {
            writeFieldInt16(id, name, value)
        }
    }

    /**
     * @brief Write a 32-bit integer field
     * @param id The field ID
     * @param name The field name
     * @param value The 32-bit integer value to write
     */
    func writeFieldInt32(id: Int16, name: String, value: Int32): Unit {
        this.writeFieldBegin(TField(name, TType.I32, id))
        this.writeInt32(value)
        this.writeFieldEnd()
    }

    /**
     * @brief Write an optional 32-bit integer field
     * @param id The field ID
     * @param name The field name
     * @param value The optional 32-bit integer value to write
     */
    func writeFieldInt32(id: Int16, name: String, value: ?Int32): Unit {
        if (let Some(value) <- value) {
            writeFieldInt32(id, name, value)
        }
    }

    /**
     * @brief Write a 64-bit integer field
     * @param id The field ID
     * @param name The field name
     * @param value The 64-bit integer value to write
     */
    func writeFieldInt64(id: Int16, name: String, value: Int64): Unit {
        this.writeFieldBegin(TField(name, TType.I64, id))
        this.writeInt64(value)
        this.writeFieldEnd()
    }

    /**
     * @brief Write an optional 64-bit integer field
     * @param id The field ID
     * @param name The field name
     * @param value The optional 64-bit integer value to write
     */
    func writeFieldInt64(id: Int16, name: String, value: ?Int64): Unit {
        if (let Some(value) <- value) {
            writeFieldInt64(id, name, value)
        }
    }

    /**
     * @brief Write a 64-bit floating point field
     * @param id The field ID
     * @param name The field name
     * @param value The 64-bit floating point value to write
     */
    func writeFieldFloat64(id: Int16, name: String, value: Float64): Unit {
        this.writeFieldBegin(TField(name, TType.DOUBLE, id))
        this.writeFloat64(value)
        this.writeFieldEnd()
    }

    /**
     * @brief Write an optional 64-bit floating point field
     * @param id The field ID
     * @param name The field name
     * @param value The optional 64-bit floating point value to write
     */
    func writeFieldFloat64(id: Int16, name: String, value: ?Float64): Unit {
        if (let Some(value) <- value) {
            writeFieldFloat64(id, name, value)
        }
    }

    /**
     * @brief Write a string field
     * @param id The field ID
     * @param name The field name
     * @param value The string value to write
     */
    func writeFieldString(id: Int16, name: String, value: String): Unit {
        this.writeFieldBegin(TField(name, TType.STRING, id))
        this.writeString(value)
        this.writeFieldEnd()
    }

    /**
     * @brief Write an optional string field
     * @param id The field ID
     * @param name The field name
     * @param value The optional string value to write
     */
    func writeFieldString(id: Int16, name: String, value: ?String): Unit {
        if (let Some(value) <- value) {
            writeFieldString(id, name, value)
        }
    }

    /**
     * @brief Write an enum field
     * @param id The field ID
     * @param name The field name
     * @param value The enum value to write
     * @tparam T The enum type that implements TEnum
     */
    func writeFieldEnum<T>(id: Int16, name: String, value: T): Unit where T <: TEnum<T> {
        this.writeFieldBegin(TField(name, TType.I32, id))
        this.writeInt32(value.rawValue)
        this.writeFieldEnd()
    }

    /**
     * @brief Write an optional enum field
     * @param id The field ID
     * @param name The field name
     * @param value The optional enum value to write
     * @tparam T The enum type that implements TEnum
     */
    func writeFieldEnum<T>(id: Int16, name: String, value: ?T): Unit where T <: TEnum<T> {
        if (let Some(value) <- value) {
            writeFieldEnum(id, name, value)
        }
    }

    /**
     * @brief Write a binary field
     * @param id The field ID
     * @param name The field name
     * @param value The binary data to write
     */
    func writeFieldBinary(id: Int16, name: String, value: Data): Unit {
        this.writeFieldBegin(TField(name, TType.STRING, id))
        this.writeBinary(value)
        this.writeFieldEnd()
    }

    /**
     * @brief Write an optional binary field
     * @param id The field ID
     * @param name The field name
     * @param value The optional binary data to write
     */
    func writeFieldBinary(id: Int16, name: String, value: ?Data): Unit {
        if (let Some(value) <- value) {
            writeFieldBinary(id, name, value)
        }
    }

    /**
     * @brief Write a UUID field
     * @param id The field ID
     * @param name The field name
     * @param value The UUID value to write
     */
    func writeFieldUuid(id: Int16, name: String, value: UUID): Unit {
        this.writeFieldBegin(TField(name, TType.UUID, id))
        this.writeUuid(value)
        this.writeFieldEnd()
    }

    /**
     * @brief Write an optional UUID field
     * @param id The field ID
     * @param name The field name
     * @param value The optional UUID value to write
     */
    func writeFieldUuid(id: Int16, name: String, value: ?UUID): Unit {
        if (let Some(value) <- value) {
            writeFieldUuid(id, name, value)
        }
    }
}
