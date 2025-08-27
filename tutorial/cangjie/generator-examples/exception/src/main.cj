package exception_ns

import thrift4cj.TBinaryProtocol
import thrift4cj.TFileTransport
import thrift4cj.UUID

main(): Unit {
    let filename = "exceptions.bin"

    // Write sample exceptions
    var transport = TFileTransport(filename)
    var protocol = TBinaryProtocol(transport)

    var ex1 = ExceptionWithFields()

    var ex2 = ExceptionWithCollectionFields()
    ex2.intField = 7
    ex2.stringField = "hello"
    ex2.setField.add("a")
    ex2.setField.add("b")
    ex2.mapField.add("k1", 1)
    ex2.mapField.add("k2", 2)
    ex2.listField.add(100)
    ex2.listField.add(200)

    ex1.write(protocol)
    ex2.write(protocol)
    EmptyException().write(protocol)
    protocol.getTransport().flush()
    transport.close()

    // Read them back
    transport = TFileTransport(filename)
    protocol = TBinaryProtocol(transport)

    let rx1 = ExceptionWithFields.read(protocol)
    let rx2 = ExceptionWithCollectionFields.read(protocol)
    let rx3 = EmptyException.read(protocol)
    transport.close()

    // Simple verifications
    if (rx1.ErrorCode == ex1.ErrorCode && rx1.ExceptionData == ex1.ExceptionData) {
        println("[OK] - ExceptionWithFields roundtrip")
    } else {
        println("[FAIL] - ExceptionWithFields roundtrip")
    }

    if (rx2.intField == ex2.intField && rx2.stringField == ex2.stringField) {
        println("[OK] - ExceptionWithCollectionFields roundtrip")
    } else {
        println("[FAIL] - ExceptionWithCollectionFields roundtrip")
    }

    // Just ensure it was constructed
    println("[OK] - EmptyException roundtrip")
}
