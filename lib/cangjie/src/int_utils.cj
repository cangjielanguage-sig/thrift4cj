package thrift4cj

/**
 * @brief Utility class for integer operations and constants.
 */
public class IntUtils {

    /**
     * @brief Converts a signed Int8 to an unsigned UInt8.
     * Negative values are converted using two's complement representation.
     * @param signedByte the signed byte value to convert
     * @return the unsigned byte representation
     */
    public static func int8ToUInt8(signedByte: Int8): UInt8 {
        return if (signedByte >= 0) {
            UInt8(signedByte)
        } else {
            let temp: Int16 = Int16(signedByte) + 256i16
            UInt8(temp & 0x00FF)
        }
    }

    /**
     * @brief Converts an unsigned UInt8 to a signed Int8.
     * Values greater than 127 are treated as negative using two's complement.
     * @param unsignedValue the unsigned byte value to convert
     * @return the signed byte representation
     */
    public static func uint8ToInt8(unsignedValue: UInt8): Int8 {
        if (unsignedValue <= 127u8) {
            Int8(unsignedValue)
        } else {
            // Convert to signed using two's complement
            let temp = Int16(unsignedValue) - 256i16
            Int8(temp)
        }
    }
}
