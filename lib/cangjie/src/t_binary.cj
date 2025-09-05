package thrift4cj

public type Data = Array<Byte>

extend Data <: TSerializable<Data> {
    public static func thriftType(): TType {
        TType.STRING
    }

    public static func read(proto: TProtocol): Data {
        proto.readBinary()
    }

    public func write(proto: TProtocol): Unit {
        proto.writeBinary(this)
    }
}

extend Data {
    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: 19)
        for (b in this) {
            hasher.write(b)
        }
        return hasher.finish()
    }
}
