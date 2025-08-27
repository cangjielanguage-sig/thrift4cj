package thrift4cj

public interface TEnum<T> <: TSerializable<TEnum<T>> & Hashable {
    prop rawValue: Int32

    static func thriftType(): TType {
        TType.I32
    }

    func hashCode(): Int64 {
        rawValue.hashCode()
    }

    func write(proto: TProtocol): Unit {
        proto.writeInt32(rawValue)
    }
}
