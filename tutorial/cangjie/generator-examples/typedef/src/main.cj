package typedef_ns

import thrift4cj.TJSONProtocol
import thrift4cj.TFileTransport
import thrift4cj.TList
import thrift4cj.TMap
import thrift4cj.TSet
import thrift4cj.UUID
import std.fs.File
import std.fs.Path

main(): Unit {
    let doc1 = DocumentMetadata(
        UUID(),
        "Design Doc",
        5_u8,
        TList<UUID>([UUID(), UUID()]),
        TMap<String, Float64>([("thrift", 0.95), ("cangjie", 0.99)]),
        TSet<Byte>([1_u8, 2_u8, 3_u8])
    )

    let doc2 = DocumentMetadata(
        UUID(),
        "API Spec",
        3_u8,
        TList<UUID>([UUID()]),
        TMap<String, Float64>([("api", 0.9)]),
        TSet<Byte>([1_u8])
    )

    let catalog = DocumentCatalog(TList<DocumentMetadata>([doc1, doc2]))

    let filename = "documents.json"
    var transport = TFileTransport(filename)
    var protocol = TJSONProtocol(transport)

    catalog.write(protocol)
    protocol.getTransport().flush()
    transport.close()

    println("[OK] - Documents written to ${filename}")

    transport = TFileTransport(filename)
    protocol = TJSONProtocol(transport)

    let newCatalog = DocumentCatalog.read(protocol)

    transport.close()

    println("[OK] - Read back ${newCatalog.documents.size} documents")
}
