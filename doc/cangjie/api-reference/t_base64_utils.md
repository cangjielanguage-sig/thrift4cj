# TBase64Utils

Base64 encoding and decoding utilities for Thrift. This class provides efficient low-level Base64 operations for encoding/decoding byte arrays. It includes static methods for direct array manipulation without creating intermediate objects.

## Class Declaration

```cangjie
public class TBase64Utils
```

## Constants

### `DECODE_TABLE: Array<UInt8>`

Base64 decoding table mapping characters to 6-bit values. The value 255 indicates invalid characters. This is a 256-element lookup table optimized for fast decoding operations.

## Static Methods

### Encoding

#### `encode(src: Array<UInt8>, srcOff: Int32, len: Int32, dst: Array<UInt8>, dstOff: Int32): Unit`

Encode len bytes of data in src at offset srcOff, storing the result into dst at offset dstOff. This is a low-level encoding method optimized for performance.

**Parameters:**
- `src: Array<UInt8>` - the source of bytes to encode
- `srcOff: Int32` - the offset into the source to read the unencoded bytes
- `len: Int32` - the number of bytes to encode (must be 1, 2, or 3)
- `dst: Array<UInt8>` - the destination for the encoding
- `dstOff: Int32` - the offset into the destination to place the encoded bytes

**Constraints:**
- `len` must be 1, 2, or 3
- `dst` must have at least len+1 bytes of space at dstOff
- `src` and `dst` should not be the same object
- This method does no validation of input values for performance reasons

### Decoding

#### `decode(src: Array<UInt8>, srcOff: Int32, len: Int32, dst: Array<UInt8>, dstOff: Int32): Unit`

Decode len bytes of data in src at offset srcOff, storing the result into dst at offset dstOff. This is a low-level decoding method optimized for performance.

**Parameters:**
- `src: Array<UInt8>` - the source of bytes to decode
- `srcOff: Int32` - the offset into the source to read the encoded bytes
- `len: Int32` - the number of bytes to decode (must be 2, 3, or 4)
- `dst: Array<UInt8>` - the destination for the decoding
- `dstOff: Int32` - the offset into the destination to place the decoded bytes

**Constraints:**
- `len` must be 2, 3, or 4
- `dst` must have at least len-1 bytes of space at dstOff
- `src` and `dst` may be the same object as long as dstOff <= srcOff
- This method does no validation of input values for performance reasons

