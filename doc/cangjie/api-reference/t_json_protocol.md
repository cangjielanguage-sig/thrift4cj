# TJSONProtocol

Thrift JSON protocol (version 1) implementation. This protocol provides JSON-based serialization for Thrift data structures. No built-in JSON parser is used - all parsing and emitting is done manually to ensure compatibility and control over the JSON format.

## Class Declaration

```cangjie
public class TJSONProtocol <: TProtocol
```

## Constants

### JSON Syntax Characters

```cangjie
public static let COLON: Data = ":"
public static let COMMA: Data = ","
public static let QUOTE: Data = "\""
public static let BACKSLASH: Data = "\\"
public static let LEFT_BRACE: Data = "{"
public static let RIGHT_BRACE: Data = "}"
public static let LEFT_BRACKET: Data = "["
public static let RIGHT_BRACKET: Data = "]"
```

### JSON Escape Characters

```cangjie
public static let QUOTE_BYTE: Data = [0x22]     // "
public static let BACKSLASH_BYTE: Data = [0x5C] // \
public static let CHAR_0: Data = [0x30]         // 0
public static let CHAR_B: Data = [0x62]         // b
public static let CHAR_F: Data = [0x66]         // f
public static let CHAR_N: Data = [0x6E]         // n
public static let CHAR_R: Data = [0x72]         // r
public static let CHAR_T: Data = [0x74]         // t
public static let CHAR_U: Data = [0x75]         // u
```

## Constructor

```cangjie
public init(transport: TTransport)
```

Create JSON protocol with transport.

**Parameters:**
- `transport: TTransport` - the underlying transport for reading and writing JSON data

## Public Methods

### Transport Access

#### `getTransport(): TTransport`

Get the underlying transport used by this protocol.

**Returns:**
- `TTransport` - the transport instance

### Message Operations

#### `readMessageBegin(): (String, TMessageType, Int32)`

Begin reading a message header from the stream.

**Returns:**
- `(String, TMessageType, Int32)` - tuple of (message name, message type, sequence id)

**Throws:**
- `TProtocolException` - on malformed data or bad version

#### `readMessageEnd(): Unit`

Finish reading a message header (closes array context).

#### `readMessageType(): TMessageType`

Read a message type encoded as integer.

**Returns:**
- `TMessageType` - message type read from JSON

#### `writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit`

Begin writing a message header.

**Parameters:**
- `name: String` - message name
- `messageType: TMessageType` - type of message
- `sequenceID: Int32` - sequence identifier

#### `writeMessageEnd(): Unit`

Finish writing a message header.

### Struct Operations

#### `readStructBegin(): String`

Begin reading a struct.

**Returns:**
- `String` - empty name for JSON protocol

#### `readStructEnd(): Unit`

Finish reading a struct.

#### `writeStructBegin(name: String): Unit`

Begin writing a struct.

**Parameters:**
- `name: String` - struct name (ignored by JSON protocol)

#### `writeStructEnd(): Unit`

Finish writing a struct.

### Field Operations

#### `readFieldBegin(): TField`

Begin reading a field.

**Returns:**
- `TField` - TField with field information, or STOP if '}' encountered

#### `readFieldEnd(): Unit`

Finish reading a field value.

#### `writeFieldBegin(field: TField): Unit`

Begin writing a field header.

**Parameters:**
- `field: TField` - field information to write

#### `writeFieldStop(): Unit`

Write STOP field (no-op body).

#### `writeFieldEnd(): Unit`

Finish writing a field value.

### Map Operations

#### `readMapBegin(): (TType, TType, Int32)`

Begin reading a map header.

**Returns:**
- `(TType, TType, Int32)` - tuple of (keyType, valueType, count)

#### `readMapEnd(): Unit`

Finish reading a map (closes object and header array).

#### `writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit`

Begin writing a map header.

**Parameters:**
- `keyType: TType` - type of map keys
- `valueType: TType` - type of map values
- `size: Int32` - number of elements in the map

#### `writeMapEnd(): Unit`

Finish writing a map.

### Set Operations

#### `readSetBegin(): (TType, Int32)`

Begin reading a set header.

**Returns:**
- `(TType, Int32)` - tuple of (elemType, count)

#### `readSetEnd(): Unit`

Finish reading a set.

#### `writeSetBegin(elementType: TType, size: Int32): Unit`

Begin writing a set header.

**Parameters:**
- `elementType: TType` - type of set elements
- `size: Int32` - number of elements in the set

#### `writeSetEnd(): Unit`

Finish writing a set.

### List Operations

#### `readListBegin(): (TType, Int32)`

Begin reading a list header.

**Returns:**
- `(TType, Int32)` - tuple of (elemType, count)

#### `readListEnd(): Unit`

Finish reading a list.

#### `writeListBegin(elementType: TType, size: Int32): Unit`

Begin writing a list header.

**Parameters:**
- `elementType: TType` - type of list elements
- `size: Int32` - number of elements in the list

#### `writeListEnd(): Unit`

Finish writing a list.

### Primitive Type Read Operations

#### `readBool(): Bool`

Read a boolean value.

**Returns:**
- `Bool` - boolean value read from JSON

#### `readByte(): Byte`

Read a byte value.

**Returns:**
- `Byte` - byte value read from JSON

#### `readInt16(): Int16`

Read a 16-bit integer.

**Returns:**
- `Int16` - 16-bit integer value read from JSON

#### `readInt32(): Int32`

Read a 32-bit integer.

**Returns:**
- `Int32` - 32-bit integer value read from JSON

#### `readInt64(): Int64`

Read a 64-bit integer.

**Returns:**
- `Int64` - 64-bit integer value read from JSON

#### `readFloat64(): Float64`

Read a double-precision floating point number.

**Returns:**
- `Float64` - double-precision floating point value read from JSON

#### `readString(): String`

Read a string value.

**Returns:**
- `String` - string value read from JSON

#### `readBinary(): Data`

Read binary data encoded as base64 string.

**Returns:**
- `Data` - binary data decoded from base64

#### `readUuid(): UUID`

Read UUID from JSON as a hyphenated string.

**Returns:**
- `UUID` - UUID value read from JSON

### Primitive Type Write Operations

#### `writeBool(value: Bool): Unit`

Write a boolean value.

**Parameters:**
- `value: Bool` - boolean value to write

#### `writeByte(value: Byte): Unit`

Write a byte value.

**Parameters:**
- `value: Byte` - byte value to write

#### `writeInt16(value: Int16): Unit`

Write a 16-bit integer value.

**Parameters:**
- `value: Int16` - 16-bit integer value to write

#### `writeInt32(value: Int32): Unit`

Write a 32-bit integer value.

**Parameters:**
- `value: Int32` - 32-bit integer value to write

#### `writeInt64(value: Int64): Unit`

Write a 64-bit integer value.

**Parameters:**
- `value: Int64` - 64-bit integer value to write

#### `writeFloat64(value: Float64): Unit`

Write a double-precision floating point value.

**Parameters:**
- `value: Float64` - double-precision floating point value to write

#### `writeString(value: String): Unit`

Write a string value.

**Parameters:**
- `value: String` - string value to write

#### `writeBinary(data: Data): Unit`

Write binary data encoded as base64 string.

**Parameters:**
- `data: Data` - binary data to encode and write

#### `writeUuid(uuid: UUID): Unit`

Write UUID to JSON as a hyphenated string.

**Parameters:**
- `uuid: UUID` - UUID value to write

### Utility Methods

#### `getMinSerializedSize(dataType: TType): Int32`

Get minimum serialized size for a data type.

**Parameters:**
- `dataType: TType` - the Thrift data type

**Returns:**
- `Int32` - minimum number of bytes required for serialization

## Type Name Mapping

JSON protocol uses compact type names for efficiency:

| TType | JSON Name |
|-------|-----------|
| BOOL | "tf" |
| BYTE | "i8" |
| I16 | "i16" |
| I32 | "i32" |
| I64 | "i64" |
| DOUBLE | "dbl" |
| STRUCT | "rec" |
| STRING | "str" |
| MAP | "map" |
| LIST | "lst" |
| SET | "set" |
| UUID | "uid" |

## JSON Format Examples

### Message Format
```json
[1, "methodName", 1, 42]
```
Format: `[version, name, type, seqid]`

### Struct Format
```json
{
  "1": {"i32": 42},
  "2": {"str": "hello"}
}
```
Format: `{fieldId: {typeName: value}, ...}`

### List/Set Format
```json
["i32", 3, 1, 2, 3]
```
Format: `[typeName, count, elem1, elem2, ...]`

### Map Format
```json
["i32", "str", 2, {"1": "one", "2": "two"}]
```
Format: `[keyType, valueType, count, {key: value, ...}]`

---

# TJSONBaseContext

Base JSON context that coordinates punctuation between elements. This class tracks whether numeric tokens must be escaped (quoted) and coordinates punctuation between JSON elements. Used as a parent for pair (object) and list (array) contexts.

## Class Declaration

```cangjie
open class TJSONBaseContext
```

## Public Methods

### `writeConditionalDelimiter(): Unit`

Write a delimiter if required by the current JSON context. Writes delimiters like comma between array elements or colon/comma in objects.

### `readConditionalDelimiter(): Unit`

Consume an expected delimiter from input when required. Consumes delimiters like comma/colon between tokens as required by the current JSON context.

### `escapeNumbers(): Bool`

Indicate whether numeric values must be quoted in this context.

**Returns:**
- `Bool` - true if numbers should be emitted as strings (e.g., for object keys)

---

# TJSONListContext

JSON list (array) context. Manages comma insertion when writing and expects commas between elements when reading JSON arrays.

## Class Declaration

```cangjie
class TJSONListContext <: TJSONBaseContext
```

---

# TJSONPairContext

JSON pair (object) context. Alternates between name/value positions: writes/reads ':' between them and ',' between pairs. Returns true from escapeNumbers() while at the name position, forcing numeric keys to be quoted per JSON rules.

## Class Declaration

```cangjie
class TJSONPairContext <: TJSONBaseContext
```

---

# TJSONLookaheadReader

JSON lookahead reader for one-byte lookahead semantics. Provides one-byte lookahead functionality for JSON parsing, allowing peeking at the next byte without consuming it.

## Class Declaration

```cangjie
class TJSONLookaheadReader
```

## Constructor

```cangjie
public init(transport: TTransport)
```

Create a 1-byte lookahead reader on top of a transport.

**Parameters:**
- `transport: TTransport` - underlying transport to read from

## Public Methods

### `reset(): Unit`

Reset the lookahead state so the next read fetches a new byte.

### `read(): Byte`

Read one byte from the underlying transport. Uses one-byte lookahead semantics.

**Returns:**
- `Byte` - the next byte

**Throws:**
- `TProtocolException` - when EOF is reached unexpectedly

### `peek(): Byte`

Peek one byte ahead without consuming it from the stream.

**Returns:**
- `Byte` - the next byte (not consumed)

**Throws:**
- `TProtocolException` - when EOF is reached unexpectedly

## Notes

### String Encoding
- UTF-8 encoding for all strings
- Escape sequences: `\"`, `\\`, `\/`, `\b`, `\f`, `\n`, `\r`, `\t`, `\uXXXX`
- Unicode surrogate pairs supported
- Control characters (<0x20) encoded as `\u00XX`

### Binary Data
- Encoded as base64 strings
- Standard base64 alphabet with padding

### Number Encoding
- Integers as JSON numbers or quoted strings (context-dependent)
- Floating point as JSON numbers
- Special values (NaN, Infinity) quoted as strings

### Version
- Protocol version 1
- Version mismatch throws TProtocolException.BAD_VERSION

### Performance
- Manual JSON parsing/generation (no library dependencies)
- Context stack for proper nesting
- One-byte lookahead for efficient parsing

### Compatibility
- Compatible with standard Thrift JSON protocol
- Human-readable format
- Language-independent representation
- Suitable for debugging and web APIs
