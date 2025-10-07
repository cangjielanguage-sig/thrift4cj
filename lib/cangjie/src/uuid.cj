package thrift4cj

import std.random.Random
import std.convert.RadixConvertible

/**
 * @brief Universally Unique Identifier (UUID) implementation.
 * Provides generation, parsing, and comparison of UUIDs.
 * Implements standard UUID format: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
 */
public class UUID <: Hashable & Comparable<UUID> & ToString { //cjlint-ignore !G.ENU.01 // 'UUID' redeclared as different kind of symbol
    private let bytes: Data

    /**
     * @brief Creates a new random UUID.
     * Generates a random 128-bit UUID using system randomness.
     */
    public init() {
        // Generate random UUID
        this(generateRandomBytes(16))
    }

    /**
     * @brief Creates a UUID from raw byte data.
     * @param bytes The 16-byte data representing the UUID
     */
    public init(bytes: Data) {
        if (bytes.size != 16) {
            // Handle invalid UUID size
            this.bytes = Data()
        } else {
            this.bytes = bytes
        }
    }

    /**
     * @brief Creates a UUID by parsing a standard UUID string.
     * @param uuidString The UUID string in format xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
     */
    public init(uuidString: String) {
        // Parse UUID string format: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
        bytes = parseUUIDString(uuidString)
    }

    /**
     * @brief Compares this UUID with another for equality.
     * @param other The UUID to compare with
     * @return True if both UUIDs have identical byte representations
     */
    public operator func ==(other: UUID): Bool {
        bytes == other.bytes
    }

    /**
     * @brief Compares this UUID with another for inequality.
     * @param other The UUID to compare with
     * @return True if the UUIDs have different byte representations
     */
    public operator func !=(other: UUID): Bool {
        bytes != other.bytes
    }

    /**
     * @brief Computes a hash code for this UUID.
     * @return A hash code based on the UUID's byte content
     */
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(bytes.hashCode())
        hasher.finish()
    }

    /**
     * @brief Gets the raw byte data of this UUID.
     * @return The 16-byte Data object representing this UUID
     */
    public func getBytes(): Data {
        bytes
    }

    /**
     * @brief Converts this UUID to its standard string representation.
     * @return A string in format xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
     */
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
        Data(Random().nextBytes(count))
    }

    private static func parseUUIDString(uuidString: String): Data {
        // Remove hyphens and normalize
        let clean = uuidString.replace("-", "").toAsciiLower()
        if (clean.size != 32) {
            return Data()
        }

        var out: Data = Data(16, repeat: 0)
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

    /**
     * @brief Compares this UUID with another for ordering.
     * @param that The UUID to compare with
     * @return Ordering result (LT, EQ, or GT) based on byte comparison
     */
    public func compare(that: UUID): Ordering {
        bytes.compare(that.bytes)
    }
}
