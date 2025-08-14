package thrift4cj

interface TProtocol {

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
    
    func readString(): String
    func readBool(): Bool
    func readByte(): UInt8
    func readI16(): Int16
    func readI32(): Int32
    func readI64(): Int64
    func readF64(): Float64
    func readBytes(): Array<Byte>
    func readUUID(): UUID
    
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
    
    func writeString(value: String): Unit
    func writeBool(value: Bool): Unit
    func writeByte(value: UInt8): Unit
    func writeI16(value: Int16): Unit
    func writeI32(value: Int32): Unit
    func writeI64(value: Int64): Unit
    func writeF64(value: Float64): Unit
    func writeBytes(value: Array<Byte>): Unit
    func writeUUID(value: UUID): Unit
}
