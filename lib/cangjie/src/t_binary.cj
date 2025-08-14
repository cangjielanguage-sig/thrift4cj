package thrift4cj

type Data = Array<Byte>

extend Data <: TSerializable<Data> {
    public static func thriftType(): TType {
        TType.STRING
    }

    public static func read(proto: TProtocol): Array<Byte> {
        proto.read<Array<Byte>>()
    }

    public func write(proto: TProtocol): Unit {
        proto.write(this)
    }
}

