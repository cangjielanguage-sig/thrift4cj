package thrift4cj

/**
 * @brief Enumeration of Thrift data types
 * Defines all supported data types in the Thrift protocol with their
 * corresponding wire format byte values. Each type has a unique byte
 * identifier used in the binary wire format for efficient serialization.
 */
public enum TType <: Equatable<TType> & Hashable & ToString {
    STOP
    | VOID
    | BOOL
    | BYTE
    | DOUBLE
    | I16
    | I32
    | I64
    | STRING
    | STRUCT
    | MAP
    | SET
    | LIST
    // cjlint-ignore -start !G.ENU.01
    | UUID
    // cjlint-ignore -end !G.ENU.01

    /**
     * @brief Convert this TType to its wire format byte value.
     * @return The byte value used in the Thrift wire protocol
     */
    public func toByte(): Byte {
        match (this) {
            case STOP => 0
            case VOID => 1
            case BOOL => 2
            case BYTE => 3
            case DOUBLE => 4
            case I16 => 6
            case I32 => 8
            case I64 => 10
            case STRING => 11
            case STRUCT => 12
            case MAP => 13
            case SET => 14
            case LIST => 15
            case UUID => 16
        }
    }

    /**
     * @brief Check if two TType values are equal
     * @param other The other TType to compare with
     * @return True if the types are equal, false otherwise
     */
    public operator func ==(other: TType): Bool { //cjlint-ignore !G.OPR.01 // Avoid overloading the operator '==' that violates usage habits.
        match ((this, other)) {
            case (STOP, STOP) => true
            case (VOID, VOID) => true
            case (BOOL, BOOL) => true
            case (BYTE, BYTE) => true
            case (DOUBLE, DOUBLE) => true
            case (I16, I16) => true
            case (I32, I32) => true
            case (I64, I64) => true
            case (STRING, STRING) => true
            case (STRUCT, STRUCT) => true
            case (MAP, MAP) => true
            case (SET, SET) => true
            case (LIST, LIST) => true
            case (UUID, UUID) => true
            case _ => false
        }
    }

    /**
     * @brief Get the hash code for this TType
     * @return The hash code based on the byte value
     */
    public func hashCode(): Int64 {
        toByte().hashCode()
    }

    /**
     * @brief Get the string representation of this TType
     * @return The string name of the type
     */
    public func toString(): String {
        match (this) {
            case STOP => "STOP"
            case VOID => "VOID"
            case BOOL => "BOOL"
            case BYTE => "BYTE"
            case DOUBLE => "DOUBLE"
            case I16 => "I16"
            case I32 => "I32"
            case I64 => "I64"
            case STRING => "STRING"
            case STRUCT => "STRUCT"
            case MAP => "MAP"
            case SET => "SET"
            case LIST => "LIST"
            case UUID => "UUID"
        }
    }

    /**
     * @brief Create a TType from a wire format byte value.
     * @param byte The byte value from the wire protocol
     * @return The corresponding TType
     * @throws TProtocolException if the byte value is invalid
     */
    public static func fromByte(byte: Byte): TType {
        match (byte) {
            case 0 => STOP
            case 1 => VOID
            case 2 => BOOL
            case 3 => BYTE
            case 4 => DOUBLE
            case 6 => I16
            case 8 => I32
            case 10 => I64
            case 11 => STRING
            case 12 => STRUCT
            case 13 => MAP
            case 14 => SET
            case 15 => LIST
            case 16 => UUID
            case _ => throw TProtocolException(TProtocolException.NOT_IMPLEMENTED, "Invalid type byte ${byte}")
        }
    }
}
