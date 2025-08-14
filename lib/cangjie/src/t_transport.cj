package thrift4cj

interface TTransport {
    
    // Required
    func read(size: Int): Array<Byte>
    func write(data: Array<Byte>): Unit
    func flush(): Unit
    
    // Optional (default provided)
    func readAll(size: Int): Array<Byte>
    func isOpen(): Bool
    func open(): Unit
    func close(): Unit
}

// extend TTransport {
//     func isOpen(): Bool { 
//         return true 
//     }
    
//     func open() { 
//         // Default implementation does nothing
//     }
    
//     func close() { 
//         // Default implementation does nothing
//     }
    
//     func readAll(size: Int): Array<Byte> {
//         var buff = Array<Byte>()
//         var have = 0
//         while have < size {
//             let chunk = this.read(size: size - have)
//             have += chunk.count
//             buff.append(chunk)
//             if chunk.count == 0 {
//                 // Handle end of file error
//             }
//         }
//         return buff
//     }
// }

interface TAsyncTransport <: TTransport {
    func flush(completion: (TAsyncTransport, ?TException) -> Unit): Unit
}

interface TAsyncTransportFactory {
    func newTransport(): TTransport
}
