package thrift4cj

/**
 * @brief Enumeration of Thrift message types
 * Defines the types of messages that can be sent in Thrift RPC communication.
 * Each message type has a corresponding integer and byte representation used
 * in the Thrift protocol.
 */
public enum TMessageType <: Equatable<TMessageType> {
    CALL | REPLY | EXCEPTION | ONEWAY

    /**
     * @brief Convert this message type to its 32-bit integer representation.
     * @return The integer value used in the protocol
     */
    public func toInt32(): Int32 {
        return match (this) {
            case CALL => 1
            case REPLY => 2
            case EXCEPTION => 3
            case ONEWAY => 4
        }
    }

    /**
     * @brief Check if two message types are equal
     * @param other The other message type to compare with
     * @return True if the message types are the same, false otherwise
     */
    public operator func ==(other: TMessageType): Bool { //cjlint-ignore !G.OPR.01 // Avoid overloading the operator '==' that violates usage habits.
        match ((this, other)) {
            case (CALL, CALL) => true
            case (REPLY, REPLY) => true
            case (EXCEPTION, EXCEPTION) => true
            case (ONEWAY, ONEWAY) => true
            case _ => false
        }
    }

    /**
     * @brief Convert this message type to its byte representation.
     * @return The byte value used in the protocol
     */
    public func toByte(): Byte {
        match (this) {
            case CALL => 1u8
            case REPLY => 2u8
            case EXCEPTION => 3u8
            case ONEWAY => 4u8
        }
    }

    /**
     * @brief Create a TMessageType from a byte value.
     * @param byte The byte value from the protocol
     * @return The corresponding TMessageType
     * @throws TProtocolException if the byte value is invalid
     */
    public static func fromByte(byte: Byte): TMessageType {
        match (byte) {
            case 1 => CALL
            case 2 => REPLY
            case 3 => EXCEPTION
            case 4 => ONEWAY
            case _ => throw TProtocolException(TProtocolException.NOT_IMPLEMENTED, "Invalid message type byte ${byte}")
        }
    }
}
