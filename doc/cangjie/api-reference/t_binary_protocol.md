# TBinaryProtocol

TBinaryProtocol implements the Thrift binary protocol. This protocol writes data in a binary format that is efficient for network transmission. It supports both strict and non-strict modes for reading and writing messages, providing compatibility with different Thrift client versions.

## Class Declaration

```cangjie
public class TBinaryProtocol <: TProtocol
```

## Constructors

### Default Constructor

```cangjie
public init(transport: TTransport)
```

Creates a TBinaryProtocol with default settings. Uses non-strict reading and strict writing by default.

**Parameters:**
- `transport: TTransport` - the transport layer to use for data transmission

### Custom Strict Mode Constructor

```cangjie
public init(transport: TTransport, strictRead: Bool, strictWrite: Bool)
```

Creates a TBinaryProtocol with custom strict mode settings.

**Parameters:**
- `transport: TTransport` - the transport layer to use for data transmission
- `strictRead: Bool` - whether to enforce strict reading of messages
- `strictWrite: Bool` - whether to enforce strict writing of messages

## Public Methods

### Transport Access

#### `getTransport(): TTransport`

Get the underlying transport.

**Returns:**
- `TTransport` - the transport used by this protocol

### Message Operations

#### `readMessageBegin(): (String, TMessageType, Int32)`

Read the beginning of a message from the transport. Handles both versioned (new) and unversioned (old) message formats.

**Returns:**
- `(String, TMessageType, Int32)` - tuple containing (message name, message type, sequence ID)

**Throws:**
- `TProtocolException` - on malformed data or bad version

#### `readMessageEnd(): Unit`

Read the end of a message. No-op for binary protocol.

#### `writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit`

Write the beginning of a message to the transport. Supports both strict and non-strict writing modes.

**Parameters:**
- `name: String` - the name of the message/method
- `messageType: TMessageType` - the type of the message (CALL, REPLY, EXCEPTION, ONEWAY)
- `sequenceID: Int32` - the sequence ID for message correlation

#### `writeMessageEnd(): Unit`

Write the end of a message. No-op for binary protocol.

#### `readMessageType(): TMessageType`

Read a message type from the transport.

**Returns:**
- `TMessageType` - the message type (CALL, REPLY, EXCEPTION, ONEWAY)

**Throws:**
- `TProtocolException` - if unexpected end of input occurs

### Struct Operations

#### `readStructBegin(): String`

Read the beginning of a struct. Binary protocol doesn't read struct names.

**Returns:**
- `String` - empty string as struct names are not transmitted in binary protocol

#### `readStructEnd(): Unit`

Read the end of a struct. No-op for binary protocol.

#### `writeStructBegin(name: String): Unit`

Write the beginning of a struct. Binary protocol doesn't write struct names.

**Parameters:**
- `name: String` - the struct name (ignored in binary protocol)

#### `writeStructEnd(): Unit`

Write the end of a struct. No-op for binary protocol.

### Field Operations

#### `readFieldBegin(): TField`

Read the beginning of a field.

**Returns:**
- `TField` - TField containing field type and ID (name is empty)

**Throws:**
- `TProtocolException` - if unexpected end of input occurs

#### `readFieldEnd(): Unit`

Read the end of a field. No-op for binary protocol.

#### `writeFieldBegin(field: TField): Unit`

Write the beginning of a field.

**Parameters:**
- `field: TField` - the field information containing type and ID

#### `writeFieldStop(): Unit`

Write a field stop marker to indicate end of struct fields.

#### `writeFieldEnd(): Unit`

Write the end of a field. No-op for binary protocol.

### Map Operations

#### `readMapBegin(): (TType, TType, Int32)`

Read the beginning of a map.

**Returns:**
- `(TType, TType, Int32)` - tuple containing (key type, value type, size)

**Throws:**
- `TProtocolException` - if unexpected end of input occurs

#### `readMapEnd(): Unit`

Read the end of a map. No-op for binary protocol.

#### `writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit`

Write the beginning of a map.

**Parameters:**
- `keyType: TType` - the type of the map keys
- `valueType: TType` - the type of the map values
- `size: Int32` - the number of key-value pairs in the map

#### `writeMapEnd(): Unit`

Write the end of a map. No-op for binary protocol.

### Set Operations

#### `readSetBegin(): (TType, Int32)`

Read the beginning of a set.

**Returns:**
- `(TType, Int32)` - tuple containing (element type, size)

**Throws:**
- `TProtocolException` - if unexpected end of input occurs

#### `readSetEnd(): Unit`

Read the end of a set. No-op for binary protocol.

#### `writeSetBegin(elementType: TType, size: Int32): Unit`

Write the beginning of a set.

**Parameters:**
- `elementType: TType` - the type of elements in the set
- `size: Int32` - the number of elements in the set

#### `writeSetEnd(): Unit`

Write the end of a set. No-op for binary protocol.

### List Operations

#### `readListBegin(): (TType, Int32)`

Read the beginning of a list.

**Returns:**
- `(TType, Int32)` - tuple containing (element type, size)

**Throws:**
- `TProtocolException` - if unexpected end of input occurs

#### `readListEnd(): Unit`

Read the end of a list. No-op for binary protocol.

#### `writeListBegin(elementType: TType, size: Int32): Unit`

Write the beginning of a list.

**Parameters:**
- `elementType: TType` - the type of elements in the list
- `size: Int32` - the number of elements in the list

#### `writeListEnd(): Unit`

Write the end of a list. No-op for binary protocol.

### Primitive Type Read Operations

#### `readBool(): Bool`

Read a boolean value from the transport.

**Returns:**
- `Bool` - the boolean value (true if byte is non-zero)

**Throws:**
- `TProtocolException` - if unexpected end of input occurs

#### `readByte(): Byte`

Read a single byte from the transport.

**Returns:**
- `Byte` - the byte value

**Throws:**
- `TProtocolException` - if unexpected end of input occurs

#### `readInt16(): Int16`

Read a 16-bit integer.

**Returns:**
- `Int16` - the 16-bit integer

**Throws:**
- `TProtocolException` - on malformed data or bad version

#### `readInt32(): Int32`

Read a 32-bit integer.

**Returns:**
- `Int32` - the 32-bit integer

**Throws:**
- `TProtocolException` - on malformed data or bad version

#### `readInt64(): Int64`

Read a 64-bit integer.

**Returns:**
- `Int64` - the 64-bit integer

**Throws:**
- `TProtocolException` - on malformed data or bad version

#### `readFloat64(): Float64`

Read a 64-bit floating point number.

**Returns:**
- `Float64` - the 64-bit floating point number

**Throws:**
- `TProtocolException` - on malformed data or bad version

#### `readString(): String`

Read a string from the transport.

**Returns:**
- `String` - the UTF-8 decoded string

**Throws:**
- `TProtocolException` - if size is negative or unexpected end of input occurs

#### `readBinary(): Data`

Read binary data from the transport.

**Returns:**
- `Data` - the binary data

**Throws:**
- `TProtocolException` - on malformed data or bad version

#### `readUuid(): UUID`

Read a UUID from the transport.

**Returns:**
- `UUID` - the UUID object reconstructed from 16 bytes

**Throws:**
- `TProtocolException` - if unexpected end of input occurs

### Primitive Type Write Operations

#### `writeBool(value: Bool): Unit`

Write a boolean value to the transport.

**Parameters:**
- `value: Bool` - the boolean value to write (true = 1, false = 0)

#### `writeByte(value: Byte): Unit`

Write a single byte to the transport.

**Parameters:**
- `value: Byte` - the byte value to write

#### `writeInt16(value: Int16): Unit`

Write a 16-bit integer to the transport.

**Parameters:**
- `value: Int16` - the 16-bit integer to write (big-endian format)

#### `writeInt32(value: Int32): Unit`

Write a 32-bit integer to the transport.

**Parameters:**
- `value: Int32` - the 32-bit integer to write (big-endian format)

#### `writeInt64(value: Int64): Unit`

Write a 64-bit integer to the transport.

**Parameters:**
- `value: Int64` - the 64-bit integer to write (big-endian format)

#### `writeFloat64(value: Float64): Unit`

Write a 64-bit floating point number to the transport.

**Parameters:**
- `value: Float64` - the 64-bit floating point number to write (big-endian format)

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
- `uuid: UUID` - the UUID to write (16 bytes in rearranged format)

### Utility Methods

#### `getMinSerializedSize(dataType: TType): Int32`

Get the minimum serialized size for a given data type.

**Parameters:**
- `dataType: TType` - the Thrift data type

**Returns:**
- `Int32` - the minimum number of bytes required to serialize this type

**Size Reference:**
- STOP: 0 bytes
- VOID: 0 bytes
- BOOL: 1 byte
- BYTE: 1 byte
- DOUBLE: 8 bytes
- I16: 2 bytes
- I32: 4 bytes
- I64: 8 bytes
- STRING: 4 bytes (length prefix)
- STRUCT: 1 byte (variable size)
- MAP: 6 bytes (key type + value type + size)
- SET: 5 bytes (element type + size)
- LIST: 5 bytes (element type + size)
- UUID: 16 bytes

## Notes

- All integer types are written in big-endian format
- Strings are UTF-8 encoded with a 4-byte length prefix
- Binary data includes a 4-byte length prefix
- The protocol supports version detection for backward compatibility
- Many operations are no-ops in the binary protocol for efficiency

