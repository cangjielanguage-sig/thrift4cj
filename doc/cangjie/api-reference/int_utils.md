# IntUtils

Utility class for integer operations and constants.

## Class Declaration

```cangjie
public class IntUtils
```

## Static Methods

### Integer Conversion

#### `int8ToUInt8(signedByte: Int8): UInt8`

Converts a signed Int8 to an unsigned UInt8. Negative values are converted using two's complement representation.

**Parameters:**
- `signedByte: Int8` - the signed byte value to convert

**Returns:**
- `UInt8` - the unsigned byte representation

#### `uint8ToInt8(unsignedValue: UInt8): Int8`

Converts an unsigned UInt8 to a signed Int8. Values greater than 127 are treated as negative using two's complement.

**Parameters:**
- `unsignedValue: UInt8` - the unsigned byte value to convert

**Returns:**
- `Int8` - the signed byte representation

