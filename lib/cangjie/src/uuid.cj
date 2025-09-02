package thrift4cj

import std.random.Random
import std.convert.RadixConvertible

// cjlint-ignore -start !G.ENU.01
public class UUID <: Hashable & Equatable<UUID> & Comparable<UUID> & ToString {
    // cjlint-ignore -end !G.ENU.01
    private let bytes: Data

    public init() {
        // Generate random UUID
        this(generateRandomBytes(16))
    }

    public init(bytes: Data) {
        if (bytes.size != 16) {
            // Handle invalid UUID size
            this.bytes = Data()
        } else {
            this.bytes = bytes
        }
    }

    public init(uuidString: String) {
        // Parse UUID string format: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
        bytes = parseUUIDString(uuidString)
    }

    public operator func ==(other: UUID): Bool {
        bytes == other.bytes
    }

    public operator func !=(other: UUID): Bool {
        bytes != other.bytes
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        for (b in bytes) {
            hasher.write(b)
        }
        hasher.finish()
    }

    public func getBytes(): Data {
        bytes
    }

    public func toString(): String {
        if (bytes.size != 16) {
            return ""
        }

        // Convert to standard UUID string format
        let result = StringBuilder()
        for (i in 0..16) {
            if (i == 4 || i == 6 || i == 8 || i == 10) {
                result.append("-")
            }
            result.append(byteToHex(bytes[i]))
        }
        result.toString()
    }

    private static func generateRandomBytes(count: Int32): Data {
        // Placeholder for random byte generation
        Random().nextBytes(count)
    }

    private static func parseUUIDString(uuidString: String): Data {
        // Remove hyphens and normalize
        let clean = uuidString.replace("-", "").toAsciiLower()
        if (clean.size != 32) {
            return Data()
        }

        var out = Data(16, repeat: 0)
        for (i in 0..16) {
            let start = i * 2
            let hexByte = clean[start..(start + 2)]
            out[i] = hexToByte(hexByte)
        }
        out
    }

    private static func byteToHex(byte: Byte): String {
        var s = Int32(byte & 0xFF).toString(radix: 16)
        if (s.size == 1) {
            s = "0" + s
        }
        s
    }

    private static func hexToByte(hex: String): Byte {
        Byte.parse(hex, radix: 16)
    }

    public func compare(that: UUID): Ordering {
        bytes.toString().compare(that.bytes.toString())
    }
}
