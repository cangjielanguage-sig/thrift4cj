package thrift4cj

import std.convert.*

/**
 * TBinaryProtocol implements the Thrift binary protocol.
 * This protocol writes data in a binary format that is efficient for network transmission.
 */
public class TBinaryProtocol <: TProtocol {
    // Version constants
    private static let VERSION_MASK: Int64 = 0xffff0000
    private static let VERSION_1: Int64 = 0x80010000

    private let transport: TTransport
    private let strictRead: Bool
    private let strictWrite: Bool

    public init(transport: TTransport) {
        this.transport = transport
        this.strictRead = false
        this.strictWrite = false
    }

    public init(transport: TTransport, strictRead: Bool, strictWrite: Bool) {
        this.transport = transport
        this.strictRead = strictRead
        this.strictWrite = strictWrite
    }

    public func readMessageBegin(): (String, TMessageType, Int32) {
        let size = this.readInt32()
        if (size < 0) {
            // Versioned message (new format)
            let version = Int64(size) & VERSION_MASK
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

    public func readMessageEnd(): Unit {
        // No-op for binary protocol
    }

    public func readStructBegin(): String {
        // Binary protocol doesn't read struct names
        return String.empty
    }

    public func readStructEnd(): Unit {
        // No-op for binary protocol
    }

    public func readFieldBegin(): TField {
        let fieldType = this.readByte()
        if (fieldType == TType.STOP.toByte()) {
            return TField(String.empty, TType.STOP, 0)
        }
        let id = this.readInt16()
        return TField(String.empty, TType.fromByte(fieldType), id)
    }

    public func readFieldEnd(): Unit {
        // No-op for binary protocol
    }

    public func readMapBegin(): (TType, TType, Int32) {
        let keyType = TType.fromByte(this.readByte())
        let valueType = TType.fromByte(this.readByte())
        let size = this.readInt32()
        return (keyType, valueType, size)
    }

    public func readMapEnd(): Unit {
        // No-op for binary protocol
    }

    public func readSetBegin(): (TType, Int32) {
        let elementType = TType.fromByte(this.readByte())
        let size = this.readInt32()
        return (elementType, size)
    }

    public func readSetEnd(): Unit {
        // No-op for binary protocol
    }

    public func readListBegin(): (TType, Int32) {
        let elementType = TType.fromByte(this.readByte())
        let size = this.readInt32()
        return (elementType, size)
    }

    public func readListEnd(): Unit {
        // No-op for binary protocol
    }

    public func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        if (this.strictWrite) {
            let version = Int32(VERSION_1 | Int64(messageType.toByte()))
            this.writeInt32(version)
            this.writeString(name)
            this.writeInt32(sequenceID)
        } else {
            this.writeString(name)
            this.writeByte(messageType.toByte())
            this.writeInt32(sequenceID)
        }
    }

    public func writeMessageEnd(): Unit {
        // No-op for binary protocol
    }

    public func writeStructBegin(name: String): Unit {
        // Binary protocol doesn't write struct names
    }

    public func writeStructEnd(): Unit {
        // No-op for binary protocol
    }

    public func writeFieldBegin(field: TField): Unit {
        this.writeByte(field.fieldType.toByte())
        this.writeInt16(field.id)
    }

    public func writeFieldStop(): Unit {
        this.writeByte(TType.STOP.toByte())
    }

    public func writeFieldEnd(): Unit {
        // No-op for binary protocol
    }

    public func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit {
        this.writeByte(keyType.toByte())
        this.writeByte(valueType.toByte())
        this.writeInt32(size)
    }

    public func writeMapEnd(): Unit {
        // No-op for binary protocol
    }

    public func writeSetBegin(elementType: TType, size: Int32): Unit {
        this.writeByte(elementType.toByte())
        this.writeInt32(size)
    }

    public func writeSetEnd(): Unit {
        // No-op for binary protocol
    }

    public func writeListBegin(elementType: TType, size: Int32): Unit {
        this.writeByte(elementType.toByte())
        this.writeInt32(size)
    }

    public func writeListEnd(): Unit {
        // No-op for binary protocol
    }

    public func getTransport(): TTransport {
        this.transport
    }

    public func readBool(): Bool {
        let byte = this.readByte()
        byte != 0u8
    }

    public func readBinary(): Data {
        let size = this.readInt32()
        if (size == 0) {
            return []
        }

        // Check for negative size (invalid)
        if (size < 0) {
            throw TProtocolException(TProtocolException.NEGATIVE_SIZE, "Negative binary size")
        }

        // Read the binary data
        let data = this.transport.read(size)
        if (Int32(data.size) < size) {
            throw TProtocolException(TProtocolException.UNKNOWN, "Unexpected end of input")
        }

        return data
    }

    public func readByte(): Byte {
        let bytes = this.transport.read(1)
        if (bytes.size < 1) {
            throw TProtocolException(TProtocolException.UNKNOWN, "Unexpected end of input")
        }
        bytes[0]
    }

    public func readInt16(): Int16 {
        let bytes = this.transport.read(2)
        if (bytes.size < 2) {
            throw TProtocolException(TProtocolException.UNKNOWN, "Unexpected end of input")
        }
        // Convert big-endian bytes to Int16
        (Int16(bytes[0]) << 8) | Int16(bytes[1])
    }

    public func readInt32(): Int32 {
        let bytes = this.transport.read(4)
        if (bytes.size < 4) {
            throw TProtocolException(TProtocolException.UNKNOWN, "Unexpected end of input")
        }
        // Convert big-endian bytes to Int32
        (Int32(bytes[0]) << 24) | (Int32(bytes[1]) << 16) | (Int32(bytes[2]) << 8) | Int32(bytes[3])
    }

    public func readInt64(): Int64 {
        let bytes = this.transport.read(8)
        if (bytes.size < 8) {
            throw TProtocolException(TProtocolException.UNKNOWN, "Unexpected end of input")
        }
        // Convert big-endian bytes to Int64
        (Int64(bytes[0]) << 56) | (Int64(bytes[1]) << 48) | (Int64(bytes[2]) << 40) | (Int64(bytes[3]) << 32) | (Int64(bytes[4]) <<
            24) | (Int64(bytes[5]) << 16) | (Int64(bytes[6]) << 8) | Int64(bytes[7])
    }

    public func readFloat64(): Float64 {
        let bytes = this.transport.read(8)
        if (bytes.size < 8) {
            throw TProtocolException(TProtocolException.UNKNOWN, "Unexpected end of input")
        }
        // Convert big-endian bytes to Int64 bits, then to Float64
        let bits = (UInt64(bytes[0]) << 56) | (UInt64(bytes[1]) << 48) | (UInt64(bytes[2]) << 40) | (UInt64(bytes[3]) <<
            32) | (UInt64(bytes[4]) << 24) | (UInt64(bytes[5]) << 16) | (UInt64(bytes[6]) << 8) | UInt64(bytes[7])
        Float64.fromBits(bits)
    }

    public func readString(): String {
        let length = this.readInt32()
        if (length < 0) {
            throw TProtocolException(TProtocolException.NEGATIVE_SIZE, "Negative string length")
        }
        this.readStringBody(length)
    }

    private func readStringBody(size: Int32): String {
        if (size == 0) {
            return String.empty
        }
        let bytes = this.transport.read(size)
        if (Int32(bytes.size) < size) {
            throw TProtocolException(TProtocolException.UNKNOWN, "Unexpected end of input")
        }
        // Convert bytes to string (assuming UTF-8 encoding)
        String.fromUtf8(bytes)
    }

    public func readMessageType(): TMessageType {
        let byte = this.readByte()
        TMessageType.fromByte(byte)
    }

    public func readUuid(): UUID {
        // Read 16 bytes for UUID
        let bytes = this.transport.read(16)
        if (bytes.size < 16) {
            throw TProtocolException(TProtocolException.UNKNOWN, "Unexpected end of input")
        }

        // Reconstruct UUID bytes in correct order
        let uuidBytes = Array<Byte>(16, repeat: 0u8)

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

    public func writeBool(value: Bool): Unit {
        let byteValue = if (value) {
            1u8
        } else {
            0u8
        }
        this.writeByte(byteValue)
    }

    public func writeByte(value: Byte): Unit {
        this.transport.write([value])
    }

    public func writeInt16(value: Int16): Unit {
        // Convert Int16 to big-endian bytes
        let bytes = [UInt8((value >> 8) & 0xFF), UInt8(value & 0xFF)]
        this.transport.write(bytes)
    }

    public func writeInt32(value: Int32): Unit {
        // Convert Int32 to big-endian bytes
        let bytes = [UInt8((value >> 24) & 0xFF), UInt8((value >> 16) & 0xFF), UInt8((value >> 8) & 0xFF),
            UInt8(value & 0xFF)]
        this.transport.write(bytes)
    }

    public func writeInt64(value: Int64): Unit {
        // Convert Int64 to big-endian bytes
        let bytes = [UInt8((value >> 56) & 0xFF), UInt8((value >> 48) & 0xFF), UInt8((value >> 40) & 0xFF),
            UInt8((value >> 32) & 0xFF), UInt8((value >> 24) & 0xFF), UInt8((value >> 16) & 0xFF),
            UInt8((value >> 8) & 0xFF), UInt8(value & 0xFF)]
        this.transport.write(bytes)
    }

    public func writeFloat64(value: Float64): Unit {
        // Convert Float64 to big-endian bytes using bit manipulation
        let bits = value.toBits()
        let bytes = [UInt8((bits >> 56) & 0xFF), UInt8((bits >> 48) & 0xFF), UInt8((bits >> 40) & 0xFF),
            UInt8((bits >> 32) & 0xFF), UInt8((bits >> 24) & 0xFF), UInt8((bits >> 16) & 0xFF), UInt8((bits >> 8) & 0xFF),
            UInt8(bits & 0xFF)]
        this.transport.write(bytes)
    }

    public func writeString(value: String): Unit {
        let bytes = value.toArray()
        this.writeInt32(Int32(bytes.size))
        this.transport.write(bytes)
    }

    public func writeBinary(data: Data): Unit {
        let length = Int32(data.size)
        this.writeInt32(length)
        this.transport.write(data)
    }

    public func writeUuid(uuid: UUID): Unit {
        // Get UUID bytes
        let uuidBytes = uuid.getBytes()

        // Create temporary buffer for UUID bytes
        let inoutTemp = Array<Byte>(16, repeat: 0u8)

        // Extract least significant bits (last 8 bytes)
        for (i in 0..8) {
            inoutTemp[i] = uuidBytes[8 + i]
        }

        // Extract most significant bits (first 8 bytes)
        for (i in 0..8) {
            inoutTemp[8 + i] = uuidBytes[i]
        }

        // Write the 16 bytes to transport
        this.transport.write(inoutTemp)
    }

    public func checkReadBytesAvailable<KEY, VALUE>(map: TMap<KEY, VALUE>): Unit where KEY <: TSerializable<KEY> & Hashable & Equatable<KEY>,
        VALUE <: TSerializable<VALUE> & Hashable & Equatable<VALUE> {
        // For TMap, we need to check based on the generic types K and V
        // Since we can't access the generic types at runtime, we'll use a conservative estimate
        let elemSize = this.getMinSerializedSize(TType.STRING.toByte()) + this.getMinSerializedSize(
            TType.STRING.toByte())
        // TODO: Implement proper byte availability checking when transport supports it
        // this.transport.checkReadBytesAvailable(map.size * elemSize)
    }

    public func checkReadBytesAvailable<T>(list: TList<T>): Unit where T <: TSerializable<T> & Hashable & Equatable<T> {
        // For TList, we need to check based on the generic type E
        // Since we can't access the generic types at runtime, we'll use a conservative estimate
        let elemSize = this.getMinSerializedSize(TType.STRING.toByte())
        // TODO: Implement proper byte availability checking when transport supports it
        // this.transport.checkReadBytesAvailable(list.size * elemSize)
    }

    public func checkReadBytesAvailable<T>(set: TSet<T>): Unit where T <: TSerializable<T> & Hashable & Equatable<T> {
        // For TSet, we need to check based on the generic type E
        // Since we can't access the generic types at runtime, we'll use a conservative estimate
        let elemSize = this.getMinSerializedSize(TType.STRING.toByte())
        // TODO: Implement proper byte availability checking when transport supports it
        // this.transport.checkReadBytesAvailable(set.size * elemSize)
    }

    public func getMinSerializedSize(dataType: Byte): Int32 {
        match (dataType) {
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
}
