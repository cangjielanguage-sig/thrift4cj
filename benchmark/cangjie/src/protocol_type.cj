package thrift_benchmark_cangjie

public enum ProtocolType <: ToString {
    BINARY_PROTOCOL
    | COMPACT_PROTOCOL
    | JSON_PROTOCOL

    public func toInt(): Int64 {
        match (this) {
            case BINARY_PROTOCOL => 0
            case COMPACT_PROTOCOL => 1
            case JSON_PROTOCOL => 2
        }
    }

    public static func fromInt(intValue: Int64): ProtocolType {
        match (intValue) {
            case 0 => BINARY_PROTOCOL
            case 1 => COMPACT_PROTOCOL
            case 2 => JSON_PROTOCOL
            case _ => throw IllegalArgumentException("Invalid value for ProtocolType: ${intValue}")
        }
    }

    public func toString(): String {
        match (this) {
            case BINARY_PROTOCOL => "BinaryProtocol"
            case COMPACT_PROTOCOL => "CompactProtocol"
            case JSON_PROTOCOL => "JsonProtocol"
        }
    }
}
