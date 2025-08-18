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
}
