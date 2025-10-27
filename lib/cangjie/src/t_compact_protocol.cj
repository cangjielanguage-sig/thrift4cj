package thrift4cj

import std.collection.ArrayList
import std.collection.ArrayStack
import std.binary.LittleEndianOrder
import std.binary.BigEndianOrder

/**
 * @brief Compact type enumeration for the Thrift compact protocol.
 * Maps Thrift types to their compact protocol representations.
 */
public enum TCType {
    STOP
    | TRUE
    | FALSE
    | I8
    | I16
    | I32
    | I64
    | DOUBLE
    | BINARY
    | LIST
    | SET
    | MAP
    | STRUCT
    | TUUID

    /**
     * @brief Returns enum value as integer.
     */
    public prop value: Int32 {
        get() {
            match (this) {
                case STOP => 0x00
                case TRUE => 0x01
                case FALSE => 0x02
                case I8 => 0x03
                case I16 => 0x04
                case I32 => 0x05
                case I64 => 0x06
                case DOUBLE => 0x07
                case BINARY => 0x08
                case LIST => 0x09
                case SET => 0x0A
                case MAP => 0x0B
                case STRUCT => 0x0C
                case TUUID => 0x0D
            }
        }
    }
}

/**
 * @brief TCompactProtocol implements the Thrift compact protocol
 * This protocol uses variable-length encoding and compact representations
 * to minimize the size of serialized data. It is more efficient than the binary protocol
 * for sparse data structures and small numeric values, using zigzag encoding
 * for integers and field delta encoding for structs.
 */
public class TCompactProtocol <: TProtocol {
    public static let PROTOCOL_ID: Byte = 0x82_u8
    public static let VERSION: Byte = 1_u8
    public static let VERSION_MASK: Byte = 0x1F_u8
    public static let TYPE_MASK: Byte = 0xE0_u8
    public static let TYPE_BITS: Byte = 0x07_u8
    public static let TYPE_SHIFT_AMOUNT: Int32 = 5_i32

    private let transport: TTransport

    // State
    private var lastField = ArrayStack<Byte>()
    private var lastFieldId: Byte = 0_u8
    private var boolFieldType: ?TType = None
    private var boolFieldId: ?Int32 = None
    private var boolFieldName: ?String = None
    private var booleanValue: ?Bool = None
    private let tmpBuf = Array<UInt8>(8, repeat: 0u8)

    private var currentMessageName: ?String = None

    private static let INVERTED_7F: UInt64 = !0x7F_u64
    private static let INVERTED_7F_32: UInt32 = !0x7F_u32

    /**
     * @brief Creates a TCompactProtocol instance.
     * @param transport The transport layer to use for data transmission
     */
    public init(transport: TTransport) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this.transport = transport
    }

    /**
     * @brief Get the minimum serialized size for a given data type.
     * @param dataType The Thrift data type
     * @return The minimum number of bytes required to serialize this type in compact format
     */
    public func getMinSerializedSize(dataType: TType): Int64 {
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
     * @brief Convert a signed 32-bit integer to zigzag encoded unsigned integer.
     * ZigZag encoding maps signed integers to unsigned integers so that
     * numbers with a small absolute value have a small varint encoded value.
     * @param n The signed integer to encode
     * @return The zigzag encoded unsigned integer
     */
    private func i32ToZigZag(n: Int32): UInt32 {
        UInt32((n << 1) ^ (n >> 31))
    }

    /**
     * @brief Convert a signed 64-bit integer to zigzag encoded unsigned integer.
     * @param n The signed integer to encode
     * @return The zigzag encoded unsigned integer
     */
    public static func i64ToZigZag(n: Int64): UInt64 {
        UInt64((n << 1) ^ (n >> 63))
    }

    private func zigZagToI32(u: UInt32): Int32 {
        Int32(u >> 1) ^ -Int32(u & 1)
    }

    private func zigZagToI64(u: UInt64): Int64 {
        Int64(u >> 1) ^ -Int64(u & 1)
    }

    private let writeByteReusableData = ReusableData(1)

    private func writeByteDirect(b: Byte): Unit {
        writeByteReusableData[0] = b
        transport.write(writeByteReusableData)
    }

    private func readByteDirect(): Byte {
        transport.readAll(tmpBuf, 0, 1)
        tmpBuf[0]
    }

    private let writeVarint32ReusableData = ReusableData(4)

    private func writeVarint32(value: UInt32): Unit {
        writeVarint32ReusableData.buffer.clear()

        var v = value // cjlint-ignore !G.VAR.02 Prefere variable to follow principle of minimizing scope
        while (true) {
            if ((v & INVERTED_7F_32) == 0) {
                writeVarint32ReusableData.buffer.add(UInt8(v))
                break
            } else {
                writeVarint32ReusableData.buffer.add(UInt8((v & 0x7F_u32) | 0x80_u32))
                v >>= 7
            }
        }
        transport.write(writeVarint32ReusableData)
    }

    private let writeVarint64ReusableData = ReusableData(8)

    private func writeVarint64(value: UInt64): Unit {
        var v = value // cjlint-ignore !G.VAR.02 Prefere variable to follow principle of minimizing scope
        writeVarint64ReusableData.buffer.clear()

        while (true) {
            if ((v & INVERTED_7F) == 0) {
                writeVarint64ReusableData.buffer.add(UInt8(v))
                break
            } else {
                writeVarint64ReusableData.buffer.add(UInt8((v & 0x7F_u64) | 0x80_u64))
                v >>= 7
            }
        }
        transport.write(writeVarint64ReusableData)
    }

    private func readVarint32(): UInt32 {
        var result: UInt32 = 0
        var shift: UInt32 = 0 // cjlint-ignore !G.VAR.02 Prefere variable to follow principle of minimizing scope
        while (true) {
            let bbyte: UInt8 = readByteDirect()
            result |= UInt32(bbyte & 0x7F) << shift
            if ((bbyte & 0x80) == 0) {
                break
            }
            shift += 7
        }

        return result
    }

    private func readVarint64(): UInt64 {
        var result: UInt64 = 0
        var shift: UInt64 = 0 // cjlint-ignore !G.VAR.02 Predere variable to follow principle of minimizing scope
        while (true) {
            let bbyte: UInt8 = readByteDirect()
            result |= UInt64(bbyte & 0x7F) << shift
            if ((bbyte & 0x80) == 0) {
                break
            }
            shift += 7
        }

        return result
    }

    private func ttype(compactTypeVal: Byte): TType {
        match (compactTypeVal) {
            case 0x00_u8 => TType.STOP
            case 0x01_u8 | 0x02_u8 => TType.BOOL
            case 0x03_u8 => TType.BYTE
            case 0x04_u8 => TType.I16
            case 0x05_u8 => TType.I32
            case 0x06_u8 => TType.I64
            case 0x07_u8 => TType.DOUBLE
            case 0x08_u8 => TType.STRING
            case 0x09_u8 => TType.LIST
            case 0x0A_u8 => TType.SET
            case 0x0B_u8 => TType.MAP
            case 0x0C_u8 => TType.STRUCT
            case 0x0D_u8 => TType.UUID
            case _ => TType.VOID
        }
    }

    private func compactType(ttype: TType): Byte {
        match (ttype) {
            case TType.STOP => 0x00_u8
            case TType.VOID => 0x03_u8
            case TType.BOOL => 0x02_u8
            case TType.BYTE => 0x03_u8
            case TType.DOUBLE => 0x07_u8
            case TType.I16 => 0x04_u8
            case TType.I32 => 0x05_u8
            case TType.I64 => 0x06_u8
            case TType.STRING => 0x08_u8
            case TType.STRUCT => 0x0C_u8
            case TType.MAP => 0x0B_u8
            case TType.SET => 0x0A_u8
            case TType.LIST => 0x09_u8
            case TType.UUID => 0x0D_u8
        }
    }

    /**
     * @brief Read the beginning of a message from the transport.
     * @return Tuple containing (message name, message type, sequence ID)
     * @throws TException if protocol ID or version is invalid
     */
    public func readMessageBegin(): (String, TMessageType, Int32) {
        let protoId = readByteDirect()
        if (protoId != TCompactProtocol.PROTOCOL_ID) {
            throw TException("Wrong Protocol ID")
        }

        let versionAndType = readByteDirect()
        let version = versionAndType & TCompactProtocol.VERSION_MASK
        if (version != TCompactProtocol.VERSION) {
            throw TException("Bad Protocol Version")
        }
        let typeBits = (Int32(versionAndType) >> TCompactProtocol.TYPE_SHIFT_AMOUNT) & Int32(TCompactProtocol.TYPE_BITS)
        let messageType = match (typeBits) {
            case 1_i32 => TMessageType.CALL
            case 2_i32 => TMessageType.REPLY
            case 3_i32 => TMessageType.EXCEPTION
            case 4_i32 => TMessageType.ONEWAY
            case _ => TMessageType.CALL
        }
        let seq = zigZagToI32(readVarint32())
        let name = this.readString()
        (name, messageType, seq)
    }
    /**
     * @brief Read the end of a message.
     * No-op for compact protocol.
     */
    public func readMessageEnd(): Unit {}

    /**
     * @brief Read the beginning of a struct.
     * @return Empty string as struct names are not transmitted in compact protocol
     */
    public func readStructBegin(): String {
        lastField.add(lastFieldId)
        lastFieldId = 0
        return ""
    }

    /**
     * @brief Read the end of a struct.
     */
    public func readStructEnd(): Unit {
        lastFieldId = lastField.remove() ?? 0
    }

    /**
     * @brief Read the beginning of a field.
     * Handles field delta encoding and boolean value optimization.
     * @return TField containing field type and ID
     * @throws TException if field reading fails
     */
    public func readFieldBegin(): TField {
        let header = readByteDirect()
        let typeNibble = header & 0x0F_u8
        if (typeNibble == 0_u8) {
            return TField(String.empty, TType.STOP, 0)
        }

        var fieldId: Int32 = 0
        let modifier = (header & 0xF0_u8) >> 4
        if (modifier == 0_u8) {
            fieldId = Int32(zigZagToI32(readVarint32()))
        } else {
            fieldId = Int32(Int32(lastFieldId) + Int32(modifier))
        }

        let fieldType = ttype(typeNibble)
        if (typeNibble == UInt8(TCType.TRUE.value) || typeNibble == UInt8(TCType.FALSE.value)) {
            booleanValue = (typeNibble == UInt8(TCType.TRUE.value))
        }
        lastFieldId = UInt8(fieldId)
        TField(String.empty, fieldType, Int16(fieldId))
    }
    /**
     * @brief Read the end of a field.
     * No-op for compact protocol.
     */
    public func readFieldEnd(): Unit {}

    /**
     * @brief Read the beginning of a map
     * @return Tuple containing (key type, value type, size)
     * @throws TException if map reading fails
     */
    public func readMapBegin(): (TType, TType, Int32) {
        var keyAndValueType: Byte = 0x08_u8 // default BINARY
        let size = readVarint32()
        if (size != 0) {
            keyAndValueType = readByteDirect()
        }
        let keyType = ttype((keyAndValueType >> 4))
        let valueType = ttype(keyAndValueType & 0x0F_u8)
        return (keyType, valueType, Int32(size))
    }

    /**
     * @brief Read the end of a map
     * No-op for compact protocol.
     */
    public func readMapEnd(): Unit {}

    /**
     * @brief Read the beginning of a set
     * @return Tuple containing (element type, size)
     * @throws TException if set reading fails
     */
    public func readSetBegin(): (TType, Int32) {
        readListBegin()
    }

    /**
     * @brief Read the end of a set
     * No-op for compact protocol.
     */
    public func readSetEnd(): Unit {}

    /**
     * @brief Read the beginning of a list
     * @return Tuple containing (element type, size)
     * @throws TException if list reading fails
     */
    public func readListBegin(): (TType, Int32) {
        let sizeAndType = readByteDirect()
        var size: UInt32 = UInt32(sizeAndType >> 4) & 0x0F
        let elementType = ttype(sizeAndType & 0x0F)
        if (size == 15) {
            size = readVarint32()
        }
        return (elementType, Int32(size))
    }

    /**
     * @brief Read the end of a list
     * No-op for compact protocol.
     */
    public func readListEnd(): Unit {}

    /**
     * @brief Read a string from the transport.
     * @return The UTF-8 decoded string
     * @throws TException if string reading fails
     */
    public func readString(): String {
        let length = readVarint32()
        if (length == 0) {
            return String.empty
        }
        let data = Array<UInt8>(Int64(length), repeat: 0u8)
        transport.readAll(data)
        return String.fromUtf8(data)
    }

    /**
     * @brief Read a boolean value from the transport.
     * Uses cached boolean value if available from field reading.
     * @return The boolean value
     */
    public func readBool(): Bool {
        match (booleanValue) {
            case Some(v) =>
                booleanValue = None
                return v
            case None =>
                let b = readByteDirect()
                Int32(b) == TCType.TRUE.value
        }
    }

    /**
     * @brief Read a single byte from the transport.
     * @return The byte value
     */
    public func readByte(): Byte {
        UInt8(readByteDirect())
    }
    /**
     * @brief Read a 16-bit integer from the transport
     * @return The 16-bit integer value (zigzag decoded)
     * @throws TException if reading fails
     */
    public func readInt16(): Int16 {
        Int16(zigZagToI32(readVarint32()))
    }
    /**
     * @brief Read a 32-bit integer from the transport
     * @return The 32-bit integer value (zigzag decoded)
     * @throws TException if reading fails
     */
    public func readInt32(): Int32 {
        zigZagToI32(readVarint32())
    }
    /**
     * @brief Read a 64-bit integer from the transport
     * @return The 64-bit integer value (zigzag decoded)
     * @throws TException if reading fails
     */
    public func readInt64(): Int64 {
        zigZagToI64(readVarint64())
    }

    /**
     * @brief Read a 64-bit floating point number from the transport
     * @return The 64-bit floating point value
     * @throws TException if reading fails
     */
    public func readFloat64(): Float64 {
        transport.readAll(tmpBuf, 0, 8)
        return littleEndianBytesToFloat64(tmpBuf.slice(0, 8))
    }

    /**
     * @brief Read binary data from the transport.
     * @return The binary data as a Data object
     */
    public func readBinary(): Data {
        let length = readVarint32()
        let data = Array<UInt8>(Int64(length), repeat: 0u8)
        transport.readAll(data)
        return Data(data)
    }

    /**
     * @brief Read a UUID from the transport.
     * @return The UUID object from 16 bytes
     */
    public func readUuid(): UUID {
        let data = Array<UInt8>(16, repeat: 0u8)
        transport.readAll(data, 0, 16)
        UUID(Data(data))
    }

    /**
     * @brief Read a message type from the transport
     * @return The message type (CALL, REPLY, EXCEPTION, ONEWAY)
     * @throws TException if reading fails
     */
    public func readMessageType(): TMessageType {
        let b = this.readByte()
        TMessageType.fromByte(b)
    }

    /**
     * @brief Write the beginning of a message to the transport.
     * @param name The name of the message/method
     * @param messageType The type of the message
     * @param sequenceID The sequence ID for message correlation
     * @throws TException if message writing fails
     */
    public func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        writeByteDirect(TCompactProtocol.PROTOCOL_ID)
        let typeBits = UInt8((messageType.toInt32()) << TCompactProtocol.TYPE_SHIFT_AMOUNT) & TCompactProtocol.TYPE_MASK
        let next: UInt8 = (TCompactProtocol.VERSION & TCompactProtocol.VERSION_MASK) | typeBits
        writeByteDirect(next)
        writeVarint32(i32ToZigZag(sequenceID))
        this.writeString(name)
        this.currentMessageName = Some(name)
    }

    /**
     * @brief Write the end of a message.
     * No-op for compact protocol.
     */
    public func writeMessageEnd(): Unit {}

    /**
     * @brief Write the beginning of a struct.
     * @param name The struct name (ignored in compact protocol)
     */
    public func writeStructBegin(_: String): Unit {
        lastField.add(lastFieldId)
        lastFieldId = 0
    }

    /**
     * @brief Write the end of a struct.
     */
    public func writeStructEnd(): Unit {
        lastFieldId = lastField.remove() ?? 0
    }

    /**
     * @brief Write the beginning of a field
     * @param name The field name
     * @param fieldType The field type
     * @param fieldID The field ID
     * @throws TException if field writing fails
     */
    public func writeFieldBegin(name: String, fieldType: TType, fieldID: Int32): Unit {
        if (fieldType == TType.BOOL) {
            boolFieldName = Some(name)
            boolFieldType = Some(fieldType)
            boolFieldId = Some(fieldID)
            return
        }
        writeFieldBeginInternal(fieldType, UInt8(fieldID), 0xFF)
    }

    private func writeFieldBeginInternal(fieldType: TType, fieldID: UInt8, typeOverride: Byte): Unit {
        let typeToWrite: Byte = if (typeOverride == 0xFF_u8) { // cjlint-ignore !G.VAR.02 Prefere variable to follow principle of minimizing scope
            compactType(fieldType)
        } else {
            typeOverride
        }

        let diff: UInt8 = fieldID - lastFieldId

        if (fieldID > lastFieldId && diff <= 15) {
            writeByteDirect(diff << 4 | typeToWrite)
        } else {
            writeByteDirect(typeToWrite)
            writeInt16(Int16(fieldID))
        }

        lastFieldId = fieldID
    }

    /**
     * @brief Write a field stop marker.
     */
    public func writeFieldStop(): Unit {
        writeByteDirect(UInt8(TCType.STOP.value))
    }

    /**
     * @brief Write the end of a field.
     * No-op for compact protocol.
     */
    public func writeFieldEnd(): Unit {}

    /**
     * @brief Write the beginning of a map
     * @param keyType The type of the map keys
     * @param valueType The type of the map values
     * @param size The number of key-value pairs in the map
     * @throws TException if map writing fails
     */
    public func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit {
        if (size == 0) {
            writeByteDirect(0_u8)
        } else {
            writeVarint32(UInt32(size))
            let compactedTypes: UInt8 = compactType(keyType) << 4 | compactType(valueType)
            writeByteDirect(compactedTypes)
        }
    }

    /**
     * @brief Write the end of a map
     * No-op for compact protocol.
     */
    public func writeMapEnd(): Unit {}

    /**
     * @brief Write the beginning of a set
     * @param elementType The type of elements in the set
     * @param size The number of elements in the set
     * @throws TException if set writing fails
     */
    public func writeSetBegin(elementType: TType, size: Int32): Unit {
        writeCollectionBegin(elementType, size)
    }

    /**
     * @brief Write the end of a set
     * No-op for compact protocol.
     */
    public func writeSetEnd(): Unit {}

    /**
     * @brief Write the beginning of a list
     * @param elementType The type of elements in the list
     * @param size The number of elements in the list
     * @throws TException if list writing fails
     */
    public func writeListBegin(elementType: TType, size: Int32): Unit {
        writeCollectionBegin(elementType, size)
    }

    private func writeCollectionBegin(elementType: TType, size: Int32): Unit {
        let ctype: Byte = compactType(elementType) // cjlint-ignore !G.VAR.02 Prefere variable to follow principle of minimizing scope
        if (size <= 14) {
            writeByteDirect(UInt8(size << 4_i32) | ctype)
        } else {
            writeByteDirect(0xF0_u8 | ctype)
            writeVarint32(UInt32(size))
        }
    }

    /**
     * @brief Write the end of a list
     * No-op for compact protocol.
     */
    public func writeListEnd(): Unit {}

    /**
     * @brief Write a string to the transport.
     * @param value The string to write (UTF-8 encoded)
     */
    public func writeString(value: String): Unit {
        let writeStringData = Data(value)
        writeVarint32(UInt32(writeStringData.size))

        if (writeStringData.size > 0) {
            transport.write(writeStringData)
        }
    }

    /**
     * @brief Write a boolean value to the transport
     * @param value The boolean value to write
     */
    public func writeBool(value: Bool): Unit {
        match (boolFieldId) {
            case Some(fid) => match (boolFieldType) { // cjlint-ignore !G.VAR.02 Prefere variable to follow principle of minimizing scope
                case Some(ft) =>
                    let tOverride = if (value) {
                        TCType.TRUE.value
                    } else {
                        TCType.FALSE.value
                    }
                    writeFieldBeginInternal(ft, UInt8(fid), UInt8(tOverride))
                    boolFieldId = None
                    boolFieldType = None
                    boolFieldName = None

                case None =>
                    let tOverride = if (value) {
                        TCType.TRUE.value
                    } else {
                        TCType.FALSE.value
                    }
                    writeByteDirect(UInt8(tOverride))
            }

            case None =>
                let tOverride = if (value) {
                    TCType.TRUE.value
                } else {
                    TCType.FALSE.value
                }
                writeByteDirect(UInt8(tOverride))
        }
    }

    /**
     * @brief Write a single byte to the transport
     * @param value The byte value to write
     */
    public func writeByte(value: Byte): Unit {
        writeByteDirect(value)
    }
    /**
     * @brief Write a 16-bit integer to the transport
     * @param value The 16-bit integer to write (zigzag encoded)
     */
    public func writeInt16(value: Int16): Unit {
        writeVarint32(i32ToZigZag(Int32(value)))
    }
    /**
     * @brief Write a 32-bit integer to the transport
     * @param value The 32-bit integer to write (zigzag encoded)
     */
    public func writeInt32(value: Int32): Unit {
        writeVarint32(i32ToZigZag(value))
    }
    /**
     * @brief Write a 64-bit integer to the transport
     * @param value The 64-bit integer to write (zigzag encoded)
     */
    public func writeInt64(value: Int64): Unit {
        writeVarint64(i64ToZigZag(value))
    }

    /**
     * @brief Write a 64-bit floating point number to the transport
     * @param value The 64-bit floating point number to write
     */
    public func writeFloat64(value: Float64): Unit {
        transport.write(float64ToLittleEndianBytes(value))
    }

    /**
     * @brief Write binary data to the transport.
     * @param data The binary data to write
     */
    public func writeBinary(data: Data): Unit {
        writeVarint32(UInt32(data.size))
        if (data.size > 0) {
            transport.write(data)
        }
    }

    /**
     * @brief Write a UUID to the transport.
     * @param uuid The UUID to write (16 bytes)
     */
    public func writeUuid(uuid: UUID): Unit {
        let b = uuid.getBytes()
        transport.write(b)
    }

    /**
     * @brief Write the beginning of a field using TField object
     * @param field The field information containing name, type, and ID
     */
    public func writeFieldBegin(field: TField): Unit {
        this.writeFieldBegin(field.name, field.fieldType, Int32(field.id))
    }

    /**
     * @brief Get the underlying transport.
     * @return The transport used by this protocol
     */
    public func getTransport(): TTransport { //cjlint-ignore !G.ITF.04 // The return type of function is interface, please avoid directly using interface as return type, and Try to constrain the generic type by interface as return type.
        this.transport
    }

    /**
     * @brief Check if there are enough bytes available to read a map
     * @param _ The map to check (unused parameter)
     * @tparam KEY The key type of the map
     * @tparam VALUE The value type of the map
     */
    public func checkReadBytesAvailable<KEY, VALUE>(_: TMap<KEY, VALUE>): Unit where KEY <: TSerializable<KEY> & Hashable & Equatable<KEY>,
        VALUE <: TSerializable<VALUE> & Hashable & Equatable<VALUE> {}

    /**
     * @brief Check if there are enough bytes available to read a list
     * @param _ The list to check (unused parameter)
     * @tparam T The element type of the list
     */
    public func checkReadBytesAvailable<T>(_: TList<T>): Unit where T <: TSerializable<T> & Hashable & Equatable<T> {}

    /**
     * @brief Check if there are enough bytes available to read a set
     * @param _ The set to check (unused parameter)
     * @tparam T The element type of the set
     */
    public func checkReadBytesAvailable<T>(_: TSet<T>): Unit where T <: TSerializable<T> & Hashable & Equatable<T> {}

    /**
     * @brief Get the minimum serialized size for a byte value
     * @param _ The byte value (unused parameter)
     * @return Always returns 0 for byte values
     */
    public func getMinSerializedSize(_: Byte): Int64 {
        0
    }

    /**
     * @throws IllegalArgumentException if littleEndianBytes has size less than 8 bytes
     */
    private func littleEndianBytesToFloat64(littleEndianBytes: Array<UInt8>): Float64 {
        return match (Endian.Platform) {
            case Big => Float64.readBigEndian(littleEndianBytes)
            case Little => Float64.readLittleEndian(littleEndianBytes)
        }
    }

    private let writeFloat64Data = Data(8, repeat: 0)

    private func float64ToLittleEndianBytes(littleOrBigEndianValue: Float64): Data {
        match (Endian.Platform) {
            case Big => littleOrBigEndianValue.writeBigEndian(writeFloat64Data.getStorage())
            case Little => littleOrBigEndianValue.writeLittleEndian(writeFloat64Data.getStorage())
        }

        return writeFloat64Data
    }
}
