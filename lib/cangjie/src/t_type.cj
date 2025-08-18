package thrift4cj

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
    | TUUID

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
            case TUUID => 16
        }
    }

    public operator func ==(other: TType): Bool {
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
            case (TUUID, TUUID) => true
            case _ => false
        }
    }
    public func hashCode(): Int64 {
        toByte().hashCode()
    }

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
            case TUUID => "TUUID"
        }
    }
}
