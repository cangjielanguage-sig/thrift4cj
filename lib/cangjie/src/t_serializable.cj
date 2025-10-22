package thrift4cj

//cjlint-ignore -start !G.ITF.04 // The type of parameter(s) is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
//cjlint-ignore -start !G.ITF.02 // Prefer implementing interfaces at the type definition level rather than through extension.
/**
 * @brief Thrift-serializable contract for value types used with TProtocol
 * A type implementing this interface must provide static methods to:
 * - report its Thrift wire type (TType)
 * - read an instance from a TProtocol
 * - write an instance to a TProtocol
 * This interface enables automatic serialization and deserialization
 * of primitive and complex types in Thrift protocols.
 */
public interface TSerializable<T> where T <: TSerializable<T> {
    /**
     * @brief The Thrift TType used to encode values of T.
     * @return The wire type for this serializable type
     */
    static func thriftType(): TType

    /**
     * @brief Read a value of type T from TProtocol.
     * @param proto The protocol to read from
     * @return The deserialized value
     */
    static func read(proto: TProtocol): T

    /**
     * @brief Write this value to TProtocol.
     * @param proto The protocol to write to
     */
    func write(proto: TProtocol): Unit

    /**
     * @brief Compare two optional boolean values
     *
     * @param first The first optional boolean value
     * @param second The second optional boolean value
     * @return Ordering based on the comparison
     */
    func compare(first: ?Bool, second: ?Bool): Ordering {
        match ((first, second)) {
            case (Some(first: Bool), Some(second: Bool)) =>
                if (first == second) {
                    Ordering.EQ
                } else {
                    if (first) {
                        Ordering.GT
                    } else {
                        Ordering.LT
                    }
                }
            case (Some(_), None) => Ordering.GT
            case (None, Some(_)) => Ordering.LT
            case (None, None) => Ordering.EQ
        }
    }

    /**
     * @brief Compare two optional values of any comparable type
     *
     * @param first The first optional value
     * @param second The second optional value
     * @return Ordering based on the comparison
     * @tparam TYPE The type of values being compared, must implement Comparable
     */
    func compare<TYPE>(first: ?TYPE, second: ?TYPE): Ordering where TYPE <: Comparable<TYPE> {
        match ((first, second)) {
            case (Some(first: Bool), Some(second: Bool)) => compare(first, second)
            case (Some(first), Some(second)) => first.compare(second)
            case (Some(_), None) => Ordering.GT
            case (None, Some(_)) => Ordering.LT
            case (None, None) => Ordering.EQ
        }
    }
}

extend Bool <: TSerializable<Bool> {
    /**
     * @brief Get the Thrift type for Bool
     * @return TType.BOOL
     */
    public static func thriftType(): TType {
        TType.BOOL
    }

    /**
     * @brief Read a Bool value from protocol
     * @param proto The protocol to read from
     * @return The boolean value
     */
    public static func read(proto: TProtocol): Bool {
        proto.readBool()
    }

    /**
     * @brief Write this Bool value to protocol
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeBool(this)
    }
}

extend Byte <: TSerializable<Byte> {
    /**
     * @brief Get the Thrift type for Byte
     * @return TType.BYTE
     */
    public static func thriftType(): TType {
        TType.BYTE
    }

    /**
     * @brief Read a Byte value from protocol
     * @param proto The protocol to read from
     * @return The byte value
     */
    public static func read(proto: TProtocol): Byte {
        proto.readByte()
    }

    /**
     * @brief Write this Byte value to protocol
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeByte(this)
    }
}

extend Int8 <: TSerializable<Int8> {
    /**
     * @brief Get the Thrift type for Int8
     * @return TType.BYTE
     */
    public static func thriftType(): TType {
        TType.BYTE
    }

    /**
     * @brief Read an Int8 value from protocol
     * @param proto The protocol to read from
     * @return The 8-bit integer value
     */
    public static func read(proto: TProtocol): Int8 {
        proto.readInt8()
    }

    /**
     * @brief Write this Int8 value to protocol
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeInt8(this)
    }
}

extend Int16 <: TSerializable<Int16> {
    /**
     * @brief Get the Thrift type for Int16
     * @return TType.I16
     */
    public static func thriftType(): TType {
        TType.I16
    }

    /**
     * @brief Read an Int16 value from protocol
     * @param proto The protocol to read from
     * @return The 16-bit integer value
     */
    public static func read(proto: TProtocol): Int16 {
        proto.readInt16()
    }

    /**
     * @brief Write this Int16 value to protocol
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeInt16(this)
    }
}

extend Int32 <: TSerializable<Int32> {
    /**
     * @brief Get the Thrift type for Int32
     * @return TType.I32
     */
    public static func thriftType(): TType {
        TType.I32
    }

    /**
     * @brief Read an Int32 value from protocol
     * @param proto The protocol to read from
     * @return The 32-bit integer value
     */
    public static func read(proto: TProtocol): Int32 {
        proto.readInt32()
    }

    /**
     * @brief Write this Int32 value to protocol
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeInt32(this)
    }
}

extend Int64 <: TSerializable<Int64> {
    /**
     * @brief Get the Thrift type for Int64
     * @return TType.I64
     */
    public static func thriftType(): TType {
        TType.I64
    }

    /**
     * @brief Read an Int64 value from protocol
     * @param proto The protocol to read from
     * @return The 64-bit integer value
     */
    public static func read(proto: TProtocol): Int64 {
        proto.readInt64()
    }

    /**
     * @brief Write this Int64 value to protocol
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeInt64(this)
    }
}

extend Float64 <: TSerializable<Float64> {
    /**
     * @brief Get the Thrift type for Float64
     * @return TType.DOUBLE
     */
    public static func thriftType(): TType {
        TType.DOUBLE
    }

    /**
     * @brief Read a Float64 value from protocol
     * @param proto The protocol to read from
     * @return The 64-bit floating point value
     */
    public static func read(proto: TProtocol): Float64 {
        proto.readFloat64()
    }

    /**
     * @brief Write this Float64 value to protocol
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeFloat64(this)
    }
}

extend String <: TSerializable<String> {
    /**
     * @brief Get the Thrift type for String
     * @return TType.STRING
     */
    public static func thriftType(): TType {
        TType.STRING
    }

    /**
     * @brief Read a String value from protocol
     * @param proto The protocol to read from
     * @return The string value
     */
    public static func read(proto: TProtocol): String {
        proto.readString()
    }

    /**
     * @brief Write this String value to protocol
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeString(this)
    }
}

extend UUID <: TSerializable<UUID> {
    /**
     * @brief Get the Thrift type for UUID
     * @return TType.UUID
     */
    public static func thriftType(): TType {
        TType.UUID
    }

    /**
     * @brief Read a UUID value from protocol
     * @param proto The protocol to read from
     * @return The UUID value
     */
    public static func read(proto: TProtocol): UUID {
        UUID(proto.readBinary())
    }

    /**
     * @brief Write this UUID value to protocol
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeBinary(this.getBytes())
    }
}
//cjlint-ignore -end !G.ITF.02
//cjlint-ignore -end !G.ITF.04
