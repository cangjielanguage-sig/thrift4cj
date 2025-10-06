package thrift4cj

import std.collection.HashMap

public abstract class TUnion<T> <: TSerializable<T> & Hashable & Comparable<T> where T <: TUnion<T> {
    protected var value: Any
    protected var currentField: TField
    protected var structName: String

    public init(name: String) {
        value = String.empty
        currentField = TField(String.empty, TType.STRING, 0)
        structName = name
    }

    protected func getFieldMap(): HashMap<Int16, TField>

    /**
     * @throws TException - should be implemented by subclasses
     */
    public static func read(_ /* protocol */ : TProtocol): T {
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
