package thrift4cj

public interface TEnum<T> <: TSerializable<T> & Comparable<T> & Hashable where T <: TEnum<T> {
    prop rawValue: Int32

    static func thriftType(): TType {
        TType.I32
    }

    func hashCode(): Int64 {
        rawValue.hashCode()
    }

    /**
     * Read an enum from a protocol
     *
     * @param protocol the protocol to read from
     * @return the enum
     * @throws TProtocolException if the enum is invalid
     */
    static func read(protocol: TProtocol): T {
        let rawValue = protocol.readInt32()
        match (findByValue(rawValue)) {
            case Some(enumValue) => enumValue
            case None => throw TProtocolException("Invalid Operation value: ${rawValue}")
        }
    }

    func write(protocol: TProtocol): Unit {
        protocol.writeInt32(rawValue)
    }

    func compare(other: T): Ordering {
        this.rawValue.compare(other.rawValue)
    }

    static func findByValue(value: Int32): ?T
    func toString(): String
}
