package thrift4cj

/**
 * @brief Interface for Thrift enum types.
 * Provides serialization, comparison, and hashing capabilities for enums.
 * Enums are serialized as 32-bit integers in Thrift protocol.
 */
public interface TEnum<T> <: TSerializable<T> & Comparable<T> & Hashable where T <: TEnum<T> {
    /**
     * @brief The raw integer value of this enum constant.
     */
    prop rawValue: Int32

    /**
     * @brief Returns the Thrift type for enums (always I32).
     * @return TType.I32
     */
    static func thriftType(): TType {
        TType.I32
    }

    func hashCode(): Int64 {
        rawValue.hashCode()
    }

    /**
     * @brief Read an enum value from the protocol.
     * @param protocol The protocol to read from
     * @return The enum value
     * @throws TProtocolException if the value is not valid for this enum
     */
    static func read(protocol: TProtocol): T { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let rawValue = protocol.readInt32()
        match (findByValue(rawValue)) {
            case Some(enumValue) => enumValue
            case None => throw TProtocolException("Invalid Operation value: ${rawValue}")
        }
    }

    /**
     * @brief Write this enum value to the protocol.
     * @param protocol The protocol to write to
     */
    func write(protocol: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        protocol.writeInt32(rawValue)
    }

    func compare(other: T): Ordering {
        this.rawValue.compare(other.rawValue)
    }

    static func findByValue(value: Int32): ?T
    func toString(): String
}
