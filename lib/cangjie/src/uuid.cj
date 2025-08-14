package thrift4cj

import std.random.Random
import std.convert.RadixConvertible

class UUID {
    private let bytes: Array<Byte>
    
    init() {
        // Generate random UUID
        this(generateRandomBytes(16))
    }
    
    init(bytes: Array<Byte>) {
        if (bytes.size != 16) {
            // Handle invalid UUID size
            this.bytes = Array<Byte>()
        } else {
            this.bytes = bytes
        }
    }
    
    init(uuidString: String) {
        // Parse UUID string format: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
        this.bytes = parseUUIDString(uuidString)
    }
    
    public func getBytes(): Array<Byte> {
        return this.bytes
    }
    
    public func toString(): String {
        if (this.bytes.size != 16) {
            return ""
        }
        
        // Convert to standard UUID string format
        let result = StringBuilder()
        for (i in 0 .. 16) {
            if (i == 4 || i == 6 || i == 8 || i == 10) {
                result.append("-")
            }
            result.append(byteToHex(this.bytes[i]))
        }
        return result.toString()
    }
    
    private static func generateRandomBytes(count: Int): Array<Byte> {
        // Placeholder for random byte generation
        let random = Random()
        return random.nextBytes(16)
    }
    
    private static func parseUUIDString(uuidString: String): Array<Byte> {
        // Remove hyphens and convert hex to bytes
        let cleanString = uuidString.replace("-", "")
        if (cleanString.size != 32) {
            return Array<Byte>()
        }
        
        let bytes = Array<Byte>()
        for (i in 0 .. 16) {
            let start = i * 2
            let end = start + 2
            let hexByte = cleanString[start .. end]
            bytes[i] = hexToByte(hexByte)
        }
        return bytes
    }
    
    private static func byteToHex(byte: Byte): String {
        return byte.toString(radix: 16)
    }
    
    private static func hexToByte(hex: String): Byte {
        return Byte.parse(hex, radix: 16)
    }
}
