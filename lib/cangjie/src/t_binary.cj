package thrift4cj

public type Data = Array<Byte>

extend Data <: TSerializable<Data> {
    public static func thriftType(): TType {
        TType.STRING
    }

    public static func read(proto: TProtocol): Data {
        proto.read<Data>()
    }

    public func write(proto: TProtocol): Unit {
        proto.write(this)
    }
}
