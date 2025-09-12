package thrift4cj

import std.collection.HashMap

public abstract class TUnion<T> <: TSerializable<T> & Hashable & Equatable<T> & Comparable<T> where T <: TUnion<T> {
    protected var value: Any
    protected var currentField: TField
    protected var structName: String

    public init(structName: String) {
        this.value = String.empty
        this.currentField = TField(String.empty, TType.STRING, 0)
        this.structName = structName
    }

    protected func getFieldMap(): HashMap<Int16, TField>

    public static func read(protocol: TProtocol): T {
        throw TException("Not implemented. Use read from subclass instead.")
    }

    public func getStructName(): String {
        structName
    }

    public func getCurrentField(): TField {
        currentField
    }

    public static func thriftType(): TType {
        TType.STRUCT
    }

    public operator func !=(other: T): Bool {
        !(this == other)
    }

    public func write(protocol: TProtocol): Unit {
        protocol.writeStructBegin(structName)
        protocol.writeFieldBegin(currentField)
        writeAny(protocol, value)
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()
    }

    protected func writeAny(protocol: TProtocol, value: Any): Unit

    public func validate(): Unit {}
}
