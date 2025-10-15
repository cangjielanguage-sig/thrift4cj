# TType

Enumeration of Thrift data types. Defines all supported data types in the Thrift protocol with their corresponding wire format byte values. Each type has a unique byte identifier used in the binary wire format for efficient serialization.

## Enum Declaration

```cangjie
public enum TType <: Equatable<TType> & Hashable & ToString
```

## Enum Values

- **STOP** (0) - Marks the end of a struct's fields
- **VOID** (1) - No data (for void return types)
- **BOOL** (2) - Boolean value
- **BYTE** (3) - Single byte (unsigned 8-bit)
- **DOUBLE** (4) - 64-bit floating point
- **I16** (6) - 16-bit signed integer
- **I32** (8) - 32-bit signed integer
- **I64** (10) - 64-bit signed integer
- **STRING** (11) - UTF-8 string or binary data
- **STRUCT** (12) - Nested struct
- **MAP** (13) - Key-value map
- **SET** (14) - Set of unique values
- **LIST** (15) - Ordered list
- **UUID** (16) - UUID value

## Methods

### `toByte(): Byte`

Convert this TType to its wire format byte value.

**Returns:**
- `Byte` - the byte value used in the Thrift wire protocol

### `fromByte(byte: Byte): TType`

Create a TType from a wire format byte value.

**Parameters:**
- `byte: Byte` - the byte value from the wire protocol

**Returns:**
- `TType` - the corresponding TType

**Throws:**
- `TProtocolException` - if the byte value is invalid

### `operator func ==(other: TType): Bool`

Check if two TType values are equal.

**Parameters:**
- `other: TType` - the other TType to compare with

**Returns:**
- `Bool` - true if the types are equal, false otherwise

### `hashCode(): Int64`

Get the hash code for this TType.

**Returns:**
- `Int64` - the hash code based on the byte value

### `toString(): String`

Get the string representation of this TType.

**Returns:**
- `String` - the string name of the type

## Purpose

TType provides:
- Type identification in Thrift protocol
- Wire format encoding/decoding
- Type validation during serialization
- Type safety for protocol operations
- Foundation for dynamic type handling

## Usage Examples

### Converting to/from Bytes

```cangjie
// Convert to byte
let typeInt32 = TType.I32
let byte = typeInt32.toByte()
println("I32 wire value: ${byte}")  // 8

// Convert from byte
let typeFromWire = TType.fromByte(8)
println("Type: ${typeFromWire}")  // I32
assert(typeFromWire == TType.I32)
```

### Type Comparison

```cangjie
let type1 = TType.STRING
let type2 = TType.STRING
let type3 = TType.I32

if (type1 == type2) {
    println("Types are equal")
}

if (type1 != type3) {
    println("Types are different")
}
```

### Using in Protocol

```cangjie
// Writing field type
let fieldType = TType.STRING
protocol.writeByte(fieldType.toByte())

// Reading field type
let wireType = protocol.readByte()
let readType = TType.fromByte(wireType)

match (readType) {
    case TType.STRING => 
        let value = protocol.readString()
    case TType.I32 =>
        let value = protocol.readInt32()
    case _ =>
        TProtocolUtil.skip(protocol, readType)
}
```

### Type Validation

```cangjie
func validateFieldType(expected: TType, actual: TType): Unit {
    if (expected != actual) {
        throw TProtocolException(
            TProtocolException.INVALID_DATA,
            "Expected ${expected}, got ${actual}"
        )
    }
}

// Usage
let expected = TType.I32
let actual = TType.fromByte(wireValue)
validateFieldType(expected, actual)
```

### String Representation

```cangjie
let type = TType.STRUCT
println("Type name: ${type.toString()}")  // "STRUCT"

// For debugging
func debugField(name: String, type: TType, value: Any) {
    println("Field ${name}: ${type.toString()} = ${value}")
}
```

## Wire Format Byte Values

| Type | Byte Value | Description |
|------|-----------|-------------|
| STOP | 0 | Field list terminator |
| VOID | 1 | No data |
| BOOL | 2 | Boolean |
| BYTE | 3 | 8-bit unsigned |
| DOUBLE | 4 | 64-bit float |
| I16 | 6 | 16-bit signed int |
| I32 | 8 | 32-bit signed int |
| I64 | 10 | 64-bit signed int |
| STRING | 11 | UTF-8 string/binary |
| STRUCT | 12 | Nested structure |
| MAP | 13 | Key-value map |
| SET | 14 | Unique value set |
| LIST | 15 | Ordered list |
| UUID | 16 | UUID |

## Type Categories

### Simple Types
```cangjie
let simpleTypes = [
    TType.BOOL,
    TType.BYTE,
    TType.I16,
    TType.I32,
    TType.I64,
    TType.DOUBLE,
    TType.STRING,
    TType.UUID
]
```

### Container Types
```cangjie
let containerTypes = [
    TType.LIST,
    TType.SET,
    TType.MAP
]
```

### Special Types
```cangjie
let specialTypes = [
    TType.STOP,    // Terminator
    TType.VOID,    // No data
    TType.STRUCT   // Nested structure
]
```

## Common Patterns

### Type Checking

```cangjie
func isContainerType(type: TType): Bool {
    match (type) {
        case TType.LIST | TType.SET | TType.MAP => true
        case _ => false
    }
}

func isNumericType(type: TType): Bool {
    match (type) {
        case TType.BYTE | TType.I16 | TType.I32 | TType.I64 | TType.DOUBLE => true
        case _ => false
    }
}
```

### Reading Typed Values

```cangjie
func readValue(protocol: TProtocol, type: TType): Any {
    match (type) {
        case TType.BOOL => protocol.readBool()
        case TType.BYTE => protocol.readByte()
        case TType.I16 => protocol.readInt16()
        case TType.I32 => protocol.readInt32()
        case TType.I64 => protocol.readInt64()
        case TType.DOUBLE => protocol.readFloat64()
        case TType.STRING => protocol.readString()
        case TType.UUID => protocol.readUuid()
        case TType.STRUCT =>
            protocol.readStructBegin()
            // Read struct fields...
            protocol.readStructEnd()
        case TType.LIST =>
            let (elemType, size) = protocol.readListBegin()
            // Read list elements...
            protocol.readListEnd()
        case TType.MAP =>
            let (keyType, valueType, size) = protocol.readMapBegin()
            // Read map entries...
            protocol.readMapEnd()
        case TType.SET =>
            let (elemType, size) = protocol.readSetBegin()
            // Read set elements...
            protocol.readSetEnd()
        case _ =>
            throw TProtocolException(
                TProtocolException.INVALID_DATA,
                "Unsupported type: ${type}"
            )
    }
}
```

### Skipping by Type

```cangjie
func skipValue(protocol: TProtocol, type: TType): Unit {
    TProtocolUtil.skip(protocol, type)
}

// Skip unknown field
let field = protocol.readFieldBegin()
if (field.fieldId == -1) {
    skipValue(protocol, field.fieldType)
}
protocol.readFieldEnd()
```

## Using in Collections

```cangjie
// HashMap with TType as key
let typeSizes = HashMap<TType, Int32>()
typeSizes[TType.BOOL] = 1
typeSizes[TType.BYTE] = 1
typeSizes[TType.I16] = 2
typeSizes[TType.I32] = 4
typeSizes[TType.I64] = 8

// HashSet of TType
let supportedTypes = HashSet<TType>()
supportedTypes.add(TType.I32)
supportedTypes.add(TType.STRING)
supportedTypes.add(TType.STRUCT)

if (supportedTypes.contains(TType.I32)) {
    println("I32 is supported")
}
```

## Error Handling

```cangjie
// Invalid byte value
try {
    let type = TType.fromByte(99)  // Invalid
} catch (e: TProtocolException) {
    if (e.getType() == TProtocolException.NOT_IMPLEMENTED) {
        println("Invalid type byte: ${e.message}")
    }
}

// Type mismatch
func expectType(expected: TType, actual: TType): Unit {
    if (expected != actual) {
        throw TProtocolException(
            TProtocolException.INVALID_DATA,
            "Type mismatch: expected ${expected}, got ${actual}"
        )
    }
}
```

## Serialization Context

### Writing Fields

```cangjie
// Write field header with type
func writeField(protocol: TProtocol, name: String, type: TType, id: Int16) {
    protocol.writeFieldBegin(TField(name, type, id))
    
    // Write value based on type
    match (type) {
        case TType.I32 => protocol.writeInt32(value)
        case TType.STRING => protocol.writeString(value)
        // ...
    }
    
    protocol.writeFieldEnd()
}
```

### Reading Fields

```cangjie
// Read field and determine type
protocol.readStructBegin()

while (true) {
    let field = protocol.readFieldBegin()
    
    if (field.fieldType == TType.STOP) {
        break
    }
    
    match ((field.fieldId, field.fieldType)) {
        case (1, TType.I32) => id = protocol.readInt32()
        case (2, TType.STRING) => name = protocol.readString()
        case _ => TProtocolUtil.skip(protocol, field.fieldType)
    }
    
    protocol.readFieldEnd()
}

protocol.readStructEnd()
```

## Type Size Estimation

```cangjie
func getMinSerializedSize(type: TType): Int32 {
    match (type) {
        case TType.STOP | TType.VOID => 0
        case TType.BOOL | TType.BYTE => 1
        case TType.I16 => 2
        case TType.I32 => 4
        case TType.I64 | TType.DOUBLE => 8
        case TType.STRING => 4  // Length prefix
        case TType.UUID => 16
        case TType.STRUCT => 1  // At least STOP marker
        case TType.LIST | TType.SET => 5  // Type + size
        case TType.MAP => 6  // Key type + value type + size
    }
}
```

## Best Practices

1. **Use type constants**: Don't hardcode byte values
2. **Validate types**: Check received types match expected
3. **Handle unknown types**: Skip gracefully
4. **Use toString() for logging**: Better readability
5. **Match exhaustively**: Handle all type cases
6. **Check STOP marker**: End of field list
7. **Use with TField**: For field metadata
8. **Cache type conversions**: If performance critical

## Testing

```cangjie
@Test
func testTypeToByte() {
    assert(TType.STOP.toByte() == 0)
    assert(TType.BOOL.toByte() == 2)
    assert(TType.I32.toByte() == 8)
    assert(TType.STRING.toByte() == 11)
}

@Test
func testTypeFromByte() {
    assert(TType.fromByte(0) == TType.STOP)
    assert(TType.fromByte(2) == TType.BOOL)
    assert(TType.fromByte(8) == TType.I32)
    assert(TType.fromByte(11) == TType.STRING)
}

@Test
func testInvalidByte() {
    try {
        TType.fromByte(99)
        assert(false, "Should throw")
    } catch (e: TProtocolException) {
        assert(e.getType() == TProtocolException.NOT_IMPLEMENTED)
    }
}

@Test
func testTypeEquality() {
    assert(TType.I32 == TType.I32)
    assert(TType.I32 != TType.STRING)
}
```

## Protocol Compatibility

TType byte values are standardized across all Thrift implementations:
- Compatible with Java, Python, C++, Go, etc.
- Wire format is language-independent
- Byte values are fixed and cannot change
- New types get new byte values

## Notes

- Enum with 14 distinct type values
- Implements Equatable, Hashable, and ToString
- Wire format uses single byte for type identification
- STOP (0) is special - marks end of field list
- STRING type used for both text and binary data
- UUID is relatively new addition to Thrift
- Byte values are not sequential (historical reasons)
- Some byte values are skipped (e.g., 5, 7, 9)
- fromByte() throws on invalid values
- All types have unique byte values
- Used extensively throughout Thrift protocol
- Essential for type safety and validation
- Supports pattern matching for type handling
- Can be used as HashMap/HashSet keys

