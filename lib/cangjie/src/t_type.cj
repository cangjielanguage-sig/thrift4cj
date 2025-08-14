package thrift4cj

enum TType {
    STOP | VOID | BOOL | BYTE | DOUBLE | I16 | I32 | I64 | STRING | STRUCT | MAP | SET | LIST | UUID
    
    public func toByte(): Byte {
        return match(this) {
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
}
