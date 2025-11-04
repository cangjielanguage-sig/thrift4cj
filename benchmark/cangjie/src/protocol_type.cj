package thrift_benchmark_cangjie

public enum ProtocolType <: ToString {
    Binary
    | Compact
    | Json

    public func toInt(): Int64 {
        match (this) {
            case Binary => 0
            case Compact => 1
            case Json => 2
        }
    }

    public static func fromInt(intValue: Int64): ProtocolType {
        match (intValue) {
            case 0 => Binary
            case 1 => Compact
            case 2 => Json
            case _ => throw IllegalArgumentException("Invalid value for ProtocolType: ${intValue}") // cjlint-ignore !G.ERR.01 - The exception types that may be thrown should be described in the API comments
        }
    }

    public func toString(): String {
        match (this) {
            case Binary => "Binary"
            case Compact => "Compact"
            case Json => "Json"
        }
    }
}
