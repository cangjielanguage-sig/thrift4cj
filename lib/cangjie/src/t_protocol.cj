package thrift4cj

public interface TProtocol {

    // Reading Methods
    func readMessageBegin(): (String, TMessageType, Int32)
    func readMessageEnd(): Unit
    func readStructBegin(): String
    func readStructEnd(): Unit
    func readFieldBegin(): (String, TType, Int32)
    func readFieldEnd(): Unit
    func readMapBegin(): (TType, TType, Int32)
    func readMapEnd(): Unit
    func readSetBegin(): (TType, Int32)
    func readSetEnd(): Unit
    func readListBegin(): (TType, Int32)
    func readListEnd(): Unit

    func read<T>(): T

    // Writing methods
    func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit
    func writeMessageEnd(): Unit
    func writeStructBegin(name: String): Unit
    func writeStructEnd(): Unit
    func writeFieldBegin(name: String, fieldType: TType, fieldID: Int32): Unit
    func writeFieldStop(): Unit
    func writeFieldEnd(): Unit
    func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit
    func writeMapEnd(): Unit
    func writeSetBegin(elementType: TType, size: Int32): Unit
    func writeSetEnd(): Unit
    func writeListBegin(elementType: TType, size: Int32): Unit
    func writeListEnd(): Unit

    func write<T>(value: T): Unit
}
