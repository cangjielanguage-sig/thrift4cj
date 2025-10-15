# TSerializable

Thrift-serializable contract for value types used with TProtocol. A type implementing this interface must provide static methods to report its Thrift wire type (TType), read an instance from a TProtocol, and write an instance to a TProtocol. This interface enables automatic serialization and deserialization of primitive and complex types in Thrift protocols.

## Interface Declaration

```cangjie
public interface TSerializable<T> where T <: TSerializable<T>
```

## Static Methods

### `thriftType(): TType`

The Thrift TType used to encode values of T.

**Returns:**
- `TType` - the wire type for this serializable type

### `read(proto: TProtocol): T`

Read a value of type T from TProtocol.

**Parameters:**
- `proto: TProtocol` - the protocol to read from

**Returns:**
- `T` - the deserialized value

## Instance Methods

### `write(proto: TProtocol): Unit`

Write this value to TProtocol.

**Parameters:**
- `proto: TProtocol` - the protocol to write to

### Comparison Helpers

#### `compare(first: ?Bool, second: ?Bool): Ordering`

Compare two optional boolean values.

**Parameters:**
- `first: ?Bool` - the first optional boolean value
- `second: ?Bool` - the second optional boolean value

**Returns:**
- `Ordering` - based on the comparison

#### `compare<TYPE>(first: ?TYPE, second: ?TYPE): Ordering where TYPE <: Comparable<TYPE>`

Compare two optional values of any comparable type.

**Parameters:**
- `first: ?TYPE` - the first optional value
- `second: ?TYPE` - the second optional value

**Returns:**
- `Ordering` - based on the comparison

**Type Parameters:**
- `TYPE` - the type of values being compared, must implement Comparable

## Built-in Implementations

### Bool

```cangjie
extend Bool <: TSerializable<Bool>
```

**Methods:**
- `static func thriftType(): TType` - returns `TType.BOOL`
- `static func read(proto: TProtocol): Bool` - reads boolean from protocol
- `func write(proto: TProtocol): Unit` - writes boolean to protocol

### Byte

```cangjie
extend Byte <: TSerializable<Byte>
```

**Methods:**
- `static func thriftType(): TType` - returns `TType.BYTE`
- `static func read(proto: TProtocol): Byte` - reads byte from protocol
- `func write(proto: TProtocol): Unit` - writes byte to protocol

### Int8

```cangjie
extend Int8 <: TSerializable<Int8>
```

**Methods:**
- `static func thriftType(): TType` - returns `TType.BYTE`
- `static func read(proto: TProtocol): Int8` - reads signed 8-bit integer from protocol
- `func write(proto: TProtocol): Unit` - writes signed 8-bit integer to protocol

### Int16

```cangjie
extend Int16 <: TSerializable<Int16>
```

**Methods:**
- `static func thriftType(): TType` - returns `TType.I16`
- `static func read(proto: TProtocol): Int16` - reads 16-bit integer from protocol
- `func write(proto: TProtocol): Unit` - writes 16-bit integer to protocol

### Int32

```cangjie
extend Int32 <: TSerializable<Int32>
```

**Methods:**
- `static func thriftType(): TType` - returns `TType.I32`
- `static func read(proto: TProtocol): Int32` - reads 32-bit integer from protocol
- `func write(proto: TProtocol): Unit` - writes 32-bit integer to protocol

### Int64

```cangjie
extend Int64 <: TSerializable<Int64>
```

**Methods:**
- `static func thriftType(): TType` - returns `TType.I64`
- `static func read(proto: TProtocol): Int64` - reads 64-bit integer from protocol
- `func write(proto: TProtocol): Unit` - writes 64-bit integer to protocol

### Float64

```cangjie
extend Float64 <: TSerializable<Float64>
```

**Methods:**
- `static func thriftType(): TType` - returns `TType.DOUBLE`
- `static func read(proto: TProtocol): Float64` - reads 64-bit floating point from protocol
- `func write(proto: TProtocol): Unit` - writes 64-bit floating point to protocol

### String

```cangjie
extend String <: TSerializable<String>
```

**Methods:**
- `static func thriftType(): TType` - returns `TType.STRING`
- `static func read(proto: TProtocol): String` - reads string from protocol
- `func write(proto: TProtocol): Unit` - writes string to protocol

### UUID

```cangjie
extend UUID <: TSerializable<UUID>
```

**Methods:**
- `static func thriftType(): TType` - returns `TType.UUID`
- `static func read(proto: TProtocol): UUID` - reads UUID from protocol (via binary)
- `func write(proto: TProtocol): Unit` - writes UUID to protocol (via binary)

## Purpose

TSerializable provides:
- Unified serialization interface for all types
- Type-safe protocol operations
- Extensibility for custom types
- Built-in support for primitive types
- Foundation for generic collections (TList, TMap, TSet)

## Usage Examples

### Using Built-in Types

```cangjie
// Write primitive values
let protocol = TBinaryProtocol(transport)

let value: Int32 = 42
value.write(protocol)

let name: String = "Alice"
name.write(protocol)

let flag: Bool = true
flag.write(protocol)

// Read primitive values
let readValue = Int32.read(protocol)
let readName = String.read(protocol)
let readFlag = Bool.read(protocol)
```

### Implementing for Custom Struct

```cangjie
public class Point <: TSerializable<Point> {
    public let x: Int32
    public let y: Int32
    
    public init(x: Int32, y: Int32) {
        this.x = x
        this.y = y
    }
    
    public static func thriftType(): TType {
        TType.STRUCT
    }
    
    public static func read(proto: TProtocol): Point {
        proto.readStructBegin()
        
        var x: ?Int32 = None
        var y: ?Int32 = None
        
        while (true) {
            let field = proto.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            
            match (field.fieldId) {
                case 1 => x = proto.readInt32()
                case 2 => y = proto.readInt32()
                case _ => TProtocolUtil.skip(proto, field.fieldType)
            }
            proto.readFieldEnd()
        }
        
        proto.readStructEnd()
        return Point(x.getOrThrow(), y.getOrThrow())
    }
    
    public func write(proto: TProtocol): Unit {
        proto.writeStructBegin("Point")
        proto.writeFieldInt32(1, "x", this.x)
        proto.writeFieldInt32(2, "y", this.y)
        proto.writeFieldStop()
        proto.writeStructEnd()
    }
}
```

### Implementing for Enum

```cangjie
public enum Status <: TEnum<Status> {
    | ACTIVE(0)
    | INACTIVE(1)
    | PENDING(2)
    
    public func getValue(): Int32 {
        match (this) {
            case ACTIVE => 0
            case INACTIVE => 1
            case PENDING => 2
        }
    }
}

extend Status <: TSerializable<Status> {
    public static func thriftType(): TType {
        TType.I32
    }
    
    public static func read(proto: TProtocol): Status {
        let value = proto.readInt32()
        match (value) {
            case 0 => Status.ACTIVE
            case 1 => Status.INACTIVE
            case 2 => Status.PENDING
            case _ => throw TProtocolException(
                TProtocolException.INVALID_DATA,
                "Invalid Status value: ${value}"
            )
        }
    }
    
    public func write(proto: TProtocol): Unit {
        proto.writeInt32(this.getValue())
    }
}
```

### Using with Collections

```cangjie
// TList uses TSerializable for elements
let list = TList<Int32>()
list.append(1)
list.append(2)
list.append(3)

// Write list (uses Int32's TSerializable implementation)
list.write(protocol)

// Read list
let readList = TList.read(protocol)

// TMap uses TSerializable for both keys and values
let map = TMap<String, Int32>()
map["one"] = 1
map["two"] = 2

map.write(protocol)
let readMap = TMap.read(protocol)
```

### Generic Serialization Function

```cangjie
public func serialize<T>(value: T, protocol: TProtocol): Unit 
    where T <: TSerializable<T> {
    value.write(protocol)
}

public func deserialize<T>(protocol: TProtocol): T 
    where T <: TSerializable<T> {
    T.read(protocol)
}

// Usage
let value: Int32 = 42
serialize(value, protocol)

let readValue: Int32 = deserialize(protocol)
```

### Using Comparison Helpers

```cangjie
public class User <: TSerializable<User>, Comparable<User> {
    public let id: Int32
    public let name: String
    public let email: ?String
    
    public func compare(other: User): Ordering {
        // Compare IDs first
        let idCmp = this.id.compare(other.id)
        if (idCmp != Ordering.EQ) {
            return idCmp
        }
        
        // Then names
        let nameCmp = this.name.compare(other.name)
        if (nameCmp != Ordering.EQ) {
            return nameCmp
        }
        
        // Finally optional emails using helper
        return this.compare(this.email, other.email)
    }
    
    // ... TSerializable implementation
}
```

## Type Mapping

| Cangjie Type | TType | Wire Format |
|--------------|-------|-------------|
| Bool | BOOL | 1 byte (0 or 1) |
| Byte | BYTE | 1 byte (unsigned) |
| Int8 | BYTE | 1 byte (signed) |
| Int16 | I16 | 2 bytes |
| Int32 | I32 | 4 bytes |
| Int64 | I64 | 8 bytes |
| Float64 | DOUBLE | 8 bytes |
| String | STRING | Length + UTF-8 bytes |
| UUID | UUID | 16 bytes |

## Design Patterns

### Factory Pattern

```cangjie
public interface SerializableFactory<T> where T <: TSerializable<T> {
    static func create(): T
    static func fromProtocol(proto: TProtocol): T {
        T.read(proto)
    }
}
```

### Wrapper Pattern

```cangjie
public class Versioned<T> <: TSerializable<Versioned<T>> 
    where T <: TSerializable<T> {
    public let version: Int32
    public let data: T
    
    public static func thriftType(): TType {
        TType.STRUCT
    }
    
    public static func read(proto: TProtocol): Versioned<T> {
        proto.readStructBegin()
        var version: ?Int32 = None
        var data: ?T = None
        
        while (true) {
            let field = proto.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            
            match (field.fieldId) {
                case 1 => version = Int32.read(proto)
                case 2 => data = T.read(proto)
                case _ => TProtocolUtil.skip(proto, field.fieldType)
            }
            proto.readFieldEnd()
        }
        
        proto.readStructEnd()
        return Versioned(version.getOrThrow(), data.getOrThrow())
    }
    
    public func write(proto: TProtocol): Unit {
        proto.writeStructBegin("Versioned")
        proto.writeFieldInt32(1, "version", this.version)
        proto.writeFieldBegin(TField("data", T.thriftType(), 2))
        this.data.write(proto)
        proto.writeFieldEnd()
        proto.writeFieldStop()
        proto.writeStructEnd()
    }
}
```

### Builder Pattern

```cangjie
public class UserBuilder {
    private var id: ?Int32 = None
    private var name: ?String = None
    
    public func setId(id: Int32): UserBuilder {
        this.id = Some(id)
        return this
    }
    
    public func setName(name: String): UserBuilder {
        this.name = Some(name)
        return this
    }
    
    public func fromProtocol(proto: TProtocol): UserBuilder {
        let user = User.read(proto)
        this.id = Some(user.id)
        this.name = Some(user.name)
        return this
    }
    
    public func build(): User {
        User(id.getOrThrow(), name.getOrThrow())
    }
}
```

## Best Practices

1. **Always implement all three methods**: `thriftType()`, `read()`, `write()`
2. **Validate in read()**: Check for required fields and valid values
3. **Handle optional fields**: Use Option types for optional fields
4. **Skip unknown fields**: Use `TProtocolUtil.skip()` for forward compatibility
5. **Use consistent field IDs**: Never change field IDs in existing types
6. **Implement efficiently**: Avoid allocations in hot paths
7. **Thread-safe implementation**: Ensure read/write methods are thread-safe
8. **Document wire format**: Comment on non-obvious serialization choices

## Testing Serialization

```cangjie
// Round-trip test
public func testRoundTrip<T>(value: T): Unit where T <: TSerializable<T>, Equatable<T> {
    let writeTransport = TMemoryBufferTransport()
    let writeProtocol = TBinaryProtocol(writeTransport)
    
    // Write
    value.write(writeProtocol)
    
    // Read back
    let readTransport = TMemoryBufferTransport(writeTransport.writeBuffer)
    let readProtocol = TBinaryProtocol(readTransport)
    let readValue = T.read(readProtocol)
    
    // Verify
    assert(value == readValue, "Round-trip failed")
}

// Test
testRoundTrip(42 as Int32)
testRoundTrip("Hello" as String)
testRoundTrip(true as Bool)
```

## Performance Considerations

- Built-in implementations are highly optimized
- Struct serialization has overhead for field framing
- Collections have size prefix overhead
- Binary protocol is fastest
- Compact protocol is smallest
- JSON protocol is slowest but human-readable

## Error Handling

```cangjie
try {
    let value = MyStruct.read(protocol)
} catch (e: TProtocolException) {
    match (e.getType()) {
        case TProtocolException.INVALID_DATA =>
            println("Invalid data format")
        case TProtocolException.SIZE_LIMIT =>
            println("Data too large")
        case _ =>
            println("Serialization error: ${e.message}")
    }
}
```

## Notes

- Core interface for type-safe serialization
- Self-describing types (know their TType)
- Enables generic collection implementations
- All primitive types have built-in implementations
- Generated Thrift structs implement this interface
- Static methods enable construction from protocol
- Instance method enables writing to protocol
- Comparison helpers support optional field comparison
- Extensible for custom types
- Foundation of Thrift's type system
- Works with all protocol implementations
- Thread-safe when properly implemented

