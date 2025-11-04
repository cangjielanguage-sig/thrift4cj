package thrift_benchmark_cangjie

public enum TransportType <: ToString {
    PagedByteArray
    | ByteArray
    | Nullable

    public func toInt(): Int64 {
        match (this) {
            case PagedByteArray => 0
            case ByteArray => 1
            case Nullable => 2
        }
    }

    public static func fromInt(intValue: Int64): TransportType {
        match (intValue) {
            case 0 => PagedByteArray
            case 1 => ByteArray
            case 2 => Nullable
            case _ => throw IllegalArgumentException("Invalid value for TransportType: ${intValue}") // cjlint-ignore !G.ERR.01 - The exception types that may be thrown should be described in the API comments
        }
    }

    public func toString(): String {
        match (this) {
            case PagedByteArray => "PagedByteArray"
            case ByteArray => "ByteArray"
            case Nullable => "Nullable"
        }
    }
}
