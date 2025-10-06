package thrift4cj

/**
 * @brief Thrift-serializable contract for value types used with TProtocol.
 *
 * A type implementing this interface must provide static methods to:
 * - report its Thrift wire type (TType)
 * - read an instance from a TProtocol
 * - write an instance to a TProtocol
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
    public static func thriftType(): TType {
        TType.BOOL
    }

    public static func read(proto: TProtocol): Bool {
        proto.readBool()
    }

    public func write(proto: TProtocol): Unit {
        proto.writeBool(this)
    }
}

extend Byte <: TSerializable<Byte> {
    public static func thriftType(): TType {
        TType.BYTE
    }

    public static func read(proto: TProtocol): Byte {
        proto.readByte()
    }

    public func write(proto: TProtocol): Unit {
        proto.writeByte(this)
    }
}

extend Int8 <: TSerializable<Int8> {
    public static func thriftType(): TType {
        TType.BYTE
    }

    public static func read(proto: TProtocol): Int8 {
        proto.readInt8()
    }

    public func write(proto: TProtocol): Unit {
        proto.writeInt8(this)
    }
}

extend Int16 <: TSerializable<Int16> {
    public static func thriftType(): TType {
        TType.I16
    }

    public static func read(proto: TProtocol): Int16 {
        proto.readInt16()
    }

    public func write(proto: TProtocol): Unit {
        proto.writeInt16(this)
    }
}

extend Int32 <: TSerializable<Int32> {
    public static func thriftType(): TType {
        TType.I32
    }

    public static func read(proto: TProtocol): Int32 {
        proto.readInt32()
    }

    public func write(proto: TProtocol): Unit {
        proto.writeInt32(this)
    }
}

extend Int64 <: TSerializable<Int64> {
    public static func thriftType(): TType {
        TType.I64
    }

    public static func read(proto: TProtocol): Int64 {
        proto.readInt64()
    }

    public func write(proto: TProtocol): Unit {
        proto.writeInt64(this)
    }
}

extend Float64 <: TSerializable<Float64> {
    public static func thriftType(): TType {
        TType.DOUBLE
    }

    public static func read(proto: TProtocol): Float64 {
        proto.readFloat64()
    }

    public func write(proto: TProtocol): Unit {
        proto.writeFloat64(this)
    }
}

extend String <: TSerializable<String> {
    public static func thriftType(): TType {
        TType.STRING
    }

    public static func read(proto: TProtocol): String {
        proto.readString()
    }

    public func write(proto: TProtocol): Unit {
        proto.writeString(this)
    }
}

extend UUID <: TSerializable<UUID> {
    public static func thriftType(): TType {
        TType.UUID
    }

    public static func read(proto: TProtocol): UUID {
        UUID(proto.readBinary())
    }

    public func write(proto: TProtocol): Unit {
        proto.writeBinary(this.getBytes())
    }
}
