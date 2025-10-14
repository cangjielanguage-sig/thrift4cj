package thrift4cj

import std.convert.Parsable

/**
 * @brief TBinaryProtocol implements the Thrift binary protocol
 * This protocol writes data in a binary format that is efficient for network transmission.
 * It supports both strict and non-strict modes for reading and writing messages, providing
 * compatibility with different Thrift client versions.
 */
public class TBinaryProtocol <: TProtocol {
    // Version constants
    private static let VERSION_MASK: UInt32 = 0xffff0000
    private static let VERSION_1: UInt32 = 0x80010000

    private let transport: TTransport
    private let strictRead: Bool
    private let strictWrite: Bool

    /**
     * Reusable write buffers to avoid per-call allocations when emitting
     * fixed-width primitives and small headers. Sized exactly to the amount
     * of bytes written per operation to perform a single transport write.
     */
    private let writeBuffer1: Data = Data(1, repeat: 0u8)
    private let writeBuffer2: Data = Data(2, repeat: 0u8)
    private let writeBuffer3: Data = Data(3, repeat: 0u8)
    private let writeBuffer4: Data = Data(4, repeat: 0u8)
    private let writeBuffer5: Data = Data(5, repeat: 0u8)
    private let writeBuffer6: Data = Data(6, repeat: 0u8)
    private let writeBuffer8: Data = Data(8, repeat: 0u8)
    private let writeBuffer16: Data = Data(16, repeat: 0u8)

    /**
     * @brief Creates a TBinaryProtocol with default settings.
     * Uses non-strict reading and strict writing by default.
     * @param transport The transport layer to use for data transmission
     */
    public init(transport: TTransport) {
        this.transport = transport
        this.strictRead = false
        this.strictWrite = true
    }

    /**
     * @brief Creates a TBinaryProtocol with custom strict mode settings.
     * @param transport The transport layer to use for data transmission
     * @param strictRead Whether to enforce strict reading of messages
     * @param strictWrite Whether to enforce strict writing of messages
     */
    public init(transport: TTransport, strictRead: Bool, strictWrite: Bool) {
        this.transport = transport
        this.strictRead = strictRead
        this.strictWrite = strictWrite
    }

    /**
     * @brief Read the beginning of a message from the transport.
     * Handles both versioned (new) and unversioned (old) message formats.
     * @return Tuple containing (message name, message type, sequence ID)
     * @throws TProtocolException on malformed data or bad version
     */
    public func readMessageBegin(): (String, TMessageType, Int32) {
        let size = this.readUInt32()
        if (size > UInt32(Int32.Max)) {
            // Versioned message (new format)
            let version = size & VERSION_MASK
            if (version != VERSION_1) {
                throw TProtocolException(TProtocolException.BAD_VERSION, "Bad version in readMessageBegin")
            }
            let name = this.readString()
            let messageType = TMessageType.fromByte(UInt8(size & 0x000000ff))
            let seqid = this.readInt32()
            return (name, messageType, seqid)
        } else {
            // Unversioned message (old format)
            if (this.strictRead) {
                throw TProtocolException(TProtocolException.BAD_VERSION,
                    "Missing version in readMessageBegin, old client?")
            }
            let name = this.readStringBody(Int32(size))
            let messageType = this.readMessageType()
            let seqid = this.readInt32()
            return (name, messageType, seqid)
        }
    }

    /**
     * @brief Read the end of a message.
     * No-op for binary protocol.
     */
    public func readMessageEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Read the beginning of a struct.
     * Binary protocol doesn't read struct names.
     * @return Empty string as struct names are not transmitted in binary protocol
     */
    public func readStructBegin(): String {
        // Binary protocol doesn't read struct names
        return String.empty
    }

    /**
     * @brief Read the end of a struct.
     * No-op for binary protocol.
     */
    public func readStructEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Read the beginning of a field.
     * @return TField containing field type and ID (name is empty)
     * @throws TProtocolException if unexpected end of input occurs
     */
    public func readFieldBegin(): TField {
        let fieldType = this.readByte()
        if (fieldType == TType.STOP.toByte()) {
            return TField(String.empty, TType.STOP, 0)
        }
        let id = this.readInt16()
        return TField(String.empty, TType.fromByte(fieldType), id)
    }

    /**
     * @brief Read the end of a field.
     * No-op for binary protocol.
     */
    public func readFieldEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Read the beginning of a map.
     * @return Tuple containing (key type, value type, size)
     * @throws TProtocolException if unexpected end of input occurs
     */
    public func readMapBegin(): (TType, TType, Int32) {
        let keyType = TType.fromByte(this.readByte())
        let valueType = TType.fromByte(this.readByte())
        let size = this.readInt32()
        return (keyType, valueType, size)
    }

    /**
     * @brief Read the end of a map.
     * No-op for binary protocol.
     */
    public func readMapEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Read the beginning of a set.
     * @return Tuple containing (element type, size)
     * @throws TProtocolException if unexpected end of input occurs
     */
    public func readSetBegin(): (TType, Int32) {
        let elementType = TType.fromByte(this.readByte())
        let size = this.readInt32()
        return (elementType, size)
    }

    /**
     * @brief Read the end of a set.
     * No-op for binary protocol.
     */
    public func readSetEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Read the beginning of a list.
     * @return Tuple containing (element type, size)
     * @throws TProtocolException if unexpected end of input occurs
     */
    public func readListBegin(): (TType, Int32) {
        let elementType = TType.fromByte(this.readByte())
        let size = this.readInt32()
        return (elementType, size)
    }

    /**
     * @brief Read the end of a list.
     * No-op for binary protocol.
     */
    public func readListEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Write the beginning of a message to the transport.
     * Supports both strict and non-strict writing modes.
     * @param name The name of the message/method
     * @param messageType The type of the message (CALL, REPLY, EXCEPTION, ONEWAY)
     * @param sequenceID The sequence ID for message correlation
     */
    public func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        if (this.strictWrite) {
            let version = VERSION_1 | UInt32(messageType.toByte())
            this.writeUInt32(version)
            this.writeString(name)
            this.writeInt32(sequenceID)
        } else {
            this.writeString(name)
            this.writeByte(messageType.toByte())
            this.writeInt32(sequenceID)
        }
    }

    /**
     * @brief Write the end of a message.
     * No-op for binary protocol.
     */
    public func writeMessageEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Write the beginning of a struct.
     * Binary protocol doesn't write struct names.
     * @param name The struct name (ignored in binary protocol)
     */
    public func writeStructBegin(_ /* name */ : String): Unit {
        // Binary protocol doesn't write struct names
    }

    /**
     * @brief Write the end of a struct.
     * No-op for binary protocol.
     */
    public func writeStructEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Write the beginning of a field.
     * Packs field type (1 byte) and field id (2 bytes, big-endian) into a
     * single 3-byte write to reduce transport overhead.
     * @param field The field information containing type and ID
     */
    public func writeFieldBegin(field: TField): Unit {
        let typeByte = field.fieldType.toByte()
        writeBuffer3[0] = typeByte
        writeBuffer3[1] = UInt8((field.id >> 8) & 0xFF)
        writeBuffer3[2] = UInt8(field.id & 0xFF)
        this.transport.write(writeBuffer3)
    }

    /**
     * @brief Write a field stop marker to indicate end of struct fields.
     */
    public func writeFieldStop(): Unit {
        this.writeByte(TType.STOP.toByte())
    }

    /**
     * @brief Write the end of a field.
     * No-op for binary protocol.
     */
    public func writeFieldEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Write the beginning of a map.
     * Emits key type (1 byte), value type (1 byte) and size (4 bytes, big-endian)
     * in a single 6-byte transport write to reduce overhead.
     * @param keyType The type of the map keys
     * @param valueType The type of the map values
     * @param size The number of key-value pairs in the map
     */
    public func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit {
        writeBuffer6[0] = keyType.toByte()
        writeBuffer6[1] = valueType.toByte()
        writeBuffer6[2] = UInt8((size >> 24) & 0xFF)
        writeBuffer6[3] = UInt8((size >> 16) & 0xFF)
        writeBuffer6[4] = UInt8((size >> 8) & 0xFF)
        writeBuffer6[5] = UInt8(size & 0xFF)
        this.transport.write(writeBuffer6)
    }

    /**
     * @brief Write the end of a map
     * No-op for binary protocol.
     */
    public func writeMapEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Write the beginning of a set.
     * Emits element type (1 byte) and size (4 bytes, big-endian) в одной записи (5 байт).
     * @param elementType The type of elements in the set
     * @param size The number of elements in the set
     */
    public func writeSetBegin(elementType: TType, size: Int32): Unit {
        writeBuffer5[0] = elementType.toByte()
        writeBuffer5[1] = UInt8((size >> 24) & 0xFF)
        writeBuffer5[2] = UInt8((size >> 16) & 0xFF)
        writeBuffer5[3] = UInt8((size >> 8) & 0xFF)
        writeBuffer5[4] = UInt8(size & 0xFF)
        this.transport.write(writeBuffer5)
    }

    /**
     * @brief Write the end of a set
     * No-op for binary protocol.
     */
    public func writeSetEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Write the beginning of a list.
     * Emits element type (1 byte) and size (4 bytes, big-endian) одной записью (5 байт).
     * @param elementType The type of elements in the list
     * @param size The number of elements in the list
     */
    public func writeListBegin(elementType: TType, size: Int32): Unit {
        writeBuffer5[0] = elementType.toByte()
        writeBuffer5[1] = UInt8((size >> 24) & 0xFF)
        writeBuffer5[2] = UInt8((size >> 16) & 0xFF)
        writeBuffer5[3] = UInt8((size >> 8) & 0xFF)
        writeBuffer5[4] = UInt8(size & 0xFF)
        this.transport.write(writeBuffer5)
    }

    /**
     * @brief Write the end of a list
     * No-op for binary protocol.
     */
    public func writeListEnd(): Unit {
        // No-op for binary protocol
    }

    /**
     * @brief Get the underlying transport.
     * @return The transport used by this protocol
     */
    public func getTransport(): TTransport {
        transport
    }

    /**
     * @brief Read a boolean value from the transport.
     * @return The boolean value (true if byte is non-zero)
     * @throws TProtocolException if unexpected end of input occurs
     */
    public func readBool(): Bool {
        let byte = readByte()
        byte != 0u8
    }

    /**
     * @brief Read binary data from the transport.
     * @return The binary data
     * @throws TProtocolException on malformed data or bad version
     */
    public func readBinary(): Data {
        let size = readInt32()
        // Centralized checks (negative and availability)
        checkStringReadLength(size)
        if (size == 0) {
            return Data()
        }

        // Read the binary data
        this.transport.readAll(size)
    }

    /**
     * @brief Read a single byte from the transport.
     * @return The byte value
     * @throws TProtocolException if unexpected end of input occurs
     */
    public func readByte(): Byte {
        this.transport.readAll(1)[0]
    }

    /**
     * @brief Read a 16-bit integer
     * @return the 16-bit integer
     * @throws TProtocolException on malformed data or bad version
     */
    public func readInt16(): Int16 {
        let bytes = this.transport.readAll(2)
        // Convert big-endian bytes to Int16
        (Int16(bytes[0]) << 8) | Int16(bytes[1])
    }

    /**
     * @brief Read a 32-bit integer
     * @return the 32-bit integer
     * @throws TProtocolException on malformed data or bad version
     */
    public func readInt32(): Int32 {
        let bytes = this.transport.readAll(4)
        // Convert big-endian bytes to Int32
        (Int32(bytes[0]) << 24) | (Int32(bytes[1]) << 16) | (Int32(bytes[2]) << 8) | Int32(bytes[3])
    }

    /**
     * @brief Read a 32-bit unsigned integer
     * @return the 32-bit unsigned integer
     * @throws TProtocolException on malformed data or bad version
     */
    private func readUInt32(): UInt32 {
        let bytes = this.transport.readAll(4)
        // Convert big-endian bytes to UInt32
        (UInt32(bytes[0]) << 24) | (UInt32(bytes[1]) << 16) | (UInt32(bytes[2]) << 8) | UInt32(bytes[3])
    }

    /**
     * @brief Read a 64-bit integer
     * @return the 64-bit integer
     * @throws TProtocolException on malformed data or bad version
     */
    public func readInt64(): Int64 {
        let bytes = this.transport.readAll(8)
        // Convert big-endian bytes to Int64
        (Int64(bytes[0]) << 56) | (Int64(bytes[1]) << 48) | (Int64(bytes[2]) << 40) | (Int64(bytes[3]) << 32) | (Int64(bytes[4]) <<
            24) | (Int64(bytes[5]) << 16) | (Int64(bytes[6]) << 8) | Int64(bytes[7])
    }

    /**
     * @brief Read a 64-bit floating point number
     * @return the 64-bit floating point number
     * @throws TProtocolException on malformed data or bad version
     */
    public func readFloat64(): Float64 {
        let bytes = this.transport.readAll(8)
        // Convert big-endian bytes to Int64 bits, then to Float64
        let bits = (UInt64(bytes[0]) << 56) | (UInt64(bytes[1]) << 48) | (UInt64(bytes[2]) << 40) | (UInt64(bytes[3]) <<
            32) | (UInt64(bytes[4]) << 24) | (UInt64(bytes[5]) << 16) | (UInt64(bytes[6]) << 8) | UInt64(bytes[7])
        Float64.fromBits(bits)
    }

    /**
     * @brief Read a string from the transport.
     * @return The UTF-8 decoded string
     * @throws TProtocolException if size is negative or unexpected end of input occurs
     */
    public func readString(): String {
        let length = this.readInt32()
        readStringBody(length)
    }

    private func readStringBody(size: Int32): String {
        checkStringReadLength(size)

        if (size == 0) {
            return String.empty
        }

        let bytes = transport.readAll(size)

        // Convert bytes to string (assuming UTF-8 encoding)
        String.fromUtf8(bytes)
    }

    /**
     * @brief Read a message type from the transport
     * @return The message type (CALL, REPLY, EXCEPTION, ONEWAY)
     * @throws TProtocolException if unexpected end of input occurs
     */
    public func readMessageType(): TMessageType {
        let byte = this.readByte()
        TMessageType.fromByte(byte)
    }

    /**
     * @brief Read a UUID from the transport.
     * @return The UUID object reconstructed from 16 bytes
     * @throws TProtocolException if unexpected end of input occurs
     */
    public func readUuid(): UUID {
        // Read 16 bytes for UUID
        let bytes = this.transport.read(16)
        if (bytes.size < 16) {
            throw TProtocolException(TProtocolException.UNKNOWN, "Unexpected end of input")
        }

        // Reconstruct UUID bytes in correct order
        let uuidBytes: Data = Data(16, repeat: 0u8)

        // Copy least significant bits (first 8 bytes read)
        for (i in 0..8) {
            uuidBytes[8 + i] = bytes[i]
        }

        // Copy most significant bits (last 8 bytes read)
        for (i in 0..8) {
            uuidBytes[i] = bytes[8 + i]
        }

        // Create UUID from reconstructed bytes
        UUID(uuidBytes)
    }

    /**
     * @brief Write a boolean value to the transport.
     * @param value The boolean value to write (true = 1, false = 0)
     */
    public func writeBool(value: Bool): Unit {
        let byteValue = if (value) {
            1u8
        } else {
            0u8
        }
        this.writeByte(byteValue)
    }

    /**
     * @brief Write a single byte to the transport
     * @param value The byte value to write
     */
    public func writeByte(value: Byte): Unit {
        writeBuffer1[0] = value
        this.transport.write(writeBuffer1)
    }

    /**
     * @brief Write a 16-bit integer to the transport
     * @param value The 16-bit integer to write (big-endian format)
     */
    public func writeInt16(value: Int16): Unit {
        // Convert Int16 to big-endian bytes
        writeBuffer2[0] = UInt8((value >> 8) & 0xFF)
        writeBuffer2[1] = UInt8(value & 0xFF)
        this.transport.write(writeBuffer2)
    }

    /**
     * @brief Write a 32-bit integer to the transport
     * @param value The 32-bit integer to write (big-endian format)
     */
    public func writeInt32(value: Int32): Unit {
        // Convert Int32 to big-endian bytes
        writeBuffer4[0] = UInt8((value >> 24) & 0xFF)
        writeBuffer4[1] = UInt8((value >> 16) & 0xFF)
        writeBuffer4[2] = UInt8((value >> 8) & 0xFF)
        writeBuffer4[3] = UInt8(value & 0xFF)
        this.transport.write(writeBuffer4)
    }

    private func writeUInt32(value: UInt32): Unit {
        // Convert UInt32 to big-endian bytes
        writeBuffer4[0] = UInt8((value >> 24) & 0xFF)
        writeBuffer4[1] = UInt8((value >> 16) & 0xFF)
        writeBuffer4[2] = UInt8((value >> 8) & 0xFF)
        writeBuffer4[3] = UInt8(value & 0xFF)
        this.transport.write(writeBuffer4)
    }

    /**
     * @brief Write a 64-bit integer to the transport
     * @param value The 64-bit integer to write (big-endian format)
     */
    public func writeInt64(value: Int64): Unit {
        // Convert Int64 to big-endian bytes using a fresh contiguous buffer.
        // Empirically faster in our setup for this specific path.
        let bytes: Data = Data(
            UInt8((value >> 56) & 0xFF), UInt8((value >> 48) & 0xFF), UInt8((value >> 40) & 0xFF),
            UInt8((value >> 32) & 0xFF), UInt8((value >> 24) & 0xFF), UInt8((value >> 16) & 0xFF),
            UInt8((value >> 8) & 0xFF), UInt8(value & 0xFF)
        )
        this.transport.write(bytes)
    }

    /**
     * @brief Write a 64-bit floating point number to the transport
     * @param value The 64-bit floating point number to write (big-endian format)
     */
    public func writeFloat64(value: Float64): Unit {
        // Convert Float64 to big-endian bytes using bit manipulation
        let bits = value.toBits()
        writeBuffer8[0] = UInt8((bits >> 56) & 0xFF)
        writeBuffer8[1] = UInt8((bits >> 48) & 0xFF)
        writeBuffer8[2] = UInt8((bits >> 40) & 0xFF)
        writeBuffer8[3] = UInt8((bits >> 32) & 0xFF)
        writeBuffer8[4] = UInt8((bits >> 24) & 0xFF)
        writeBuffer8[5] = UInt8((bits >> 16) & 0xFF)
        writeBuffer8[6] = UInt8((bits >> 8) & 0xFF)
        writeBuffer8[7] = UInt8(bits & 0xFF)
        this.transport.write(writeBuffer8)
    }

    /**
     * @brief Write a string to the transport.
     * @param value The string to write (UTF-8 encoded)
     */
    public func writeString(value: String): Unit {
        let bytes: Data = Data(value.toArray())
        this.writeInt32(Int32(bytes.size))
        this.transport.write(bytes)
    }

    /**
     * @brief Write binary data to the transport.
     * @param data The binary data to write
     */
    public func writeBinary(data: Data): Unit {
        let length = Int32(data.size)
        this.writeInt32(length)
        this.transport.write(data)
    }

    /**
     * @brief Write a UUID to the transport.
     * @param uuid The UUID to write (16 bytes in rearranged format)
     */
    public func writeUuid(uuid: UUID): Unit {
        // Get UUID bytes
        let uuidBytes = uuid.getBytes()
        // Reuse writeBuffer16 as a temporary buffer for UUID bytes
        for (i in 0..8) {
            writeBuffer16[i] = uuidBytes[8 + i]
        }
        for (i in 0..8) {
            writeBuffer16[8 + i] = uuidBytes[i]
        }
        this.transport.write(writeBuffer16)
    }

    /**
     * @brief Get the minimum serialized size for a given data type.
     * @param dataType The Thrift data type
     * @return The minimum number of bytes required to serialize this type
     */
    public func getMinSerializedSize(dataType: TType): Int32 {
        match (dataType.toByte()) {
            case 0 => 0 // TType.STOP
            case 1 => 0 // TType.VOID
            case 2 => 1 // TType.BOOL
            case 3 => 1 // TType.BYTE
            case 4 => 8 // TType.DOUBLE
            case 6 => 2 // TType.I16
            case 8 => 4 // TType.I32
            case 10 => 8 // TType.I64
            case 11 => 4 // TType.STRING (length prefix)
            case 12 => 1 // TType.STRUCT (variable size)
            case 13 => 6 // TType.MAP (key type + value type + size)
            case 14 => 5 // TType.SET (element type + size)
            case 15 => 5 // TType.LIST (element type + size)
            case 16 => 16 // TType.UUID
            case _ => 0
        }
    }

    /**
     * @brief Check if the string read length is valid.
     * @param size The length of the string to read.
     * @throws TProtocolException if the string read length is invalid.
     */
    private func checkStringReadLength(size: Int32): Unit {
        if (size < 0) {
            throw TProtocolException(TProtocolException.NEGATIVE_SIZE, "Negative length: ${size}")
        }
        transport.ensureReadBytesAvailable(Int64(size))
    }
}
