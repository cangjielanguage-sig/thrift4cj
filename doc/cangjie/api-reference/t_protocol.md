# TProtocol

Core Thrift protocol interface for reading and writing data. Defines the contract for serializing and deserializing Thrift types to/from the underlying transport layer.

## Interface Declaration

```cangjie
public interface TProtocol
```

## Reading Methods

### Message Operations

#### `readMessageBegin(): (String, TMessageType, Int32)`

Read the beginning of a message.

**Returns:**
- `(String, TMessageType, Int32)` - tuple containing (message name, message type, sequence ID)

**Throws:**
- `TProtocolException` - on protocol errors

#### `readMessageEnd(): Unit`

Read the end of a message.

#### `readMessageType(): TMessageType`

Read message type.

**Returns:**
- `TMessageType` - the message type

### Struct Operations

#### `readStructBegin(): String`

Read the beginning of a struct.

**Returns:**
- `String` - the struct name (may be empty for some protocols)

#### `readStructEnd(): Unit`

Read the end of a struct.

#### `readFieldBegin(): TField`

Read the beginning of a field.

**Returns:**
- `TField` - containing field information (name, type, ID)

#### `readFieldEnd(): Unit`

Read the end of a field.

### Collection Operations

#### `readMapBegin(): (TType, TType, Int32)`

Read the beginning of a map.

**Returns:**
- `(TType, TType, Int32)` - tuple containing (key type, value type, size)

#### `readMapEnd(): Unit`

Read the end of a map.

#### `readSetBegin(): (TType, Int32)`

Read the beginning of a set.

**Returns:**
- `(TType, Int32)` - tuple containing (element type, size)

#### `readSetEnd(): Unit`

Read the end of a set.

#### `readListBegin(): (TType, Int32)`

Read the beginning of a list.

**Returns:**
- `(TType, Int32)` - tuple containing (element type, size)

#### `readListEnd(): Unit`

Read the end of a list.

### Basic Type Reading

#### `readBool(): Bool`

Read a boolean value.

**Returns:**
- `Bool` - the boolean value

#### `readByte(): Byte`

Read a byte value.

**Returns:**
- `Byte` - the byte value

#### `readInt8(): Int8`

Read a signed 8-bit integer.

**Returns:**
- `Int8` - the signed 8-bit integer value

#### `readInt16(): Int16`

Read a signed 16-bit integer.

**Returns:**
- `Int16` - the signed 16-bit integer value

#### `readInt32(): Int32`

Read a signed 32-bit integer.

**Returns:**
- `Int32` - the signed 32-bit integer value

#### `readInt64(): Int64`

Read a signed 64-bit integer.

**Returns:**
- `Int64` - the signed 64-bit integer value

#### `readFloat64(): Float64`

Read a 64-bit floating point value.

**Returns:**
- `Float64` - the 64-bit floating point value

#### `readString(): String`

Read a string value.

**Returns:**
- `String` - the string value

#### `readBinary(): Data`

Read binary data.

**Returns:**
- `Data` - the binary data as a Data object

#### `readUuid(): UUID`

Read a UUID value.

**Returns:**
- `UUID` - the UUID value

## Writing Methods

### Message Operations

#### `writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit`

Write the beginning of a message.

**Parameters:**
- `name: String` - the message name
- `messageType: TMessageType` - the message type
- `sequenceID: Int32` - the sequence ID

#### `writeMessageEnd(): Unit`

Write the end of a message.

### Struct Operations

#### `writeStructBegin(name: String): Unit`

Write the beginning of a struct.

**Parameters:**
- `name: String` - the struct name

#### `writeStructEnd(): Unit`

Write the end of a struct.

#### `writeFieldBegin(field: TField): Unit`

Write the beginning of a field.

**Parameters:**
- `field: TField` - the field information

#### `writeFieldStop(): Unit`

Write field stop marker.

#### `writeFieldEnd(): Unit`

Write the end of a field.

### Collection Operations

#### `writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit`

Write the beginning of a map.

**Parameters:**
- `keyType: TType` - the key type
- `valueType: TType` - the value type
- `size: Int32` - the map size

#### `writeMapEnd(): Unit`

Write the end of a map.

#### `writeSetBegin(elementType: TType, size: Int32): Unit`

Write the beginning of a set.

**Parameters:**
- `elementType: TType` - the element type
- `size: Int32` - the set size

#### `writeSetEnd(): Unit`

Write the end of a set.

#### `writeListBegin(elementType: TType, size: Int32): Unit`

Write the beginning of a list.

**Parameters:**
- `elementType: TType` - the element type
- `size: Int32` - the list size

#### `writeListEnd(): Unit`

Write the end of a list.

### Basic Type Writing

#### `writeBool(value: Bool): Unit`

Write a boolean value.

**Parameters:**
- `value: Bool` - the boolean value to write

#### `writeByte(value: Byte): Unit`

Write a byte value.

**Parameters:**
- `value: Byte` - the byte value to write

#### `writeInt8(value: Int8): Unit`

Write a signed 8-bit integer.

**Parameters:**
- `value: Int8` - the signed 8-bit integer value to write

#### `writeInt16(value: Int16): Unit`

Write a signed 16-bit integer.

**Parameters:**
- `value: Int16` - the signed 16-bit integer value to write

#### `writeInt32(value: Int32): Unit`

Write a signed 32-bit integer.

**Parameters:**
- `value: Int32` - the signed 32-bit integer value to write

#### `writeInt64(value: Int64): Unit`

Write a signed 64-bit integer.

**Parameters:**
- `value: Int64` - the signed 64-bit integer value to write

#### `writeFloat64(value: Float64): Unit`

Write a 64-bit floating point value.

**Parameters:**
- `value: Float64` - the 64-bit floating point value to write

#### `writeString(value: String): Unit`

Write a string value.

**Parameters:**
- `value: String` - the string value to write

#### `writeBinary(data: Data): Unit`

Write binary data.

**Parameters:**
- `data: Data` - the binary data to write

#### `writeUuid(uuid: UUID): Unit`

Write a UUID value.

**Parameters:**
- `uuid: UUID` - the UUID value to write

## Convenience Field Writing Methods

### `writeFieldBool(id: Int16, name: String, value: Bool): Unit`

Write a boolean field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: Bool` - the boolean value to write

### `writeFieldBool(id: Int16, name: String, value: ?Bool): Unit`

Write an optional boolean field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: ?Bool` - the optional boolean value to write

### `writeFieldByte(id: Int16, name: String, value: Byte): Unit`

Write a byte field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: Byte` - the byte value to write

### `writeFieldByte(id: Int16, name: String, value: ?Byte): Unit`

Write an optional byte field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: ?Byte` - the optional byte value to write

### `writeFieldInt16(id: Int16, name: String, value: Int16): Unit`

Write a 16-bit integer field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: Int16` - the 16-bit integer value to write

### `writeFieldInt16(id: Int16, name: String, value: ?Int16): Unit`

Write an optional 16-bit integer field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: ?Int16` - the optional 16-bit integer value to write

### `writeFieldInt32(id: Int16, name: String, value: Int32): Unit`

Write a 32-bit integer field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: Int32` - the 32-bit integer value to write

### `writeFieldInt32(id: Int16, name: String, value: ?Int32): Unit`

Write an optional 32-bit integer field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: ?Int32` - the optional 32-bit integer value to write

### `writeFieldInt64(id: Int16, name: String, value: Int64): Unit`

Write a 64-bit integer field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: Int64` - the 64-bit integer value to write

### `writeFieldInt64(id: Int16, name: String, value: ?Int64): Unit`

Write an optional 64-bit integer field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: ?Int64` - the optional 64-bit integer value to write

### `writeFieldFloat64(id: Int16, name: String, value: Float64): Unit`

Write a 64-bit floating point field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: Float64` - the 64-bit floating point value to write

### `writeFieldFloat64(id: Int16, name: String, value: ?Float64): Unit`

Write an optional 64-bit floating point field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: ?Float64` - the optional 64-bit floating point value to write

### `writeFieldString(id: Int16, name: String, value: String): Unit`

Write a string field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: String` - the string value to write

### `writeFieldString(id: Int16, name: String, value: ?String): Unit`

Write an optional string field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: ?String` - the optional string value to write

### `writeFieldEnum<T>(id: Int16, name: String, value: T): Unit where T <: TEnum<T>`

Write an enum field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: T` - the enum value to write

**Type Parameters:**
- `T` - the enum type that implements TEnum

### `writeFieldEnum<T>(id: Int16, name: String, value: ?T): Unit where T <: TEnum<T>`

Write an optional enum field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: ?T` - the optional enum value to write

**Type Parameters:**
- `T` - the enum type that implements TEnum

### `writeFieldBinary(id: Int16, name: String, value: Data): Unit`

Write a binary field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: Data` - the binary data to write

### `writeFieldBinary(id: Int16, name: String, value: ?Data): Unit`

Write an optional binary field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: ?Data` - the optional binary data to write

### `writeFieldUuid(id: Int16, name: String, value: UUID): Unit`

Write a UUID field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: UUID` - the UUID value to write

### `writeFieldUuid(id: Int16, name: String, value: ?UUID): Unit`

Write an optional UUID field.

**Parameters:**
- `id: Int16` - the field ID
- `name: String` - the field name
- `value: ?UUID` - the optional UUID value to write

## Transport and Utility Methods

### `getTransport(): TTransport`

Get the underlying transport associated with this protocol. This allows access to transport-specific operations like flush().

**Returns:**
- `TTransport` - the underlying TTransport instance

### `ensureReadBytesAvailable(keyType: TType, valueType: TType, count: Int64): Unit`

Check if there are enough bytes available to read a map.

**Parameters:**
- `keyType: TType` - the key type of the map
- `valueType: TType` - the value type of the map
- `count: Int64` - the number of map entries

### `ensureReadBytesAvailable(elementType: TType, count: Int64): Unit`

Check if there are enough bytes available to read a set or a list.

**Parameters:**
- `elementType: TType` - the element type of the set or list
- `count: Int64` - the number of elements

### `getMinSerializedSize(dataType: TType): Int32`

Return minimum serialized size in bytes.

**Parameters:**
- `dataType: TType` - the type to return the minimum amount of bytes needed to serialize it

**Returns:**
- `Int32` - minimum serialized size

## Purpose

TProtocol is the core abstraction for data serialization in Thrift. It:
- Separates serialization format from transport mechanism
- Enables protocol interoperability (binary, compact, JSON)
- Provides structured reading/writing of complex types
- Supports optional fields and backward compatibility
- Validates data integrity during read/write operations

## Common Implementations

- **TBinaryProtocol**: Efficient binary format
- **TCompactProtocol**: Space-efficient variable-length encoding
- **TJSONProtocol**: Human-readable JSON format
- **TMultiplexedProtocol**: Service multiplexing decorator

## Usage Example

### Writing a Struct

```cangjie
public func write(protocol: TProtocol): Unit {
    protocol.writeStructBegin("User")
    
    // Write field 1: id (required)
    protocol.writeFieldBegin(TField("id", TType.I32, 1))
    protocol.writeInt32(this.id)
    protocol.writeFieldEnd()
    
    // Write field 2: name (required)
    protocol.writeFieldBegin(TField("name", TType.STRING, 2))
    protocol.writeString(this.name)
    protocol.writeFieldEnd()
    
    // Write field 3: email (optional)
    if (let Some(email) <- this.email) {
        protocol.writeFieldBegin(TField("email", TType.STRING, 3))
        protocol.writeString(email)
        protocol.writeFieldEnd()
    }
    
    protocol.writeFieldStop()
    protocol.writeStructEnd()
}
```

### Reading a Struct

```cangjie
public static func read(protocol: TProtocol): User {
    protocol.readStructBegin()
    
    var id: ?Int32 = None
    var name: ?String = None
    var email: ?String = None
    
    while (true) {
        let field = protocol.readFieldBegin()
        if (field.fieldType == TType.STOP) {
            break
        }
        
        match (field.fieldId) {
            case 1 => id = protocol.readInt32()
            case 2 => name = protocol.readString()
            case 3 => email = protocol.readString()
            case _ => TProtocolUtil.skip(protocol, field.fieldType)
        }
        protocol.readFieldEnd()
    }
    
    protocol.readStructEnd()
    return User(id.getOrThrow(), name.getOrThrow(), email)
}
```

### Using Convenience Methods

```cangjie
public func write(protocol: TProtocol): Unit {
    protocol.writeStructBegin("Person")
    
    // Simpler field writing with convenience methods
    protocol.writeFieldInt32(1, "id", this.id)
    protocol.writeFieldString(2, "name", this.name)
    protocol.writeFieldInt16(3, "age", this.age)
    protocol.writeFieldBool(4, "active", this.active)
    
    // Optional fields
    protocol.writeFieldString(5, "email", this.email)  // handles Option
    protocol.writeFieldFloat64(6, "score", this.score)
    
    protocol.writeFieldStop()
    protocol.writeStructEnd()
}
```

### Writing Collections

```cangjie
// Write a list
protocol.writeListBegin(TType.STRING, list.size)
for (item in list) {
    protocol.writeString(item)
}
protocol.writeListEnd()

// Write a map
protocol.writeMapBegin(TType.STRING, TType.I32, map.size)
for ((key, value) in map) {
    protocol.writeString(key)
    protocol.writeInt32(value)
}
protocol.writeMapEnd()
```

### Reading Collections

```cangjie
// Read a list
let (elemType, size) = protocol.readListBegin()
let list = ArrayList<String>()
for (i in 0..size) {
    list.append(protocol.readString())
}
protocol.readListEnd()

// Read a map
let (keyType, valueType, size) = protocol.readMapBegin()
let map = HashMap<String, Int32>()
for (i in 0..size) {
    let key = protocol.readString()
    let value = protocol.readInt32()
    map[key] = value
}
protocol.readMapEnd()
```

## Protocol Selection

```cangjie
// Binary protocol (fastest, most compact)
let protocol = TBinaryProtocol(transport)

// Compact protocol (smaller size, slightly slower)
let protocol = TCompactProtocol(transport)

// JSON protocol (human-readable, debugging)
let protocol = TJSONProtocol(transport)

// Multiplexed protocol (multiple services)
let baseProtocol = TBinaryProtocol(transport)
let protocol = TMultiplexedProtocol(baseProtocol, "MyService")
```

## Message Types

```cangjie
// Client sends CALL
protocol.writeMessageBegin("getUser", TMessageType.CALL, seqId)

// Server sends REPLY
protocol.writeMessageBegin("getUser", TMessageType.REPLY, seqId)

// Server sends EXCEPTION
protocol.writeMessageBegin("getUser", TMessageType.EXCEPTION, seqId)

// Client sends ONEWAY (no response expected)
protocol.writeMessageBegin("log", TMessageType.ONEWAY, seqId)
```

## Error Handling

```cangjie
try {
    let value = protocol.readInt32()
} catch (e: TProtocolException) {
    match (e.getType()) {
        case TProtocolException.INVALID_DATA =>
            println("Malformed data")
        case TProtocolException.SIZE_LIMIT =>
            println("Size limit exceeded")
        case _ =>
            println("Protocol error: ${e.message}")
    }
}
```

## Best Practices

1. **Always use begin/end pairs**: `writeStructBegin` must be paired with `writeStructEnd`
2. **Write STOP marker**: End struct fields with `writeFieldStop()`
3. **Handle unknown fields**: Use `TProtocolUtil.skip()` for forward compatibility
4. **Validate required fields**: Check for missing required fields after reading
5. **Flush transport**: Call `getTransport().flush()` after writing complete message
6. **Check available bytes**: Use `ensureReadBytesAvailable()` before reading large collections
7. **Use convenience methods**: Prefer `writeFieldInt32()` over manual begin/write/end

## Thread Safety

- Interface itself is stateless
- Implementations typically wrap a TTransport
- Thread safety depends on underlying transport
- Don't share protocol instances across threads
- Use separate protocol per connection/thread

## Performance Tips

- Binary protocol is fastest for production
- Compact protocol for size-constrained environments
- JSON protocol only for debugging/development
- Reuse protocol instances when possible
- Buffer small writes (use buffered transports)
- Avoid allocations in hot paths

## Notes

- Core interface for all Thrift serialization
- Protocol-independent application code
- Generated code uses this interface
- Supports forward and backward compatibility
- Provides both low-level and convenience methods
- Optional field handling built-in
- Type-safe with generic enum support
- Extensible for custom protocols
- All protocols work with all transports
- Essential for Thrift RPC framework

