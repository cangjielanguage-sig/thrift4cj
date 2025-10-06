package thrift4cj

public enum TMessageType <: Equatable<TMessageType> {
    CALL | REPLY | EXCEPTION | ONEWAY

    public func toInt32(): Int32 {
        return match (this) {
            case CALL => 1
            case REPLY => 2
            case EXCEPTION => 3
            case ONEWAY => 4
        }
    }

    public operator func ==(other: TMessageType): Bool {
        match ((this, other)) {
            case (CALL, CALL) => true
            case (REPLY, REPLY) => true
            case (EXCEPTION, EXCEPTION) => true
            case (ONEWAY, ONEWAY) => true
            case _ => false
        }
    }

    public func toByte(): Byte {
        match (this) {
            case CALL => 1u8
            case REPLY => 2u8
            case EXCEPTION => 3u8
            case ONEWAY => 4u8
        }
    }

    /**
     * @throws TProtocolException if the byte is invalid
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
