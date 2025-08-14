package thrift4cj

public enum TMessageType {
    CALL | REPLY | EXCEPTION | ONEWAY
    
    public func toInt32(): Int32 {
        return match(this) {
            case CALL => 1
            case REPLY => 2
            case EXCEPTION => 3
            case ONEWAY => 4
        }
    }
}
