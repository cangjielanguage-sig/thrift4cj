# TCompactProtocol

TCompactProtocol implements the Thrift compact protocol. This protocol uses variable-length encoding and compact representations to minimize the size of serialized data. It is more efficient than the binary protocol for sparse data structures and small numeric values, using zigzag encoding for integers and field delta encoding for structs.

## Enum: TCType

Compact type enumeration for the Thrift compact protocol. Maps Thrift types to their compact protocol representations.

### Enum Values

```cangjie
public enum TCType {
    STOP      // 0x00
    | TRUE    // 0x01
    | FALSE   // 0x02
    | I8      // 0x03
    | I16     // 0x04
    | I32     // 0x05
    | I64     // 0x06
    | DOUBLE  // 0x07
    | BINARY  // 0x08
    | LIST    // 0x09
    | SET     // 0x0A
    | MAP     // 0x0B
    | STRUCT  // 0x0C
    | TUUID   // 0x0D
}
```

### Properties

#### `value: Int32`

Returns enum value as integer.

**Returns:**
- `Int32` - the integer value corresponding to the compact type

## Class Declaration

```cangjie
public class TCompactProtocol <: TProtocol
```

## Constants

### Protocol Constants

```cangjie
public static let PROTOCOL_ID: Byte = 0x82
public static let VERSION: Byte = 1
public static let VERSION_MASK: Byte = 0x1F
public static let TYPE_MASK: Byte = 0xE0
public static let TYPE_BITS: Byte = 0x07
public static let TYPE_SHIFT_AMOUNT: Int32 = 5
```

## Constructor

```cangjie
public init(transport: TTransport)
```

Creates a TCompactProtocol instance.

**Parameters:**
- `transport: TTransport` - the transport layer to use for data transmission

## Static Methods

### `i64ToZigZag(n: Int64): UInt64`

Convert a signed 64-bit integer to zigzag encoded unsigned integer. ZigZag encoding maps signed integers to unsigned integers so that numbers with a small absolute value have a small varint encoded value.

**Parameters:**
- `n: Int64` - the signed integer to encode

**Returns:**
- `UInt64` - the zigzag encoded unsigned integer

## Public Methods

### Transport Access

#### `getTransport(): TTransport`

Get the underlying transport.

**Returns:**
- `TTransport` - the transport used by this protocol

### Message Operations

#### `readMessageBegin(): (String, TMessageType, Int32)`

Read the beginning of a message from the transport.

**Returns:**
- `(String, TMessageType, Int32)` - tuple containing (message name, message type, sequence ID)

**Throws:**
- `TException` - if protocol ID or version is invalid

#### `readMessageEnd(): Unit`

Read the end of a message. No-op for compact protocol.

#### `readMessageType(): TMessageType`

Read a message type from the transport.

**Returns:**
- `TMessageType` - the message type (CALL, REPLY, EXCEPTION, ONEWAY)

**Throws:**
- `TException` - if reading fails

#### `writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit`

Write the beginning of a message to the transport.

**Parameters:**
- `name: String` - the name of the message/method
- `messageType: TMessageType` - the type of the message
- `sequenceID: Int32` - the sequence ID for message correlation

**Throws:**
- `TException` - if message writing fails

#### `writeMessageEnd(): Unit`

Write the end of a message. No-op for compact protocol.

### Struct Operations

#### `readStructBegin(): String`

Read the beginning of a struct.

**Returns:**
- `String` - empty string as struct names are not transmitted in compact protocol

#### `readStructEnd(): Unit`

Read the end of a struct.

#### `writeStructBegin(name: String): Unit`

Write the beginning of a struct.

**Parameters:**
- `name: String` - the struct name (ignored in compact protocol)

#### `writeStructEnd(): Unit`

Write the end of a struct.

### Field Operations

#### `readFieldBegin(): TField`

Read the beginning of a field. Handles field delta encoding and boolean value optimization.

**Returns:**
- `TField` - TField containing field type and ID

**Throws:**
- `TException` - if field reading fails

#### `readFieldEnd(): Unit`

Read the end of a field. No-op for compact protocol.

#### `writeFieldBegin(name: String, fieldType: TType, fieldID: Int32): Unit`

Write the beginning of a field.

**Parameters:**
- `name: String` - the field name
- `fieldType: TType` - the field type
- `fieldID: Int32` - the field ID

**Throws:**
- `TException` - if field writing fails

#### `writeFieldBegin(field: TField): Unit`

Write the beginning of a field using TField object.

**Parameters:**
- `field: TField` - the field information containing name, type, and ID

#### `writeFieldStop(): Unit`

Write a field stop marker.

#### `writeFieldEnd(): Unit`

Write the end of a field. No-op for compact protocol.

### Map Operations

#### `readMapBegin(): (TType, TType, Int32)`

Read the beginning of a map.

**Returns:**
- `(TType, TType, Int32)` - tuple containing (key type, value type, size)

**Throws:**
- `TException` - if map reading fails

#### `readMapEnd(): Unit`

Read the end of a map. No-op for compact protocol.

#### `writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit`

Write the beginning of a map.

**Parameters:**
- `keyType: TType` - the type of the map keys
- `valueType: TType` - the type of the map values
- `size: Int32` - the number of key-value pairs in the map

**Throws:**
- `TException` - if map writing fails

#### `writeMapEnd(): Unit`

Write the end of a map. No-op for compact protocol.

### Set Operations

#### `readSetBegin(): (TType, Int32)`

Read the beginning of a set.

**Returns:**
- `(TType, Int32)` - tuple containing (element type, size)

**Throws:**
- `TException` - if set reading fails

#### `readSetEnd(): Unit`

Read the end of a set. No-op for compact protocol.

#### `writeSetBegin(elementType: TType, size: Int32): Unit`

Write the beginning of a set.

**Parameters:**
- `elementType: TType` - the type of elements in the set
- `size: Int32` - the number of elements in the set

**Throws:**
- `TException` - if set writing fails

#### `writeSetEnd(): Unit`

Write the end of a set. No-op for compact protocol.

### List Operations

#### `readListBegin(): (TType, Int32)`

Read the beginning of a list.

**Returns:**
- `(TType, Int32)` - tuple containing (element type, size)

**Throws:**
- `TException` - if list reading fails

#### `readListEnd(): Unit`

Read the end of a list. No-op for compact protocol.

#### `writeListBegin(elementType: TType, size: Int32): Unit`

Write the beginning of a list.

**Parameters:**
- `elementType: TType` - the type of elements in the list
- `size: Int32` - the number of elements in the list

**Throws:**
- `TException` - if list writing fails

#### `writeListEnd(): Unit`

Write the end of a list. No-op for compact protocol.

### Primitive Type Read Operations

#### `readBool(): Bool`

Read a boolean value from the transport. Uses cached boolean value if available from field reading.

**Returns:**
- `Bool` - the boolean value

#### `readByte(): Byte`

Read a single byte from the transport.

**Returns:**
- `Byte` - the byte value

#### `readInt16(): Int16`

Read a 16-bit integer from the transport.

**Returns:**
- `Int16` - the 16-bit integer value (zigzag decoded)

**Throws:**
- `TException` - if reading fails

#### `readInt32(): Int32`

Read a 32-bit integer from the transport.

**Returns:**
- `Int32` - the 32-bit integer value (zigzag decoded)

**Throws:**
- `TException` - if reading fails

#### `readInt64(): Int64`

Read a 64-bit integer from the transport.

**Returns:**
- `Int64` - the 64-bit integer value (zigzag decoded)

**Throws:**
- `TException` - if reading fails

#### `readFloat64(): Float64`

Read a 64-bit floating point number from the transport.

**Returns:**
- `Float64` - the 64-bit floating point value

**Throws:**
- `TException` - if reading fails

#### `readString(): String`

Read a string from the transport.

**Returns:**
- `String` - the UTF-8 decoded string

**Throws:**
- `TException` - if string reading fails

#### `readBinary(): Data`

Read binary data from the transport.

**Returns:**
- `Data` - the binary data as a Data object

#### `readUuid(): UUID`

Read a UUID from the transport.

**Returns:**
- `UUID` - the UUID object from 16 bytes

### Primitive Type Write Operations

#### `writeBool(value: Bool): Unit`

Write a boolean value to the transport.

**Parameters:**
- `value: Bool` - the boolean value to write

#### `writeByte(value: Byte): Unit`

Write a single byte to the transport.

**Parameters:**
- `value: Byte` - the byte value to write

#### `writeInt16(value: Int16): Unit`

Write a 16-bit integer to the transport.

**Parameters:**
- `value: Int16` - the 16-bit integer to write (zigzag encoded)

#### `writeInt32(value: Int32): Unit`

Write a 32-bit integer to the transport.

**Parameters:**
- `value: Int32` - the 32-bit integer to write (zigzag encoded)

#### `writeInt64(value: Int64): Unit`

Write a 64-bit integer to the transport.

**Parameters:**
- `value: Int64` - the 64-bit integer to write (zigzag encoded)

#### `writeFloat64(value: Float64): Unit`

Write a 64-bit floating point number to the transport.

**Parameters:**
- `value: Float64` - the 64-bit floating point number to write

#### `writeString(value: String): Unit`

Write a string to the transport.

**Parameters:**
- `value: String` - the string to write (UTF-8 encoded)

#### `writeBinary(data: Data): Unit`

Write binary data to the transport.

**Parameters:**
- `data: Data` - the binary data to write

#### `writeUuid(uuid: UUID): Unit`

Write a UUID to the transport.

**Parameters:**
- `uuid: UUID` - the UUID to write (16 bytes)

### Utility Methods

#### `getMinSerializedSize(dataType: TType): Int32`

Get the minimum serialized size for a given data type.

**Parameters:**
- `dataType: TType` - the Thrift data type

**Returns:**
- `Int32` - the minimum number of bytes required to serialize this type in compact format

#### `getMinSerializedSize(value: Byte): Int32`

Get the minimum serialized size for a byte value.

**Parameters:**
- `value: Byte` - the byte value (unused parameter)

**Returns:**
- `Int32` - always returns 0 for byte values

#### `checkReadBytesAvailable<KEY, VALUE>(map: TMap<KEY, VALUE>): Unit`

Check if there are enough bytes available to read a map.

**Type Parameters:**
- `KEY` - the key type of the map
- `VALUE` - the value type of the map

**Parameters:**
- `map: TMap<KEY, VALUE>` - the map to check (unused parameter)

#### `checkReadBytesAvailable<T>(list: TList<T>): Unit`

Check if there are enough bytes available to read a list.

**Type Parameters:**
- `T` - the element type of the list

**Parameters:**
- `list: TList<T>` - the list to check (unused parameter)

#### `checkReadBytesAvailable<T>(set: TSet<T>): Unit`

Check if there are enough bytes available to read a set.

**Type Parameters:**
- `T` - the element type of the set

**Parameters:**
- `set: TSet<T>` - the set to check (unused parameter)

## Notes

### Encoding Features

- **Variable-length encoding**: Uses varints for efficient integer encoding
- **ZigZag encoding**: Small signed integers (both positive and negative) are encoded efficiently
- **Field delta encoding**: Sequential field IDs use delta encoding to save space
- **Boolean optimization**: Boolean field values are encoded in the field header
- **Compact collection sizes**: Small collections use packed size encoding

### Performance Characteristics

- More efficient than binary protocol for sparse data structures
- Better performance for small numeric values
- Optimized for network transmission with minimal overhead
- Field IDs that differ by 15 or less from previous field use only 1 byte

### Compatibility

- Protocol ID: 0x82
- Version: 1
- Compatible with other Thrift compact protocol implementations

