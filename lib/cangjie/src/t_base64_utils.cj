package thrift4cj

/**
 * @brief Base64 encoding and decoding utilities for Thrift
 * This class provides efficient low-level Base64 operations for encoding/decoding byte arrays.
 * It includes static methods for direct array manipulation without creating intermediate objects.
 */
public class TBase64Utils {
    /**
     * Base64 encoding table mapping 6-bit values to characters.
     */
    private static let ENCODE_TABLE: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

    /**
     * Base64 decoding table mapping characters to 6-bit values.
     * -1 indicates invalid characters.
     */
    public static let DECODE_TABLE: Array<UInt8> = [255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
        255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
        255, 255, 255, 255, 255, 255, 255, 62, 255, 255, 255, 63, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 255, 255, 255,
        255, 255, 255, 255, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25,
        255, 255, 255, 255, 255, 255, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46,
        47, 48, 49, 50, 51, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
        255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
        255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
        255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
        255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
        255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
        255, 255, 255, 255, 255]

    /**
     * @brief Encode len bytes of data in src at offset srcOff, storing the result into dst at offset dstOff
     * len must be 1, 2, or 3. dst must have at least len+1 bytes of space at dstOff. src and dst
     * should not be the same object. This method does no validation of the input values in the
     * interest of performance.
     * @param src the source of bytes to encode
     * @param srcOff the offset into the source to read the unencoded bytes
     * @param len the number of bytes to encode (must be 1, 2, or 3)
     * @param dst the destination for the encoding
     * @param dstOff the offset into the destination to place the encoded bytes
     */
    public static func encode(src: Array<UInt8>, srcOff: Int32, len: Int32, dst: Array<UInt8>, dstOff: Int32): Unit {
        let idx = Int64(dstOff)
        let srcIdx = Int64(srcOff)
        dst[idx] = ENCODE_TABLE[Int64((src[srcIdx]) >> 2) & 0x3F]
        if (len == 3) {
            dst[idx + 1] = ENCODE_TABLE[Int64(((src[srcIdx] << 4) & 0x30) | ((src[srcIdx + 1] >> 4) & 0x0F))]
            dst[idx + 2] = ENCODE_TABLE[Int64(((src[srcIdx + 1] << 2) & 0x3C) | ((src[srcIdx + 2] >> 6) & 0x03))]
            dst[idx + 3] = ENCODE_TABLE[Int64((src[srcIdx + 2] & 0x3F))]
        } else if (len == 2) {
            dst[idx + 1] = ENCODE_TABLE[Int64(((src[srcIdx] << 4) & 0x30) | ((src[srcIdx + 1] >> 4) & 0x0F))]
            dst[idx + 2] = ENCODE_TABLE[Int64((src[srcIdx + 1] << 2) & 0x3C)]
        } else { // len == 1
            dst[idx + 1] = ENCODE_TABLE[Int64((src[srcIdx] << 4) & 0x30)]
        }
    }

    /**
     * @brief Decode len bytes of data in src at offset srcOff, storing the result into dst at offset dstOff
     * len must be 2, 3, or 4. dst must have at least len-1 bytes of space at dstOff. src and dst may
     * be the same object as long as dstoff <= srcOff. This method does no validation of the input
     * values in the interest of performance.
     * @param src the source of bytes to decode
     * @param srcOff the offset into the source to read the encoded bytes
     * @param len the number of bytes to decode (must be 2, 3, or 4)
     * @param dst the destination for the decoding
     * @param dstOff the offset into the destination to place the decoded bytes
     */
    public static func decode(src: Array<UInt8>, srcOff: Int32, len: Int32, dst: Array<UInt8>, dstOff: Int32): Unit {
        let idx = Int64(dstOff)
        let srcIdx = Int64(srcOff)
        dst[idx] = ((DECODE_TABLE[Int64(src[srcIdx]) & 0x0FF]) << 2) | ((DECODE_TABLE[Int64(src[srcIdx + 1]) & 0x0FF]) >>
            4)
        if (len > 2) {
            dst[idx + 1] = (((DECODE_TABLE[Int64(src[srcIdx + 1]) & 0x0FF]) << 4) & 0xF0) | ((DECODE_TABLE[Int64(src[srcIdx +
                        2]) & 0x0FF]) >> 2)
            if (len > 3) {
                dst[idx + 2] = (((DECODE_TABLE[Int64(src[srcIdx + 2]) & 0x0FF]) << 6) & 0xC0) | (DECODE_TABLE[Int64(src[srcIdx +
                            3]) & 0x0FF])
            }
        }
    }
}
