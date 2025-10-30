package thrift_benchmark_cangjie

public enum TransportType <: ToString {
    PAGED_BYTE_ARRAY_TRANSPORT
    | BYTE_ARRAY_TRANSPORT
    | NULL_TRANSPORT

    public func toInt(): Int64 {
        match (this) {
            case PAGED_BYTE_ARRAY_TRANSPORT => 0
            case BYTE_ARRAY_TRANSPORT => 1
            case NULL_TRANSPORT => 2
        }
    }

    public static func fromInt(intValue: Int64): TransportType {
        match (intValue) {
            case 0 => PAGED_BYTE_ARRAY_TRANSPORT
            case 1 => BYTE_ARRAY_TRANSPORT
            case 2 => NULL_TRANSPORT
            case _ => throw IllegalArgumentException("Invalid value for TransportType: ${intValue}")
        }
    }

    public func toString(): String {
        match (this) {
            case PAGED_BYTE_ARRAY_TRANSPORT => "PagedByteArrayTransport"
            case BYTE_ARRAY_TRANSPORT => "ByteArrayTransport"
            case NULL_TRANSPORT => "NullTransport (for tests only!)"
        }
    }
}
