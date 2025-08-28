package exception_example

import thrift4cj.UUID
import thrift4cj.TSet
import thrift4cj.TMap
import thrift4cj.TList
import thrift4cj.Data
import thrift4cj.TBinaryProtocol
import thrift4cj.TFileTransport
import thrift4cj.TByteArrayTransport

main(): Unit {
    let srcEx1 = EmptyException()
    let srcEx2 = ExceptionWithPrimitiveFields()
    let srxEx3 = ExceptionWithCollections(7, "hello", TSet<String>(), TMap<String, Int32>(), TList<Int64>())
    srxEx3.setField.add("a")
    srxEx3.setField.add("b")
    srxEx3.mapField.add("k1", 1)
    srxEx3.mapField.add("k2", 2)
    srxEx3.listField.add(100)
    srxEx3.listField.add(200)

    let transport = TByteArrayTransport()
    let protocol = TBinaryProtocol(transport)

    srcEx1.write(protocol)
    srcEx2.write(protocol)
    srxEx3.write(protocol)
    protocol.getTransport().flush()

    let dstEx1 = EmptyException.read(protocol)
    let dstEx2 = ExceptionWithPrimitiveFields.read(protocol)
    let dstEx3 = ExceptionWithCollections.read(protocol)
    transport.close()

    // Simple verifications
    if (dstEx1 == srcEx1) {
        println("[OK] - EmptyException roundtrip")
    }

    if (dstEx2 == srcEx2) {
        println("[OK] - ExceptionWithFields roundtrip")
    } else {
        println("[FAIL] - ExceptionWithFields roundtrip")
    }

    if (dstEx3 == srxEx3) {
        println("[OK] - ExceptionWithCollectionFields roundtrip")
    } else {
        println("[FAIL] - ExceptionWithCollectionFields roundtrip")
    }
}
